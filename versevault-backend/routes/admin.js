// routes/admin.js
// ─────────────────────────────────────────────
// Admin authentication + dashboard stats
// ─────────────────────────────────────────────
const express  = require('express');
const router   = express.Router();
const bcrypt   = require('bcryptjs');
const jwt      = require('jsonwebtoken');
const { getPool, sql } = require('../config/db');
const auth     = require('../middleware/auth');

// ────────────────────────────────────────────
// POST /api/admin/login
// Body: { username, password }
// ────────────────────────────────────────────
router.post('/login', async (req, res, next) => {
  try {
    const { username, password } = req.body;
    if (!username || !password)
      return res.status(400).json({ error: 'Username and password required' });

    const pool   = await getPool();
    const result = await pool.request()
      .input('username', sql.NVarChar(100), username)
      .query('SELECT * FROM Users WHERE username = @username');

    const user = result.recordset[0];
    if (!user)
      return res.status(401).json({ error: 'Invalid credentials' });

    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid)
      return res.status(401).json({ error: 'Invalid credentials' });

    // Update last login
    await pool.request()
      .input('id', sql.Int, user.user_id)
      .query('UPDATE Users SET last_login = GETDATE() WHERE user_id = @id');

    const token = jwt.sign(
      { user_id: user.user_id, username: user.username, role: user.role },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      token,
      user: { user_id: user.user_id, username: user.username, role: user.role },
    });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/admin/stats  — dashboard counts
// ────────────────────────────────────────────
router.get('/stats', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT
        (SELECT COUNT(*) FROM Poems)     AS total_poems,
        (SELECT COUNT(*) FROM Quotes)    AS total_quotes,
        (SELECT COUNT(*) FROM Authors)   AS total_authors,
        (SELECT COUNT(*) FROM Themes)    AS total_themes,
        (SELECT COUNT(*) FROM Poems  WHERE language_id = 1) AS english_poems,
        (SELECT COUNT(*) FROM Poems  WHERE language_id = 2) AS urdu_poems,
        (SELECT COUNT(*) FROM Poems  WHERE language_id = 3) AS persian_poems,
        (SELECT COUNT(*) FROM Poems  WHERE language_id = 4) AS punjabi_poems,
        (SELECT COUNT(*) FROM Quotes WHERE language_id = 1) AS english_quotes,
        (SELECT COUNT(*) FROM Quotes WHERE language_id = 2) AS urdu_quotes,
        (SELECT COUNT(*) FROM Quotes WHERE language_id = 3) AS persian_quotes,
        (SELECT COUNT(*) FROM Quotes WHERE language_id = 4) AS punjabi_quotes,
        (SELECT COUNT(*) FROM Poems  WHERE is_featured = 1) AS featured_poems,
        (SELECT COUNT(*) FROM Quotes WHERE is_daily_featured = 1) AS featured_quotes
    `);
    res.json(result.recordset[0]);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/admin/recent  — recently added content
// ────────────────────────────────────────────
router.get('/recent', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    const [poems, quotes] = await Promise.all([
      pool.request().query(`
        SELECT TOP 5 p.poem_id, p.title, a.name AS author_name,
               l.language_name, p.created_at
        FROM Poems p
        JOIN Authors a ON p.author_id = a.author_id
        JOIN Languages l ON p.language_id = l.language_id
        ORDER BY p.created_at DESC
      `),
      pool.request().query(`
        SELECT TOP 5 q.quote_id, LEFT(q.content, 80) AS content,
               a.name AS author_name, l.language_name, q.created_at
        FROM Quotes q
        JOIN Authors a ON q.author_id = a.author_id
        JOIN Languages l ON q.language_id = l.language_id
        ORDER BY q.created_at DESC
      `),
    ]);
    res.json({
      recent_poems:  poems.recordset,
      recent_quotes: quotes.recordset,
    });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// POST /api/admin/change-password
// ────────────────────────────────────────────
router.post('/change-password', auth, async (req, res, next) => {
  try {
    const { current_password, new_password } = req.body;
    if (!current_password || !new_password)
      return res.status(400).json({ error: 'Both passwords required' });
    if (new_password.length < 6)
      return res.status(400).json({ error: 'New password must be at least 6 characters' });

    const pool   = await getPool();
    const result = await pool.request()
      .input('id', sql.Int, req.admin.user_id)
      .query('SELECT password_hash FROM Users WHERE user_id = @id');

    const valid = await bcrypt.compare(current_password, result.recordset[0].password_hash);
    if (!valid)
      return res.status(401).json({ error: 'Current password incorrect' });

    const hash = await bcrypt.hash(new_password, 10);
    await pool.request()
      .input('id',   sql.Int,           req.admin.user_id)
      .input('hash', sql.NVarChar(255), hash)
      .query('UPDATE Users SET password_hash = @hash WHERE user_id = @id');

    res.json({ message: 'Password changed successfully' });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/admin/languages
// ────────────────────────────────────────────
router.get('/languages', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT l.language_id, l.language_name, l.direction,
        (SELECT COUNT(*) FROM Poems  WHERE language_id = l.language_id) AS poem_count,
        (SELECT COUNT(*) FROM Quotes WHERE language_id = l.language_id) AS quote_count
      FROM Languages l ORDER BY l.language_name
    `);
    res.json(result.recordset);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// POST /api/admin/languages
// ────────────────────────────────────────────
router.post('/languages', auth, async (req, res, next) => {
  try {
    const { language_name, direction } = req.body;
    if (!language_name) return res.status(400).json({ error: 'language_name required' });
    const pool = await getPool();
    const result = await pool.request()
      .input('name', sql.NVarChar(100), language_name.trim())
      .input('dir',  sql.NVarChar(3),   direction || 'LTR')
      .query(`
        INSERT INTO Languages (language_name, direction)
        OUTPUT INSERTED.language_id
        VALUES (@name, @dir)
      `);
    res.status(201).json({ message: 'Language added', language_id: result.recordset[0].language_id });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// PUT /api/admin/languages/:id
// ────────────────────────────────────────────
router.put('/languages/:id', auth, async (req, res, next) => {
  try {
    const { language_name, direction } = req.body;
    const pool = await getPool();
    await pool.request()
      .input('id',   sql.Int,          parseInt(req.params.id))
      .input('name', sql.NVarChar(100), language_name.trim())
      .input('dir',  sql.NVarChar(3),   direction || 'LTR')
      .query('UPDATE Languages SET language_name=@name, direction=@dir WHERE language_id=@id');
    res.json({ message: 'Language updated' });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// DELETE /api/admin/languages/:id
// ────────────────────────────────────────────
router.delete('/languages/:id', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    const id = parseInt(req.params.id);
    const check = await pool.request()
      .input('id', sql.Int, id)
      .query(`
        SELECT
          (SELECT COUNT(*) FROM Poems  WHERE language_id = @id) +
          (SELECT COUNT(*) FROM Quotes WHERE language_id = @id) AS in_use
      `);
    if (check.recordset[0].in_use > 0)
      return res.status(409).json({ error: 'Language is in use by existing poems/quotes and cannot be deleted.' });
    await pool.request()
      .input('id', sql.Int, id)
      .query('DELETE FROM Languages WHERE language_id = @id');
    res.json({ message: 'Language deleted' });
  } catch (err) { next(err); }
});

module.exports = router;
