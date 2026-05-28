// routes/themes.js
const express = require('express');
const router  = express.Router();
const { getPool, sql } = require('../config/db');
const auth = require('../middleware/auth');

router.get('/', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT
        t.theme_id, t.theme_name, t.category, t.description,
        (SELECT COUNT(*) FROM PoemThemes  pt WHERE pt.theme_id = t.theme_id) AS poem_count,
        (SELECT COUNT(*) FROM QuoteThemes qt WHERE qt.theme_id = t.theme_id) AS quote_count
      FROM Themes t ORDER BY t.category, t.theme_name
    `);
    const grouped = result.recordset.reduce((acc, row) => {
      if (!acc[row.category]) acc[row.category] = [];
      acc[row.category].push(row);
      return acc;
    }, {});
    res.json(grouped);
  } catch (err) { next(err); }
});

router.get('/flat', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(
      `SELECT theme_id, theme_name, category FROM Themes ORDER BY theme_name`
    );
    res.json(result.recordset);
  } catch (err) { next(err); }
});

router.get('/:name/content', async (req, res, next) => {
  try {
    const pool = await getPool();
    const themeName = req.params.name;
    const [poemsRes, quotesRes] = await Promise.all([
      pool.request().input('theme', sql.NVarChar, themeName).query(`
        SELECT p.poem_id, p.title, p.content, p.original_text, p.era,
               a.name AS author_name, l.language_name, l.direction
        FROM Poems p
        JOIN PoemThemes pt ON p.poem_id = pt.poem_id
        JOIN Themes t ON pt.theme_id = t.theme_id
        JOIN Authors a ON p.author_id = a.author_id
        JOIN Languages l ON p.language_id = l.language_id
        WHERE t.theme_name = @theme
        ORDER BY p.is_featured DESC, p.poem_id
      `),
      pool.request().input('theme', sql.NVarChar, `%${themeName}%`).query(`
        SELECT q.quote_id, q.content, q.original_text, q.theme,
               a.name AS author_name, l.language_name, l.direction
        FROM Quotes q
        JOIN Authors a ON q.author_id = a.author_id
        JOIN Languages l ON q.language_id = l.language_id
        WHERE q.theme LIKE @theme ORDER BY q.quote_id
      `),
    ]);
    res.json({ theme: themeName, poems: poemsRes.recordset, quotes: quotesRes.recordset });
  } catch (err) { next(err); }
});

router.post('/', auth, async (req, res, next) => {
  try {
    const { theme_name, category, description } = req.body;
    if (!theme_name)
      return res.status(400).json({ error: 'theme_name is required' });

    const pool = await getPool();
    const result = await pool.request()
      .input('name',     sql.NVarChar(100), theme_name)
      .input('category', sql.NVarChar(50),  category || 'Human')   // ← default so poetic forms save
      .input('desc',     sql.NVarChar(500), description || null)
      .query(`
        INSERT INTO Themes (theme_name, category, description)
        OUTPUT INSERTED.theme_id
        VALUES (@name, @category, @desc)
      `);
    res.status(201).json({ message: 'Theme added', theme_id: result.recordset[0].theme_id });
  } catch (err) { next(err); }
});

module.exports = router;