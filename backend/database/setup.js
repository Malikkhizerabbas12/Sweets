// database/setup.js - Complete Database Initialization
// Run: node database/setup.js
require('dotenv').config();
const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');

const DB_HOST = process.env.DB_HOST || 'localhost';
const DB_PORT = parseInt(process.env.DB_PORT) || 3306;
const DB_USER = process.env.DB_USER || 'root';
const DB_PASSWORD = process.env.DB_PASSWORD || '';
const DB_NAME = process.env.DB_NAME || 'earthsweet_db';

async function setupDatabase() {
  let connection;
  try {
    console.log('🔄 Connecting to MySQL...');
    
    // First connection without database
    connection = await mysql.createConnection({
      host: DB_HOST,
      port: DB_PORT,
      user: DB_USER,
      password: DB_PASSWORD,
      charset: 'utf8mb4',
      multipleStatements: true
    });
    
    console.log('✅ Connected to MySQL\n');

    // Read schema file
    const schemaPath = path.join(__dirname, 'schema.sql');
    const schema = fs.readFileSync(schemaPath, 'utf8');
    
    console.log('🔄 Running database schema...');
    
    // Execute all SQL at once (mysql2 supports multipleStatements)
    await connection.query(schema);
    
    console.log('✅ Database schema created\n');

    // Verify connection to the new database
    const dbConnection = await mysql.createConnection({
      host: DB_HOST,
      port: DB_PORT,
      user: DB_USER,
      password: DB_PASSWORD,
      database: DB_NAME,
      charset: 'utf8mb4'
    });

    console.log('✅ Connected to ' + DB_NAME + '\n');

    // Verify tables
    const [tables] = await dbConnection.execute(`
      SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
      WHERE TABLE_SCHEMA = ?
    `, [DB_NAME]);

    console.log('📋 Database Tables Created:');
    tables.forEach((t, i) => console.log(`   ${i+1}. ${t.TABLE_NAME}`));
    console.log();

    // Verify admin exists
    const [admins] = await dbConnection.execute('SELECT COUNT(*) as count FROM admins');
    if (admins[0].count > 0) {
      console.log('✅ Admin account configured');
      console.log('   Username: earthsweet_admin');
      console.log('   Password: Admin@123\n');
    }

    // Verify seed data
    const [categories] = await dbConnection.execute('SELECT COUNT(*) as count FROM categories');
    const [products] = await dbConnection.execute('SELECT COUNT(*) as count FROM products');
    
    console.log('📊 Seed Data:');
    console.log(`   Categories: ${categories[0].count}`);
    console.log(`   Products: ${products[0].count}\n`);

    console.log('╔════════════════════════════════════════╗');
    console.log('║   ✅ Database Setup Complete!          ║');
    console.log('║   🌿 EarthSweet is ready to use        ║');
    console.log('╚════════════════════════════════════════╝\n');

    console.log('Next steps:');
    console.log('  1. npm install');
    console.log('  2. npm run dev');
    console.log('  3. Visit http://localhost:5000/api/health\n');

    await dbConnection.end();
    await connection.end();
    process.exit(0);

  } catch (e) {
    console.error('\n❌ Setup Error:', e.message);
    console.error('\n📋 Troubleshooting:');
    console.error('   • Make sure MySQL is running (XAMPP/WAMP)');
    console.error('   • Check DB_HOST, DB_USER, DB_PASSWORD in .env');
    console.error('   • Windows: Check firewall settings\n');
    process.exit(1);
  }
}

setupDatabase();
