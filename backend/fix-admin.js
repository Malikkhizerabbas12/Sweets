// fix-admin.js - Admin password reset karo
// Run: node fix-admin.js
require('dotenv').config();
const bcrypt = require('bcryptjs');
const db = require('./database/db');

async function fixAdmin() {
  try {
    const username = 'earthsweet_admin';
    const password = 'Admin@123';
    const hash = await bcrypt.hash(password, 10);

    await db.execute('DELETE FROM admins WHERE username = ?', [username]);
    await db.execute(
      'INSERT INTO admins (username, password, full_name, role, is_active) VALUES (?,?,?,?,?)',
      [username, hash, 'EarthSweet Admin', 'super_admin', true]
    );
    console.log('✅ Admin ready!');
    console.log('   Username: earthsweet_admin');
    console.log('   Password: Admin@123');
    process.exit(0);
  } catch (e) {
    console.error('❌ Error:', e.message);
    process.exit(1);
  }
}
fixAdmin();
