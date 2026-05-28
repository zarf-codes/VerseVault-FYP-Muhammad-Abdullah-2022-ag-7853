// routes/authors.js
// ─────────────────────────────────────────────
const express = require('express');
const router  = express.Router();
const { getPool, sql } = require('../config/db');
const auth = require('../middleware/auth');

// ────────────────────────────────────────────
// GET /api/authors  — all authors with counts
// ────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`
      SELECT
        a.*,
        l.language_name,
        l.direction,
        (SELECT COUNT(*) FROM Poems  p WHERE p.author_id = a.author_id) AS poem_count,
        (SELECT COUNT(*) FROM Quotes q WHERE q.author_id = a.author_id) AS quote_count
      FROM Authors a
      LEFT JOIN Languages l ON a.language_id = l.language_id
      ORDER BY a.name
    `);
    res.json(result.recordset);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/authors/:id  — single author + all their works
// ────────────────────────────────────────────
router.get('/:id', async (req, res, next) => {
  try {
    const pool = await getPool();
    const id = parseInt(req.params.id);

    const [authorRes, poemsRes, quotesRes] = await Promise.all([
      pool.request().input('id', sql.Int, id).query(`
        SELECT a.*, l.language_name, l.direction
        FROM Authors a
        LEFT JOIN Languages l ON a.language_id = l.language_id
        WHERE a.author_id = @id
      `),
      pool.request().input('id', sql.Int, id).query(`
        SELECT poem_id, title, content, original_text, era, is_featured
        FROM Poems WHERE author_id = @id ORDER BY poem_id
      `),
      pool.request().input('id', sql.Int, id).query(`
        SELECT quote_id, content, original_text, theme
        FROM Quotes WHERE author_id = @id ORDER BY quote_id
      `),
    ]);

    if (!authorRes.recordset.length)
      return res.status(404).json({ error: 'Author not found' });

    res.json({
      ...authorRes.recordset[0],
      poems:  poemsRes.recordset,
      quotes: quotesRes.recordset,
    });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// POST /api/authors  — admin: add author
// ────────────────────────────────────────────
router.post('/', auth, async (req, res, next) => {
  try {
    const { name, native_name, bio, nationality,
            birth_year, death_year, language_id } = req.body;
    if (!name) return res.status(400).json({ error: 'name is required' });

    const pool = await getPool();
    const result = await pool.request()
      .input('name',        sql.NVarChar(150), name)
      .input('native_name', sql.NVarChar(150), native_name  || null)
      .input('bio',         sql.NVarChar(sql.MAX), bio      || null)
      .input('nationality', sql.NVarChar(100), nationality  || null)
      .input('birth_year',  sql.Int,           birth_year   || null)
      .input('death_year',  sql.Int,           death_year   || null)
      .input('language_id', sql.Int,           language_id  || null)
      .query(`
        INSERT INTO Authors (name, native_name, bio, nationality, birth_year, death_year, language_id)
        OUTPUT INSERTED.author_id
        VALUES (@name, @native_name, @bio, @nationality, @birth_year, @death_year, @language_id)
      `);

    res.status(201).json({ message: 'Author added', author_id: result.recordset[0].author_id });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// PUT /api/authors/:id  — admin: edit
// ────────────────────────────────────────────
router.put('/:id', auth, async (req, res, next) => {
  try {
    const { name, native_name, bio, nationality,
            birth_year, death_year } = req.body;

    const pool = await getPool();
    await pool.request()
      .input('id',          sql.Int,           parseInt(req.params.id))
      .input('name',        sql.NVarChar(150), name)
      .input('native_name', sql.NVarChar(150), native_name || null)
      .input('bio',         sql.NVarChar(sql.MAX), bio     || null)
      .input('nationality', sql.NVarChar(100), nationality || null)
      .input('birth_year',  sql.Int,           birth_year  || null)
      .input('death_year',  sql.Int,           death_year  || null)
      .query(`
        UPDATE Authors SET
          name        = @name,
          native_name = @native_name,
          bio         = @bio,
          nationality = @nationality,
          birth_year  = @birth_year,
          death_year  = @death_year
        WHERE author_id = @id
      `);

    res.json({ message: 'Author updated' });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// DELETE /api/authors/:id  — admin: delete author
// ────────────────────────────────────────────
router.delete('/:id', auth, async (req, res, next) => {
  try {
    const id   = parseInt(req.params.id);
    const pool = await getPool();

    // Delete child records first to avoid FK violations
    await pool.request().input('id', sql.Int, id).query('DELETE FROM PoemThemes WHERE poem_id IN (SELECT poem_id FROM Poems WHERE author_id = @id)');
    await pool.request().input('id', sql.Int, id).query('DELETE FROM Poems  WHERE author_id = @id');
    await pool.request().input('id', sql.Int, id).query('DELETE FROM Quotes WHERE author_id = @id');
    await pool.request().input('id', sql.Int, id).query('DELETE FROM Authors WHERE author_id = @id');

    res.json({ message: 'Author and all their works deleted' });
  } catch (err) { next(err); }
});

module.exports = router;