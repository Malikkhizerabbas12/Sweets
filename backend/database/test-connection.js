// database/test-connection.js - Database Connection Tester
// Run: node database/test-connection.js
require('dotenv').config();
const mysql = require('mysql2/promise');

const DB_HOST = process.env.DB_HOST || 'localhost';
const DB_PORT = parseInt(process.env.DB_PORT) || 3306;
const DB_USER = process.env.DB_USER || 'root';
const DB_PASSWORD = process.env.DB_PASSWORD || '';
const DB_NAME = process.env.DB_NAME || 'earthsweet_db';

async function testConnection() {
  console.log('\n╔════════════════════════════════════════╗');
  console.log('║   Database Connection Test             ║');
  console.log('╚════════════════════════════════════════╝\n');

  console.log('📋 Configuration:');
  console.log(`   Host: ${DB_HOST}`);
  console.log(`   Port: ${DB_PORT}`);
  console.log(`   User: ${DB_USER}`);
  console.log(`   Database: ${DB_NAME}\n`);

  try {
    console.log('🔄 Test 1: Basic MySQL Connection...');
    const basicConn = await mysql.createConnection({
      host: DB_HOST,
      port: DB_PORT,
      user: DB_USER,
      password: DB_PASSWORD,
    });
    console.log('✅ MySQL Server Connected\n');
    await basicConn.end();

    console.log('🔄 Test 2: Database Connection...');
    const dbConn = await mysql.createConnection({
      host: DB_HOST,
      port: DB_PORT,
      user: DB_USER,
      password: DB_PASSWORD,
      database: DB_NAME,
    });
    console.log(`✅ Connected to ${DB_NAME}\n`);

    console.log('🔄 Test 3: Checking Tables...');
    const [tables] = await dbConn.execute(`
      SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
      WHERE TABLE_SCHEMA = ? ORDER BY TABLE_NAME
    `, [DB_NAME]);

    if (tables.length === 0) {
      console.log('⚠️  No tables found. Run: node database/setup.js\n');
      process.exit(1);
    }

    console.log(`✅ Found ${tables.length} tables:\n`);
    tables.forEach((t, i) => {
      console.log(`   ${i+1}. ${t.TABLE_NAME}`);
    });

    console.log('\n🔄 Test 4: Checking Data...');
    const checks = [
      { table: 'admins', query: 'SELECT COUNT(*) as count FROM admins' },
      { table: 'categories', query: 'SELECT COUNT(*) as count FROM categories' },
      { table: 'products', query: 'SELECT COUNT(*) as count FROM products' },
      { table: 'customers', query: 'SELECT COUNT(*) as count FROM customers' },
      { table: 'orders', query: 'SELECT COUNT(*) as count FROM orders' },
    ];

    for (const check of checks) {
      try {
        const [rows] = await dbConn.execute(check.query);
        const count = rows[0].count;
        const status = count > 0 ? '✅' : '⚠️ ';
        console.log(`   ${status} ${check.table}: ${count} records`);
      } catch (e) {
        console.log(`   ❌ ${check.table}: Error`);
      }
    }

    console.log('\n🔄 Test 5: Connection Pool...');
    const pool = mysql.createPool({
      host: DB_HOST,
      port: DB_PORT,
      database: DB_NAME,
      user: DB_USER,
      password: DB_PASSWORD,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
    });

    const poolConn = await pool.getConnection();
    console.log('✅ Connection Pool Working\n');
    poolConn.release();
    await pool.end();

    console.log('╔════════════════════════════════════════╗');
    console.log('║   ✅ All Tests Passed!                 ║');
    console.log('║   Backend ready to use                 ║');
    console.log('╚════════════════════════════════════════╝\n');

    console.log('Next: npm run dev\n');
    await dbConn.end();
    process.exit(0);

  } catch (error) {
    console.error('\n❌ Connection Failed:', error.message);
    console.error('\n📋 Common Issues:\n');

    if (error.code === 'PROTOCOL_CONNECTION_LOST') {
      console.error('   • MySQL service نہ چل رہا');
      console.error('   • XAMPP/WAMP میں MySQL شروع کریں');
    } else if (error.code === 'ER_BAD_DB_ERROR') {
      console.error('   • Database موجود نہیں');
      console.error('   • Run: node database/setup.js');
    } else if (error.code === 'ER_ACCESS_DENIED_ERROR') {
      console.error('   • Username یا password غلط');
      console.error('   • .env فائل میں چیک کریں');
    } else if (error.code === 'ECONNREFUSED') {
      console.error('   • MySQL port (3306) بند ہے');
      console.error('   • MySQL service شروع کریں');
    } else {
      console.error('   •', error.message);
    }

    console.error('\n');
    process.exit(1);
  }
}

testConnection();
