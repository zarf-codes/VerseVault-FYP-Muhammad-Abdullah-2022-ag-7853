// routes/search.js
// ─────────────────────────────────────────────
// Full text search across poems, quotes, authors
// ─────────────────────────────────────────────
const express = require('express');
const router  = express.Router();
const { getPool, sql } = require('../config/db');

// ────────────────────────────────────────────
// GET /api/search?q=love&type=poems&lang=Urdu
// type: all | poems | quotes (default: all)
// ────────────────────────────────────────────
router.get('/', async (req, res, next) => {
  try {
    const q    = (req.query.q    || '').trim();
    const type = (req.query.type || 'all').toLowerCase();
    const lang = req.query.lang  || '';

    if (!q || q.length < 2)
      return res.status(400).json({ error: 'Query must be at least 2 characters' });

    const pool    = await getPool();
    const keyword = `%${q}%`;
    const results = { poems: [], quotes: [] };

    // ── Poems ────────────────────────────────
    if (type === 'all' || type === 'poems') {
      const req1 = pool.request()
        .input('q',    sql.NVarChar, keyword)
        .input('q2',   sql.NVarChar, keyword)
        .input('q3',   sql.NVarChar, keyword)
        .input('q4',   sql.NVarChar, keyword);

      let pWhere = `(
        p.title           LIKE @q  OR
        p.content         LIKE @q2 OR
        p.original_text   LIKE @q3 OR
        a.name            LIKE @q4
      )`;

      if (lang) {
        req1.input('lang', sql.NVarChar, lang);
        pWhere += ' AND l.language_name = @lang';
      }

      const pRes = await req1.query(`
        SELECT TOP 20
          'poem' AS result_type,
          p.poem_id   AS id,
          p.title,
          LEFT(p.content, 120) AS excerpt,
          a.name  AS author_name,
          l.language_name,
          l.direction,
          p.era
        FROM Poems p
        JOIN Authors   a ON p.author_id   = a.author_id
        JOIN Languages l ON p.language_id = l.language_id
        WHERE ${pWhere}
        ORDER BY p.is_featured DESC, p.poem_id
      `);
      results.poems = pRes.recordset;
    }

    // ── Quotes ───────────────────────────────
    if (type === 'all' || type === 'quotes') {
      const req2 = pool.request()
        .input('q',  sql.NVarChar, keyword)
        .input('q2', sql.NVarChar, keyword)
        .input('q3', sql.NVarChar, keyword);

      let qWhere = `(
        q.content       LIKE @q  OR
        q.original_text LIKE @q2 OR
        a.name          LIKE @q3
      )`;

      if (lang) {
        req2.input('lang', sql.NVarChar, lang);
        qWhere += ' AND l.language_name = @lang';
      }

      const qRes = await req2.query(`
        SELECT TOP 15
          'quote' AS result_type,
          q.quote_id  AS id,
          q.content,
          q.original_text,
          a.name  AS author_name,
          l.language_name,
          l.direction,
          q.theme
        FROM Quotes q
        JOIN Authors   a ON q.author_id   = a.author_id
        JOIN Languages l ON q.language_id = l.language_id
        WHERE ${qWhere}
        ORDER BY q.is_daily_featured DESC, q.quote_id
      `);
      results.quotes = qRes.recordset;
    }

    res.json({
      query: q,
      total: results.poems.length + results.quotes.length,
      ...results,
    });
  } catch (err) { next(err); }
});

module.exports = router;
