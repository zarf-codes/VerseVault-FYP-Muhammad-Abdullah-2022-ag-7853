// config/db.js
// ─────────────────────────────────────────────
// MSSQL connection pool — shared across all routes
// ─────────────────────────────────────────────
const sql = require('mssql');
require('dotenv').config();

const config = {
  server:   process.env.DB_SERVER,
  port:     parseInt(process.env.DB_PORT) || 1433,
  database: process.env.DB_NAME,
  user:     process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  options: {
    trustServerCertificate: true,
    enableArithAbort:     true,
    encrypt:              false,
  },
  pool: {
    max:               10,
    min:               0,
    idleTimeoutMillis: 30000,
  },
  connectionTimeout: 30000,
  requestTimeout:    30000,
};

// Single pool instance shared across the app
let pool = null;

async function getPool() {
  if (pool) return pool;
  try {
    pool = await sql.connect(config);
    console.log('✓  Connected to MSSQL:', process.env.DB_NAME);
    pool.on('error', err => {
      console.error('DB pool error:', err);
      pool = null;
    });
    return pool;
  } catch (err) {
    console.error('✗  DB connection failed:', err.message);
    throw err;
  }
}

module.exports = { getPool, sql };