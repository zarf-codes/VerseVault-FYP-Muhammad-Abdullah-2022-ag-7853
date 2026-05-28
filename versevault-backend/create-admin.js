// create-admin.js
// ─────────────────────────────────────────────
// Run ONCE to create your admin account in the DB
// Usage: node create-admin.js
// ─────────────────────────────────────────────
require('dotenv').config();
const sql    = require('mssql');
const bcrypt = require('bcryptjs');

// ── Change these if you want a different username/password ──
const ADMIN_USERNAME = 'admin';
const ADMIN_PASSWORD = 'versevault2024';
// ────────────────────────────────────────────────────────────

const config = {
  server:   process.env.DB_SERVER,
  port:     parseInt(process.env.DB_PORT) || 1433,
  database: process.env.DB_NAME,
  user:     process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  options: {
    trustServerCertificate: true,
    enableArithAbort: true,
    encrypt: false,
  },
};

async function run() {
  console.log('\n══════════════════════════════════════');
  console.log('  VerseVault — Create Admin User');
  console.log('══════════════════════════════════════\n');

  try {
    const pool = await sql.connect(config);
    console.log('✓ Connected to database:', process.env.DB_NAME);

    // Check if user already exists
    const existing = await pool.request()
      .input('u', sql.NVarChar(100), ADMIN_USERNAME)
      .query('SELECT user_id FROM Users WHERE username = @u');

    if (existing.recordset.length > 0) {
      // Update password instead
      const hash = await bcrypt.hash(ADMIN_PASSWORD, 10);
      await pool.request()
        .input('u', sql.NVarChar(100), ADMIN_USERNAME)
        .input('h', sql.NVarChar(255), hash)
        .query('UPDATE Users SET password_hash = @h WHERE username = @u');
      console.log(`✓ Admin user "${ADMIN_USERNAME}" already exists — password updated.`);
    } else {
      // Create new
      const hash = await bcrypt.hash(ADMIN_PASSWORD, 10);
      await pool.request()
        .input('u', sql.NVarChar(100), ADMIN_USERNAME)
        .input('h', sql.NVarChar(255), hash)
        .input('r', sql.NVarChar(50),  'admin')
        .query(`INSERT INTO Users (username, password_hash, role) VALUES (@u, @h, @r)`);
      console.log(`✓ Admin user "${ADMIN_USERNAME}" created.`);
    }

    console.log('\n══════════════════════════════════════');
    console.log('  You can now log into the admin panel');
    console.log(`  Username: ${ADMIN_USERNAME}`);
    console.log(`  Password: ${ADMIN_PASSWORD}`);
    console.log('══════════════════════════════════════\n');

    await pool.close();
    process.exit(0);
  } catch (err) {
    console.error('\n✗ Error:', err.message);
    console.log('\nMake sure:');
    console.log('  1. Your .env file has the correct DB settings');
    console.log('  2. SQL Server is running (node diagnose.js to check)');
    console.log('  3. The Users table exists in your database\n');
    process.exit(1);
  }
}

run();
