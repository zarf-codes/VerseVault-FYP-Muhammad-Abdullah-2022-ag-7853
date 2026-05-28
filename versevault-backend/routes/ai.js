// routes/ai.js — Groq + Gemini Image (Nano Banana)
const express = require('express');
const router  = express.Router();
const fetch   = require('node-fetch');

const GROQ_URL   = 'https://api.groq.com/openai/v1/chat/completions';
const GROQ_MODEL = process.env.GROQ_MODEL || 'llama-3.3-70b-versatile';

// ── POST /api/ai/generate ─────────────────────
router.post('/generate', async (req, res, next) => {
  try {
    const { prompt } = req.body;
    if (!prompt || prompt.trim().length < 5)
      return res.status(400).json({ error: 'Prompt is too short' });

    const text = await callGroq(
      `You are a master poet specializing in English, Urdu, Persian and Punjabi poetry.
Write a beautiful, original poem:

"${prompt}"

Title on first line, blank line, then the poem. No commentary.`
    );
    res.json({ result: text });
  } catch (err) { next(err); }
});

// ── POST /api/ai/analyze ──────────────────────
router.post('/analyze', async (req, res, next) => {
  try {
    const { poem } = req.body;
    if (!poem || poem.trim().length < 10)
      return res.status(400).json({ error: 'Poem text too short' });

    const text = await callGroq(
      `Analyze this poem. Cover:
1. Emotional tone and mood
2. Major themes
3. Literary devices (metaphor, imagery, symbolism)
4. Cultural or historical context
5. Overall impact

Poem:
${poem}

Be insightful but concise.`
    );
    res.json({ result: text });
  } catch (err) { next(err); }
});

// ── POST /api/ai/recommend ────────────────────
router.post('/recommend', async (req, res, next) => {
  try {
    const { mood, poems } = req.body;
    if (!mood) return res.status(400).json({ error: 'Mood required' });

    let poemList = poems || [];
    if (poemList.length === 0) {
      try {
        const { getPool } = require('../config/db');
        const pool = await getPool();
        const result = await pool.request().query(`
          SELECT TOP 60
            p.title,
            a.name AS author_name,
            l.language_name,
            p.themes
          FROM Poems p
          JOIN Authors a ON p.author_id = a.author_id
          JOIN Languages l ON p.language_id = l.language_id
          ORDER BY NEWID()
        `);
        poemList = result.recordset;
      } catch (dbErr) {
        console.error('AI recommend DB query error', dbErr);
      }
    }

    const list = poemList.slice(0, 60)
      .map(p => `"${p.title}" by ${p.author_name} (${p.language_name} — ${p.themes || p.theme || ''})`)
      .join('\n');

    const text = await callGroq(
      `You are a warm, personal literary companion.
A reader says they feel this way: "${mood}"

Based on the available poetry database:
${list}

Recommend 2-3 specific poems from this list that match their mood. For each, give the title, author, and a brief, heartfelt explanation of why it fits. Do not recommend poems that are not in the list above.`
    );
    res.json({ result: text });
  } catch (err) { next(err); }
});

// ── POST /api/ai/translate ────────────────────
router.post('/translate', async (req, res, next) => {
  try {
    const { text, from_lang, to_lang } = req.body;
    if (!text) return res.status(400).json({ error: 'Text required' });

    const result = await callGroq(
      `Translate this ${from_lang || 'poem'} to ${to_lang || 'English'}.
Preserve poetic quality. Translation only, no commentary.

${text}`
    );
    res.json({ result });
  } catch (err) { next(err); }
});

// ── POST /api/ai/archive ──────────────────────
router.post('/archive', async (req, res, next) => {
  try {
    const { question } = req.body;
    if (!question || question.trim().length < 5)
      return res.status(400).json({ error: 'Question is too short' });

    let poemList = [];
    try {
      const { getPool } = require('../config/db');
      const pool = await getPool();
      const dbRes = await pool.request().query(`
        SELECT TOP 30 p.title, a.name AS author_name, l.language_name
        FROM Poems p
        JOIN Authors a ON p.author_id = a.author_id
        JOIN Languages l ON p.language_id = l.language_id
        ORDER BY p.poem_id
      `);
      poemList = dbRes.recordset.map(p => `"${p.title}" by ${p.author_name} (${p.language_name})`);
    } catch (e) {
      console.log('Archive db fail fallback', e);
    }

    const context = poemList.length > 0 ? `Here are some active works in the library:\n${poemList.join('\n')}\n` : '';
    const answer = await callGroq(
      `You are the Chief Archivist of VerseVault.
${context}
Answer the user's question about poetry, poets, literary history, or the collection:
"${question}"

Be scholarly, poetic, and engaging but concise.`
    );
    res.json({ result: answer });
  } catch (err) { next(err); }
});

// ── POST /api/ai/compare ──────────────────────
router.post('/compare', async (req, res, next) => {
  try {
    const { poets } = req.body;
    if (!poets || poets.trim().length < 3)
      return res.status(400).json({ error: 'Please enter poets to compare' });

    const analysis = await callGroq(
      `You are a comparative literature professor.
Analyze and compare the poetic styles, themes, languages, and philosophies of these poets:
"${poets}"

Provide a structured, beautifully written, and deeply insightful comparative overview. Keep it concise but meaningful.`
    );
    res.json({ result: analysis });
  } catch (err) { next(err); }
});

// ── POST /api/ai/write-style ──────────────────
router.post('/write-style', async (req, res, next) => {
  try {
    const { poet, prompt } = req.body;
    if (!poet) return res.status(400).json({ error: 'Poet name is required' });

    const poem = await callGroq(
      `You are a master poet.
Write an original poem in the exact style, tone, meter, and thematic spirit of the legendary poet: "${poet}".
The poem should be inspired by or about: "${prompt || 'longing and the passage of time'}".

Title on first line, followed by the poem. No commentary.`
    );
    res.json({ result: poem });
  } catch (err) { next(err); }
});

// ── POST /api/ai/quote-finder ─────────────────
router.post('/quote-finder', async (req, res, next) => {
  try {
    const { query } = req.body;
    if (!query) return res.status(400).json({ error: 'Query is required' });

    let quoteList = [];
    try {
      const { getPool } = require('../config/db');
      const pool = await getPool();
      const dbRes = await pool.request().query(`
        SELECT TOP 40 q.content, a.name AS author_name
        FROM Quotes q
        JOIN Authors a ON q.author_id = a.author_id
        ORDER BY NEWID()
      `);
      quoteList = dbRes.recordset;
    } catch (e) {
      console.log('Quotes db query failed', e);
    }

    const formattedList = quoteList.map(q => `"${q.content}" — ${q.author_name}`).join('\n');
    const answer = await callGroq(
      `You are a literary quote finder.
Based on the following collection of quotes:
${formattedList}

Find the 2-3 most relevant quotes that reflect, answer, or match the user's thought/theme:
"${query}"

Present them beautifully, and add a brief, one-sentence poetic context explaining why each quote matches their thought.`
    );
    res.json({ result: answer });
  } catch (err) { next(err); }
});


// ── POST /api/ai/image ────────────────────────
// Generates poetry art using Pollinations.ai (free, no API key) with Groq prompt expansion
// Body: { title, author, language, theme, lines }
router.post('/image', async (req, res, next) => {
  try {
    const { title, author, language, theme, lines } = req.body;
    if (!title && !lines)
      return res.status(400).json({ error: 'title or lines required' });

    // Build artistic prompt based on language/theme
    const langStyle = {
      'Urdu':    'Mughal miniature painting, intricate calligraphy, gold leaf, deep indigo and crimson, ornate border',
      'Persian': 'Persian manuscript illumination, Sufi mystical art, arabesque patterns, turquoise and gold',
      'Punjabi': 'Punjabi folk art, vibrant earthy tones, Sufi devotional aesthetic, warm ochre and rose',
      'English': 'romantic oil painting, impressionist watercolour, soft ethereal light, muted gold and blue',
    }[language] || 'classical poetry art, watercolour, soft golden light';

    const themeStyle = theme ? `themes of ${theme},` : '';
    const excerpt    = lines ? `inspired by: ${lines.slice(0, 100)},` : '';

    const defaultPrompt =
      `fine art illustration, poetry collection, "${title}" by ${author}, ` +
      `${themeStyle} ${excerpt} ${langStyle}, ` +
      `no text, no words, no letters, cinematic composition, highly detailed, masterpiece`;

    let imagePrompt = defaultPrompt;

    // Use Groq to generate a stunning, expanded artistic description of the poem
    try {
      const gres = await callGroq(
        `You are a visual artist and creative director. 
Read this poetry detail:
Title: "${title}"
Author: "${author}"
Theme: "${theme || 'General'}"
Poem excerpt: "${lines ? lines.slice(0, 200) : ''}"

Based on the emotional tone and content, write a single paragraph describing a gorgeous, symbolic visual art piece that represents this poem. 
Incorporate the artistic style: "${langStyle}".
Specify elements, lighting, composition, and colors.
Do NOT include any text, letters, book covers, or words in the description. 
Return ONLY the single paragraph description itself. Do not include introductory or concluding words.`
      );
      if (gres && gres.trim().length > 10) {
        imagePrompt = `${gres.trim()}, highly detailed, fine art, masterpiece, no text, no words, no letters`;
      }
    } catch (groqErr) {
      console.log('AI image prompt expansion fallback triggered:', groqErr.message);
      // Silently fall back to default prompt if Groq fails or is not configured
      imagePrompt = defaultPrompt;
    }

    // Pollinations.ai — free, no key, using top-tier FLUX model
    const encoded  = encodeURIComponent(imagePrompt);
    const seed     = Math.floor(Math.random() * 999999);
    const url      = `https://image.pollinations.ai/prompt/${encoded}?width=1024&height=1024&seed=${seed}&nologo=true&enhance=true&model=flux`;

    const imgRes = await fetch(url);
    if (!imgRes.ok)
      throw new Error(`Pollinations error ${imgRes.status}`);

    const buffer  = await imgRes.buffer();
    const b64     = buffer.toString('base64');
    const mime    = imgRes.headers.get('content-type') || 'image/jpeg';

    res.json({
      image:  `data:${mime};base64,${b64}`,
      prompt: imagePrompt,
    });

  } catch (err) { next(err); }
});

// ── GET/POST /api/ai/tts ──────────────────────
// Generates poetry recitation audio using Google Cloud Neural Text-to-Speech API
router.all('/tts', async (req, res, next) => {
  try {
    const text = req.method === 'POST' ? req.body.text : req.query.text;
    if (!text || text.trim().length < 2)
      return res.status(400).json({ error: 'Text is too short' });

    const googleApiKey = process.env.GOOGLE_API_KEY && process.env.GOOGLE_API_KEY !== 'your_google_api_key_here' ? process.env.GOOGLE_API_KEY : null;

    if (!googleApiKey) {
      return res.status(503).json({ 
        error: 'TTS service not configured. Please define a valid GOOGLE_API_KEY in .env.' 
      });
    }

    console.log('Using Google Cloud Neural TTS Voice Synthesis...');
    const response = await fetch(`https://texttospeech.googleapis.com/v1/texttospeech:synthesize?key=${googleApiKey}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        input: { text: text },
        voice: {
          languageCode: process.env.GOOGLE_VOICE_LANG || 'en-GB',
          name: process.env.GOOGLE_VOICE_NAME || 'en-GB-Neural2-B',
          ssmlGender: 'MALE'
        },
        audioConfig: {
          audioEncoding: 'MP3',
          speakingRate: 0.80, // Poet-philosopher slower pacing
          pitch: -2.0 // Warmed-up deep chest resonance
        }
      })
    });

    if (!response.ok) {
      const errJson = await response.json().catch(() => ({}));
      throw new Error(`Google Cloud TTS error (${response.status}): ${errJson.error?.message || 'Unknown error'}`);
    }

    const data = await response.json();
    if (!data.audioContent) {
      throw new Error('Google Cloud TTS returned no audioContent');
    }

    const audioBuffer = Buffer.from(data.audioContent, 'base64');
    res.set({
      'Content-Type': 'audio/mpeg',
      'Content-Disposition': 'inline; filename="recitation.mp3"'
    });
    return res.send(audioBuffer);

  } catch (err) {
    console.error('TTS synthesis error:', err);
    res.status(500).json({ error: err.message });
  }
});

// ── Internal Groq caller ──────────────────────
async function callGroq(prompt) {
  const key = process.env.GROQ_API_KEY;
  if (!key || key === 'your_groq_key_here') {
    throw Object.assign(
      new Error('Add your GROQ_API_KEY to .env — get it free at console.groq.com'),
      { status: 503 }
    );
  }

  const response = await fetch(GROQ_URL, {
    method: 'POST',
    headers: {
      'Content-Type':  'application/json',
      'Authorization': `Bearer ${key}`,
    },
    body: JSON.stringify({
      model:       GROQ_MODEL,
      messages:    [{ role: 'user', content: prompt }],
      max_tokens:  1200,
      temperature: 0.8,
    }),
  });

  if (!response.ok) {
    const err = await response.json().catch(() => ({}));
    throw Object.assign(
      new Error(err.error?.message || `Groq error ${response.status}`),
      { status: response.status }
    );
  }

  const data = await response.json();
  return data.choices[0].message.content;
}

module.exports = router;