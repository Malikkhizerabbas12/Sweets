-- ============================================
-- EarthSweet Database Schema
-- Run: paste in phpMyAdmin OR
--      mysql -u root -p < database/schema.sql
-- ============================================

CREATE DATABASE IF NOT EXISTS earthsweet_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE earthsweet_db;

-- ── admins ───────────────────────────────────
CREATE TABLE IF NOT EXISTS admins (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(50) UNIQUE NOT NULL,
  password   VARCHAR(255) NOT NULL,
  email      VARCHAR(100),
  full_name  VARCHAR(100) DEFAULT 'Admin',
  role       ENUM('super_admin','admin','staff') DEFAULT 'admin',
  is_active  BOOLEAN DEFAULT TRUE,
  last_login DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── customers ────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  full_name    VARCHAR(100) NOT NULL,
  phone        VARCHAR(20) UNIQUE NOT NULL,
  email        VARCHAR(100),
  city         VARCHAR(50),
  address      TEXT,
  password     VARCHAR(255) NOT NULL,
  is_verified  BOOLEAN DEFAULT FALSE,
  is_active    BOOLEAN DEFAULT TRUE,
  total_orders INT DEFAULT 0,
  created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_phone (phone)
);

-- ── categories ───────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name_en     VARCHAR(50) NOT NULL,
  name_ur     VARCHAR(100),
  slug        VARCHAR(50) UNIQUE NOT NULL,
  description TEXT,
  is_active   BOOLEAN DEFAULT TRUE,
  sort_order  INT DEFAULT 0,
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ── products ─────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  category_id     INT,
  name_en         VARCHAR(150) NOT NULL,
  name_ur         VARCHAR(200),
  slug            VARCHAR(150) UNIQUE NOT NULL,
  description_en  TEXT,
  description_ur  TEXT,
  price           DECIMAL(10,2) NOT NULL,
  price_wholesale DECIMAL(10,2),
  unit            VARCHAR(20) DEFAULT 'kg',
  stock_qty       INT DEFAULT 0,
  min_order_qty   INT DEFAULT 1,
  badge           VARCHAR(30),
  emoji           VARCHAR(10) DEFAULT '🌾',
  image_url       VARCHAR(500),
  is_active       BOOLEAN DEFAULT TRUE,
  is_featured     BOOLEAN DEFAULT FALSE,
  total_sold      INT DEFAULT 0,
  created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
  INDEX idx_category (category_id),
  INDEX idx_active (is_active),
  INDEX idx_featured (is_featured)
);

-- ── orders ───────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  order_number     VARCHAR(20) UNIQUE NOT NULL,
  customer_id      INT,
  customer_name    VARCHAR(100) NOT NULL,
  customer_phone   VARCHAR(20) NOT NULL,
  customer_city    VARCHAR(50) NOT NULL,
  delivery_address TEXT,
  subtotal         DECIMAL(10,2) DEFAULT 0,
  delivery_fee     DECIMAL(10,2) DEFAULT 0,
  total_amount     DECIMAL(10,2) NOT NULL,
  status           ENUM('pending','confirmed','processing','shipped','delivered','cancelled') DEFAULT 'pending',
  payment_method   VARCHAR(80) DEFAULT 'cod',
  payment_proof_url VARCHAR(500),
  payment_status   ENUM('unpaid','paid','refunded') DEFAULT 'unpaid',
  notes            TEXT,
  admin_notes      TEXT,
  confirmed_at     DATETIME,
  shipped_at       DATETIME,
  delivered_at     DATETIME,
  created_at       DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  INDEX idx_order_number (order_number),
  INDEX idx_status (status),
  INDEX idx_created (created_at)
);

-- ── order_items ──────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  order_id     INT NOT NULL,
  product_id   INT,
  product_name VARCHAR(150) NOT NULL,
  product_unit VARCHAR(20) DEFAULT 'kg',
  quantity     INT NOT NULL DEFAULT 1,
  unit_price   DECIMAL(10,2) NOT NULL,
  total_price  DECIMAL(10,2) NOT NULL,
  created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
  INDEX idx_order (order_id)
);

-- ── contact_messages ─────────────────────────
CREATE TABLE IF NOT EXISTS contact_messages (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  phone      VARCHAR(20),
  email      VARCHAR(100),
  message    TEXT NOT NULL,
  is_read    BOOLEAN DEFAULT FALSE,
  reply      TEXT,
  replied_at DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ── delivery_cities ──────────────────────────
CREATE TABLE IF NOT EXISTS delivery_cities (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  city_name    VARCHAR(50) NOT NULL,
  delivery_fee DECIMAL(8,2) DEFAULT 200,
  is_active    BOOLEAN DEFAULT TRUE,
  sort_order   INT DEFAULT 0
);

-- ── site_settings ────────────────────────────
CREATE TABLE IF NOT EXISTS site_settings (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  setting_key VARCHAR(50) UNIQUE NOT NULL,
  setting_val TEXT,
  updated_at  DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================
-- SEED DATA
-- ============================================

-- Admin (password: Admin@123)
-- Hash generated properly via fix-admin.js
INSERT IGNORE INTO admins (username, password, full_name, role) VALUES
('earthsweet_admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'EarthSweet Admin', 'super_admin');

-- Categories
INSERT IGNORE INTO categories (name_en, name_ur, slug, description, sort_order) VALUES
('Gur',       'گڑ',  'gur',    'Pure traditional jaggery products',    1),
('Shakar',    'شکر', 'shakar', 'Natural raw sugar products',           2),
('Sugarcane', 'گنا', 'ganna',  'Fresh sugarcane and juice products',   3);

-- Products
INSERT IGNORE INTO products
  (category_id, name_en, name_ur, slug, description_en, description_ur,
   price, price_wholesale, unit, stock_qty, badge, emoji, is_featured)
VALUES
(1,'Pure Desi Gur 500g','خالص دیسی گڑ ۵۰۰گ','pure-desi-gur-500g',
  'Traditional stone-pressed jaggery. 500g packet. Pure flavor, zero additives.',
  'روایتی پتھر کا گڑ، خالص اور بغیر ملاوٹ، 500 گرام',
  150.00,130.00,'500g',600,'Best','🍯',TRUE),

(1,'Pure Desi Gur 1kg','خالص دیسی گڑ ١کلو','pure-desi-gur-1kg',
  'Traditional stone-pressed jaggery. 1kg packet. Pure flavor, zero additives.',
  'روایتی پتھر کا گڑ، خالص اور بغیر ملاوٹ، 1 کلوگرام',
  300.00,260.00,'1kg',500,'Best Seller','🍯',TRUE),

(1,'Black Gur - Kali Gur','کالا گڑ','black-gur-kali',
  'Dark, rich black gur with strong molasses flavor. Excellent for health.',
  'سیاہ اور گہرے رنگ کا گڑ، بہت فائدہ مند',
  280.00,240.00,'kg',300,'Premium','🟫',FALSE),

(1,'Aam Papar Gur 500g','عام پاپڑ گڑ ۵۰۰گ','aam-papar-gur-500g',
  'Soft and light gur pieces — ideal for tea and traditional desserts.',
  'نرم اور ہلکا گڑ — چائے اور مٹھائیوں کے لیے',
  140.00,120.00,'500g',400,'Popular','🌾',FALSE),

(1,'Aam Papar Gur 1kg','عام پاپڑ گڑ ١کلو','aam-papar-gur-1kg',
  'Soft and light gur pieces — ideal for tea and traditional desserts.',
  'نرم اور ہلکا گڑ — چائے اور مٹھائیوں کے لیے',
  280.00,240.00,'1kg',350,'Popular','🌾',TRUE),

(1,'Premium Gur Block 5kg','پریمیم گڑ بلاک ۵کلو','premium-gur-block-5kg',
  'Premium 5kg block — perfect for bulk buyers and sweet shops. Best value.',
  'اعلیٰ 5 کلو بلاک — بڑے خریداروں کے لیے، بہترین قیمت',
  1450.00,1200.00,'5kg',200,'Bulk','🟫',FALSE),

(1,'Premium Gift Pack Deluxe','پریمیم گفٹ پیک','premium-gift-pack',
  'Luxury gift pack with pure Desi Gur + Black Gur + Shakar. Perfect for gifting.',
  'شاندار گفٹ پیک - دیسی گڑ، کالا گڑ، اور شکر کے ساتھ',
  1200.00,1000.00,'pack',80,'Premium','🎁',TRUE),

(1,'Organic Gur Packet','آرگینک گڑ پیکٹ','organic-gur-packet',
  'Certified organic gur with no chemicals. 100% natural.',
  'سرٹیفائیڈ آرگینک گڑ، 100% قدرتی',
  400.00,340.00,'kg',250,'Natural','♻️',FALSE),

(2,'Premium White Shakar 500g','اعلیٰ سفید شکر ۵۰۰گ','premium-white-shakar-500g',
  'Fine-grain raw sugar — pure and unrefined. 500g packet.',
  'باریک قدرتی شکر، خالص اور غیر ریفائنڈ، 500 گرام',
  90.00,75.00,'500g',900,'Natural','🍚',TRUE),

(2,'Premium White Shakar 1kg','اعلیٰ سفید شکر ١کلو','premium-white-shakar-1kg',
  'Fine-grain raw sugar — pure and unrefined. 1kg packet.',
  'باریک قدرتی شکر، خالص اور غیر ریفائنڈ، 1 کلوگرام',
  180.00,155.00,'1kg',800,'Natural','🍚',FALSE),

(2,'Golden Shakar 500g','سنہری شکر ۵۰۰گ','golden-shakar-500g',
  'Coarse golden sugar with natural molasses. 500g packet.',
  'سنہری شکر - قدرتی ملاس کے ساتھ، 500 گرام',
  100.00,85.00,'500g',700,'Premium','🟡',FALSE),

(2,'Golden Shakar 1kg','سنہری شکر ١کلو','golden-shakar-1kg',
  'Coarse golden sugar with natural molasses. 1kg packet.',
  'سنہری شکر - قدرتی ملاس کے ساتھ، 1 کلوگرام',
  200.00,170.00,'1kg',600,'Premium','🟡',TRUE),

(3,'Fresh Sugarcane Bundle','تازہ گنا بنڈل','sugarcane-bundle',
  'Fresh-cut sugarcane bundles — sweet, juicy and farm-fresh. Per bundle.',
  'تازہ کٹا ہوا گنا، میٹھا اور رسیلا - ایک بنڈل',
  150.00,120.00,'bundle',300,'Fresh','🌿',TRUE),

(3,'Premium Sugarcane Juice','پریمیم گنے کا رس','sugarcane-juice-premium',
  'Cold-pressed pure sugarcane juice — no water, no additives. 1 litre.',
  'ٹھنڈا دبایا گیا خالص گنے کا رس، 1 لیٹر',
  120.00,100.00,'1L',150,'Fresh','🥤',TRUE),

(3,'Sugarcane Juice 5L Pack','گنے کا رس ۵لیٹر','sugarcane-juice-5l',
  'Bulk sugarcane juice — perfect for events and businesses.',
  'بڑی مقدار میں گنے کا رس - تقریبات کے لیے',
  500.00,400.00,'5L',50,'Bulk','🥤',FALSE);

-- Delivery cities
INSERT IGNORE INTO delivery_cities (city_name, delivery_fee, sort_order) VALUES
('Karachi',300,1),('Lahore',200,2),('Islamabad',250,3),
('Rawalpindi',250,4),('Faisalabad',180,5),('Multan',180,6),
('Sargodha',100,7),('Gujranwala',180,8),('Sialkot',200,9),
('Hyderabad',300,10),('Peshawar',280,11),('Quetta',350,12),
('Bahawalpur',200,13),('Sahiwal',180,14),('Abbottabad',280,15);

-- Site settings
INSERT IGNORE INTO site_settings (setting_key, setting_val) VALUES
('site_name',         'EarthSweet'),
('whatsapp',          '923167348570'),
('phone',             '0316-7348570'),
('admin_email',       'support@earthsweets.pk'),
('address',           'Sargodha, Punjab, Pakistan'),
('business_hours',    'Mon-Sat: 8AM - 8PM'),
('free_delivery_above','2000'),
('default_delivery_fee','200'),
('order_prefix',      'ES');
