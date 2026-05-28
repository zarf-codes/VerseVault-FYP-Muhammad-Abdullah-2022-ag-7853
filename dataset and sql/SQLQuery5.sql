-- ============================================================
--  VERSEVAULT — Fix Missing PoemThemes
--  Assigns themes to all Urdu, Persian & Punjabi poems
--  that currently have 0 theme associations.
--  Safe to run multiple times (NOT EXISTS guards on every row).
-- ============================================================
USE poetry_archive;
GO

-- ============================================================
--  URDU POEMS
-- ============================================================

-- 27: ہزاروں خواہشیں — Thousands of Desires (Ghalib)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 27, theme_id FROM Themes WHERE theme_name IN ('Love','Longing','Desire') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=27 AND theme_id=Themes.theme_id);

-- 28: شاہین — The Eagle (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 28, theme_id FROM Themes WHERE theme_name IN ('Freedom','Selfhood','Resilience') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=28 AND theme_id=Themes.theme_id);

-- 29: مجھ سے پہلی سی محبت — That First Love (Faiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 29, theme_id FROM Themes WHERE theme_name IN ('Love','Heartbreak','Memory') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=29 AND theme_id=Themes.theme_id);

-- 30: رنجش ہی سہی — Let There Be Bitterness (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 30, theme_id FROM Themes WHERE theme_name IN ('Heartbreak','Longing','Separation') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=30 AND theme_id=Themes.theme_id);

-- 31: دعا — Prayer (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 31, theme_id FROM Themes WHERE theme_name IN ('Prayer','Hope','Faith') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=31 AND theme_id=Themes.theme_id);

-- 32: آنے والا پل — The Passing Moment (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 32, theme_id FROM Themes WHERE theme_name IN ('Transience','Time','Nostalgia') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=32 AND theme_id=Themes.theme_id);

-- 33: گلوں میں رنگ بھرے — Fill the Flowers with Color (Faiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 33, theme_id FROM Themes WHERE theme_name IN ('Beauty','Hope','Nature') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=33 AND theme_id=Themes.theme_id);

-- 34: نہ گنواؤ ناوکِ نیم کش — Do Not Waste Half-drawn Arrows (Faiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 34, theme_id FROM Themes WHERE theme_name IN ('Resilience','Freedom','Passion') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=34 AND theme_id=Themes.theme_id);

-- 35: مسجدِ قرطبہ — Mosque of Cordoba (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 35, theme_id FROM Themes WHERE theme_name IN ('Faith','Art','Eternity') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=35 AND theme_id=Themes.theme_id);

-- 36: پیامِ عشق — Message of Love (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 36, theme_id FROM Themes WHERE theme_name IN ('Love','Divine Love','Devotion') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=36 AND theme_id=Themes.theme_id);

-- 37: ستاروں سے آگے — Beyond the Stars (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 37, theme_id FROM Themes WHERE theme_name IN ('Selfhood','Freedom','Existence') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=37 AND theme_id=Themes.theme_id);

-- 95: ترا جہاں ابھیاد ہے — Your World is Uninhabited (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 95, theme_id FROM Themes WHERE theme_name IN ('Loneliness','Existence','Selfhood') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=95 AND theme_id=Themes.theme_id);

-- 96: مشرق — The East (Iqbal)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 96, theme_id FROM Themes WHERE theme_name IN ('Identity','Patriotism','Humanity') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=96 AND theme_id=Themes.theme_id);

-- 99: بازیچہ اطفال ہے دنیا — The World is a Playground of Children (Ghalib)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 99, theme_id FROM Themes WHERE theme_name IN ('Existence','Transience','Melancholy') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=99 AND theme_id=Themes.theme_id);

-- 102: یہ مقامِ وفا ہے — This is a Place of Loyalty (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 102, theme_id FROM Themes WHERE theme_name IN ('Devotion','Love','Suffering') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=102 AND theme_id=Themes.theme_id);

-- 103: رانجھا رانجھا کردی — I Became Ranjha (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 103, theme_id FROM Themes WHERE theme_name IN ('Love','Madness','Devotion') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=103 AND theme_id=Themes.theme_id);

-- 106: محبت اب نہیں ہوگی — Love Will Not Happen Again (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 106, theme_id FROM Themes WHERE theme_name IN ('Heartbreak','Loss','Regret') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=106 AND theme_id=Themes.theme_id);

-- 107: یاد — Memory (Faraz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 107, theme_id FROM Themes WHERE theme_name IN ('Memory','Nostalgia','Longing') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=107 AND theme_id=Themes.theme_id);

-- 133: تسکیں کو ہم نہ روئیں (Ghalib)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 133, theme_id FROM Themes WHERE theme_name IN ('Grief','Suffering','Acceptance') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=133 AND theme_id=Themes.theme_id);

-- ============================================================
--  PERSIAN POEMS
-- ============================================================

-- 38: نی نامه — The Reed Flute's Song (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 38, theme_id FROM Themes WHERE theme_name IN ('Longing','Divine Love','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=38 AND theme_id=Themes.theme_id);

-- 39: آفتاب — The Sun Never Says (Hafiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 39, theme_id FROM Themes WHERE theme_name IN ('Devotion','Beauty','Divine Love') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=39 AND theme_id=Themes.theme_id);

-- 40: بیا، بیا — Come, Whoever You Are (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 40, theme_id FROM Themes WHERE theme_name IN ('Acceptance','Faith','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=40 AND theme_id=Themes.theme_id);

-- 41: انگشتِ قضا — The Moving Finger (Omar Khayyam)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 41, theme_id FROM Themes WHERE theme_name IN ('Fate','Time','Acceptance') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=41 AND theme_id=Themes.theme_id);

-- 42: سکوت — Silence (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 42, theme_id FROM Themes WHERE theme_name IN ('Silence','Awareness','Enlightenment') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=42 AND theme_id=Themes.theme_id);

-- 43: جام می — A Jug of Wine (Omar Khayyam)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 43, theme_id FROM Themes WHERE theme_name IN ('Transience','Joy','Existence') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=43 AND theme_id=Themes.theme_id);

-- 44: چراغ دل — Lamp of the Heart (Hafiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 44, theme_id FROM Themes WHERE theme_name IN ('Enlightenment','Divine Love','Hope') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=44 AND theme_id=Themes.theme_id);

-- 45: گلستان — The Rose Garden (Saadi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 45, theme_id FROM Themes WHERE theme_name IN ('Wisdom','Beauty','Nature') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=45 AND theme_id=Themes.theme_id);

-- 46: دریای نور — The Sea of Light (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 46, theme_id FROM Themes WHERE theme_name IN ('Divine Union','Ecstasy','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=46 AND theme_id=Themes.theme_id);

-- 47: رقص عشق — Dance of Love (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 47, theme_id FROM Themes WHERE theme_name IN ('Love','Ecstasy','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=47 AND theme_id=Themes.theme_id);

-- 48: گنج — The Treasure (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 48, theme_id FROM Themes WHERE theme_name IN ('Enlightenment','Selfhood','Awareness') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=48 AND theme_id=Themes.theme_id);

-- 49: میخانه — The Tavern of Ruin (Hafiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 49, theme_id FROM Themes WHERE theme_name IN ('Desire','Ecstasy','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=49 AND theme_id=Themes.theme_id);

-- 109: در میان جان ما — Within Our Soul (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 109, theme_id FROM Themes WHERE theme_name IN ('Divine Love','Awareness','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=109 AND theme_id=Themes.theme_id);

-- 110: آن کس که عشق را یافت — One Who Found Love (Rumi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 110, theme_id FROM Themes WHERE theme_name IN ('Love','Enlightenment','Divine Union') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=110 AND theme_id=Themes.theme_id);

-- 114: زاهد خشک مگذر — Do Not Pass the Dry Ascetic (Hafiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 114, theme_id FROM Themes WHERE theme_name IN ('Sufism','Joy','Desire') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=114 AND theme_id=Themes.theme_id);

-- 115: آن قصر که جمشید — The Palace Where Jamshid Held the Cup (Omar Khayyam)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 115, theme_id FROM Themes WHERE theme_name IN ('Transience','Mortality','Time') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=115 AND theme_id=Themes.theme_id);

-- 117: بیا که قصر امل — Come, For the Palace of Hope (Hafiz)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 117, theme_id FROM Themes WHERE theme_name IN ('Hope','Transience','Joy') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=117 AND theme_id=Themes.theme_id);

-- 119: هر که دانش دارد — Whoever Has Knowledge (Saadi)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 119, theme_id FROM Themes WHERE theme_name IN ('Wisdom','Humility','Truth') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=119 AND theme_id=Themes.theme_id);

-- ============================================================
--  PUNJABI POEMS
-- ============================================================

-- 50: بلھیا کی جاناں — Who Am I? (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 50, theme_id FROM Themes WHERE theme_name IN ('Identity','Selfhood','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=50 AND theme_id=Themes.theme_id);

-- 51: تیرے عشق نچایا — Love Made Me Dance (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 51, theme_id FROM Themes WHERE theme_name IN ('Love','Ecstasy','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=51 AND theme_id=Themes.theme_id);

-- 52: رانجھا رانجھا کردی — I Became Ranjha (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 52, theme_id FROM Themes WHERE theme_name IN ('Love','Madness','Devotion') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=52 AND theme_id=Themes.theme_id);

-- 53: مسجد ڈھا دے — Tear Down the Mosque (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 53, theme_id FROM Themes WHERE theme_name IN ('Sufism','Identity','Truth') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=53 AND theme_id=Themes.theme_id);

-- 54: پڑھ پڑھ عالم — Scholar's Pride (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 54, theme_id FROM Themes WHERE theme_name IN ('Wisdom','Humility','Truth') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=54 AND theme_id=Themes.theme_id);

-- 55: اک الف — One Letter (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 55, theme_id FROM Themes WHERE theme_name IN ('Faith','Enlightenment','Awareness') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=55 AND theme_id=Themes.theme_id);

-- 56: مٹی دا بندہ — Child of Clay (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 56, theme_id FROM Themes WHERE theme_name IN ('Mortality','Humility','Existence') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=56 AND theme_id=Themes.theme_id);

-- 57: دل دریا سمندروں — Heart Vast as the Ocean (Sultan Bahu)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 57, theme_id FROM Themes WHERE theme_name IN ('Love','Sufism','Longing') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=57 AND theme_id=Themes.theme_id);

-- 58: ہیر — Heer Excerpt (Waris Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 58, theme_id FROM Themes WHERE theme_name IN ('Love','Suffering','Separation') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=58 AND theme_id=Themes.theme_id);

-- 59: آبیات — Abyat of Sultan Bahu
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 59, theme_id FROM Themes WHERE theme_name IN ('Devotion','Divine Love','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=59 AND theme_id=Themes.theme_id);

-- 60: نہ میں مومن — Neither Believer Nor Infidel (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 60, theme_id FROM Themes WHERE theme_name IN ('Identity','Sufism','Existence') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=60 AND theme_id=Themes.theme_id);

-- 121: عشق دی گلی — The Lane of Love (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 121, theme_id FROM Themes WHERE theme_name IN ('Love','Devotion','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=121 AND theme_id=Themes.theme_id);

-- 122: میں وی جھوماں — I Too Shall Dance (Bulleh Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 122, theme_id FROM Themes WHERE theme_name IN ('Ecstasy','Joy','Sufism') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=122 AND theme_id=Themes.theme_id);

-- 125: عشق دا پنجاب — Punjab of Love (Waris Shah)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 125, theme_id FROM Themes WHERE theme_name IN ('Love','Patriotism','Memory') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=125 AND theme_id=Themes.theme_id);

-- 127: مٹی دا بندہ — Man of Clay (Sultan Bahu)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 127, theme_id FROM Themes WHERE theme_name IN ('Mortality','Humility','Surrender') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=127 AND theme_id=Themes.theme_id);

-- 129: دل دریا سمندروں ڈونگھے — Heart Deeper Than Oceans (Sultan Bahu)
INSERT INTO PoemThemes(poem_id, theme_id) SELECT 129, theme_id FROM Themes WHERE theme_name IN ('Love','Longing','Divine Union') AND NOT EXISTS (SELECT 1 FROM PoemThemes WHERE poem_id=129 AND theme_id=Themes.theme_id);

-- ============================================================
--  VERIFY — run after to confirm all poems now have themes
-- ============================================================
-- SELECT p.poem_id, p.title, l.language_name, COUNT(pt.theme_id) AS theme_count
-- FROM Poems p
-- JOIN Languages l ON p.language_id = l.language_id
-- LEFT JOIN PoemThemes pt ON p.poem_id = pt.poem_id
-- WHERE l.language_id IN (2,3,4)
-- GROUP BY p.poem_id, p.title, l.language_name
-- HAVING COUNT(pt.theme_id) = 0
-- ORDER BY l.language_name, p.poem_id;
-- (Should return 0 rows if everything worked)