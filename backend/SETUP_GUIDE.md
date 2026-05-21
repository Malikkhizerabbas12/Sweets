# 🌿 EarthSweet Backend Setup Guide

Backend اور Database کو connect کرنے کا مکمل طریقہ۔

## ✅ Current Status

- ✨ Backend fully configured with Express.js
- 🗄️ MySQL database schema ready
- 🔐 Authentication (JWT) configured
- 📦 All dependencies in package.json
- 🌐 API routes integrated with database

## 🚀 Quick Start (5 مینٹ میں شروع کریں)

### Step 1: MySQL شروع کریں

**Windows (XAMPP استعمال کریں):**
```bash
# XAMPP Control Panel کھولیں
# Start کریں: Apache اور MySQL
```

### Step 2: Dependencies انسٹال کریں

```bash
cd backend
npm install
```

### Step 3: Database Setup

```bash
# Database اور تمام tables بنائیں
node database/setup.js
```

**Output:**
```
✅ Connected to MySQL
✅ Database schema created
📋 Database Tables Created:
   1. admins
   2. customers
   3. categories
   4. products
   5. orders
   6. order_items
   7. contact_messages
   8. delivery_cities
   9. site_settings
```

### Step 4: Server شروع کریں

```bash
# Development mode (auto-reload)
npm run dev

# یا normal mode
npm start
```

**Success Output:**
```
╔══════════════════════════════════════╗
║   🌿 EarthSweet Backend Running      ║
║   Port : 5000                         ║
║   API  : http://localhost:5000/api   ║
║   Health: http://localhost:5000/api/health
╚══════════════════════════════════════╝
```

## 🔧 Environment Variables (.env)

```env
# Server
PORT=5000
NODE_ENV=development

# Database (XAMPP defaults)
DB_HOST=localhost
DB_PORT=3306
DB_NAME=earthsweet_db
DB_USER=root
DB_PASSWORD=

# JWT
JWT_SECRET=earthsweet_jwt_secret_2024_change_this

# CORS
FRONTEND_URL=http://localhost:3000
```

## 📊 Database Connection Flow

```
Flutter App
    ↓
API Call (HTTP)
    ↓
Express Server (backend/server.js)
    ↓
Routes (backend/routes/index.js)
    ↓
MySQL Pool Connection (backend/database/db.js)
    ↓
MySQL Database (earthsweet_db)
```

## 🔐 Admin Account

After setup.js:
- **Username:** earthsweet_admin
- **Password:** Admin@123

تبدیل کریں: `backend/fix-admin.js` میں

## 🧪 Test API Endpoints

### Health Check
```bash
curl http://localhost:5000/api/health
```

### Get Products
```bash
curl http://localhost:5000/api/products
```

### Register Customer
```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "full_name": "Ali Ahmed",
    "phone": "03001234567",
    "password": "Pass@123",
    "city": "Lahore",
    "email": "ali@example.com"
  }'
```

### Place Order
```bash
curl -X POST http://localhost:5000/api/orders \
  -H "Content-Type: application/json" \
  -d '{
    "customer_name": "Muhammad",
    "customer_phone": "03001111111",
    "customer_city": "Karachi",
    "delivery_address": "House 5, Street 1",
    "payment_method": "cod",
    "items": [
      {"product_id": 1, "quantity": 2}
    ]
  }'
```

## 📚 API Routes (Connected to Database)

### Public Routes
- `GET /api/health` - Health check
- `GET /api/products` - تمام مصنوعات
- `GET /api/products/:slug` - ایک مصنوع
- `GET /api/categories` - تمام اقسام
- `GET /api/cities` - ڈیلیوری شہر
- `GET /api/orders/:orderNumber` - آرڈر ٹریک کریں
- `POST /api/orders` - نیا آرڈر بنائیں
- `POST /api/auth/register` - رجسٹر کریں
- `POST /api/auth/login` - لاگ ان کریں
- `GET /api/auth/me` - موجودہ صارف کی تفصیلات
- `POST /api/contact` - رابطہ فارم

### Admin Routes (Protected)
- `POST /api/admin/login` - Admin لاگ ان
- `GET /api/admin/stats` - ڈیش بورڈ
- `GET /api/admin/orders` - تمام آرڈرز
- `PATCH /api/admin/orders/:id/status` - آرڈر سٹیٹس بدلیں
- `GET /api/admin/products` - تمام مصنوعات
- `POST /api/admin/products` - نئی مصنوع
- `PUT /api/admin/products/:id` - مصنوع میں ترمیم
- `DELETE /api/admin/products/:id` - مصنوع حذف کریں
- `GET /api/admin/customers` - تمام صارفین
- `GET /api/admin/messages` - رابطہ پیغام

## ⚠️ Troubleshooting

### ❌ "MySQL Connection Failed"
```
✅ حل:
1. XAMPP/WAMP میں MySQL شروع کریں
2. .env میں DB_HOST اور DB_PASSWORD چیک کریں
3. port 3306 استعمال ہو رہا ہے؟
```

### ❌ "Database earthsweet_db not found"
```
✅ حل:
node database/setup.js دوبارہ چلائیں
```

### ❌ "Port 5000 already in use"
```
✅ حل:
.env میں PORT تبدیل کریں یا:
netstat -ano | findstr :5000
taskkill /PID <PID> /F
```

## 🗄️ Database Schema Overview

| Table | Purpose |
|-------|---------|
| admins | ایڈمن اکاؤنٹ |
| customers | صارفین |
| products | مصنوعات |
| categories | اقسام |
| orders | آرڈرز |
| order_items | آرڈر کی چیزیں |
| delivery_cities | ڈیلیوری شہر |
| contact_messages | رابطہ پیغام |
| site_settings | سائٹ سیٹنگز |

## 📝 npm Scripts

```bash
npm start          # سرور شروع کریں
npm run dev        # Development (auto-reload)
npm run setup      # Database setup
```

## 🔒 Security Notes

- [ ] JWT_SECRET بدلیں (production میں)
- [ ] CORS origin کو محدود کریں
- [ ] Database password سیٹ کریں
- [ ] Rate limiting فعال (پہلے سے ہے)
- [ ] HTTPS استعمال کریں (production)

## ✨ Backend مکمل ہے!

اب Frontend کو API URLs کے ساتھ connect کریں:
```
API_BASE_URL = http://localhost:5000/api
```

---

**سوالات ہو تو پوچھیں! Backend مکمل طور پر database سے جڑا ہوا ہے۔** ✅
