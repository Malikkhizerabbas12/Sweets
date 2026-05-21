// database/db.js - MySQL Connection Pool
require('dotenv').config();
const mysql = require('mysql2/promise');

const DB_NAME = process.env.DB_NAME || 'earthsweet_db';

const pool = mysql.createPool({
  host:     process.env.DB_HOST     || 'localhost',
  port:     parseInt(process.env.DB_PORT) || 3306,
  database: DB_NAME,
  user:     process.env.DB_USER     || 'root',
  password: process.env.DB_PASSWORD || '',
  waitForConnections: true,
  connectionLimit:    10,
  queueLimit:         0,
  charset:            'utf8mb4',
  timezone:           '+05:00',
});

async function ensurePaymentProofColumn() {
  try {
    const [rows] = await pool.execute(
      `SELECT COUNT(*) as count
       FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = ?
         AND TABLE_NAME = 'orders'
         AND COLUMN_NAME = 'payment_proof_url'`,
      [DB_NAME]
    );
    const count = rows?.[0]?.count ?? 0;
    if (count === 0) {
      await pool.execute(
        'ALTER TABLE orders ADD COLUMN payment_proof_url VARCHAR(500)'
      );
      console.log('✅ Added orders.payment_proof_url');
    }
  } catch (err) {
    console.error('⚠️ Schema check failed:', err.message);
  }
}

async function ensurePaymentMethodFlexible() {
  try {
    const [rows] = await pool.execute(
      `SELECT DATA_TYPE as data_type
       FROM INFORMATION_SCHEMA.COLUMNS
       WHERE TABLE_SCHEMA = ?
         AND TABLE_NAME = 'orders'
         AND COLUMN_NAME = 'payment_method'
       LIMIT 1`,
      [DB_NAME]
    );
    const dataType = rows?.[0]?.data_type;
    if (dataType === 'enum') {
      await pool.execute(
        "ALTER TABLE orders MODIFY payment_method VARCHAR(80) DEFAULT 'cod'"
      );
      console.log('Updated orders.payment_method to VARCHAR');
    }
  } catch (err) {
    console.error('Payment method schema check failed:', err.message);
  }
}

pool.getConnection()
  .then(conn => {
    console.log('✅ MySQL Connected:', DB_NAME);
    conn.release();
    void ensurePaymentProofColumn();
    void ensurePaymentMethodFlexible();
  })
  .catch(err => {
    console.error('❌ MySQL Connection Failed:', err.message);
    console.error('   XAMPP mein MySQL start karo!');
    process.exit(1);
  });

module.exports = pool;
