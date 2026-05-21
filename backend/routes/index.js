// routes/index.js - EarthSweet All API Routes
const express  = require('express');
const bcrypt   = require('bcryptjs');
const jwt      = require('jsonwebtoken');
const multer   = require('multer');
const fs       = require('fs');
const path     = require('path');
const nodemailer = require('nodemailer');
const Stripe = require('stripe');
const { Resend } = require('resend');
const { Inngest } = require('inngest');
const { serve } = require('inngest/express');
const { PostHog } = require('posthog-node');
const db       = require('../database/db');
const { authCustomer, authAdmin } = require('../middleware/auth');
const supabase = require('../supabase');
const router   = express.Router();

const JWT_SECRET  = process.env.JWT_SECRET || 'earthsweet_secret';
const ORDER_PREFIX = process.env.ORDER_PREFIX || 'ES';
const PAYMENT_SETTINGS_KEY = 'payment_methods_config';
const DEFAULT_ADMIN_EMAIL = process.env.ADMIN_EMAIL || 'support@earthsweets.pk';
const stripe = process.env.STRIPE_SECRET_KEY ? Stripe(process.env.STRIPE_SECRET_KEY) : null;
const resend = process.env.RESEND_API_KEY ? new Resend(process.env.RESEND_API_KEY) : null;
const inngest = new Inngest({ id: process.env.INNGEST_APP_ID || 'earthsweets' });
const posthog = process.env.POSTHOG_API_KEY
  ? new PostHog(process.env.POSTHOG_API_KEY, {
      host: process.env.POSTHOG_HOST || 'https://app.posthog.com',
    })
  : null;
const DEFAULT_PRODUCT_UPLOADS_DIR = 'C:\\Users\\khize\\Downloads\\sweet\\EarthSweet_Backend\\earthsweet-backend\\uploads\\products';
const PRODUCT_UPLOADS_DIR = process.env.PRODUCT_UPLOADS_DIR || DEFAULT_PRODUCT_UPLOADS_DIR;
const LOCAL_PRODUCT_UPLOADS_DIR = path.join(__dirname, '../uploads/products');
const LOCAL_PAYMENT_UPLOADS_DIR = path.join(__dirname, '../assets/payment_screenshots');
const PAYMENT_UPLOADS_DIR = process.env.PAYMENT_UPLOADS_DIR || LOCAL_PAYMENT_UPLOADS_DIR;

const PAYMENT_METHODS = [
  {
    id: 'cod',
    name: 'Cash on Delivery',
    short_name: 'COD',
    account_name: '',
    account_number: '',
    instructions: 'Parcel receive karte waqt cash pay karein.'
  },
  {
    id: 'jazzcash',
    name: 'JazzCash',
    short_name: 'JazzCash',
    account_name: 'KHIZER ABBAS',
    account_number: '03167348579',
    instructions: 'JazzCash par payment bhej kar WhatsApp par screenshot send karein.'
  },
  {
    id: 'easypaisa',
    name: 'EasyPaisa',
    short_name: 'EasyPaisa',
    account_name: 'KHIZER ABBAS',
    account_number: '03167348579',
    instructions: 'EasyPaisa par payment bhej kar WhatsApp par screenshot send karein.'
  },
  {
    id: 'bank_transfer',
    name: 'Bank Transfer',
    short_name: 'Bank',
    account_name: 'KHIZER ABBAS',
    account_number: '03167348579',
    instructions: 'Bank transfer ke baad WhatsApp par receipt send karein.'
  },
  {
    id: 'stripe',
    name: 'Card Payment',
    short_name: 'Card',
    account_name: '',
    account_number: '',
    instructions: 'Pay securely by debit or credit card through Stripe.'
  }
];

function defaultPaymentSettings() {
  return {
    whatsapp: '923167348579',
    methods: PAYMENT_METHODS.map((method) => ({ ...method })),
  };
}

function normalizePaymentSettings(rawValue) {
  const defaults = defaultPaymentSettings();
  let parsed = rawValue;

  if (typeof rawValue === 'string' && rawValue.trim()) {
    try {
      parsed = JSON.parse(rawValue);
    } catch {
      parsed = null;
    }
  }

  if (!parsed || typeof parsed !== 'object') {
    return defaults;
  }

  const rawMethods = Array.isArray(parsed.methods) && parsed.methods.length
    ? parsed.methods
    : defaults.methods;
  const mergedMethods = rawMethods.map((method, index) => {
    const override = method && typeof method === 'object' ? method : {};
    const idSource =
      override.id ||
      override.short_name ||
      override.shortName ||
      override.name ||
      `payment_${index + 1}`;
    const id = String(idSource)
      .trim()
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '_')
      .replace(/^_+|_+$/g, '');
    const defaultMethod =
      defaults.methods.find((item) => item.id === id) ||
      defaults.methods.find((item) => item.short_name === override.short_name) ||
      {};
    return {
      ...defaultMethod,
      ...(override && typeof override === 'object' ? override : {}),
      id: id || `payment_${index + 1}`,
      name: override?.name?.toString() || defaultMethod.name || 'Payment Account',
      short_name: override?.short_name?.toString() || override?.shortName?.toString() || defaultMethod.short_name || 'Account',
      account_name: override?.account_name?.toString() || override?.accountName?.toString() || defaultMethod.account_name || '',
      account_number: override?.account_number?.toString() || override?.accountNumber?.toString() || defaultMethod.account_number || '',
      instructions: override?.instructions?.toString() || defaultMethod.instructions || '',
      enabled: override.enabled !== false,
    };
  });

  return {
    whatsapp: String(parsed.whatsapp || defaults.whatsapp),
    methods: mergedMethods,
  };
}

async function loadPaymentSettings() {
  try {
    const [rows] = await db.execute(
      'SELECT setting_val FROM site_settings WHERE setting_key = ?',
      [PAYMENT_SETTINGS_KEY]
    );
    if (!rows.length) return defaultPaymentSettings();
    return normalizePaymentSettings(rows[0]?.setting_val);
  } catch (e) {
    console.warn('Failed to load payment settings:', e.message);
    return defaultPaymentSettings();
  }
}

function paymentSettingsResponse(settings) {
  const methods = settings.methods.filter((method) => method.enabled !== false).map((method) => ({
    id: method.id,
    name: method.name,
    short_name: method.short_name,
    account_name: method.account_name,
    account_number: method.account_number,
    instructions: method.instructions,
    enabled: method.enabled !== false,
  }));

  const paymentAccount =
    methods.find((method) => method.id !== 'cod' && (method.account_name || method.account_number)) ||
    methods[0] ||
    null;

  return {
    success: true,
    whatsapp: settings.whatsapp,
    payment_account: paymentAccount
      ? {
          name: paymentAccount.account_name,
          number: paymentAccount.account_number,
        }
      : { name: '', number: '' },
    methods,
  };
}

// ── Helper ────────────────────────────────────────────────
function makeOrderNumber() {
  const d   = new Date();
  const date = `${d.getFullYear()}${String(d.getMonth()+1).padStart(2,'0')}${String(d.getDate()).padStart(2,'0')}`;
  const rand = Math.floor(1000 + Math.random() * 9000);
  return `${ORDER_PREFIX}-${date}-${rand}`;
}

function apiOrigin(req) {
  return `${req.protocol}://${req.get('host')}`;
}

function getProductUploadsDir() {
  return fs.existsSync(PRODUCT_UPLOADS_DIR) ? PRODUCT_UPLOADS_DIR : LOCAL_PRODUCT_UPLOADS_DIR;
}

function ensureDir(dirPath) {
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
}

function getPaymentUploadsDir() {
  const paymentDir = PAYMENT_UPLOADS_DIR;
  ensureDir(paymentDir);
  return paymentDir;
}

function paymentProofUrl(req, paymentProof) {
  if (!paymentProof) return '';
  if (/^https?:\/\//i.test(paymentProof)) return paymentProof;
  if (paymentProof.startsWith('/')) return `${apiOrigin(req)}${paymentProof}`;
  if (paymentProof.startsWith('uploads/') || paymentProof.startsWith('assets/')) {
    return `${apiOrigin(req)}/${paymentProof}`;
  }
  return `${apiOrigin(req)}/assets/payment_screenshots/${path.basename(paymentProof)}`;
}

function normalizePaymentStatus(value) {
  const status = String(value || 'unpaid').toLowerCase();
  return ['unpaid', 'paid', 'refunded'].includes(status) ? status : 'unpaid';
}

const paymentProofStorage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, getPaymentUploadsDir());
  },
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const safeExt =
      ['.jpg', '.jpeg', '.png', '.webp', '.gif'].includes(ext) ? ext : '.jpg';
    const name = `payment-${Date.now()}-${Math.round(Math.random() * 1e6)}${safeExt}`;
    cb(null, name);
  },
});

const uploadPaymentProof = multer({
  storage: paymentProofStorage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const allowed = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];
    const hasImageMime = file.mimetype?.startsWith('image/');
    const hasImageExt = allowed.includes(ext);
    if (!hasImageMime && !hasImageExt) {
      return cb(new Error('Only image files are allowed (jpg, png, webp, gif)'));
    }
    return cb(null, true);
  },
});

function getUploadFiles() {
  const imagesDir = getProductUploadsDir();
  if (!fs.existsSync(imagesDir)) return [];
  return fs.readdirSync(imagesDir)
    .filter((file) => /\.(jpg|jpeg|png|webp|gif|jfif)$/i.test(file))
    .sort();
}

function productImageUrl(req, imageUrl, fallbackIndex = 0) {
  if (imageUrl && /^https?:\/\//i.test(imageUrl)) return imageUrl;
  if (imageUrl && imageUrl.startsWith('/')) return `${apiOrigin(req)}${imageUrl}`;
  if (imageUrl && imageUrl.startsWith('uploads/')) return `${apiOrigin(req)}/${imageUrl}`;
  if (imageUrl && imageUrl.startsWith('assets/')) {
    const files = getUploadFiles();
    if (!files.length) return imageUrl;
    return `${apiOrigin(req)}/uploads/products/${files[fallbackIndex % files.length]}`;
  }
  if (imageUrl) return `${apiOrigin(req)}/uploads/products/${path.basename(imageUrl)}`;

  const files = getUploadFiles();
  if (!files.length) return '';
  return `${apiOrigin(req)}/uploads/products/${files[fallbackIndex % files.length]}`;
}

function productPayload(req, product, index = 0) {
  return {
    ...product,
    name: product.name_en || product.name || '',
    description: product.description_en || product.description || '',
    image: productImageUrl(req, product.image_url || product.image, (product.id || index) - 1),
    category: product.category_name || product.category || 'EarthSweet',
    stock: Number(product.stock_qty ?? product.stock ?? 0),
    sold: Number(product.total_sold ?? product.sold ?? 0),
    rating: Number(product.rating ?? 4.7),
    reviews: Number(product.reviews ?? Math.max(10, product.total_sold || 12)),
    badge: product.badge || (product.is_featured ? 'Featured' : null),
    price: Number(product.price || 0)
  };
}

function formatMoney(value) {
  return `Rs. ${Number(value || 0).toLocaleString('en-PK', {
    minimumFractionDigits: 0,
    maximumFractionDigits: 0
  })}`;
}

function normalizePaymentMethod(value) {
  const method = String(value || 'cod')
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/^_+|_+$/g, '');
  return method || 'cod';
}

function escapeHtml(value) {
  return String(value || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function mailTransport() {
  const host = process.env.SMTP_HOST;
  const user = process.env.SMTP_USER;
  const pass = process.env.SMTP_PASS;
  if (!host || !user || !pass) return null;

  return nodemailer.createTransport({
    host,
    port: Number(process.env.SMTP_PORT || 587),
    secure: process.env.SMTP_SECURE === 'true',
    auth: { user, pass },
  });
}

function captureEvent(distinctId, event, properties = {}) {
  if (!posthog) return;
  posthog.capture({
    distinctId: distinctId || 'anonymous',
    event,
    properties,
  });
}

async function getAdminEmail() {
  const [settingRows] = await db.execute(
    "SELECT setting_val FROM site_settings WHERE setting_key IN ('admin_email', 'email') ORDER BY FIELD(setting_key, 'admin_email', 'email') LIMIT 1"
  );
  const settingEmail = settingRows[0]?.setting_val?.toString().trim();
  if (settingEmail && settingEmail.includes('@')) return settingEmail;

  const [adminRows] = await db.execute(
    'SELECT email FROM admins WHERE is_active = 1 AND email IS NOT NULL AND email != "" ORDER BY id ASC LIMIT 1'
  );
  const adminEmail = adminRows[0]?.email?.toString().trim();
  if (adminEmail && adminEmail.includes('@')) return adminEmail;

  return DEFAULT_ADMIN_EMAIL;
}

async function sendContactEmail(messageData) {
  if (resend) {
    const to = await getAdminEmail();
    await resend.emails.send({
      from: process.env.RESEND_FROM || 'EarthSweets <onboarding@resend.dev>',
      to,
      replyTo: messageData.email || undefined,
      subject: `New EarthSweets message from ${messageData.name}`,
      html: `
        <h2>New EarthSweets message</h2>
        <p><strong>Name:</strong> ${escapeHtml(messageData.name)}</p>
        <p><strong>Phone:</strong> ${escapeHtml(messageData.phone || '-')}</p>
        <p><strong>Email:</strong> ${escapeHtml(messageData.email || '-')}</p>
        <p><strong>Message:</strong></p>
        <p>${escapeHtml(messageData.message).replace(/\n/g, '<br>')}</p>
      `,
    });
    return true;
  }

  const transport = mailTransport();
  if (!transport) {
    console.warn('Resend/SMTP not configured. Message saved in admin only.');
    return false;
  }

  const to = await getAdminEmail();
  await transport.sendMail({
    from: process.env.SMTP_FROM || process.env.SMTP_USER,
    to,
    replyTo: messageData.email || undefined,
    subject: `New EarthSweets message from ${messageData.name}`,
    text: [
      `Name: ${messageData.name}`,
      `Phone: ${messageData.phone || '-'}`,
      `Email: ${messageData.email || '-'}`,
      '',
      messageData.message,
    ].join('\n'),
    html: `
      <h2>New EarthSweets message</h2>
      <p><strong>Name:</strong> ${escapeHtml(messageData.name)}</p>
      <p><strong>Phone:</strong> ${escapeHtml(messageData.phone || '-')}</p>
      <p><strong>Email:</strong> ${escapeHtml(messageData.email || '-')}</p>
      <p><strong>Message:</strong></p>
      <p>${escapeHtml(messageData.message).replace(/\n/g, '<br>')}</p>
    `,
  });
  return true;
}

async function sendOrderEmail(orderData) {
  if (!resend) return false;
  const to = await getAdminEmail();
  await resend.emails.send({
    from: process.env.RESEND_FROM || 'EarthSweets <onboarding@resend.dev>',
    to,
    subject: `New EarthSweets order ${orderData.order_number}`,
    html: `
      <h2>New order received</h2>
      <p><strong>Order:</strong> ${escapeHtml(orderData.order_number)}</p>
      <p><strong>Customer:</strong> ${escapeHtml(orderData.customer_name)}</p>
      <p><strong>Phone:</strong> ${escapeHtml(orderData.customer_phone)}</p>
      <p><strong>City:</strong> ${escapeHtml(orderData.customer_city)}</p>
      <p><strong>Total:</strong> ${escapeHtml(formatMoney(orderData.total_amount))}</p>
      <p><strong>Payment:</strong> ${escapeHtml(orderData.payment_method)}</p>
    `,
  });
  return true;
}

const contactMessageEmail = inngest.createFunction(
  { id: 'contact-message-email', triggers: { event: 'contact/message.created' } },
  async ({ event }) => {
    await sendContactEmail(event.data);
    captureEvent(event.data.email || event.data.phone || 'anonymous', 'contact_message_email_sent', {
      message_id: event.data.id,
    });
    return { ok: true };
  }
);

const orderCreatedEmail = inngest.createFunction(
  { id: 'order-created-email', triggers: { event: 'order/created' } },
  async ({ event }) => {
    await sendOrderEmail(event.data);
    captureEvent(event.data.customer_phone || 'anonymous', 'order_email_sent', {
      order_number: event.data.order_number,
      total_amount: event.data.total_amount,
    });
    return { ok: true };
  }
);

const inngestFunctions = [contactMessageEmail, orderCreatedEmail];

async function createStripeCheckoutSession(req, order) {
  if (!stripe) {
    throw new Error('Stripe is not configured. Set STRIPE_SECRET_KEY.');
  }

  const appUrl = process.env.APP_URL || req.get('origin') || 'http://localhost:3000';
  const currency = (process.env.STRIPE_CURRENCY || 'pkr').toLowerCase();
  const lineItems = order.items.map(({ product, qty }) => ({
    price_data: {
      currency,
      product_data: { name: product.name_en },
      unit_amount: Math.max(1, Math.round(Number(product.price || 0) * 100)),
    },
    quantity: qty,
  }));

  if (Number(order.delivery_fee || 0) > 0) {
    lineItems.push({
      price_data: {
        currency,
        product_data: { name: 'Delivery fee' },
        unit_amount: Math.max(1, Math.round(Number(order.delivery_fee || 0) * 100)),
      },
      quantity: 1,
    });
  }

  return stripe.checkout.sessions.create({
    mode: 'payment',
    line_items: lineItems,
    success_url: `${appUrl}/orders?payment=success&session_id={CHECKOUT_SESSION_ID}`,
    cancel_url: `${appUrl}/orders?payment=cancelled`,
    customer_email: order.customer_email || undefined,
    metadata: {
      order_id: String(order.order_id),
      order_number: order.order_number,
      customer_phone: order.customer_phone,
    },
  });
}

// ============================================================
// PUBLIC ROUTES
// ============================================================

router.use('/inngest', serve({ client: inngest, functions: inngestFunctions }));

// Health check
router.get('/health', (req, res) => {
  res.json({ success: true, message: '🌿 EarthSweet API is running!', time: new Date() });
});

router.post('/stripe/webhook', async (req, res) => {
  if (!stripe) {
    return res.status(400).json({ success: false, message: 'Stripe not configured' });
  }

  let event;
  try {
    const webhookSecret = process.env.STRIPE_WEBHOOK_SECRET;
    event = webhookSecret
      ? stripe.webhooks.constructEvent(req.body, req.headers['stripe-signature'], webhookSecret)
      : JSON.parse(req.body.toString('utf8'));
  } catch (e) {
    return res.status(400).send(`Webhook Error: ${e.message}`);
  }

  try {
    if (event.type === 'checkout.session.completed') {
      const session = event.data.object;
      const orderId = session.metadata?.order_id;
      if (orderId) {
        await db.execute(
          "UPDATE orders SET payment_status = 'paid', status = 'confirmed', confirmed_at = COALESCE(confirmed_at, NOW()) WHERE id = ?",
          [orderId]
        );
      }
      captureEvent(session.metadata?.customer_phone || session.customer_email || 'anonymous', 'stripe_payment_succeeded', {
        order_id: orderId,
        order_number: session.metadata?.order_number,
        amount_total: session.amount_total,
        currency: session.currency,
      });
    }
    res.json({ received: true });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Webhook handling failed' });
  }
});

// ── Products ─────────────────────────────────────────────
router.get('/products', async (req, res) => {
  try {
    const { category, featured, search } = req.query;
    let sql = `
      SELECT p.*, c.name_en as category_name, c.slug as category_slug
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.is_active = 1`;
    const params = [];

    if (category) {
      sql += ' AND c.slug = ?';
      params.push(category);
    }
    if (featured === 'true') {
      sql += ' AND p.is_featured = 1';
    }
    if (search) {
      sql += ' AND (p.name_en LIKE ? OR p.name_ur LIKE ?)';
      params.push(`%${search}%`, `%${search}%`);
    }
    sql += ' ORDER BY p.is_featured DESC, p.id ASC';

    const [products] = await db.execute(sql, params);
    res.json({
      success: true,
      products: products.map((product, index) => productPayload(req, product, index))
    });
  } catch (e) {
    console.error('GET /products error:', e.message);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Single product by slug
router.get('/products/:slug', async (req, res) => {
  try {
    const [rows] = await db.execute(
      'SELECT * FROM products WHERE slug = ? AND is_active = 1',
      [req.params.slug]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'Product not found' });
    res.json({ success: true, product: productPayload(req, rows[0]) });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.get('/payment-methods', async (req, res) => {
  try {
    const settings = await loadPaymentSettings();
    res.json(paymentSettingsResponse(settings));
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.post('/newsletter', async (req, res) => {
  try {
    const email = String(req.body.email || '').trim().toLowerCase();
    if (!email || !email.includes('@')) {
      return res.status(400).json({ success: false, message: 'Valid email required' });
    }
    await db.execute(`
      CREATE TABLE IF NOT EXISTS newsletter_subscribers (
        id INT AUTO_INCREMENT PRIMARY KEY,
        email VARCHAR(150) UNIQUE NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);
    await db.execute(
      'INSERT IGNORE INTO newsletter_subscribers (email) VALUES (?)',
      [email]
    );
    res.json({ success: true, message: 'Subscribed successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Categories ───────────────────────────────────────────
router.get('/categories', async (req, res) => {
  try {
    const [categories] = await db.execute(
      'SELECT * FROM categories WHERE is_active = 1 ORDER BY sort_order'
    );
    res.json({ success: true, categories });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Cities ───────────────────────────────────────────────
router.get('/cities', async (req, res) => {
  try {
    const [cities] = await db.execute(
      'SELECT * FROM delivery_cities WHERE is_active = 1 ORDER BY sort_order'
    );
    res.json({ success: true, cities });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Payment proof upload ───────────────────────────────
router.post('/payment-proof', authCustomer, (req, res) => {
  uploadPaymentProof.single('file')(req, res, (err) => {
    if (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'File missing' });
    }
    const url = `${apiOrigin(req)}/assets/payment_screenshots/${req.file.filename}`;
    return res.json({ success: true, url, filename: req.file.filename });
  });
});

// ── Orders (public track) ────────────────────────────────
router.get('/orders/:orderNumber', async (req, res) => {
  try {
    const [orders] = await db.execute(
      'SELECT * FROM orders WHERE order_number = ?',
      [req.params.orderNumber.toUpperCase()]
    );
    if (!orders.length) return res.status(404).json({ success: false, message: 'Order not found' });

    const [items] = await db.execute(
      'SELECT * FROM order_items WHERE order_id = ?',
      [orders[0].id]
    );
    res.json({ success: true, order: { ...orders[0], items } });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Place Order ──────────────────────────────────────────
router.post('/orders', async (req, res) => {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const {
      customer_name, customer_phone, customer_city,
      delivery_address, payment_method = 'cod',
      items = [], notes, customer_id, payment_proof_url
    } = req.body;
    const finalPaymentMethod = normalizePaymentMethod(payment_method);
    if (finalPaymentMethod === 'stripe' && !stripe) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Stripe is not configured yet' });
    }

    if (!customer_name || !customer_phone || !customer_city) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'Name, phone, city required' });
    }
    if (!items.length) {
      await conn.rollback();
      return res.status(400).json({ success: false, message: 'No items in order' });
    }

    // Get delivery fee
    const [cityRows] = await conn.execute(
      'SELECT delivery_fee FROM delivery_cities WHERE city_name = ? AND is_active = 1',
      [customer_city]
    );
    const [settingRows] = await conn.execute(
      "SELECT setting_val FROM site_settings WHERE setting_key = 'default_delivery_fee'"
    );
    const deliveryFee = cityRows.length ? parseFloat(cityRows[0].delivery_fee) : parseFloat(settingRows[0]?.setting_val || 200);

    // Calculate totals
    let subtotal = 0;
    const orderItems = [];
    for (const item of items) {
      const [prod] = await conn.execute(
        'SELECT id, name_en, price, unit, stock_qty FROM products WHERE id = ? AND is_active = 1',
        [item.product_id]
      );
      if (!prod.length) continue;
      const p = prod[0];
      const qty = parseInt(item.quantity) || 1;
      const lineTotal = parseFloat(p.price) * qty;
      subtotal += lineTotal;
      orderItems.push({ product: p, qty, lineTotal });
    }

    const totalAmount = subtotal + deliveryFee;
    const orderNumber = makeOrderNumber();

    // Insert order
    const [result] = await conn.execute(
      `INSERT INTO orders
        (order_number, customer_id, customer_name, customer_phone, customer_city,
         delivery_address, subtotal, delivery_fee, total_amount, payment_method,
         payment_proof_url, notes)
       VALUES (?,?,?,?,?,?,?,?,?,?,?,?)`,
      [orderNumber, customer_id || null, customer_name, customer_phone,
       customer_city, delivery_address || '', subtotal, deliveryFee, totalAmount,
       finalPaymentMethod, payment_proof_url || null, notes || '']
    );
    const orderId = result.insertId;

    // Insert items
    for (const { product: p, qty, lineTotal } of orderItems) {
      await conn.execute(
        `INSERT INTO order_items (order_id, product_id, product_name, product_unit, quantity, unit_price, total_price)
         VALUES (?,?,?,?,?,?,?)`,
        [orderId, p.id, p.name_en, p.unit, qty, p.price, lineTotal]
      );
      await conn.execute(
        'UPDATE products SET stock_qty = stock_qty - ?, total_sold = total_sold + ? WHERE id = ?',
        [qty, qty, p.id]
      );
    }

    // Update customer order count
    if (customer_id) {
      await conn.execute(
        'UPDATE customers SET total_orders = total_orders + 1 WHERE id = ?',
        [customer_id]
      );
    }

    await conn.commit();

    let checkoutSession = null;
    if (finalPaymentMethod === 'stripe') {
      checkoutSession = await createStripeCheckoutSession(req, {
        order_id: orderId,
        order_number: orderNumber,
        customer_name,
        customer_phone,
        customer_city,
        customer_email: req.body.customer_email || req.body.email,
        total_amount: totalAmount,
        delivery_fee: deliveryFee,
        items: orderItems,
      });
    }

    const orderEvent = {
      order_id: orderId,
      order_number: orderNumber,
      customer_name,
      customer_phone,
      customer_city,
      total_amount: totalAmount,
      payment_method: finalPaymentMethod,
    };
    inngest.send({ name: 'order/created', data: orderEvent }).catch((err) => {
      console.error('Inngest order event failed:', err.message);
    });
    captureEvent(customer_phone, 'order_created', orderEvent);

    res.json({
      success: true,
      message: 'Order placed successfully!',
      order_number: orderNumber,
      total_amount: totalAmount,
      delivery_fee: deliveryFee,
      subtotal,
      payment_method: finalPaymentMethod,
      payment_proof_url: payment_proof_url || null,
      payment_account: ['cod', 'stripe'].includes(finalPaymentMethod) ? null : {
        name: 'KHIZER ABBAS',
        number: '03167348579'
      },
      checkout_url: checkoutSession?.url || null,
      stripe_session_id: checkoutSession?.id || null,
    });
  } catch (e) {
    await conn.rollback();
    console.error('POST /orders error:', e.message);
    res.status(500).json({ success: false, message: 'Order failed: ' + e.message });
  } finally {
    conn.release();
  }
});

// ── Auth ─────────────────────────────────────────────────
router.post('/auth/register', async (req, res) => {
  try {
    const { full_name, phone, password, city, email } = req.body;
    if (!full_name || !phone || !password) {
      return res.status(400).json({ success: false, message: 'Name, phone, password required' });
    }
    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Password min 6 characters' });
    }
    const hash = await bcrypt.hash(password, 10);
    const [result] = await db.execute(
      'INSERT INTO customers (full_name, phone, email, city, password) VALUES (?,?,?,?,?)',
      [full_name, phone, email || null, city || null, hash]
    );
    const token = jwt.sign({ id: result.insertId, phone, isCustomer: true }, JWT_SECRET, { expiresIn: '30d' });
    res.json({
      success: true,
      message: 'Account created!',
      token,
      customer: { id: result.insertId, full_name, phone, city }
    });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ success: false, message: 'Phone already registered' });
    }
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.post('/auth/login', async (req, res) => {
  try {
    const { phone, password } = req.body;
    if (!phone || !password) {
      return res.status(400).json({ success: false, message: 'Phone and password required' });
    }
    const [rows] = await db.execute(
      'SELECT * FROM customers WHERE phone = ? AND is_active = 1', [phone]
    );
    if (!rows.length) return res.status(401).json({ success: false, message: 'Invalid credentials' });

    const ok = await bcrypt.compare(password, rows[0].password);
    if (!ok) return res.status(401).json({ success: false, message: 'Invalid credentials' });

    const token = jwt.sign({ id: rows[0].id, phone, isCustomer: true }, JWT_SECRET, { expiresIn: '30d' });
    res.json({
      success: true,
      token,
      customer: {
        id: rows[0].id, full_name: rows[0].full_name,
        phone: rows[0].phone, city: rows[0].city
      }
    });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.get('/auth/me', authCustomer, async (req, res) => {
  try {
    const [rows] = await db.execute(
      'SELECT id, full_name, phone, email, city, total_orders, created_at FROM customers WHERE id = ?',
      [req.user.id]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'User not found' });

    const [orders] = await db.execute(
      'SELECT id, order_number, total_amount, status, created_at FROM orders WHERE customer_id = ? ORDER BY created_at DESC LIMIT 10',
      [req.user.id]
    );
    res.json({ success: true, customer: rows[0], orders });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Contact ──────────────────────────────────────────────
router.post('/contact', async (req, res) => {
  try {
    const name = String(req.body.name || '').trim();
    const phone = String(req.body.phone || '').trim();
    const email = String(req.body.email || '').trim().toLowerCase();
    const message = String(req.body.message || '').trim();
    if (!name || !message) {
      return res.status(400).json({ success: false, message: 'Name and message required' });
    }
    if (email && !email.includes('@')) {
      return res.status(400).json({ success: false, message: 'Valid email required' });
    }
    const [result] = await db.execute(
      'INSERT INTO contact_messages (name, phone, email, message) VALUES (?,?,?,?)',
      [name, phone || null, email || null, message]
    );
    const messageEvent = { id: result.insertId, name, phone, email, message };
    inngest.send({ name: 'contact/message.created', data: messageEvent }).catch((err) => {
      console.error('Inngest contact event failed:', err.message);
    });
    captureEvent(email || phone || 'anonymous', 'contact_message_created', {
      message_id: result.insertId,
    });
    res.json({
      success: true,
      message: 'Message received! We will contact you soon.',
      email_queued: true,
    });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ============================================================
// ADMIN ROUTES
// ============================================================

// Admin Login
router.post('/admin/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    if (!username || !password) {
      return res.status(400).json({ success: false, message: 'Username and password required' });
    }
    const [rows] = await db.execute(
      'SELECT * FROM admins WHERE username = ? AND is_active = 1', [username]
    );
    if (!rows.length) return res.status(401).json({ success: false, message: 'Invalid credentials' });

    const ok = await bcrypt.compare(password, rows[0].password);
    if (!ok) return res.status(401).json({ success: false, message: 'Invalid credentials' });

    await db.execute('UPDATE admins SET last_login = NOW() WHERE id = ?', [rows[0].id]);
    const token = jwt.sign(
      { id: rows[0].id, username, role: rows[0].role, isAdmin: true },
      JWT_SECRET, { expiresIn: '7d' }
    );
    res.json({ success: true, token, admin: { id: rows[0].id, username, full_name: rows[0].full_name, role: rows[0].role } });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin Stats
router.get('/admin/stats', authAdmin, async (req, res) => {
  try {
    const [[{ total_orders }]]    = await db.execute('SELECT COUNT(*) as total_orders FROM orders');
    const [[{ pending }]]         = await db.execute("SELECT COUNT(*) as pending FROM orders WHERE status='pending'");
    const [[{ total_revenue }]]   = await db.execute("SELECT COALESCE(SUM(total_amount),0) as total_revenue FROM orders WHERE status != 'cancelled'");
    const [[{ total_customers }]] = await db.execute('SELECT COUNT(*) as total_customers FROM customers');
    const [[{ total_products }]]  = await db.execute('SELECT COUNT(*) as total_products FROM products WHERE is_active=1');
    const [[{ unread_messages }]] = await db.execute('SELECT COUNT(*) as unread_messages FROM contact_messages WHERE is_read=0');
    const [recent_orders] = await db.execute(
      'SELECT id, order_number, customer_name, total_amount, status, created_at FROM orders ORDER BY created_at DESC LIMIT 5'
    );
    res.json({
      success: true,
      stats: { total_orders, pending, total_revenue, total_customers, total_products, unread_messages },
      recent_orders
    });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.get('/admin/dashboard', authAdmin, async (req, res) => {
  try {
    const [[{ total_orders }]] = await db.execute('SELECT COUNT(*) as total_orders FROM orders');
    const [[{ pending }]] = await db.execute("SELECT COUNT(*) as pending FROM orders WHERE status='pending'");
    const [[{ total_revenue }]] = await db.execute("SELECT COALESCE(SUM(total_amount),0) as total_revenue FROM orders WHERE status != 'cancelled'");
    const [[{ total_customers }]] = await db.execute('SELECT COUNT(*) as total_customers FROM customers');
    const [[{ total_products }]] = await db.execute('SELECT COUNT(*) as total_products FROM products WHERE is_active=1');
    const [[{ low_stock }]] = await db.execute('SELECT COUNT(*) as low_stock FROM products WHERE is_active=1 AND stock_qty <= 25');
    const [[{ out_of_stock }]] = await db.execute('SELECT COUNT(*) as out_of_stock FROM products WHERE is_active=1 AND stock_qty <= 0');
    const [[{ unread_messages }]] = await db.execute('SELECT COUNT(*) as unread_messages FROM contact_messages WHERE is_read=0');

    const [recentOrders] = await db.execute(`
      SELECT order_number, customer_name, total_amount, status, created_at
      FROM orders
      ORDER BY created_at DESC
      LIMIT 6
    `);
    const [topProducts] = await db.execute(`
      SELECT p.*, c.name_en as category_name, (p.total_sold * p.price) as revenue
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.is_active = 1
      ORDER BY p.total_sold DESC, p.id DESC
      LIMIT 6
    `);
    const [recentMessages] = await db.execute(`
      SELECT id, name, phone, email, message, is_read, created_at
      FROM contact_messages
      ORDER BY created_at DESC
      LIMIT 5
    `);

    const salesValues = [0, 0, 0, 0, 0, 0, Number(total_revenue || 0)];
    const orderValues = [0, 0, 0, 0, 0, 0, Number(total_orders || 0)];
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Today'];

    res.json({
      success: true,
      stats: [
        { label: 'Total Orders', value: String(total_orders), delta: `${pending} pending` },
        { label: 'Total Sales', value: formatMoney(total_revenue), delta: 'Live database' },
        { label: 'Total Customers', value: String(total_customers), delta: 'Registered' },
        { label: 'Total Products', value: String(total_products), delta: `${low_stock} low stock` },
        { label: 'Payment Methods', value: '4', delta: 'COD, JazzCash, EasyPaisa, Bank' },
      ],
      sales: { labels, values: salesValues },
      orders: { labels, values: orderValues },
      recent_orders: recentOrders.map((order) => ({
        id: `#${order.order_number}`,
        customer: order.customer_name,
        date: order.created_at,
        amount: formatMoney(order.total_amount),
        status: order.status,
      })),
      top_products: topProducts.map((product, index) => ({
        name: product.name_en,
        image: productPayload(req, product, index).image,
        sold: Number(product.total_sold || 0),
        revenue: Number(product.revenue || 0),
      })),
      recent_messages: recentMessages,
      mini_stats: [
        { label: 'Low Stock Products', value: String(low_stock), link: 'View Products' },
        { label: 'Out of Stock Products', value: String(out_of_stock), link: 'View Products' },
        { label: 'Unread Messages', value: String(unread_messages), link: 'View Messages' },
        { label: 'WhatsApp Number', value: '03167348579', link: 'KHIZER ABBAS' },
        { label: 'Pending Orders', value: String(pending), link: 'View Orders' },
      ],
    });
  } catch (e) {
    console.error('GET /admin/dashboard error:', e.message);
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - All Orders
router.get('/admin/orders', authAdmin, async (req, res) => {
  try {
    const { status, page = 1, limit = 20 } = req.query;
    let sql = 'SELECT * FROM orders';
    const params = [];
    if (status) { sql += ' WHERE status = ?'; params.push(status); }
    sql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
    params.push(parseInt(limit), (parseInt(page) - 1) * parseInt(limit));
    const [orders] = await db.execute(sql, params);
    res.json({ success: true, orders });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Update Order Status
router.patch('/admin/orders/:id/status', authAdmin, async (req, res) => {
  try {
    const { status } = req.body;
    const valid = ['pending','confirmed','processing','shipped','delivered','cancelled'];
    if (!valid.includes(status)) {
      return res.status(400).json({ success: false, message: 'Invalid status' });
    }
    const timeFields = {
      confirmed: 'confirmed_at',
      shipped:   'shipped_at',
      delivered: 'delivered_at'
    };
    let sql = 'UPDATE orders SET status = ?';
    const params = [status];
    if (timeFields[status]) { sql += `, ${timeFields[status]} = NOW()`; }
    sql += ' WHERE id = ?';
    params.push(req.params.id);
    await db.execute(sql, params);
    res.json({ success: true, message: 'Status updated' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Payments list and screenshot records
router.get('/admin/payments', authAdmin, async (req, res) => {
  try {
    const { status } = req.query;
    const where = [];
    const params = [];

    if (status) {
      const finalStatus = normalizePaymentStatus(status);
      where.push('payment_status = ?');
      params.push(finalStatus);
    }

    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : '';
    const [rows] = await db.execute(
      `SELECT id, order_number, customer_name, customer_phone, customer_city,
              total_amount, status, payment_method, payment_status,
              payment_proof_url, created_at
       FROM orders
       ${whereSql}
       ORDER BY created_at DESC`,
      params
    );

    res.json({
      success: true,
      payments: rows.map((row) => ({
        ...row,
        payment_proof_url: paymentProofUrl(req, row.payment_proof_url),
      })),
    });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.patch('/admin/payments/:id/status', authAdmin, async (req, res) => {
  try {
    const paymentStatus = normalizePaymentStatus(req.body.payment_status);
    await db.execute(
      'UPDATE orders SET payment_status = ? WHERE id = ?',
      [paymentStatus, req.params.id]
    );
    res.json({ success: true, message: 'Payment status updated' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.post('/admin/payments/:id/proof', authAdmin, (req, res) => {
  uploadPaymentProof.single('file')(req, res, async (err) => {
    if (err) {
      return res.status(400).json({ success: false, message: err.message });
    }
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'File missing' });
    }

    try {
      const dbUrl = `/assets/payment_screenshots/${req.file.filename}`;
      await db.execute(
        'UPDATE orders SET payment_proof_url = ? WHERE id = ?',
        [dbUrl, req.params.id]
      );
      return res.json({
        success: true,
        message: 'Payment screenshot saved',
        url: `${apiOrigin(req)}${dbUrl}`,
        filename: req.file.filename,
      });
    } catch (e) {
      return res.status(500).json({ success: false, message: 'Server error' });
    }
  });
});

// Admin - Product images from the configured uploads/products folder
router.get('/admin/product-images', authAdmin, async (req, res) => {
  try {
    const files = getUploadFiles();
    const images = files.map((file) => ({
      name: file,
      url: `${apiOrigin(req)}/uploads/products/${file}`
    }));
    res.json({ success: true, images });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Products used by the Flutter admin panel
router.get('/admin/products', authAdmin, async (req, res) => {
  try {
    const [products] = await db.execute(`
      SELECT p.*, c.name_en as category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      ORDER BY p.created_at DESC, p.id DESC
    `);
    res.json({
      success: true,
      products: products.map((product, index) => productPayload(req, product, index))
    });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.post('/admin/products', authAdmin, async (req, res) => {
  try {
    const {
      category_id,
      name_en,
      name_ur,
      slug,
      description_en,
      description_ur,
      price,
      price_wholesale,
      unit,
      stock_qty,
      badge,
      emoji,
      image_url,
      is_featured
    } = req.body;

    if (!name_en || !price) {
      return res.status(400).json({ success: false, message: 'Name and price required' });
    }

    const finalSlug = (slug || name_en)
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '');

    const [result] = await db.execute(`
      INSERT INTO products (
        category_id, name_en, name_ur, slug, description_en, description_ur,
        price, price_wholesale, unit, stock_qty, badge, emoji, image_url,
        is_featured, is_active
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
    `, [
      category_id || null,
      name_en,
      name_ur || '',
      finalSlug,
      description_en || '',
      description_ur || '',
      price,
      price_wholesale || null,
      unit || 'kg',
      stock_qty || 0,
      badge || null,
      emoji || '🌾',
      image_url || null,
      is_featured ? 1 : 0
    ]);

    const [rows] = await db.execute('SELECT * FROM products WHERE id = ?', [result.insertId]);
    res.json({
      success: true,
      message: 'Product added successfully',
      product: rows.length ? productPayload(req, rows[0]) : null
    });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ success: false, message: 'Slug already exists' });
    }
    res.status(500).json({ success: false, message: e.message || 'Server error' });
  }
});

router.put('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    const allowed = [
      'category_id', 'name_en', 'name_ur', 'slug', 'description_en',
      'description_ur', 'price', 'price_wholesale', 'unit', 'stock_qty',
      'badge', 'emoji', 'image_url', 'is_featured', 'is_active'
    ];
    const updates = [];
    const values = [];

    for (const field of allowed) {
      if (req.body[field] !== undefined) {
        updates.push(`${field} = ?`);
        if (field === 'is_featured' || field === 'is_active') {
          values.push(req.body[field] ? 1 : 0);
        } else {
          values.push(req.body[field]);
        }
      }
    }

    if (!updates.length) {
      return res.status(400).json({ success: false, message: 'No fields to update' });
    }

    values.push(req.params.id);
    await db.execute(`UPDATE products SET ${updates.join(', ')} WHERE id = ?`, values);
    res.json({ success: true, message: 'Product updated successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: e.message || 'Server error' });
  }
});

router.delete('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    await db.execute('UPDATE products SET is_active = 0 WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Product deleted successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Products
router.get('/admin/products', authAdmin, async (req, res) => {
  try {
    const [products] = await db.execute(
      'SELECT p.*, c.name_en as category_name FROM products p LEFT JOIN categories c ON p.category_id=c.id ORDER BY p.id DESC'
    );
    res.json({ success: true, products });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.post('/admin/products', authAdmin, async (req, res) => {
  try {
    const { category_id, name_en, name_ur, slug, description_en, description_ur,
            price, price_wholesale, unit, stock_qty, badge, emoji, is_featured } = req.body;
    if (!name_en || !price) {
      return res.status(400).json({ success: false, message: 'Name and price required' });
    }
    const [result] = await db.execute(
      `INSERT INTO products (category_id,name_en,name_ur,slug,description_en,description_ur,
        price,price_wholesale,unit,stock_qty,badge,emoji,is_featured)
       VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)`,
      [category_id||null, name_en, name_ur||'',
       slug || name_en.toLowerCase().replace(/\s+/g,'-'),
       description_en||'', description_ur||'',
       price, price_wholesale||null, unit||'kg',
       stock_qty||0, badge||null, emoji||'🌾', is_featured?1:0]
    );
    res.json({ success: true, message: 'Product added!', id: result.insertId });
  } catch (e) {
    if (e.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ success: false, message: 'Slug already exists' });
    }
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.put('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    const { name_en, name_ur, description_en, description_ur, price, price_wholesale,
            unit, stock_qty, badge, emoji, is_featured, is_active, category_id } = req.body;
    await db.execute(
      `UPDATE products SET category_id=?,name_en=?,name_ur=?,description_en=?,
        description_ur=?,price=?,price_wholesale=?,unit=?,stock_qty=?,badge=?,
        emoji=?,is_featured=?,is_active=? WHERE id=?`,
      [category_id||null, name_en, name_ur||'', description_en||'', description_ur||'',
       price, price_wholesale||null, unit||'kg', stock_qty||0, badge||null,
       emoji||'🌾', is_featured?1:0, is_active!==false?1:0, req.params.id]
    );
    res.json({ success: true, message: 'Product updated!' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.delete('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    await db.execute('UPDATE products SET is_active = 0 WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Product deleted' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Customers
router.get('/admin/customers', authAdmin, async (req, res) => {
  try {
    const [customers] = await db.execute(
      'SELECT id, full_name, phone, email, city, total_orders, created_at FROM customers ORDER BY created_at DESC'
    );
    res.json({ success: true, customers });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Messages
router.get('/admin/messages', authAdmin, async (req, res) => {
  try {
    const [messages] = await db.execute(
      'SELECT * FROM contact_messages ORDER BY created_at DESC'
    );
    res.json({ success: true, messages });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.patch('/admin/messages/:id/read', authAdmin, async (req, res) => {
  try {
    await db.execute(
      'UPDATE contact_messages SET is_read = ? WHERE id = ?',
      [req.body.is_read === false ? 0 : 1, req.params.id]
    );
    res.json({ success: true, message: 'Message updated' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Admin - Settings
router.get('/admin/settings', authAdmin, async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM site_settings');
    const settings = {};
    rows.forEach(r => settings[r.setting_key] = r.setting_val);
    res.json({ success: true, settings });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

router.put('/admin/settings', authAdmin, async (req, res) => {
  try {
    const entries = Object.entries(req.body);
    for (const [key, val] of entries) {
      const storedVal = typeof val === 'object' && val !== null ? JSON.stringify(val) : val;
      await db.execute(
        'INSERT INTO site_settings (setting_key, setting_val) VALUES (?,?) ON DUPLICATE KEY UPDATE setting_val=?',
        [key, storedVal, storedVal]
      );
    }
    res.json({ success: true, message: 'Settings saved!' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// ── Admin Products Management ────────────────────────────
// Get all products (admin)
router.get('/admin/products', authAdmin, async (req, res) => {
  try {
    const [products] = await db.execute(`
      SELECT p.*, c.name_en as category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      ORDER BY p.created_at DESC
    `);
    res.json({ success: true, products });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Get available product images
router.get('/admin/product-images', authAdmin, async (req, res) => {
  try {
    const imagesDir = path.join(__dirname, '../uploads/products');
    if (!fs.existsSync(imagesDir)) {
      return res.json({ success: true, images: [] });
    }
    
    const files = fs.readdirSync(imagesDir);
    const images = files
      .filter(f => /\.(jpg|jpeg|png|webp|gif)$/i.test(f))
      .map(f => ({
        name: f,
        url: `/uploads/products/${f}`
      }));
    
    res.json({ success: true, images });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Upload an image to Supabase Storage (multipart form-data, field: file)
const supabaseUpload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 5 * 1024 * 1024 } }).single('file');
router.post('/admin/supabase/upload', authAdmin, (req, res) => {
  if (!supabase || supabase.isConfigured === false) {
    return res.status(500).json({ success: false, message: 'Supabase not configured. Set SUPABASE_URL and SUPABASE_SERVICE_ROLE (or SUPABASE_KEY).' });
  }

  supabaseUpload(req, res, async (err) => {
    if (err) return res.status(400).json({ success: false, message: err.message });
    if (!req.file) return res.status(400).json({ success: false, message: 'File missing' });

    try {
      const bucket = process.env.SUPABASE_BUCKET || 'products';
      const ext = path.extname(req.file.originalname || '') || '.jpg';
      const name = `product-${Date.now()}-${Math.round(Math.random() * 1e6)}${ext}`;

      const { data, error: uploadError } = await supabase.storage.from(bucket).upload(name, req.file.buffer, {
        contentType: req.file.mimetype,
        upsert: false
      });
      if (uploadError) throw uploadError;

      const publicUrl = supabase.storage.from(bucket).getPublicUrl(name).publicURL;

      // Optionally associate with a product id if provided
      if (req.body.product_id) {
        try {
          await db.execute('UPDATE products SET image_url = ? WHERE id = ?', [publicUrl, req.body.product_id]);
        } catch (e) {
          console.warn('Failed to attach image_url to product:', e.message);
        }
      }

      res.json({ success: true, url: publicUrl, key: data?.path || name });
    } catch (e) {
      console.error('Supabase upload error:', e.message || e);
      res.status(500).json({ success: false, message: e.message || 'Upload failed' });
    }
  });
});

// Add new product
router.post('/admin/products', authAdmin, async (req, res) => {
  try {
    const {
      category_id, name_en, name_ur, slug, 
      description_en, description_ur, price, 
      image_url, badge, emoji, is_featured, stock_qty
    } = req.body;

    if (!name_en || !price) {
      return res.status(400).json({ success: false, message: 'Name and price required' });
    }

    // Create slug if not provided
    const finalSlug = slug || name_en.toLowerCase().replace(/\s+/g, '-');

    await db.execute(`
      INSERT INTO products 
      (category_id, name_en, name_ur, slug, description_en, description_ur, 
       price, image_url, badge, emoji, is_featured, stock_qty, is_active)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)
    `, [
      category_id || null, name_en, name_ur || null, finalSlug,
      description_en || null, description_ur || null, price,
      image_url || null, badge || null, emoji || '🌾',
      is_featured ? 1 : 0, stock_qty || 0
    ]);

    res.json({ success: true, message: 'Product added successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: e.message || 'Server error' });
  }
});

// Update product
router.put('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    const {
      category_id, name_en, name_ur, slug,
      description_en, description_ur, price,
      image_url, badge, emoji, is_featured, stock_qty, is_active
    } = req.body;

    const updates = [];
    const values = [];

    if (name_en !== undefined) { updates.push('name_en = ?'); values.push(name_en); }
    if (name_ur !== undefined) { updates.push('name_ur = ?'); values.push(name_ur); }
    if (slug !== undefined) { updates.push('slug = ?'); values.push(slug); }
    if (description_en !== undefined) { updates.push('description_en = ?'); values.push(description_en); }
    if (description_ur !== undefined) { updates.push('description_ur = ?'); values.push(description_ur); }
    if (price !== undefined) { updates.push('price = ?'); values.push(price); }
    if (image_url !== undefined) { updates.push('image_url = ?'); values.push(image_url); }
    if (badge !== undefined) { updates.push('badge = ?'); values.push(badge); }
    if (emoji !== undefined) { updates.push('emoji = ?'); values.push(emoji); }
    if (is_featured !== undefined) { updates.push('is_featured = ?'); values.push(is_featured ? 1 : 0); }
    if (stock_qty !== undefined) { updates.push('stock_qty = ?'); values.push(stock_qty); }
    if (is_active !== undefined) { updates.push('is_active = ?'); values.push(is_active ? 1 : 0); }
    if (category_id !== undefined) { updates.push('category_id = ?'); values.push(category_id); }

    if (!updates.length) {
      return res.status(400).json({ success: false, message: 'No fields to update' });
    }

    values.push(req.params.id);
    await db.execute(`UPDATE products SET ${updates.join(', ')} WHERE id = ?`, values);

    res.json({ success: true, message: 'Product updated successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

// Delete product
router.delete('/admin/products/:id', authAdmin, async (req, res) => {
  try {
    await db.execute('DELETE FROM products WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Product deleted successfully' });
  } catch (e) {
    res.status(500).json({ success: false, message: 'Server error' });
  }
});

module.exports = router;
