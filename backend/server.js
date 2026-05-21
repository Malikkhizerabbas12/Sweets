// server.js - EarthSweet Main Server
require('dotenv').config();

const express   = require('express');
const cors      = require('cors');
const helmet    = require('helmet');
const morgan    = require('morgan');
const rateLimit = require('express-rate-limit');
const fs        = require('fs');
const path      = require('path');
const routes    = require('./routes/index');

const app  = express();
const PORT = process.env.PORT || 5000;
const DEFAULT_PRODUCT_UPLOADS_DIR = 'C:\\Users\\khize\\Downloads\\sweet\\EarthSweet_Backend\\earthsweet-backend\\uploads\\products';
const PRODUCT_UPLOADS_DIR = process.env.PRODUCT_UPLOADS_DIR || DEFAULT_PRODUCT_UPLOADS_DIR;
const LOCAL_PRODUCT_UPLOADS_DIR = path.join(__dirname, 'uploads', 'products');
const resolvedProductUploadsDir =
  fs.existsSync(PRODUCT_UPLOADS_DIR) ? PRODUCT_UPLOADS_DIR : LOCAL_PRODUCT_UPLOADS_DIR;
const uploadsRoot = path.dirname(resolvedProductUploadsDir);
const assetsRoot = path.join(__dirname, 'assets');

if (!fs.existsSync(uploadsRoot)) {
  fs.mkdirSync(uploadsRoot, { recursive: true });
}
if (!fs.existsSync(assetsRoot)) {
  fs.mkdirSync(assetsRoot, { recursive: true });
}

// ── Security ─────────────────────────────────────────────
app.use(helmet({ contentSecurityPolicy: false }));

app.use(cors({
  origin: '*', // Production mein apna domain dalo
  methods: ['GET','POST','PUT','PATCH','DELETE','OPTIONS'],
  allowedHeaders: ['Content-Type','Authorization'],
}));

// Rate limiting
app.use('/api/', rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 300,
  message: { success: false, message: 'Too many requests, try again later.' },
}));

app.use('/api/orders', rateLimit({
  windowMs: 60 * 60 * 1000,
  max: 30,
  message: { success: false, message: 'Too many orders from this IP.' },
}));

// Stripe webhooks need the raw body before JSON parsing.
app.use('/api/stripe/webhook', express.raw({ type: 'application/json' }));

// ── Body Parsing ─────────────────────────────────────────
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// ── Logging ──────────────────────────────────────────────
app.use(morgan('dev'));

// ── Static Files ─────────────────────────────────────────
app.use('/uploads', (req, res, next) => {
  res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
  res.setHeader('Access-Control-Allow-Origin', '*');
  next();
}, express.static(uploadsRoot));

app.use('/assets', (req, res, next) => {
  res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
  res.setHeader('Access-Control-Allow-Origin', '*');
  next();
}, express.static(assetsRoot));

// ── API Routes ───────────────────────────────────────────
app.use('/api', routes);

// ── Root ─────────────────────────────────────────────────
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: '🌿 EarthSweet API',
    version: '1.0.0',
    endpoints: 'http://localhost:' + PORT + '/api/health'
  });
});

// ── 404 ──────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: `Route ${req.originalUrl} not found` });
});

// ── Error Handler ────────────────────────────────────────
app.use((err, req, res, next) => {
  console.error('❌ Error:', err.message);
  res.status(500).json({ success: false, message: 'Internal server error' });
});

// ── Start ────────────────────────────────────────────────
if (require.main === module) {
app.listen(PORT, () => {
  console.log(`
  ╔══════════════════════════════════════╗
  ║   🌿 EarthSweet Backend Running      ║
  ║   Port : ${PORT}                         ║
  ║   API  : http://localhost:${PORT}/api   ║
  ║   Health: http://localhost:${PORT}/api/health
  ╚══════════════════════════════════════╝
  `);
});
}

module.exports = app;
