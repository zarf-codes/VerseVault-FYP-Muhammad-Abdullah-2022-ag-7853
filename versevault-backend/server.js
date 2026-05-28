// server.js — VerseVault API
// ─────────────────────────────────────────────
// Entry point — wires all routes + middleware
// ─────────────────────────────────────────────
require('dotenv').config();

const express      = require('express');
const cors         = require('cors');
const rateLimit    = require('express-rate-limit');
const path         = require('path');
const errorHandler = require('./middleware/errorHandler');

// ── Route imports ─────────────────────────────
const poemsRouter  = require('./routes/poems');
const quotesRouter = require('./routes/quotes');
const authorsRouter= require('./routes/authors');
const themesRouter = require('./routes/themes');
const searchRouter = require('./routes/search');
const adminRouter  = require('./routes/admin');
const aiRouter     = require('./routes/ai');

const app  = express();
const PORT = process.env.PORT || 3000;

// ══ MIDDLEWARE ════════════════════════════════

// CORS — allow your frontend origin
app.use(cors({
  origin: [
    process.env.FRONTEND_URL || 'http://localhost:5500',
    'http://127.0.0.1:5500',
    'http://localhost:5500',
    'http://localhost:3001',
  ],
  methods:     ['GET', 'POST', 'PUT', 'DELETE'],
  credentials: true,
}));

app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true }));

// ── Serve frontend static files ───────────────
// Put your versevault_v3.html (renamed to index.html) in /public
app.use(express.static(path.join(__dirname, 'public')));

// ── Rate limiting ─────────────────────────────
// General API: 200 requests per 15 min
const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200,
  message: { error: 'Too many requests, please try again later' },
  standardHeaders: true,
  legacyHeaders: false,
});

// AI routes: 30 requests per 15 min (Groq free tier)
const aiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 30,
  message: { error: 'AI rate limit reached, please wait a few minutes' },
});

app.use('/api', apiLimiter);
app.use('/api/ai', aiLimiter);

// ══ ROUTES ════════════════════════════════════
app.use('/api/poems',   poemsRouter);
app.use('/api/quotes',  quotesRouter);
app.use('/api/authors', authorsRouter);
app.use('/api/themes',  themesRouter);
app.use('/api/search',  searchRouter);
app.use('/api/admin',   adminRouter);
app.use('/api/ai',      aiRouter);

// ── Health check ─────────────────────────────
app.get('/api/health', (req, res) => {
  res.json({
    status:  'ok',
    name:    'VerseVault API',
    version: '2.0.0',
    time:    new Date().toISOString(),
  });
});

// ── Serve frontend for all non-API routes ─────
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// ── Global error handler (always last) ────────
app.use(errorHandler);

// ══ START ══════════════════════════════════════
app.listen(PORT, () => {
  console.log('');
  console.log('  ╔══════════════════════════════════╗');
  console.log('  ║       VERSEVAULT API v2.0         ║');
  console.log('  ╚══════════════════════════════════╝');
  console.log(`  ✓  Server   → http://localhost:${PORT}`);
  console.log(`  ✓  Database → ${process.env.DB_NAME}`);
  console.log(`  ✓  Mode     → ${process.env.NODE_ENV}`);
  console.log('');
  console.log('  Routes:');
  console.log(`  GET  /api/poems`);
  console.log(`  GET  /api/quotes`);
  console.log(`  GET  /api/quotes/daily`);
  console.log(`  GET  /api/authors`);
  console.log(`  GET  /api/themes`);
  console.log(`  GET  /api/search?q=love`);
  console.log(`  POST /api/ai/generate`);
  console.log(`  POST /api/ai/analyze`);
  console.log(`  POST /api/ai/recommend`);
  console.log(`  POST /api/admin/login`);
  console.log('');
});

module.exports = app;
