// routes/poems.js
const express = require('express');
const router  = express.Router();
const { getPool, sql } = require('../config/db');
const auth = require('../middleware/auth');

const BASE_QUERY = `
  SELECT
    p.poem_id,
    p.title,
    p.native_title,
    p.original_text,
    p.translated_text,
    p.content,
    p.era,
    p.poetic_form,
    p.is_featured,
    p.created_at,
    a.author_id,
    a.name        AS author_name,
    a.native_name AS author_native,
    a.bio         AS author_bio,
    a.nationality,
    a.birth_year,
    a.death_year,
    l.language_id,
    l.language_name,
    l.direction,
    STUFF((
      SELECT ', ' + t.theme_name
      FROM PoemThemes pt2
      JOIN Themes t ON pt2.theme_id = t.theme_id
      WHERE pt2.poem_id = p.poem_id
      ORDER BY t.theme_name
      FOR XML PATH(''), TYPE
    ).value('.','NVARCHAR(MAX)'), 1, 2, '') AS themes
  FROM Poems p
  JOIN Authors  a ON p.author_id   = a.author_id
  JOIN Languages l ON p.language_id = l.language_id
`;

router.get('/', async (req, res, next) => {
  try {
    const pool = await getPool();
    const request = pool.request();
    let where = [];
    if (req.query.lang)   { request.input('lang', sql.NVarChar, req.query.lang); where.push("l.language_name = @lang"); }
    if (req.query.author) { request.input('author', sql.NVarChar, req.query.author); where.push("a.name = @author"); }
    if (req.query.theme)  { request.input('theme', sql.NVarChar, `%${req.query.theme}%`); where.push(`EXISTS (SELECT 1 FROM PoemThemes pt3 JOIN Themes t3 ON pt3.theme_id = t3.theme_id WHERE pt3.poem_id = p.poem_id AND t3.theme_name LIKE @theme)`); }
    if (req.query.era)    { request.input('era', sql.NVarChar, req.query.era); where.push("p.era = @era"); }
    if (req.query.poetic_form) { request.input('poetic_form', sql.NVarChar, req.query.poetic_form); where.push("p.poetic_form = @poetic_form"); }
    if (req.query.featured === 'true') { where.push("p.is_featured = 1"); }
    const whereClause = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const result = await request.query(`${BASE_QUERY} ${whereClause} ORDER BY p.poem_id`);
    res.json(result.recordset);
  } catch (err) { next(err); }
});

router.get('/featured', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`${BASE_QUERY} WHERE p.is_featured = 1 ORDER BY p.poem_id`);
    res.json(result.recordset);
  } catch (err) { next(err); }
});

router.get('/random', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request().query(`${BASE_QUERY} ORDER BY NEWID() OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY`);
    res.json(result.recordset[0] || null);
  } catch (err) { next(err); }
});

router.get('/:id', async (req, res, next) => {
  try {
    const pool = await getPool();
    const result = await pool.request()
      .input('id', sql.Int, parseInt(req.params.id))
      .query(`${BASE_QUERY} WHERE p.poem_id = @id`);
    if (!result.recordset.length) return res.status(404).json({ error: 'Poem not found' });
    res.json(result.recordset[0]);
  } catch (err) { next(err); }
});

router.post('/', auth, async (req, res, next) => {
  try {
    const { title, native_title, author_id, language_id, original_text,
            translated_text, content, era, poetic_form, is_featured, theme_ids } = req.body;
    if (!title || !author_id || !language_id || !content)
      return res.status(400).json({ error: 'title, author_id, language_id, content are required' });

    const pool = await getPool();
    const result = await pool.request()
      .input('title',           sql.NVarChar(300),     title)
      .input('native_title',    sql.NVarChar(300),     native_title    || null)
      .input('author_id',       sql.Int,               author_id)
      .input('language_id',     sql.Int,               language_id)
      .input('original_text',   sql.NVarChar(sql.MAX), original_text   || null)
      .input('translated_text', sql.NVarChar(sql.MAX), translated_text || null)
      .input('content',         sql.NVarChar(sql.MAX), content)
      .input('era',             sql.NVarChar(50),      era             || null)
      .input('poetic_form',     sql.NVarChar(100),     poetic_form     || null)
      .input('is_featured',     sql.Bit,               is_featured ? 1 : 0)
      .query(`
        INSERT INTO Poems
          (title, native_title, author_id, language_id, original_text, translated_text, content, era, poetic_form, is_featured)
        OUTPUT INSERTED.poem_id
        VALUES
          (@title, @native_title, @author_id, @language_id, @original_text, @translated_text, @content, @era, @poetic_form, @is_featured)
      `);

    const newId = result.recordset[0].poem_id;
    if (theme_ids && theme_ids.length) {
      for (const tid of theme_ids) {
        await pool.request()
          .input('pid', sql.Int, newId)
          .input('tid', sql.Int, tid)
          .query(`INSERT INTO PoemThemes(poem_id, theme_id) SELECT @pid, @tid WHERE NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=@pid AND theme_id=@tid)`);
      }
    }
    res.status(201).json({ message: 'Poem added', poem_id: newId });
  } catch (err) { next(err); }
});

router.put('/:id', auth, async (req, res, next) => {
  try {
    const { title, native_title, original_text, translated_text,
            content, era, poetic_form, is_featured, theme_ids } = req.body;
    const id = parseInt(req.params.id);
    const pool = await getPool();

    await pool.request()
      .input('id',              sql.Int,               id)
      .input('title',           sql.NVarChar(300),     title)
      .input('native_title',    sql.NVarChar(300),     native_title    || null)
      .input('original_text',   sql.NVarChar(sql.MAX), original_text   || null)
      .input('translated_text', sql.NVarChar(sql.MAX), translated_text || null)
      .input('content',         sql.NVarChar(sql.MAX), content)
      .input('era',             sql.NVarChar(50),      era             || null)
      .input('poetic_form',     sql.NVarChar(100),     poetic_form     || null)
      .input('is_featured',     sql.Bit,               is_featured ? 1 : 0)
      .query(`
        UPDATE Poems SET
          title           = @title,
          native_title    = @native_title,
          original_text   = @original_text,
          translated_text = @translated_text,
          content         = @content,
          era             = @era,
          poetic_form     = @poetic_form,
          is_featured     = @is_featured
        WHERE poem_id = @id
      `);

    if (Array.isArray(theme_ids)) {
      await pool.request().input('id', sql.Int, id).query('DELETE FROM PoemThemes WHERE poem_id = @id');
      for (const tid of theme_ids) {
        await pool.request()
          .input('pid', sql.Int, id)
          .input('tid', sql.Int, tid)
          .query(`INSERT INTO PoemThemes(poem_id, theme_id) SELECT @pid, @tid WHERE NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=@pid AND theme_id=@tid)`);
      }
    }
    res.json({ message: 'Poem updated' });
  } catch (err) { next(err); }
});

router.delete('/:id', auth, async (req, res, next) => {
  try {
    const pool = await getPool();
    await pool.request()
      .input('id', sql.Int, parseInt(req.params.id))
      .query('DELETE FROM Poems WHERE poem_id = @id');
    res.json({ message: 'Poem deleted' });
  } catch (err) { next(err); }
});

module.exports = router;