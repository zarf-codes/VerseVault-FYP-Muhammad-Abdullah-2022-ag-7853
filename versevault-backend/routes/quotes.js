// routes/quotes.js
// ─────────────────────────────────────────────
// All quote endpoints including daily quote
// ─────────────────────────────────────────────
const express = require('express');
const router  = express.Router();
const { getPool, sql } = require('../config/db');
const auth = require('../middleware/auth');

const BASE_QUERY = `
  SELECT
    q.quote_id,
    q.original_text,
    q.translated_text,
    q.content,
    q.theme,
    q.is_daily_featured,
    q.display_date,
    q.created_at,
    a.author_id,
    a.name        AS author_name,
    a.native_name AS author_native,
    a.bio         AS author_bio,
    a.nationality,
    a.birth_year,
    a.death_year,
    l.language_id,
    l.language_name,
    l.direction
  FROM Quotes q
  JOIN Authors   a ON q.author_id   = a.author_id
  JOIN Languages l ON q.language_id = l.language_id
`;

// ────────────────────────────────────────────
// GET /api/quotes
// Query params: lang, author, theme, featured
// ────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const pool = await getPool();
    const request = pool.request();
    let where = [];

    if (req.query.lang) {
      request.input('lang', sql.NVarChar, req.query.lang);
      where.push("l.language_name = @lang");
    }
    if (req.query.author) {
      request.input('author', sql.NVarChar, req.query.author);
      where.push("a.name = @author");
    }
    if (req.query.theme) {
      request.input('theme', sql.NVarChar, `%${req.query.theme}%`);
      where.push("q.theme LIKE @theme");
    }
    if (req.query.featured === 'true') {
      where.push("q.is_daily_featured = 1");
    }

    const whereClause = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const result = await request.query(
      `${BASE_QUERY} ${whereClause} ORDER BY q.quote_id`
    );
    res.json(result.recordset);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/quotes/daily
// Returns today's quote — uses sp_GetDailyQuote
// Auto-picks a random quote if none pinned today
// ────────────────────────────────────────────
router.get('/daily', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().execute('sp_GetDailyQuote');
    res.json(result.recordset[0] || null);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/quotes/random
// ────────────────────────────────────────────
router.get('/random', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(
      `${BASE_QUERY} ORDER BY NEWID() OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY`
    );
    res.json(result.recordset[0] || null);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// GET /api/quotes/:id
// ────────────────────────────────────────────
router.get('/:id', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', sql.Int, parseInt(req.params.id))
      .query(`${BASE_QUERY} WHERE q.quote_id = @id`);

    if (!result.recordset.length)
      return res.status(404).json({ error: 'Quote not found' });
    res.json(result.recordset[0]);
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// POST /api/quotes  — admin: add quote
// ────────────────────────────────────────────
router.post('/', auth, async (req, res, next) => {
  try {
    const { author_id, language_id, original_text,
            translated_text, content, theme, is_daily_featured } = req.body;

    if (!author_id || !language_id || !content)
      return res.status(400).json({ error: 'author_id, language_id, content are required' });

    const pool = await getPool();
    const result = await pool.request()
      .input('author_id',         sql.Int,               author_id)
      .input('language_id',       sql.Int,               language_id)
      .input('original_text',     sql.NVarChar(sql.MAX), original_text     || null)
      .input('translated_text',   sql.NVarChar(sql.MAX), translated_text   || null)
      .input('content',           sql.NVarChar(sql.MAX), content)
      .input('theme',             sql.NVarChar(200),     theme             || null)
      .input('is_daily_featured', sql.Bit,               is_daily_featured ? 1 : 0)
      .query(`
        INSERT INTO Quotes
          (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured)
        OUTPUT INSERTED.quote_id
        VALUES
          (@author_id, @language_id, @original_text, @translated_text, @content, @theme, @is_daily_featured)
      `);

    res.status(201).json({ message: 'Quote added', quote_id: result.recordset[0].quote_id });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// PUT /api/quotes/:id  — admin: edit quote
// ────────────────────────────────────────────
router.put('/:id', auth, async (req, res, next) => {
  try {
    const { original_text, translated_text, content,
            theme, is_daily_featured } = req.body;

    const pool = await getPool();
    await pool.request()
      .input('id',                sql.Int,               parseInt(req.params.id))
      .input('original_text',     sql.NVarChar(sql.MAX), original_text     || null)
      .input('translated_text',   sql.NVarChar(sql.MAX), translated_text   || null)
      .input('content',           sql.NVarChar(sql.MAX), content)
      .input('theme',             sql.NVarChar(200),     theme             || null)
      .input('is_daily_featured', sql.Bit,               is_daily_featured ? 1 : 0)
      .query(`
        UPDATE Quotes SET
          original_text     = @original_text,
          translated_text   = @translated_text,
          content           = @content,
          theme             = @theme,
          is_daily_featured = @is_daily_featured
        WHERE quote_id = @id
      `);

    res.json({ message: 'Quote updated' });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// DELETE /api/quotes/:id  — admin: delete
// ────────────────────────────────────────────
router.delete('/:id', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    await pool.request()
      .input('id', sql.Int, parseInt(req.params.id))
      .query('DELETE FROM Quotes WHERE quote_id = @id');
    res.json({ message: 'Quote deleted' });
  } catch (err) { next(err); }
});

// ────────────────────────────────────────────
// POST /api/quotes/daily/pin  — admin: pin daily
// ────────────────────────────────────────────
router.post('/daily/pin', auth, async (req, res, next) => {
  try {
    const { quote_id, display_date } = req.body;
    if (!quote_id || !display_date)
      return res.status(400).json({ error: 'quote_id and display_date required' });

    const pool = await getPool();
    await pool.request()
      .input('qid',  sql.Int,  quote_id)
      .input('date', sql.Date, new Date(display_date))
      .input('uid',  sql.Int,  req.admin.user_id)
      .query(`
        MERGE DailyQuotes AS target
        USING (SELECT @qid AS quote_id, @date AS display_date) AS src
          ON target.display_date = src.display_date
        WHEN MATCHED THEN
          UPDATE SET quote_id = @qid, pinned_by = @uid
        WHEN NOT MATCHED THEN
          INSERT (quote_id, display_date, pinned_by) VALUES (@qid, @date, @uid);
      `);

    res.json({ message: 'Daily quote pinned' });
  } catch (err) { next(err); }
});

module.exports = router;
