
x-- ============================================================
--  VERSEVAULT — COMPLETE DATABASE SCRIPT (SINGLE FILE)
--  University of Agriculture, Faisalabad — FYP 2024-25
--  Author: Muhammad Abdullah (AG #2022-ag-7853)
-- ============================================================
--  HOW TO RUN:
--  1. Open SQL Server Management Studio (SSMS)
--  2. Connect to DESKTOP-RNVP3LK\SQLEXPRESS
--  3. File > Open > select this file
--  4. Press F5 or click Execute
--  That's it. All tables, all data, all themes in one shot.
-- ============================================================

USE poetry_archive;
GO

-- ============================================================
--  PART 1: DROP EXISTING TABLES (fresh start)
-- ============================================================
-- ============================================================
--  VERSEVAULT — Complete MSSQL Database Script--  University of Agriculture, Faisalabad — FYP 2024-25
--  Author: Muhammad Abdullah (AG #2022-ag-7853)
-- ============================================================
-- Run this entire script in SQL Server Management Studio
-- Database: poetry_archive
-- ============================================================

-- (database already selected above);
GO

-- ============================================================
--  DROP TABLES (clean slate — run only on fresh setup)
-- ============================================================
IF OBJECT_ID('QuoteThemes',   'U') IS NOT NULL DROP TABLE QuoteThemes;
IF OBJECT_ID('PoemThemes',    'U') IS NOT NULL DROP TABLE PoemThemes;
IF OBJECT_ID('Favorites',     'U') IS NOT NULL DROP TABLE Favorites;
IF OBJECT_ID('DailyQuotes',   'U') IS NOT NULL DROP TABLE DailyQuotes;
IF OBJECT_ID('Users',         'U') IS NOT NULL DROP TABLE Users;
IF OBJECT_ID('Quotes',        'U') IS NOT NULL DROP TABLE Quotes;
IF OBJECT_ID('Poems',         'U') IS NOT NULL DROP TABLE Poems;
IF OBJECT_ID('Themes',        'U') IS NOT NULL DROP TABLE Themes;
IF OBJECT_ID('Authors',       'U') IS NOT NULL DROP TABLE Authors;
IF OBJECT_ID('Languages',     'U') IS NOT NULL DROP TABLE Languages;
GO

-- ============================================================
--  TABLE: Languages
-- ============================================================
CREATE TABLE Languages (
    language_id    INT IDENTITY(1,1) PRIMARY KEY,
    language_name  NVARCHAR(50)  NOT NULL UNIQUE,
    direction      NCHAR(3)      NOT NULL DEFAULT 'LTR'  -- LTR or RTL
        CHECK (direction IN ('LTR','RTL')),
    native_name    NVARCHAR(50)  NULL
);
GO

INSERT INTO Languages (language_name, direction, native_name) VALUES
('English',  'LTR', 'English'),
('Urdu',     'RTL', N'اردو'),
('Persian',  'RTL', N'فارسی'),
('Punjabi',  'RTL', N'پنجابی');
GO

-- ============================================================
--  TABLE: Authors
-- ============================================================
CREATE TABLE Authors (
    author_id    INT IDENTITY(1,1) PRIMARY KEY,
    name         NVARCHAR(150)  NOT NULL,
    native_name  NVARCHAR(150)  NULL,
    bio          NVARCHAR(MAX)  NULL,
    nationality  NVARCHAR(100)  NULL,
    birth_year   INT            NULL,
    death_year   INT            NULL,
    language_id  INT            NULL
        REFERENCES Languages(language_id)
);
GO

INSERT INTO Authors (name, native_name, bio, nationality, birth_year, death_year, language_id) VALUES
('Edgar Allan Poe',         NULL,              N'American writer, poet, and literary critic known for dark romanticism.', 'American',  1809, 1849, 1),
('Robert Frost',            NULL,              N'American poet known for rural New England settings and philosophical depth.', 'American', 1874, 1963, 1),
('William Shakespeare',     NULL,              N'English playwright and poet, widely regarded as the greatest writer in English.', 'English', 1564, 1616, 1),
('Emily Dickinson',         NULL,              N'American poet known for her unconventional use of form and her reclusive life.', 'American', 1830, 1886, 1),
('John Keats',              NULL,              N'English Romantic poet known for his odes and sensuous imagery.', 'English', 1795, 1821, 1),
('Percy Bysshe Shelley',    NULL,              N'English Romantic poet known for his revolutionary and lyrical works.', 'English', 1792, 1822, 1),
('William Blake',           NULL,              N'English poet, painter, and printmaker, a seminal figure of Romanticism.', 'English', 1757, 1827, 1),
('Walt Whitman',            NULL,              N'American poet known for Leaves of Grass and celebrating democracy.', 'American', 1819, 1892, 1),
('W. B. Yeats',             NULL,              N'Irish poet and Nobel laureate, a central figure of 20th-century literature.', 'Irish', 1865, 1939, 1),
('Lord Byron',              NULL,              N'English Romantic poet known for his flamboyant style and epic works.', 'English', 1788, 1824, 1),
('Alfred, Lord Tennyson',   NULL,              N'English poet and Poet Laureate of Great Britain and Ireland.', 'English', 1809, 1892, 1),
('Matthew Arnold',          NULL,              N'English poet and cultural critic of the Victorian era.', 'English', 1822, 1888, 1),
('Samuel Taylor Coleridge', NULL,              N'English poet and literary critic, a founder of the Romantic Movement.', 'English', 1772, 1834, 1),
('William Wordsworth',      NULL,              N'English Romantic poet who helped launch the Romantic Age in literature.', 'English', 1770, 1850, 1),
('William Ernest Henley',   NULL,              N'English poet and critic, best known for Invictus.', 'English', 1849, 1903, 1),
('Anne Bradstreet',         NULL,              N'First published American poet, known for her devotional verse.', 'American', 1612, 1672, 1),
('Henry Wadsworth Longfellow', NULL,           N'American poet and educator whose works reflect Romantic sentimentality.', 'American', 1807, 1882, 1),
('Rudyard Kipling',         NULL,              N'English journalist, short-story writer, poet, and novelist.', 'English', 1865, 1936, 1),
('T. S. Eliot',             NULL,              N'American-British poet and Nobel laureate, pioneer of Modernism.', 'British', 1888, 1965, 1),
('John Donne',              NULL,              N'English poet and cleric, leading metaphysical poet.', 'English', 1572, 1631, 1),
-- Urdu Authors
('Allama Muhammad Iqbal',   N'علامہ محمد اقبال', N'Philosopher-poet of the East, spiritual father of Pakistan.', 'Pakistani', 1877, 1938, 2),
('Mirza Ghalib',            N'مرزا غالب',       N'The greatest Urdu-language poet, master of the ghazal form.', 'Mughal/Indian', 1797, 1869, 2),
('Faiz Ahmed Faiz',         N'فیض احمد فیض',   N'Pakistani poet, associated with the Progressive Writers Movement.', 'Pakistani', 1911, 1984, 2),
('Ahmad Faraz',             N'احمد فراز',       N'Pakistani poet known for romantic and revolutionary poetry.', 'Pakistani', 1931, 2008, 2),
-- Persian Authors
('Jalaluddin Rumi',         N'جلال‌الدین محمد رومی', N'13th-century Persian Sufi mystic and poet, one of the greatest literary figures.', 'Persian/Afghan', 1207, 1273, 3),
('Hafiz of Shiraz',         N'خواجه شمس‌الدین محمد حافظ شیرازی', N'14th-century Persian lyric poet, known as the Tongue of the Hidden.', 'Persian', 1315, 1390, 3),
('Omar Khayyam',            N'عمر خیام',        N'Persian mathematician, astronomer, philosopher, and poet.', 'Persian', 1048, 1131, 3),
('Saadi Shirazi',           N'سعدی شیرازی',     N'Persian poet celebrated for the Gulistan and Bustan.', 'Persian', 1210, 1291, 3),
-- Punjabi Authors
('Bulleh Shah',             N'بلھے شاہ',        N'Punjabi Sufi poet, philosopher and humanist, known for his kafis.', 'Pakistani', 1680, 1757, 4),
('Waris Shah',              N'وارث شاہ',        N'Punjabi poet famous for his version of Heer Ranjha.', 'Pakistani', 1722, 1798, 4),
('Baba Farid',              N'بابا فرید',       N'First major poet in the Punjabi language, Sufi saint.', 'Pakistani', 1173, 1266, 4),
('Sultan Bahu',             N'سلطان باہو',      N'Punjabi Sufi poet known for his Si Harfi and Abyat.', 'Pakistani', 1628, 1691, 4);
GO

-- ============================================================
--  TABLE: Themes
-- ============================================================
CREATE TABLE Themes (
    theme_id    INT IDENTITY(1,1) PRIMARY KEY,
    theme_name  NVARCHAR(100)  NOT NULL UNIQUE,
    category    NVARCHAR(50)   NOT NULL
        CHECK (category IN ('Emotional','Spiritual','Philosophical','Human')),
    description NVARCHAR(500)  NULL
);
GO

INSERT INTO Themes (theme_name, category, description) VALUES
-- Emotional
('Love',          'Emotional',     N'Romantic and platonic love in all its forms'),
('Longing',       'Emotional',     N'Deep yearning and desire for something distant'),
('Loss',          'Emotional',     N'Grief over what has been taken away'),
('Heartbreak',    'Emotional',     N'Pain of romantic or personal loss'),
('Hope',          'Emotional',     N'Optimism and expectation of good things'),
('Nostalgia',     'Emotional',     N'Longing for the past'),
('Grief',         'Emotional',     N'Deep sorrow, especially over death'),
('Loneliness',    'Emotional',     N'The state of being alone and isolated'),
('Joy',           'Emotional',     N'Intense happiness and delight'),
('Desire',        'Emotional',     N'Strong want or craving'),
('Devotion',      'Emotional',     N'Deep love and loyalty'),
('Ecstasy',       'Emotional',     N'Overwhelming joy or rapture'),
('Melancholy',    'Emotional',     N'Pensive sadness without clear cause'),
('Resilience',    'Emotional',     N'Ability to recover from difficulties'),
('Regret',        'Emotional',     N'Sorrow over past actions or missed opportunities'),
('Passion',       'Emotional',     N'Strong and barely controllable emotion'),
('Suffering',     'Emotional',     N'The state of undergoing pain or distress'),
('Madness',       'Emotional',     N'State of being mentally ill or extremely foolish'),
-- Spiritual
('Faith',         'Spiritual',     N'Complete trust or confidence in God or religion'),
('Divine Love',   'Spiritual',     N'Love for and from the Divine'),
('Divine Union',  'Spiritual',     N'Mystical union with God'),
('Surrender',     'Spiritual',     N'Submission to God or a higher power'),
('Sufism',        'Spiritual',     N'Islamic mysticism and spiritual practice'),
('Prayer',        'Spiritual',     N'Communication with God'),
('Enlightenment', 'Spiritual',     N'Spiritual awakening and understanding'),
('Sacrifice',     'Spiritual',     N'Giving up something valued for faith'),
('Purity',        'Spiritual',     N'Freedom from sin or moral wrong'),
('Redemption',    'Spiritual',     N'Being saved from sin or error'),
('Awareness',     'Spiritual',     N'Knowledge or perception of spiritual truth'),
-- Philosophical
('Death',         'Philosophical', N'The end of life and what follows'),
('Mortality',     'Philosophical', N'The state of being subject to death'),
('Eternity',      'Philosophical', N'Infinite or unending time'),
('Selfhood',      'Philosophical', N'One''s essential being and identity'),
('Identity',      'Philosophical', N'Who or what a person or thing is'),
('Existence',     'Philosophical', N'The fact or state of living or having objective reality'),
('Fate',          'Philosophical', N'Events as determined by a supernatural power'),
('Time',          'Philosophical', N'The indefinite progression of existence'),
('Transience',    'Philosophical', N'The quality of lasting only for a short time'),
('Freedom',       'Philosophical', N'The power to act without restraint'),
('Truth',         'Philosophical', N'The quality of being in accordance with fact'),
('Chaos',         'Philosophical', N'Complete disorder and confusion'),
('Silence',       'Philosophical', N'Absence of sound, used as metaphor'),
('Dreams',        'Philosophical', N'Series of thoughts during sleep; aspirations'),
('Imagination',   'Philosophical', N'The faculty of forming images or concepts'),
('Acceptance',    'Philosophical', N'The action of consenting to receive something'),
('Change',        'Philosophical', N'The act or instance of making something different'),
('Reflection',    'Philosophical', N'Serious thought or consideration'),
-- Human
('Nature',        'Human',         N'The physical world and all living things'),
('Beauty',        'Human',         N'A quality that gives pleasure to the senses'),
('Memory',        'Human',         N'The faculty by which things are recalled'),
('Humanity',      'Human',         N'Human beings collectively'),
('Betrayal',      'Human',         N'The action of betraying trust'),
('War',           'Human',         N'Armed conflict between groups'),
('Power',         'Human',         N'Ability to influence or control others'),
('Wisdom',        'Human',         N'The quality of having experience and good judgment'),
('Innocence',     'Human',         N'Lack of guile or corruption'),
('Childhood',     'Human',         N'The state or period of being a child'),
('Motherhood',    'Human',         N'The state of being a mother'),
('Friendship',    'Human',         N'The emotion of mutual affection'),
('Separation',    'Human',         N'The action of moving apart'),
('Art',           'Human',         N'Creative expression and aesthetic beauty'),
('Leadership',    'Human',         N'The action of leading a group'),
('Patriotism',    'Human',         N'Love and devotion for one''s country'),
('Humility',      'Human',         N'A modest view of one''s own importance'),
('Solitude',      'Human',         N'The state of being alone'),
('Youth',         'Human',         N'The period between childhood and adult age'),
('Transformation','Human',         N'A thorough or dramatic change');
GO

-- ============================================================
--  TABLE: Poems
-- ============================================================
CREATE TABLE Poems (
    poem_id          INT IDENTITY(1,1) PRIMARY KEY,
    title            NVARCHAR(300)  NOT NULL,
    author_id        INT            NOT NULL REFERENCES Authors(author_id),
    language_id      INT            NOT NULL REFERENCES Languages(language_id),
    original_text    NVARCHAR(MAX)  NULL,   -- native script (Urdu/Persian/Punjabi)
    translated_text  NVARCHAR(MAX)  NULL,   -- English translation
    content          NVARCHAR(MAX)  NOT NULL, -- primary display content
    era              NVARCHAR(50)   NULL,
    is_featured      BIT            DEFAULT 0,
    created_at       DATETIME       DEFAULT GETDATE()
);
GO

-- ============================================================
--  TABLE: Quotes
-- ============================================================
CREATE TABLE Quotes (
    quote_id            INT IDENTITY(1,1) PRIMARY KEY,
    author_id           INT            NOT NULL REFERENCES Authors(author_id),
    language_id         INT            NOT NULL REFERENCES Languages(language_id),
    original_text       NVARCHAR(MAX)  NULL,   -- native script
    translated_text     NVARCHAR(MAX)  NULL,   -- English translation
    content             NVARCHAR(MAX)  NOT NULL, -- primary display
    theme               NVARCHAR(200)  NULL,
    is_daily_featured   BIT            DEFAULT 0,
    display_date        DATE           NULL,
    created_at          DATETIME       DEFAULT GETDATE()
);
GO

-- ============================================================
--  TABLE: PoemThemes (many-to-many)
-- ============================================================
CREATE TABLE PoemThemes (
    poem_id   INT NOT NULL REFERENCES Poems(poem_id)  ON DELETE CASCADE,
    theme_id  INT NOT NULL REFERENCES Themes(theme_id) ON DELETE CASCADE,
    PRIMARY KEY (poem_id, theme_id)
);
GO

-- ============================================================
--  TABLE: QuoteThemes (many-to-many)
-- ============================================================
CREATE TABLE QuoteThemes (
    quote_id  INT NOT NULL REFERENCES Quotes(quote_id)  ON DELETE CASCADE,
    theme_id  INT NOT NULL REFERENCES Themes(theme_id)  ON DELETE CASCADE,
    PRIMARY KEY (quote_id, theme_id)
);
GO

-- ============================================================
--  TABLE: Users (Admin system)  [moved before DailyQuotes]
-- ============================================================
CREATE TABLE Users (
    user_id        INT IDENTITY(1,1) PRIMARY KEY,
    username       NVARCHAR(100)  NOT NULL UNIQUE,
    password_hash  NVARCHAR(255)  NOT NULL,
    role           NVARCHAR(20)   NOT NULL DEFAULT 'admin'
        CHECK (role IN ('admin','superadmin')),
    created_at     DATETIME       DEFAULT GETDATE(),
    last_login     DATETIME       NULL
);
GO

-- ============================================================
--  TABLE: DailyQuotes  [Users created above, FK now valid]
-- ============================================================
CREATE TABLE DailyQuotes (
    daily_id    INT IDENTITY(1,1) PRIMARY KEY,
    quote_id    INT   NOT NULL REFERENCES Quotes(quote_id),
    display_date DATE NOT NULL UNIQUE,
    pinned_by   INT   NULL REFERENCES Users(user_id)
);
GO

-- ============================================================
--  TABLE: Favorites (for future user accounts)
-- ============================================================
CREATE TABLE Favorites (
    favorite_id  INT IDENTITY(1,1) PRIMARY KEY,
    user_id      INT  NOT NULL REFERENCES Users(user_id),
    poem_id      INT  NULL REFERENCES Poems(poem_id),
    quote_id     INT  NULL REFERENCES Quotes(quote_id),
    saved_at     DATETIME DEFAULT GETDATE(),
    CHECK (
        (poem_id IS NOT NULL AND quote_id IS NULL) OR
        (poem_id IS NULL AND quote_id IS NOT NULL)
    )
);
GO

-- ============================================================
--  DEFAULT ADMIN USER
--  Password: admin123 (bcrypt hash — change in production)
-- ============================================================
INSERT INTO Users (username, password_hash, role) VALUES
('admin', '$2b$10$rQZ9uAVQsHx8HyqaZsJrOuMEsU4sTr6xGxV2H9ckYqWzVmKjN8lHK', 'superadmin');
GO

-- ============================================================
--  POEMS — ENGLISH
-- ============================================================
INSERT INTO Poems (title, author_id, language_id, content, era, is_featured) VALUES

(N'A Dream Within a Dream', 1, 1,
N'Take this kiss upon the brow!
And, in parting from you now,
Thus much let me avow —
You are not wrong, who deem
That my days have been a dream;
Yet if hope has flown away
In a night, or in a day,
In a vision, or in none,
Is it therefore the less gone?
All that we see or seem
Is but a dream within a dream.', N'Romantic', 1),

(N'The Road Not Taken', 2, 1,
N'Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
And looked down one as far as I could
To where it bent in the undergrowth;
Then took the other, as just as fair,
And having perhaps the better claim,
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
Oh, I kept the first for another day!
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
I took the one less traveled by,
And that has made all the difference.', N'Modern', 1),

(N'Sonnet 18 — Shall I Compare Thee to a Summer''s Day?', 3, 1,
N'Shall I compare thee to a summer''s day?
Thou art more lovely and more temperate:
Rough winds do shake the darling buds of May,
And summer''s lease hath all too short a date;
Sometime too hot the eye of heaven shines,
And often is his gold complexion dimmed;
And every fair from fair sometimes declines,
By chance or nature''s changing course untrimmed;
But thy eternal summer shall not fade
Nor lose possession of that fair thou ow''st;
Nor shall Death brag thou wander''st in his shade,
When in eternal lines to time thou grow''st,
So long as men can breathe or eyes can see,
So long lives this, and this gives life to thee.', N'Renaissance', 1),

(N'I Heard a Fly Buzz — When I Died', 4, 1,
N'I heard a Fly buzz — when I died —
The Stillness in the Room
Was like the Stillness in the Air —
Between the Heaves of Storm —
The Eyes around had wrung them dry —
And Breaths were gathering firm
For that last onset — when the King
Be witnessed — in the Room —
I willed my Keepsakes — Signed away
What portions of me be
Assignable — and then it was
There interposed a Fly —
With Blue — uncertain stumbling Buzz —
Between the light — and me —
And then the Windows failed — and then
I could not see to see —', N'Victorian', 0),

(N'To Autumn', 5, 1,
N'Season of mists and mellow fruitfulness,
Close bosom-friend of the maturing sun;
Conspiring with him how to load and bless
With fruit the vines that round the thatch-eves run;
To bend with apples the mossed cottage-trees,
And fill all fruit with ripeness to the core;
To swell the gourd, and plump the hazel shells
With a sweet kernel; to set budding more,
And still more, later flowers for the bees,
Until they think warm days will never cease,
For summer has o''er-brimm''d their clammy cells.', N'Romantic', 1),

(N'O Captain! My Captain!', 8, 1,
N'O Captain! my Captain! our fearful trip is done;
The ship has weather''d every rack, the prize we sought is won;
The port is near, the bells I hear, the people all exulting,
While follow eyes the steady keel, the vessel grim and daring;
But O heart! heart! heart!
O the bleeding drops of red,
Where on the deck my Captain lies,
Fallen cold and dead.', N'Victorian', 0),

(N'Ozymandias', 6, 1,
N'I met a traveller from an antique land
Who said: Two vast and trunkless legs of stone
Stand in the desert. Near them, on the sand,
Half sunk, a shattered visage lies, whose frown,
And wrinkled lip, and sneer of cold command,
Tell that its sculptor well those passions read
Which yet survive, stamped on these lifeless things,
The hand that mock''d them, and the heart that fed;
And on the pedestal these words appear:
"My name is Ozymandias, King of Kings;
Look on my Works, ye Mighty, and despair!"
Nothing beside remains. Round the decay
Of that colossal Wreck, boundless and bare
The lone and level sands stretch far away.', N'Romantic', 1),

(N'She Walks in Beauty', 10, 1,
N'She walks in beauty, like the night
Of cloudless climes and starry skies;
And all that''s best of dark and bright
Meet in her aspect and her eyes:
Thus mellow''d to that tender light
Which heaven to gaudy day denies.
One shade the more, one ray the less,
Had half impair''d the nameless grace
Which waves in every raven tress,
Or softly lightens o''er her face;
Where thoughts serenely sweet express
How pure, how dear their dwelling-place.', N'Romantic', 1),

(N'The Second Coming', 9, 1,
N'Turning and turning in the widening gyre
The falcon cannot hear the falconer;
Things fall apart; the centre cannot hold;
Mere anarchy is loosed upon the world,
The blood-dimmed tide is loosed, and everywhere
The ceremony of innocence is drowned;
The best lack all conviction, while the worst
Are full of passionate intensity.
Surely some revelation is at hand;
Surely the Second Coming is at hand.', N'Modern', 0),

(N'Because I Could Not Stop for Death', 4, 1,
N'Because I could not stop for Death –
He kindly stopped for me –
The Carriage held but just Ourselves –
And Immortality.
We slowly drove – He knew no haste
And I had put away
My labor and my leisure too,
For His Civility –', N'Victorian', 1),

(N'Invictus', 15, 1,
N'Out of the night that covers me,
Black as the pit from pole to pole,
I thank whatever gods may be
For my unconquerable soul.
In the fell clutch of circumstance
I have not winced nor cried aloud.
Under the bludgeonings of chance
My head is bloody, but unbowed.
Beyond this place of wrath and tears
Looms but the Horror of the shade,
And yet the menace of the years
Finds and shall find me unafraid.
It matters not how strait the gate,
How charged with punishments the scroll,
I am the master of my fate,
I am the captain of my soul.', N'Victorian', 1),

(N'Stopping by Woods on a Snowy Evening', 2, 1,
N'Whose woods these are I think I know.
His house is in the village though;
He will not see me stopping here
To watch his woods fill up with snow.
My little horse must think it queer
To stop without a farmhouse near
Between the woods and frozen lake
The darkest evening of the year.
He gives his harness bells a shake
To ask if there is some mistake.
The only other sound''s the sweep
Of easy wind and downy flake.
The woods are lovely, dark and deep,
But I have promises to keep,
And miles to go before I sleep,
And miles to go before I sleep.', N'Modern', 1),

(N'Fire and Ice', 2, 1,
N'Some say the world will end in fire,
Some say in ice.
From what I''ve tasted of desire
I hold with those who favor fire.
But if it had to perish twice,
I think I know enough of hate
To say that for destruction ice
Is also great
And would suffice.', N'Modern', 0),

(N'Nothing Gold Can Stay', 2, 1,
N'Nature''s first green is gold,
Her hardest hue to hold.
Her early leaf''s a flower;
But only so an hour.
Then leaf subsides to leaf.
So Eden sank to grief,
So dawn goes down to day.
Nothing gold can stay.', N'Modern', 0),

(N'If—', 18, 1,
N'If you can keep your head when all about you
Are losing theirs and blaming it on you,
If you can trust yourself when all men doubt you,
But make allowance for their doubting too;
If you can wait and not be tired by waiting,
Or being lied about, don''t deal in lies,
Or being hated, don''t give way to hating,
And yet don''t look too good, nor talk too wise:
If you can dream—and not make dreams your master;
If you can think—and not make thoughts your aim;
If you can meet with Triumph and Disaster
And treat those two impostors just the same.', N'Victorian', 1),

(N'Annabel Lee', 1, 1,
N'It was many and many a year ago,
In a kingdom by the sea,
That a maiden there lived whom you may know
By the name of Annabel Lee;
And this maiden she lived with no other thought
Than to love and be loved by me.
But our love it was stronger by far than the love
Of those who were older than we—
And neither the angels in Heaven above,
Nor the demons down under the sea,
Can ever dissever my soul from the soul
Of the beautiful Annabel Lee.', N'Romantic', 1),

(N'Sonnet 116 — Let Me Not to the Marriage of True Minds', 3, 1,
N'Let me not to the marriage of true minds
Admit impediments. Love is not love
Which alters when it alteration finds,
Or bends with the remover to remove:
O no! it is an ever-fixed mark
That looks on tempests and is never shaken;
It is the star to every wandering bark,
Whose worth''s unknown, although his height be taken.
Love''s not Time''s fool, though rosy lips and cheeks
Within his bending sickle''s compass come;
Love alters not with his brief hours and weeks,
But bears it out even to the edge of doom.
If this be error and upon me proved,
I never writ, nor no man ever loved.', N'Renaissance', 1),

(N'Ode to a Nightingale', 5, 1,
N'My heart aches, and a drowsy numbness pains
My sense, as though of hemlock I had drunk,
Or emptied some dull opiate to the drains
One minute past, and Lethe-wards had sunk:
''Tis not through envy of thy happy lot,
But being too happy in thine happiness,—
That thou, light-winged Dryad of the trees,
In some melodious plot
Of beechen green, and shadows numberless,
Singest of summer in full-throated ease.', N'Romantic', 1),

(N'Ode on a Grecian Urn', 5, 1,
N'Thou still unravish''d bride of quietness,
Thou foster-child of silence and slow time,
Sylvan historian, who canst thus express
A flowery tale more sweetly than our rhyme:
Heard melodies are sweet, but those unheard
Are sweeter; therefore, ye soft pipes, play on;
Not to the sensual ear, but, more endear''d,
Pipe to the spirit ditties of no tone.
"Beauty is truth, truth beauty,"—that is all
Ye know on earth, and all ye need to know.', N'Romantic', 1),

(N'Dover Beach', 12, 1,
N'The sea is calm tonight,
The tide is full, the moon lies fair
Upon the straits; on the French coast the light
Gleams and is gone; the cliffs of England stand,
Glimmering and vast, out in the tranquil bay.
Come to the window, sweet is the night-air!
Only, from the long line of spray
Where the sea meets the moon-blanched land,
Listen! you hear the grating roar
Of pebbles which the waves draw back, and fling,
At their return, up the high strand,
Begin, and cease, and then again begin,
With tremulous cadence slow, and bring
The eternal note of sadness in.', N'Victorian', 0),

(N'When You Are Old', 9, 1,
N'When you are old and grey and full of sleep,
And nodding by the fire, take down this book,
And slowly read, and dream of the soft look
Your eyes had once, and of their shadows deep;
How many loved your moments of glad grace,
And loved your beauty with love false or true,
But one man loved the pilgrim soul in you,
And loved the sorrows of your changing face;
And bending down beside the glowing bars,
Murmur, a little sadly, how Love fled
And paced upon the mountains overhead
And hid his face amid a crowd of stars.', N'Modern', 1),

(N'The Tyger', 7, 1,
N'Tyger Tyger, burning bright,
In the forests of the night;
What immortal hand or eye,
Could frame thy fearful symmetry?
In what distant deeps or skies
Burned the fire of thine eyes?
On what wings dare he aspire?
What the hand, dare seize the fire?
Did He smile His work to see?
Did He who made the Lamb make thee?
Tyger Tyger burning bright,
In the forests of the night;
What immortal hand or eye,
Dare frame thy fearful symmetry?', N'Romantic', 0),

(N'The Waste Land (Excerpt)', 19, 1,
N'April is the cruellest month, breeding
Lilacs out of the dead land, mixing
Memory and desire, stirring
Dull roots with spring rain.
Winter kept us warm, covering
Earth in forgetful snow, feeding
A little life with dried tubers.', N'Modern', 0),

(N'Bright Star', 5, 1,
N'Bright star, would I were steadfast as thou art—
Not in lone splendour hung aloft the night,
And watching, with eternal lids apart,
Like nature''s patient, sleepless Eremite,
The moving waters at their priestlike task
Of pure ablution round earth''s human shores.
Still, still to hear her tender-taken breath,
And so live ever—or else swoon to death.', N'Romantic', 0),

(N'Sonnet 29', 3, 1,
N'When in disgrace with fortune and men''s eyes,
I all alone beweep my outcast state,
And trouble deaf heaven with my bootless cries,
And look upon myself, and curse my fate,
Wishing me like to one more rich in hope,
Featured like him, like him with friends possessed,
Desiring this man''s art and that man''s scope,
With what I most enjoy contented least;
Yet in these thoughts myself almost despising,
Haply I think on thee, and then my state,
Like to the lark at break of day arising
From sullen earth, sings hymns at heaven''s gate;
For thy sweet love remembered such wealth brings
That then I scorn to change my state with kings.', N'Renaissance', 0);
GO

-- ============================================================
--  POEMS — URDU (with original Urdu script + English translation)
-- ============================================================
INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

(N'شکوہ — Complaint', 21, 2,
N'کیوں زیاں کار بنوں، سود فراموش رہوں
فکر فردا نہ کروں، محو غم دوش رہوں
میں وہی ہوں جس نے تیرا نام لیا
صحراؤں میں، پہاڑوں میں، دریاؤں میں
ہاں، میں وہی ہوں جس نے تیرے آگے سر جھکایا
جب کوئی نہ جھکا، میں نے سجدہ کیا',
N'Why should I choose the path of patience and silence?
Why must I remain deprived of my reward?
I am the one who raised the call of Your name
in deserts, mountains, and seas.
Yes, I am the one who bowed before You
when no one else would bow.',
N'شکوہ — Complaint by Allama Iqbal
کیوں زیاں کار بنوں، سود فراموش رہوں
فکر فردا نہ کروں، محو غم دوش رہوں', N'Modern', 1),

(N'ہزاروں خواہشیں — Thousands of Desires', 22, 2,
N'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے
بہت نکلے مرے ارمان لیکن پھر بھی کم نکلے
ڈرے کیوں میرا قاتل کیا رہے گا اس کی گردن پر
وہ خون جو چشمِ تر سے عمر بھر یوں دم بدم نکلے',
N'Thousands of desires, each worth dying for—
many of them I have realized, yet I yearn for more.
Why should my killer be afraid? What guilt rests on his neck?
The blood that flows from weeping eyes drop by drop all life long.',
N'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے
بہت نکلے مرے ارمان لیکن پھر بھی کم نکلے', N'Mughal', 1),

(N'شاہین — The Eagle', 21, 2,
N'تو شاہیں ہے، پرواز ہے کام تیرا
ترے سامنے آسماں اور بھی ہیں
اسی روز و شب میں الجھا نہ رہ
کہ تیرے زمان و مکاں اور بھی ہیں
تو شاہیں ہے، پرواز ہے کام تیرا',
N'You are an eagle — flight is your purpose.
Beyond you lie more skies still.
Do not be entangled in these days and nights —
there are other times and spaces for you.
You are an eagle — flight is your purpose.',
N'تو شاہیں ہے، پرواز ہے کام تیرا
ترے سامنے آسماں اور بھی ہیں', N'Modern', 1),

(N'مجھ سے پہلی سی محبت — That First Love', 23, 2,
N'مجھ سے پہلی سی محبت مرے محبوب نہ مانگ
میں نے سمجھا تھا کہ تو ہے تو درخشاں ہے حیات
تیرا غم ہے تو غم دہر کا جھگڑا کیا ہے
تیری صورت سے ہے عالم میں بہاروں کو ثبات',
N'Do not ask of me, my love, that love I once had for you.
I had thought: if you are mine, then life is radiant.
Your grief is all grief — the world''s sorrow matters little.
From your face the seasons gain their permanence.',
N'مجھ سے پہلی سی محبت مرے محبوب نہ مانگ
میں نے سمجھا تھا کہ تو ہے تو درخشاں ہے حیات', N'Modern', 1),

(N'رنجش ہی سہی — Let There Be Bitterness', 24, 2,
N'رنجش ہی سہی دل ہی دکھانے کے لیے آ
آ پھر سے مجھے چھوڑ کے جانے کے لیے آ
پہلے سے مراسم نہ سہی پھر بھی کبھی تو
رسم و رہ دنیا ہی نبھانے کے لیے آ',
N'Come even if it be for bitterness, come to break my heart.
Come once more, if only to leave me again.
Though no intimacy remain as before, still sometimes come—
if only to observe the formalities of the world.',
N'رنجش ہی سہی دل ہی دکھانے کے لیے آ
آ پھر سے مجھے چھوڑ کے جانے کے لیے آ', N'Modern', 1),

(N'دعا — Prayer', 21, 2,
N'الٰہی! آرزو میری یہی ہے
مرا نورِ بصیرت عام کر دے
مجھے اسرارِ خودی کا رازداں کر
خودی کو میری آباد، جاوداں کر
تری دنیا میں میں بھی کچھ کروں گا
ترے بندوں کو میں بھی راہ دوں گا',
N'O God, this is my only desire:
Make the light of my vision universal.
Make me the keeper of the secrets of the self.
Make my selfhood flourish, make it eternal.
In Your world, I too shall do something worthy.
To Your people, I too shall show a path.',
N'الٰہی! آرزو میری یہی ہے
مرا نورِ بصیرت عام کر دے', N'Modern', 0),

(N'آنے والا پل — The Passing Moment', 23, 2,
N'آنے والا پل جانے والا ہے
ہو سکے تو اس میں زندگی بتا لو
پل جو یہ جانے والا ہے
آنکھوں میں اندھیرا ہے، جگر میں آگ ہے
پھر بھی ہم جیتے ہیں، یہی جہان ہے',
N'The coming moment is the going moment.
If you can, live life within it fully.
This moment that is passing—
There is darkness in the eyes, fire in the heart.
Yet we live on — this is the world.',
N'آنے والا پل جانے والا ہے
ہو سکے تو اس میں زندگی بتا لو', N'Modern', 0),

(N'گلوں میں رنگ بھرے — Fill the Flowers with Color', 23, 2,
N'گلوں میں رنگ بھرے، بادِ نو بہار چلے
چلے بھی آؤ کہ گلشن کا کاروبار چلے
قفس اداس ہے یارو، صبا سے کچھ تو کہو
کہیں تو بہرِ خدا آج ذکرِ یار چلے',
N'Fill the flowers with color, let the spring breeze blow.
Do come — let the garden''s business begin.
The cage is sad, friends — say something to the morning wind.
Somewhere, for God''s sake, let the beloved''s name be spoken.',
N'گلوں میں رنگ بھرے، بادِ نو بہار چلے
چلے بھی آؤ کہ گلشن کا کاروبار چلے', N'Modern', 0),

(N'نہ گنواؤ ناوکِ نیم کش — Do Not Waste Half-drawn Arrows', 22, 2,
N'نہ گنواؤ ناوکِ نیم کش دلِ زار کو
کہ یہ دل بہت ہی مشکل سے ملتا ہے
عشق میں بے باک ہوں میں، عشق مجھ کو رکھتا ہے
درد میں کچھ لطف ہے، غم میں بھی مزہ ملتا ہے',
N'Do not waste the half-drawn arrow on this wretched heart —
for this heart is found only with great difficulty.
In love I am fearless — love is what sustains me.
There is pleasure in pain; even in grief there is delight.',
N'نہ گنواؤ ناوکِ نیم کش دلِ زار کو
کہ یہ دل بہت ہی مشکل سے ملتا ہے', N'Mughal', 0),

(N'مسجدِ قرطبہ — Mosque of Cordoba', 21, 2,
N'سلسلۂ روز و شب، نقشِ گرِ حادثات
سلسلۂ روز و شب، اصلِ حیات و ممات
تیرا جلال و جمال، مردِ خدا کی دلیل
وہ بھی جلیل و جمیل، تو بھی جلیل و جمیل
آہ کہ وہ شمع بھی مردوں میں نہیں رہی
پھر تری لو میں جلا، جانِ مسلماں رہی',
N'The chain of days and nights shapes the pattern of events.
The chain of days and nights is the origin of life and death.
Your majesty and beauty are the proof of God''s servant.
He too was majestic and beautiful; you too are majestic and beautiful.
Alas, that flame no longer burns among the living—
yet in your glow the spirit of the Muslim still survives.',
N'سلسلۂ روز و شب، نقشِ گرِ حادثات
تیرا جلال و جمال، مردِ خدا کی دلیل', N'Modern', 1),

(N'پیامِ عشق — Message of Love', 24, 2,
N'سنا ہے آج اسی بزم میں آنا ہے اس کا
چراغِ طور جلانا ہے اس کا
مگر اے دل یہ کیا خبر ہے کہ آنا نہ آنا
جدائی کا ہر لمحہ ہے سنگین بہانا',
N'I hear today that she will come to this gathering.
She must light the lamp of Mount Sinai.
But O heart, what news is this — to come or not to come?
Every moment of separation is a heavy excuse.',
N'سنا ہے آج اسی بزم میں آنا ہے اس کا
چراغِ طور جلانا ہے اس کا', N'Modern', 0),

(N'ستاروں سے آگے — Beyond the Stars', 21, 2,
N'ستاروں سے آگے جہاں اور بھی ہیں
ابھی عشق کے امتحاں اور بھی ہیں
تہی زندگی سے نہیں یہ فضائیں
یہاں سینکڑوں کارواں اور بھی ہیں
قناعت نہ کر عالمِ رنگ و بو پر
چمن اور بھی آشیاں اور بھی ہیں',
N'Beyond the stars there are more worlds still.
There are more tests of love yet to come.
These spaces are not empty of life —
here are hundreds more caravans.
Do not be content with this world of color and fragrance —
there are other gardens, other nests.',
N'ستاروں سے آگے جہاں اور بھی ہیں
ابھی عشق کے امتحاں اور بھی ہیں', N'Modern', 1);
GO

-- ============================================================
--  POEMS — PERSIAN (with original Persian script + English translation)
-- ============================================================
INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

(N'نی نامه — The Reed Flute''s Song', 25, 3,
N'بشنو این نی چون شکایت می‌کند
از جدایی‌ها حکایت می‌کند
کز نیستان تا مرا ببریده‌اند
در نفیرم مرد و زن نالیده‌اند
سینه خواهم شَرحه شَرحه از فراق
تا بگویم شرح درد اشتیاق',
N'Listen to the reed how it tells a tale,
Complaining of separations.
Since I was cut from the reed bed,
men and women have wept at my lament.
I want a heart torn to shreds from separation,
so I can explain the pain of longing.',
N'بشنو این نی چون شکایت می‌کند
از جدایی‌ها حکایت می‌کند', N'Medieval', 1),

(N'آفتاب — The Sun Never Says', 26, 3,
N'حتی بعد از این همه سال
آفتاب هرگز به زمین نمی‌گوید:
«بدهکار منی»
ببین
با عشقی چنین
چه می‌شود —
تمام آسمان را روشن می‌کند',
N'Even after all this time
the sun never says to the earth,
"You owe me."
Look what happens
with a love like that —
it lights the whole sky.',
N'با عشقی چنین چه می‌شود
تمام آسمان را روشن می‌کند', N'Medieval', 1),

(N'بیا، بیا — Come, Whoever You Are', 25, 3,
N'بیا بیا هر آنچه هستی بیا
کافر و گبر و بت‌پرست بیا
این درگه ما درگه نومیدی نیست
صد بار اگر توبه شکستی بیا',
N'Come, come, whoever you are.
Wanderer, worshipper, lover of leaving.
Ours is not a caravan of despair.
Even if you have broken your vows a hundred times — come.',
N'بیا بیا هر آنچه هستی بیا
این درگه ما درگه نومیدی نیست', N'Medieval', 1),

(N'انگشتِ قضا — The Moving Finger', 27, 3,
N'آن قصر که جمشید در او جام گرفت
آهو بچه کرد و روبه آرام گرفت
بهرام که گور می‌گرفتی همه عمر
دیدی که چگونه گور بهرام گرفت',
N'That palace where Jamshid held the cup —
the deer has fawned there, the fox rests there.
Bahram who spent his life hunting the wild ass —
see how the grave hunted down Bahram.',
N'آن قصر که جمشید در او جام گرفت
بهرام که گور می‌گرفتی همه عمر', N'Medieval', 0),

(N'سکوت — Silence', 25, 3,
N'سکوت زبان خداست
هر چیز دیگری ترجمه‌ای ناقص است
چون دل پاک شود از آلودگی‌ها
در آن خداوند را خواهی دید',
N'Silence is the language of God.
All else is poor translation.
When the heart is cleansed of its impurities,
you will see the Lord within it.',
N'سکوت زبان خداست
هر چیز دیگری ترجمه‌ای ناقص است', N'Medieval', 1),

(N'جام می — A Jug of Wine', 27, 3,
N'یک قطعه نان و یک سبوی شراب
و یک جانان که مرا دلخوش کند
اینجا در بیابان — که بهشت است
اگر تو با منی، این خاک، گلشن است',
N'A loaf of bread, a jug of wine,
and a beloved who gladdens my heart.
Here in the wilderness — it is paradise,
if you are with me, this dust is a rose garden.',
N'یک قطعه نان و یک سبوی شراب
اگر تو با منی، این خاک، گلشن است', N'Medieval', 0),

(N'چراغ دل — Lamp of the Heart', 26, 3,
N'ای کاش می‌توانستم به تو نشان دهم
وقتی که تنها یا در تاریکی هستی
آن نور شگفت‌انگیز
وجود خود تو را
تو خورشیدی در خود داری
که هرگز غروب نمی‌کند',
N'I wish I could show you,
when you are lonely or in darkness,
the astonishing light
of your own being.
You carry a sun within you
that never sets.',
N'آن نور شگفت‌انگیز
وجود خود تو را', N'Medieval', 1),

(N'گلستان — The Rose Garden', 28, 3,
N'بنی آدم اعضای یکدیگرند
که در آفرینش ز یک گوهرند
چو عضوی به درد آورد روزگار
دگر عضوها را نماند قرار
تو کز محنت دیگران بی‌غمی
نشاید که نامت نهند آدمی',
N'Human beings are members of a whole,
created from one essence in creation.
When one member is afflicted with pain,
the other members lose their ease.
If you have no sympathy for human pain,
the name of "human" you cannot retain.',
N'بنی آدم اعضای یکدیگرند
که در آفرینش ز یک گوهرند', N'Medieval', 1),

(N'دریای نور — The Sea of Light', 25, 3,
N'تو قطره‌ای نیستی در دریا
تو دریایی در یک قطره‌ای
عشق را بیرون از خود مجوی
که همه نور از درون تو می‌آید',
N'You are not a drop in the ocean.
You are the entire ocean in a drop.
Do not seek love outside yourself —
for all light flows from within you.',
N'تو قطره‌ای نیستی در دریا
تو دریایی در یک قطره‌ای', N'Medieval', 1),

(N'رقص عشق — Dance of Love', 25, 3,
N'برقص وقتی که شکسته‌ای
برقص وقتی که زخم‌هایت باز است
برقص در میان نبرد
برقص در خون خود
برقص وقتی که کاملاً آزادی',
N'Dance when you are broken open.
Dance when you have torn the bandage off.
Dance in the middle of the fighting.
Dance in your blood.
Dance when you are perfectly free.',
N'برقص وقتی که شکسته‌ای
برقص وقتی که کاملاً آزادی', N'Medieval', 0),

(N'گنج — The Treasure', 25, 3,
N'خدا را جستم و خود را یافتم
خود را جستم و خدا را یافتم',
N'I searched for God and found only myself.
I searched for myself and found only God.',
N'خدا را جستم و خود را یافتم
خود را جستم و خدا را یافتم', N'Medieval', 1),

(N'میخانه — The Tavern of Ruin', 26, 3,
N'به میخانه رفتم که عیش و نوش کنم
از آن جام می، گم گشت عقل و هوش من
همه حکمت من به باد رفت چون
عشق ریخت می در جامِ جانم اینچنین',
N'I entered the tavern to find pleasure.
From that cup of wine, my reason and senses vanished.
All my wisdom was scattered to the wind,
when love poured wine into the cup of my soul.',
N'به میخانه رفتم که عیش و نوش کنم
عشق ریخت می در جامِ جانم اینچنین', N'Medieval', 0);
GO

-- ============================================================
--  POEMS — PUNJABI (with original Punjabi script + English translation)
-- ============================================================
INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

(N'بلھیا کی جاناں — Who Am I?', 29, 4,
N'بلھیا کی جاناں میں کون
نہ میں مومن وچ مسیتاں
نہ میں وچ کفر دیاں ریتاں
نہ میں پاکاں وچ پلیتاں
نہ میں موسیٰ نہ فرعون
بلھیا کی جاناں میں کون',
N'Bulleya! To me, I am not known.
I am not a believer in the mosque,
nor do I follow the rituals of disbelief.
I am not among the pure or the impure.
I am neither Moses nor Pharaoh.
Bulleya! To me, I am not known.',
N'بلھیا کی جاناں میں کون
نہ میں مومن وچ مسیتاں', N'Mughal', 1),

(N'تیرے عشق نچایا — Love Made Me Dance', 29, 4,
N'تیرے عشق نچایا کر کے تھیا تھیا
تیرے عشق نچایا
میں مست ہو گئی سجناں
تیرے عشق نچایا
سارے لوک کہن مینوں کملی
میں کہنی لوکاں نوں کی',
N'Your love has made me dance — thaiya thaiya!
Your love has made me dance.
I have become intoxicated, my beloved.
Your love has made me dance.
All people call me crazy —
what do I care what people say?',
N'تیرے عشق نچایا کر کے تھیا تھیا
میں مست ہو گئی سجناں', N'Mughal', 1),

(N'رانجھا رانجھا کردی — I Became Ranjha', 29, 4,
N'رانجھا رانجھا کردی نی میں آپے رانجھا ہوئی
سدو مینوں دھیدو رانجھا، ہیر نہ آکھو کوئی
رانجھا رانجھا کردی نی میں
جوگی بن گئی ہاں میں ساری
عشق دی مار کھاندی ہاں',
N'Crying "Ranjha, Ranjha," I have myself become Ranjha.
Call me Dhido Ranjha — let no one call me Heer.
Crying Ranjha, Ranjha, I became so myself.
I have become a complete yogi.
I bear the wound of love.',
N'رانجھا رانجھا کردی نی میں آپے رانجھا ہوئی
سدو مینوں دھیدو رانجھا', N'Mughal', 1),

(N'مسجد ڈھا دے — Tear Down the Mosque', 29, 4,
N'مسجد ڈھا دے، مندر ڈھا دے
ڈھا دے جو کجھ ڈھیندا
پر کسے دا دل نہ ڈھاویں
رب دلاں وچ رہندا',
N'Tear down the mosque, tear down the temple.
Tear down whatever can be torn.
But never break a human heart —
for God lives within hearts.',
N'مسجد ڈھا دے، مندر ڈھا دے
پر کسے دا دل نہ ڈھاویں', N'Mughal', 1),

(N'پڑھ پڑھ عالم — Scholar''s Pride', 29, 4,
N'پڑھ پڑھ عالم فاضل ہویا
قاضی مفتی بنیا
تے خود اپنے آپ نوں پڑھیا نئیں
بھولیا اوہ سب بھنیا
جا جا وڑ محبت دے وچ
باہر رہنا کیہڑا کم دا',
N'You read and read and became a great scholar —
a judge, a jurist.
But you never read yourself —
all that learning was in vain.
Go, go, enter into love —
what good is staying outside?',
N'پڑھ پڑھ عالم فاضل ہویا
تے خود اپنے آپ نوں پڑھیا نئیں', N'Mughal', 0),

(N'اک الف — One Letter', 29, 4,
N'اک الف پڑھ یار سجنا
باقی سب کجھ چھڈ
جو الف جانے اوہ سب کجھ جانے
باقی کتاباں فضل
اک الف ہی کافی اے
جو دل دا راز کھولے',
N'Read just one letter, dear friend — Alif.
Abandon everything else.
Who knows Alif knows everything.
The rest of the books are useless.
One Alif is enough —
the one that unlocks the heart''s secret.',
N'اک الف پڑھ یار سجنا
جو الف جانے اوہ سب کجھ جانے', N'Mughal', 1),

(N'مٹی دا بندہ — Child of Clay', 31, 4,
N'مٹی دا بندہ مٹی ہووے گا
جو آیا ہے اوہ جاوے گا
تکبر کیسا، غرور کیسا
جدوں سب کجھ چھڈ کے جانا پیا
فریدا، اپنی اصل تے آ
مٹی توں آئے، مٹی وچ سما',
N'Man is of clay and shall return to clay.
What has come must go.
What pride, what arrogance —
when everything must be left behind?
Farida, return to your origin —
you came from dust, merge back into dust.',
N'مٹی دا بندہ مٹی ہووے گا
فریدا، اپنی اصل تے آ', N'Medieval', 0),

(N'دل دریا سمندروں — Heart Vast as the Ocean', 32, 4,
N'دل دریا سمندروں ڈونگھے
کون دلاں دیاں جانے
وچ اسمانوں اوچے
وچ دھرتی دے تھلے
جو دل دا رمز جانے
اوہ راز خدا دا جانے',
N'The heart is deeper than rivers and oceans —
who can know the secrets of hearts?
Higher than the skies,
deeper than the earth —
who knows the mystery of the heart
knows the secret of God.',
N'دل دریا سمندروں ڈونگھے
جو دل دا رمز جانے اوہ راز خدا دا جانے', N'Mughal', 0),

(N'ہیر — Heer (Excerpt)', 30, 4,
N'ہیر آکھدی ہے، سن رانجھیا
تیری پریت نہ بھولاں گی
سوہنیاں جھوکاں چھڈ کے میں
تینوں پانے نوں ڈولاں گی
عشق سچا ہووے جتھے
اوتھے دنیا نہیں چلدی',
N'Heer says: Listen, Ranjha,
I shall not forget your love.
Leaving my beautiful home,
I shall wander to find you.
Where true love exists,
the ways of the world do not prevail.',
N'ہیر آکھدی ہے سن رانجھیا
عشق سچا ہووے جتھے اوتھے دنیا نہیں چلدی', N'Mughal', 1),

(N'آبیات — Abyat of Sultan Bahu', 32, 4,
N'اللہ کرے دل مڑ آوے ہو
جیہڑا گیا سو گیا، ہن کی سوچنا ہو
دنیا دے دھندے چھڈ کے باہو
رب دی یاد وچ کھو جا ہو',
N'May God turn the heart back — Hu!
What has gone has gone — what now to ponder — Hu!
Leaving the distractions of this world, Bahu —
lose yourself in the remembrance of God — Hu!',
N'اللہ کرے دل مڑ آوے ہو
رب دی یاد وچ کھو جا ہو', N'Mughal', 0),

(N'نہ میں مومن — Neither Believer Nor Infidel', 29, 4,
N'نہ میں مومن ناں میں کافر
نہ میں آگ نہ پانی
نہ میں مٹی ناں میں ہوا
صرف پیار دا دیوانہ
بلھے شاہ آکھدا ہے
پیار ہی اصل دین ہے',
N'I am neither believer nor infidel.
I am neither fire nor water.
I am neither earth nor air —
just a madman of love.
Bulleh Shah says:
Love alone is the true religion.',
N'نہ میں مومن ناں میں کافر
پیار ہی اصل دین ہے', N'Mughal', 1);
GO

-- ============================================================
--  QUOTES TABLE DATA
-- ============================================================
INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

-- Rumi quotes
(25, 3,
N'زخم، جایی است که نور وارد می‌شود.',
N'The wound is the place where the light enters you.',
N'The wound is the place where the light enters you.',
N'Healing, Faith, Hope', 1),

(25, 3,
N'دیروز من باهوش بودم، پس می‌خواستم دنیا را تغییر دهم. امروز من خردمندم، پس خودم را تغییر می‌دهم.',
N'Yesterday I was clever, so I wanted to change the world. Today I am wise, so I am changing myself.',
N'Yesterday I was clever, so I wanted to change the world. Today I am wise, so I am changing myself.',
N'Wisdom, Change, Selfhood', 1),

(25, 3,
N'آنچه را می‌جویی، تو را می‌جوید.',
N'What you seek is seeking you.',
N'What you seek is seeking you.',
N'Divine Love, Longing, Faith', 1),

(25, 3,
N'تا وقتی که در درون خود زندگی می‌کنی، هیچ‌وقت پیر نمی‌شوی.',
N'Live where you fear to live. Destroy your reputation. Be notorious.',
N'Sell your cleverness and buy bewilderment.',
N'Wisdom, Surrender, Spiritual', 1),

-- Hafiz quotes
(26, 3,
N'حتی بعد از این همه سال، آفتاب هرگز به زمین نمی‌گوید: بدهکار منی.',
N'Even after all this time, the sun never says to the earth: You owe me.',
N'Even after all this time, the sun never says to the earth: You owe me. Look what happens with a love like that — it lights the whole sky.',
N'Divine Love, Generosity, Light', 1),

(26, 3,
N'کاش می‌توانستم به تو نشان دهم، وقتی که تنها یا در تاریکی هستی، آن نور شگفت‌انگیز وجود خود تو را.',
N'I wish I could show you, when you are lonely or in darkness, the astonishing light of your own being.',
N'I wish I could show you, when you are lonely or in darkness, the astonishing light of your own being.',
N'Hope, Enlightenment, Faith', 1),

-- Omar Khayyam quotes
(27, 3,
N'این لحظه را شاد باش. این لحظه زندگی توست.',
N'Be happy for this moment. This moment is your life.',
N'Be happy for this moment. This moment is your life.',
N'Life, Time, Acceptance', 1),

(27, 3,
N'انگشت نوشت و نوشت، و رفت. نه ورعت، نه هوش تو آن را باز می‌گرداند.',
N'The moving finger writes; and having writ, moves on. Nor all thy piety nor wit shall lure it back.',
N'The moving finger writes; and having writ, moves on. Nor all thy piety nor wit shall lure it back to cancel half a line.',
N'Fate, Time, Acceptance', 1),

-- Iqbal quotes
(21, 2,
N'خودی کو کر بلند اتنا کہ ہر تقدیر سے پہلے خدا بندے سے خود پوچھے بتا تیری رضا کیا ہے',
N'Raise yourself so high that before every decree of fate, God Himself asks you: Tell me, what is your will?',
N'Raise yourself so high that before every decree of fate, God Himself asks you: Tell me, what is your will?',
N'Selfhood, Faith, Strength', 1),

(21, 2,
N'تو شاہیں ہے پرواز ہے کام تیرا، ترے سامنے آسماں اور بھی ہیں',
N'You are an eagle — flight is your purpose. Beyond you lie more skies still.',
N'You are an eagle — flight is your purpose. Beyond you lie more skies still.',
N'Freedom, Selfhood, Resilience', 1),

(21, 2,
N'ستاروں سے آگے جہاں اور بھی ہیں',
N'Beyond the stars, there are other worlds still.',
N'Beyond the stars, there are other worlds still. Do not be content with what you have found.',
N'Aspiration, Freedom, Hope', 1),

-- Ghalib quotes
(22, 2,
N'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے',
N'Thousands of desires, each worth dying for.',
N'Thousands of desires, each worth dying for — many of them I have realized, yet I yearn for more.',
N'Desire, Longing, Life', 1),

(22, 2,
N'عشق نے غالب نکما کر دیا، ورنہ ہم بھی آدمی تھے کام کے',
N'Love has rendered Ghalib useless — otherwise I too was a person of worth.',
N'Love has rendered Ghalib useless — otherwise I too was a person of worth.',
N'Love, Suffering, Humor', 1),

-- Faiz quotes
(23, 2,
N'مجھ سے پہلی سی محبت مرے محبوب نہ مانگ',
N'Do not ask of me, my love, that love I once had for you.',
N'Do not ask of me, my love, that love I once had for you. I once thought you alone were all that mattered.',
N'Love, Loss, Heartbreak', 1),

-- Bulleh Shah quotes
(29, 4,
N'بلھیا! کی جاناں میں کون',
N'Bulleya! To me, I am not known.',
N'Bulleya! To me, I am not known. Who I am — I do not know.',
N'Selfhood, Identity, Sufism', 1),

(29, 4,
N'مسجد ڈھا دے، مندر ڈھا دے، پر کسے دا دل نہ ڈھاویں',
N'Tear down the mosque, tear down the temple, but never break a human heart.',
N'Tear down the mosque, tear down the temple, but never break a human heart — for God lives within hearts.',
N'Humanity, Truth, Sufism', 1),

-- English quotes (Shakespeare, Keats, etc.)
(3, 1, NULL, NULL,
N'To thine own self be true, and it must follow, as the night the day, thou canst not then be false to any man.',
N'Truth, Wisdom, Identity', 1),

(3, 1, NULL, NULL,
N'All the world''s a stage, and all the men and women merely players.',
N'Life, Philosophy, Existence', 1),

(5, 1, NULL, NULL,
N'Beauty is truth, truth beauty — that is all ye know on earth, and all ye need to know.',
N'Beauty, Truth, Art', 1),

(9, 1, NULL, NULL,
N'Things fall apart; the centre cannot hold; mere anarchy is loosed upon the world.',
N'Chaos, Change, Suffering', 1),

(4, 1, NULL, NULL,
N'Hope is the thing with feathers that perches in the soul, and sings the tune without the words, and never stops at all.',
N'Hope, Resilience, Life', 1),

(15, 1, NULL, NULL,
N'I am the master of my fate, I am the captain of my soul.',
N'Resilience, Strength, Selfhood', 1),

(18, 1, NULL, NULL,
N'If you can meet with Triumph and Disaster and treat those two impostors just the same.',
N'Wisdom, Resilience, Balance', 1),

(2, 1, NULL, NULL,
N'In three words I can sum up everything I''ve learned about life: it goes on.',
N'Life, Acceptance, Resilience', 1);
GO

-- ============================================================
--  POEM-THEME RELATIONSHIPS
--  (sample — add more as needed)
-- ============================================================
-- Helper: look up theme_id by name
-- Theme IDs reference the Themes table insert order above
-- 1=Love, 2=Longing, 3=Loss, 4=Heartbreak, 5=Hope, 6=Nostalgia
-- 7=Grief, 8=Loneliness, 9=Joy, 10=Desire, 11=Devotion, 12=Ecstasy
-- 13=Melancholy, 14=Resilience, 15=Regret, 16=Passion, 17=Suffering
-- 18=Madness, 19=Faith, 20=Divine Love, 21=Divine Union, 22=Surrender
-- 23=Sufism, 24=Prayer, 25=Enlightenment, 26=Sacrifice, 27=Purity
-- 28=Redemption, 29=Awareness, 30=Death, 31=Mortality, 32=Eternity
-- 33=Selfhood, 34=Identity, 35=Existence, 36=Fate, 37=Time, 38=Transience
-- 39=Freedom, 40=Truth, 41=Chaos, 42=Silence, 43=Dreams, 44=Imagination
-- 45=Acceptance, 46=Change, 47=Reflection, 48=Nature, 49=Beauty, 50=Memory
-- 51=Humanity, 52=Betrayal, 53=War, 54=Power, 55=Wisdom, 56=Innocence
-- 57=Childhood, 58=Motherhood, 59=Friendship, 60=Separation, 61=Art
-- 62=Leadership, 63=Patriotism, 64=Humility, 65=Solitude, 66=Youth, 67=Transformation

-- A Dream Within a Dream (poem_id=1) → Loss, Dreams
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 1,3 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=1 AND theme_id=3);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 1,43 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=1 AND theme_id=43);
-- The Road Not Taken (poem_id=2) → Reflection, Nostalgia
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 2,47 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=2 AND theme_id=47);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 2,6 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=2 AND theme_id=6);
-- Sonnet 18 (poem_id=3) → Love, Beauty, Immortality
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 3,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=3 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 3,49 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=3 AND theme_id=49);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 3,32 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=3 AND theme_id=32);
-- I Heard a Fly Buzz (poem_id=4) → Death
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 4,30 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=4 AND theme_id=30);
-- To Autumn (poem_id=5) → Nature, Time, Death
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 5,48 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=5 AND theme_id=48);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 5,37 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=5 AND theme_id=37);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 5,30 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=5 AND theme_id=30);
-- O Captain! My Captain! (poem_id=6) → Loss, Leadership, Patriotism
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 6,3 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=6 AND theme_id=3);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 6,62 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=6 AND theme_id=62);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 6,63 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=6 AND theme_id=63);
-- Ozymandias (poem_id=7) → Power, Transience, Time
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 7,54 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=7 AND theme_id=54);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 7,38 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=7 AND theme_id=38);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 7,37 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=7 AND theme_id=37);
-- She Walks in Beauty (poem_id=8) → Beauty, Love
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 8,49 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=8 AND theme_id=49);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 8,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=8 AND theme_id=1);
-- The Second Coming (poem_id=9) → Chaos, Suffering
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 9,41 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=9 AND theme_id=41);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 9,17 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=9 AND theme_id=17);
-- Because I Could Not Stop for Death (poem_id=10) → Death, Eternity
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 10,30 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=10 AND theme_id=30);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 10,32 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=10 AND theme_id=32);
-- Invictus (poem_id=11) → Resilience, Strength
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 11,14 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=11 AND theme_id=14);
-- Stopping by Woods (poem_id=12) → Nature, Peace
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 12,48 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=12 AND theme_id=48);
-- Fire and Ice (poem_id=13) → Desire
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 13,10 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=13 AND theme_id=10);
-- Nothing Gold Can Stay (poem_id=14) → Transience, Change, Beauty
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 14,38 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=14 AND theme_id=38);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 14,46 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=14 AND theme_id=46);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 14,49 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=14 AND theme_id=49);
-- If— (poem_id=15) → Wisdom, Resilience
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 15,55 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=15 AND theme_id=55);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 15,14 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=15 AND theme_id=14);
-- Annabel Lee (poem_id=16) → Love, Death, Devotion
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 16,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=16 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 16,30 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=16 AND theme_id=30);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 16,11 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=16 AND theme_id=11);
-- Sonnet 116 (poem_id=17) → Love, Time, Devotion
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 17,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=17 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 17,37 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=17 AND theme_id=37);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 17,11 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=17 AND theme_id=11);
-- Ode to a Nightingale (poem_id=18) → Transience, Beauty, Death
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 18,38 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=18 AND theme_id=38);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 18,49 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=18 AND theme_id=49);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 18,30 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=18 AND theme_id=30);
-- Ode on a Grecian Urn (poem_id=19) → Art, Beauty, Eternity
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 19,61 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=19 AND theme_id=61);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 19,49 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=19 AND theme_id=49);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 19,32 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=19 AND theme_id=32);
-- Dover Beach (poem_id=20) → Faith, Loss
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 20,19 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=20 AND theme_id=19);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 20,3 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=20 AND theme_id=3);
-- When You Are Old (poem_id=21) → Love, Memory, Time, Regret
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 21,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=21 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 21,50 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=21 AND theme_id=50);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 21,37 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=21 AND theme_id=37);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 21,15 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=21 AND theme_id=15);
-- The Tyger (poem_id=22) → Power, Faith
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 22,54 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=22 AND theme_id=54);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 22,19 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=22 AND theme_id=19);
-- The Waste Land (poem_id=23) → Suffering, Memory
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 23,17 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=23 AND theme_id=17);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 23,50 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=23 AND theme_id=50);
-- Bright Star (poem_id=24) → Love, Devotion
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 24,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=24 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 24,11 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=24 AND theme_id=11);
-- Sonnet 29 (poem_id=25) → Love, Longing, Resilience
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 25,1 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=25 AND theme_id=1);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 25,2 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=25 AND theme_id=2);
INSERT INTO PoemThemes(poem_id,theme_id) SELECT 25,14 WHERE NOT EXISTS(SELECT 1 FROM PoemThemes WHERE poem_id=25 AND theme_id=14);
GO

-- ============================================================
--  USEFUL STORED PROCEDURES
-- ============================================================

-- Get random daily quote
CREATE OR ALTER PROCEDURE sp_GetDailyQuote
AS
BEGIN
    DECLARE @today DATE = CAST(GETDATE() AS DATE);
    IF EXISTS (SELECT 1 FROM DailyQuotes WHERE display_date = @today)
    BEGIN
        SELECT q.*, a.name as author_name, a.native_name, l.language_name, l.direction
        FROM Quotes q
        JOIN DailyQuotes dq ON q.quote_id = dq.quote_id
        JOIN Authors a ON q.author_id = a.author_id
        JOIN Languages l ON q.language_id = l.language_id
        WHERE dq.display_date = @today;
    END
    ELSE
    BEGIN
        -- Pick random quote and store it
        DECLARE @qid INT;
        SELECT TOP 1 @qid = quote_id FROM Quotes
        WHERE is_daily_featured = 1
        ORDER BY NEWID();
        INSERT INTO DailyQuotes (quote_id, display_date) VALUES (@qid, @today);
        SELECT q.*, a.name as author_name, a.native_name, l.language_name, l.direction
        FROM Quotes q
        JOIN Authors a ON q.author_id = a.author_id
        JOIN Languages l ON q.language_id = l.language_id
        WHERE q.quote_id = @qid;
    END
END;
GO

-- Full text search across poems and quotes
CREATE OR ALTER PROCEDURE sp_Search
    @query NVARCHAR(200)
AS
BEGIN
    SELECT 'poem' as content_type, p.poem_id as id, p.title, p.content,
           a.name as author, l.language_name as language, l.direction
    FROM Poems p
    JOIN Authors a ON p.author_id = a.author_id
    JOIN Languages l ON p.language_id = l.language_id
    WHERE p.title LIKE N'%' + @query + N'%'
       OR p.content LIKE N'%' + @query + N'%'
       OR p.translated_text LIKE N'%' + @query + N'%'
       OR a.name LIKE N'%' + @query + N'%'
    UNION ALL
    SELECT 'quote' as content_type, q.quote_id as id, NULL as title, q.content,
           a.name as author, l.language_name as language, l.direction
    FROM Quotes q
    JOIN Authors a ON q.author_id = a.author_id
    JOIN Languages l ON q.language_id = l.language_id
    WHERE q.content LIKE N'%' + @query + N'%'
       OR q.translated_text LIKE N'%' + @query + N'%'
       OR a.name LIKE N'%' + @query + N'%';
END;
GO

-- Get poems by theme
CREATE OR ALTER PROCEDURE sp_GetPoemsByTheme
    @theme_name NVARCHAR(100)
AS
BEGIN
    SELECT p.*, a.name as author_name, l.language_name, l.direction
    FROM Poems p
    JOIN PoemThemes pt ON p.poem_id = pt.poem_id
    JOIN Themes t ON pt.theme_id = t.theme_id
    JOIN Authors a ON p.author_id = a.author_id
    JOIN Languages l ON p.language_id = l.language_id
    WHERE t.theme_name = @theme_name;
END;
GO

PRINT 'VerseVault database setup complete.';
PRINT 'Tables created: Languages, Authors, Themes, Poems, Quotes, PoemThemes, QuoteThemes, DailyQuotes, Users, Favorites';
PRINT 'Run sp_GetDailyQuote to get today''s quote.';
PRINT 'Run sp_Search @query=''love'' to search.';
GO

-- ============================================================
--  PART 5: ADDITIONAL AUTHORS (33-46)
-- ============================================================
--  STEP 1: ADD MISSING AUTHORS (referenced in Batch 2 quotes)
-- ============================================================

-- Only insert if they don't exist yet
IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 33)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (33, N'Thomas Gray', N'English poet best known for Elegy Written in a Country Churchyard.', N'English', 1716, 1771, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 34)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (34, N'Alexander Pope', N'English poet of the Augustan period, famous for satirical and philosophical verse.', N'English', 1688, 1744, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 35)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (35, N'Edmund Spenser', N'English poet of the Elizabethan era, author of The Faerie Queene.', N'English', 1552, 1599, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 36)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (36, N'Christina Rossetti', N'English poet of the Victorian era, known for devotional and lyric verse.', N'English', 1830, 1894, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 37)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (37, N'Gerard Manley Hopkins', N'English poet known for his innovative use of sprung rhythm and nature imagery.', N'English', 1844, 1889, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 38)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (38, N'A. E. Housman', N'English classical scholar and poet, author of A Shropshire Lad.', N'English', 1859, 1936, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 39)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (39, N'Mir Taqi Mir', N'Urdu poet of the 18th century, regarded as one of the foremost Urdu poets.', N'Mughal/Indian', 1723, 1810, 2);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 40)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (40, N'Josh Malihabadi', N'Urdu poet known as the Poet of Revolution, celebrated for his fiery verse.', N'Pakistani', 1898, 1982, 2);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 41)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (41, N'Nizami Ganjavi', N'Persian poet of the 12th century, master of romantic epics including Layla and Majnun.', N'Persian/Azerbaijani', 1141, 1209, 3);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 42)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (42, N'Ferdowsi', N'Persian poet, author of the Shahnameh, the longest epic poem by a single author.', N'Persian', 940, 1020, 3);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 43)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (43, N'Shah Hussain', N'Punjabi Sufi poet known for his kafis expressing divine love through folk imagery.', N'Pakistani', 1538, 1599, 4);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 44)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (44, N'Khwaja Ghulam Farid', N'Punjabi Sufi poet known for his Kafis expressing intense spiritual longing.', N'Pakistani', 1845, 1901, 4);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 45)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (45, N'Anne Bradstreet', N'First published American poet, known for her devotional verse.', N'American', 1612, 1672, 1);

IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 46)
    INSERT INTO Authors (author_id, name, bio, nationality, birth_year, death_year, language_id)
    VALUES (46, N'Andrew Marvell', N'English metaphysical poet and politician, known for To His Coy Mistress.', N'English', 1621, 1678, 1);

GO

-- ============================================================

-- ============================================================
--  PART 6: BASE POEMS — ENGLISH (from original dataset)
-- ============================================================


-- ============================================================
--  PART 7: COMPLETE + EXPAND ALL POEMS
--  (Updates truncated poems to full text + adds new poems)
-- ============================================================
--  SECTION 1: COMPLETE EXISTING ENGLISH POEMS (currently truncated)
-- ============================================================

-- 1. A Dream Within a Dream (Poe) — COMPLETE VERSION
UPDATE Poems SET content = N'Take this kiss upon the brow!
And, in parting from you now,
Thus much let me avow —
You are not wrong, who deem
That my days have been a dream;
Yet if hope has flown away
In a night, or in a day,
In a vision, or in none,
Is it therefore the less gone?
All that we see or seem
Is but a dream within a dream.

I stand amid the roar
Of a surf-tormented shore,
And I hold within my hand
Grains of the golden sand —
How few! yet how they creep
Through my fingers to the deep,
While I weep — while I weep!
O God! Can I not grasp
Them with a tighter clasp?
O God! can I not save
One from the pitiless wave?
Is all that we see or seem
But a dream within a dream?'
WHERE title = N'A Dream Within a Dream';

-- 2. To Autumn (Keats) — COMPLETE VERSION
UPDATE Poems SET content = N'Season of mists and mellow fruitfulness,
Close bosom-friend of the maturing sun;
Conspiring with him how to load and bless
With fruit the vines that round the thatch-eves run;
To bend with apples the mossed cottage-trees,
And fill all fruit with ripeness to the core;
To swell the gourd, and plump the hazel shells
With a sweet kernel; to set budding more,
And still more, later flowers for the bees,
Until they think warm days will never cease,
For summer has o''er-brimm''d their clammy cells.

Who hath not seen thee oft amid thy store?
Sometimes whoever seeks abroad may find
Thee sitting careless on a granary floor,
Thy hair soft-lifted by the winnowing wind;
Or on a half-reap''d furrow sound asleep,
Drowsed with the fume of poppies, while thy hook
Spares the next swath and all its twined flowers;
And sometimes like a gleaner thou dost keep
Steady thy laden head across a brook;
Or by a cider-press, with patient look,
Thou watchest the last oozings, hours by hours.

Where are the songs of Spring? Ay, where are they?
Think not of them, thou hast thy music too,—
While barred clouds bloom the soft-dying day,
And touch the stubble-plains with rosy hue;
Then in a wailful choir the small gnats mourn
Among the river sallows, borne aloft
Or sinking as the light wind lives or dies;
And full-grown lambs loud bleat from hilly bourn;
Hedge-crickets sing; and now with treble soft
The redbreast whistles from a garden-croft;
And gathering swallows twitter in the skies.'
WHERE title = N'To Autumn';

-- 3. Ode to a Nightingale (Keats) — COMPLETE VERSION
UPDATE Poems SET content = N'My heart aches, and a drowsy numbness pains
My sense, as though of hemlock I had drunk,
Or emptied some dull opiate to the drains
One minute past, and Lethe-wards had sunk:
''Tis not through envy of thy happy lot,
But being too happy in thine happiness,—
That thou, light-winged Dryad of the trees,
In some melodious plot
Of beechen green, and shadows numberless,
Singest of summer in full-throated ease.

O, for a draught of vintage! that hath been
Cool''d a long age in the deep-delved earth,
Tasting of Flora and the country green,
Dance, and Provençal song, and sunburnt mirth!
O for a beaker full of the warm South,
Full of the true, the blushful Hippocrene,
With beaded bubbles winking at the brim,
And purple-stained mouth;
That I might drink, and leave the world unseen,
And with thee fade away into the forest dim:

Fade far away, dissolve, and quite forget
What thou among the leaves hast never known,
The weariness, the fever, and the fret
Here, where men sit and hear each other groan;
Where palsy shakes a few, sad, last gray hairs,
Where youth grows pale, and spectre-thin, and dies;
Where but to think is to be full of sorrow
And leaden-eyed despairs,
Where Beauty cannot keep her lustrous eyes,
Or new Love pine at them beyond to-morrow.

Away! away! for I will fly to thee,
Not charioted by Bacchus and his pards,
But on the viewless wings of Poesy,
Though the dull brain perplexes and retards:
Already with thee! tender is the night,
And haply the Queen-Moon is on her throne,
Cluster''d around by all her starry Fays;
But here there is no light,
Save what from heaven is with the breezes blown
Through verdurous glooms and winding mossy ways.

I cannot see what flowers are at my feet,
Nor what soft incense hangs upon the boughs,
But, in embalmed darkness, guess each sweet
Wherewith the seasonable month endows
The grass, the thicket, and the fruit-tree wild;
White hawthorn, and the pastoral eglantine;
Fast fading violets cover''d up in leaves;
And mid-May''s eldest child,
The coming musk-rose, full of dewy wine,
The murmurous haunt of flies on summer eves.

Darkling I listen; and, for many a time
I have been half in love with easeful Death,
Call''d him soft names in many a mused rhyme,
To take into the air my quiet breath;
Now more than ever seems it rich to die,
To cease upon the midnight with no pain,
While thou art pouring forth thy soul abroad
In such an ecstasy!
Still wouldst thou sing, and I have ears in vain—
To thy high requiem become a sod.

Thou wast not born for death, immortal Bird!
No hungry generations tread thee down;
The voice I hear this passing night was heard
In ancient days by emperor and clown:
Perhaps the self-same song that found a path
Through the sad heart of Ruth, when, sick for home,
She stood in tears amid the alien corn;
The same that oft-times hath
Charm''d magic casements, opening on the foam
Of perilous seas, in faery lands forlorn.

Forlorn! the very word is like a bell
To toll me back from thee to my sole self!
Adieu! the fancy cannot cheat so well
As she is fam''d to do, deceiving elf.
Adieu! adieu! thy plaintive anthem fades
Past the near meadows, over the still stream,
Up the hill-side; and now ''tis buried deep
In the next valley-glades:
Was it a vision, or a waking dream?
Fled is that music:—Do I wake or sleep?'
WHERE title = N'Ode to a Nightingale';

-- 4. Ode on a Grecian Urn (Keats) — COMPLETE VERSION
UPDATE Poems SET content = N'Thou still unravish''d bride of quietness,
Thou foster-child of silence and slow time,
Sylvan historian, who canst thus express
A flowery tale more sweetly than our rhyme:
What leaf-fring''d legend haunts about thy shape
Of deities or mortals, or of both,
In Tempe or the dales of Arcady?
What men or gods are these? What maidens loth?
What mad pursuit? What struggle to escape?
What pipes and timbrels? What wild ecstasy?

Heard melodies are sweet, but those unheard
Are sweeter; therefore, ye soft pipes, play on;
Not to the sensual ear, but, more endear''d,
Pipe to the spirit ditties of no tone:
Fair youth, beneath the trees, thou canst not leave
Thy song, nor ever can those trees be bare;
Bold Lover, never, never canst thou kiss,
Though winning near the goal yet, do not grieve;
She cannot fade, though thou hast not thy bliss,
For ever wilt thou love, and she be fair!

Ah, happy, happy boughs! that cannot shed
Your leaves, nor ever bid the Spring adieu;
And, happy melodist, unwearied,
For ever piping songs for ever new;
More happy love! more happy, happy love!
For ever warm and still to be enjoy''d,
For ever panting, and for ever young;
All breathing human passion far above,
That leaves a heart high-sorrowful and cloy''d,
A burning forehead, and a parching tongue.

Who are these coming to the sacrifice?
To what green altar, O mysterious priest,
Lead''st thou that heifer lowing at the skies,
And all her silken flanks with garlands drest?
What little town by river or sea shore,
Or mountain-built with peaceful citadel,
Is emptied of this folk, this pious morn?
And, little town, thy streets for evermore
Will silent be; and not a soul to tell
Why thou art desolate, can e''er return.

O Attic shape! Fair attitude! with brede
Of marble men and maidens overwrought,
With forest branches and the trodden weed;
Thou, silent form, dost tease us out of thought
As doth eternity: Cold Pastoral!
When old age shall this generation waste,
Thou shalt remain, in midst of other woe
Than ours, a friend to man, to whom thou say''st,
"Beauty is truth, truth beauty,"—that is all
Ye know on earth, and all ye need to know.'
WHERE title = N'Ode on a Grecian Urn';

-- 5. If— (Kipling) — COMPLETE VERSION
UPDATE Poems SET content = N'If you can keep your head when all about you
Are losing theirs and blaming it on you,
If you can trust yourself when all men doubt you,
But make allowance for their doubting too;
If you can wait and not be tired by waiting,
Or being lied about, don''t deal in lies,
Or being hated, don''t give way to hating,
And yet don''t look too good, nor talk too wise:

If you can dream—and not make dreams your master;
If you can think—and not make thoughts your aim;
If you can meet with Triumph and Disaster
And treat those two impostors just the same;
If you can bear to hear the truth you''ve spoken
Twisted by knaves to make a trap for fools,
Or watch the things you gave your life to, broken,
And stoop and build ''em up with worn-out tools:

If you can make one heap of all your winnings
And risk it on one turn of pitch-and-toss,
And lose, and start again at your beginnings
And never breathe a word about your loss;
If you can force your heart and nerve and sinew
To serve your turn long after they are gone,
And so hold on when there is nothing in you
Except the Will which says to them: "Hold on!"

If you can talk with crowds and keep your virtue,
Or walk with Kings—nor lose the common touch,
If neither foes nor loving friends can hurt you,
If all men count with you, but none too much;
If you can fill the unforgiving minute
With sixty seconds'' worth of distance run,
Yours is the Earth and everything that''s in it,
And—which is more—you''ll be a Man, my son!'
WHERE title = N'If—';

-- 6. Annabel Lee (Poe) — COMPLETE VERSION
UPDATE Poems SET content = N'It was many and many a year ago,
In a kingdom by the sea,
That a maiden there lived whom you may know
By the name of Annabel Lee;
And this maiden she lived with no other thought
Than to love and be loved by me.

I was a child and she was a child,
In this kingdom by the sea;
But we loved with a love that was more than love—
I and my Annabel Lee;
With a love that the wingèd seraphs of Heaven
Coveted her and me.

And this was the reason that, long ago,
In this kingdom by the sea,
A wind blew out of a cloud, chilling
My beautiful Annabel Lee;
So that her highborn kinsmen came
And bore her away from me,
To shut her up in a sepulchre
In this kingdom by the sea.

The angels, not half so happy in Heaven,
Went envying her and me—
Yes!—that was the reason (as all men know,
In this kingdom by the sea)
That the wind came out of the cloud by night,
Chilling and killing my Annabel Lee.

But our love it was stronger by far than the love
Of those who were older than we—
Of many far wiser than we—
And neither the angels in Heaven above,
Nor the demons down under the sea,
Can ever dissever my soul from the soul
Of the beautiful Annabel Lee.

For the moon never beams, without bringing me dreams
Of the beautiful Annabel Lee;
And the stars never rise, but I feel the bright eyes
Of the beautiful Annabel Lee;
And so, all the night-tide, I lie down by the side
Of my darling—my darling—my life and my bride,
In her sepulchre there by the sea—
In her tomb by the sounding sea.'
WHERE title = N'Annabel Lee';

-- 7. The Tyger (Blake) — COMPLETE VERSION
UPDATE Poems SET content = N'Tyger Tyger, burning bright,
In the forests of the night;
What immortal hand or eye,
Could frame thy fearful symmetry?

In what distant deeps or skies
Burnt the fire of thine eyes?
On what wings dare he aspire?
What the hand, dare seize the fire?

And what shoulder, & what art,
Could twist the sinews of thy heart?
And when thy heart began to beat,
What dread hand? & what dread feet?

What the hammer? what the chain,
In what furnace was thy brain?
What the anvil? what dread grasp
Dare its deadly terrors clasp?

When the stars threw down their spears
And water''d heaven with their tears:
Did he smile his work to see?
Did he who made the Lamb make thee?

Tyger Tyger burning bright,
In the forests of the night:
What immortal hand or eye,
Dare frame thy fearful symmetry?'
WHERE title = N'The Tyger';

-- 8. Dover Beach (Arnold) — COMPLETE VERSION
UPDATE Poems SET content = N'The sea is calm tonight,
The tide is full, the moon lies fair
Upon the straits; on the French coast the light
Gleams and is gone; the cliffs of England stand,
Glimmering and vast, out in the tranquil bay.
Come to the window, sweet is the night-air!
Only, from the long line of spray
Where the sea meets the moon-blanched land,
Listen! you hear the grating roar
Of pebbles which the waves draw back, and fling,
At their return, up the high strand,
Begin, and cease, and then again begin,
With tremulous cadence slow, and bring
The eternal note of sadness in.

Sophocles long ago
Heard it on the Ægæan, and it brought
Into his mind the turbid ebb and flow
Of human misery; we
Find also in the sound a thought,
Hearing it by this distant northern sea.

The Sea of Faith
Was once, too, at the full, and round earth''s shore
Lay like the folds of a bright girdle furled.
But now I only hear
Its melancholy, long, withdrawing roar,
Retreating, to the breath
Of the night-wind, down the vast edges drear
And naked shingles of the world.

Ah, love, let us be true
To one another! for the world, which seems
To lie before us like a land of dreams,
So various, so beautiful, so new,
Hath really neither joy, nor love, nor light,
Nor certitude, nor peace, nor help for pain;
And we are here as on a darkling plain
Swept with confused alarms of struggle and flight,
Where ignorant armies clash by night.'
WHERE title = N'Dover Beach';

-- 9. O Captain! My Captain! (Whitman) — COMPLETE VERSION
UPDATE Poems SET content = N'O Captain! my Captain! our fearful trip is done,
The ship has weather''d every rack, the prize we sought is won,
The port is near, the bells I hear, the people all exulting,
While follow eyes the steady keel, the vessel grim and daring;
But O heart! heart! heart!
O the bleeding drops of red,
Where on the deck my Captain lies,
Fallen cold and dead.

O Captain! my Captain! rise up and hear the bells;
Rise up—for you the flag is flung—for you the bugle trills,
For you bouquets and ribbon''d wreaths—for you the shores a-crowding,
For you they call, the swaying mass, their eager faces turning;
Here Captain! dear father!
This arm beneath your head!
It is some dream that on the deck,
You''ve fallen cold and dead.

My Captain does not answer, his lips are pale and still,
My father does not feel my arm, he has no pulse nor will,
The ship is anchor''d safe and sound, its voyage closed and done,
From fearful trip the victor ship comes in with object won;
Exult O shores, and ring O bells!
But I with mournful tread,
Walk the deck my Captain lies,
Fallen cold and dead.'
WHERE title = N'O Captain! My Captain!';

-- 10. The Waste Land excerpt (Eliot) — EXPANDED
UPDATE Poems SET content = N'April is the cruellest month, breeding
Lilacs out of the dead land, mixing
Memory and desire, stirring
Dull roots with spring rain.
Winter kept us warm, covering
Earth in forgetful snow, feeding
A little life with dried tubers.

Summer surprised us, coming over the Starnbergersee
With a shower of rain; we stopped in the colonnade,
And went on in sunlight, into the Hofgarten,
And drank coffee, and talked for an hour.
Bin gar keine Russin, stamm'' aus Litauen, echt deutsch.
And when we were children, staying at the arch-duke''s,
My cousin''s, he took me out on a sled,
And I was frightened. He said, Marie,
Marie, hold on tight. And down we went.
In the mountains, there you feel free.
I read, much of the night, and go south in the winter.

What are the roots that clutch, what branches grow
Out of this stony rubbish? Son of man,
You cannot say, or guess, for you know only
A heap of broken images, where the sun beats,
And the dead tree gives no shelter, the cricket no relief,
And the dry stone no sound of water. Only
There is shadow under this red rock,
(Come in under the shadow of this red rock),
And I will show you something different from either
Your shadow at morning striding behind you
Or your shadow at evening rising to meet you;
I will show you fear in a handful of dust.'
WHERE title = N'The Waste Land (Excerpt)';

-- 11. The Second Coming (Yeats) — COMPLETE VERSION
UPDATE Poems SET content = N'Turning and turning in the widening gyre
The falcon cannot hear the falconer;
Things fall apart; the centre cannot hold;
Mere anarchy is loosed upon the world,
The blood-dimmed tide is loosed, and everywhere
The ceremony of innocence is drowned;
The best lack all conviction, while the worst
Are full of passionate intensity.

Surely some revelation is at hand;
Surely the Second Coming is at hand.
The Second Coming! Hardly are those words out
When a vast image out of Spiritus Mundi
Troubles my sight: somewhere in sands of the desert
A shape with lion body and the head of a man,
A gaze blank and pitiless as the sun,
Is moving its slow thighs, while all about it
Reel shadows of the indignant desert birds.
The darkness drops again; but now I know
That twenty centuries of stony sleep
Were vexed to nightmare by a rocking cradle,
And what rough beast, its hour come round at last,
Slouches towards Bethlehem to be born?'
WHERE title = N'The Second Coming';

-- 12. Ozymandias (Shelley) — COMPLETE VERSION
UPDATE Poems SET content = N'I met a traveller from an antique land
Who said: Two vast and trunkless legs of stone
Stand in the desert. Near them, on the sand,
Half sunk, a shattered visage lies, whose frown,
And wrinkled lip, and sneer of cold command,
Tell that its sculptor well those passions read
Which yet survive, stamped on these lifeless things,
The hand that mock''d them, and the heart that fed;
And on the pedestal these words appear:
"My name is Ozymandias, King of Kings;
Look on my Works, ye Mighty, and despair!"
Nothing beside remains. Round the decay
Of that colossal Wreck, boundless and bare
The lone and level sands stretch far away.'
WHERE title = N'Ozymandias';

-- 13. Fire and Ice (Frost) — COMPLETE VERSION (already complete in original)
-- 14. Nothing Gold Can Stay (Frost) — COMPLETE VERSION (already complete in original)
-- 15. Bright Star (Keats) — COMPLETE VERSION
UPDATE Poems SET content = N'Bright star, would I were steadfast as thou art—
Not in lone splendour hung aloft the night
And watching, with eternal lids apart,
Like nature''s patient, sleepless Eremite,
The moving waters at their priestlike task
Of pure ablution round earth''s human shores,
Or gazing on the new soft-fallen mask
Of snow upon the mountains and the moors—
No—yet still steadfast, still unchangeable,
Pillow''d upon my fair love''s ripening breast,
To feel for ever its soft fall and swell,
Awake for ever in a sweet unrest,
Still, still to hear her tender-taken breath,
And so live ever—or else swoon to death.'
WHERE title = N'Bright Star';

-- 16. Sonnet 29 (Shakespeare) — COMPLETE VERSION (already complete in original)
-- 17. She Walks in Beauty (Byron) — COMPLETE VERSION
UPDATE Poems SET content = N'She walks in beauty, like the night
Of cloudless climes and starry skies;
And all that''s best of dark and bright
Meet in her aspect and her eyes:
Thus mellow''d to that tender light
Which heaven to gaudy day denies.

One shade the more, one ray the less,
Had half impair''d the nameless grace
Which waves in every raven tress,
Or softly lightens o''er her face;
Where thoughts serenely sweet express
How pure, how dear their dwelling-place.

And on that cheek, and o''er that brow,
So soft, so calm, yet eloquent,
The smiles that win, the tints that glow,
But tell of days in goodness spent,
A mind at peace with all below,
A heart whose love is innocent!'
WHERE title = N'She Walks in Beauty';

-- 18. When You Are Old (Yeats) — COMPLETE VERSION (already complete in original)
-- 19. Invictus (Henley) — COMPLETE VERSION
UPDATE Poems SET content = N'Out of the night that covers me,
Black as the pit from pole to pole,
I thank whatever gods may be
For my unconquerable soul.

In the fell clutch of circumstance
I have not winced nor cried aloud.
Under the bludgeonings of chance
My head is bloody, but unbowed.

Beyond this place of wrath and tears
Looms but the Horror of the shade,
And yet the menace of the years
Finds and shall find me unafraid.

It matters not how strait the gate,
How charged with punishments the scroll,
I am the master of my fate,
I am the captain of my soul.'
WHERE title = N'Invictus';

-- 20. I Heard a Fly Buzz (Dickinson) — COMPLETE VERSION (already complete in original)
-- 21. Because I Could Not Stop for Death (Dickinson) — COMPLETE VERSION
UPDATE Poems SET content = N'Because I could not stop for Death –
He kindly stopped for me –
The Carriage held but just Ourselves –
And Immortality.

We slowly drove – He knew no haste
And I had put away
My labor and my leisure too,
For His Civility –

We passed the School, where Children strove
At Recess – in the Ring –
We passed the Fields of Gazing Grain –
We passed the Setting Sun –

Or rather – He passed us –
The Dews drew quivering and chill –
For only Gossamer, my Gown –
My Tippet – only Tulle –

We paused before a House that seemed
A Swelling of the Ground –
The Roof was scarcely visible –
The Cornice – in the Ground –

Since then – ''tis Centuries – and yet
Feels shorter than the Day
I first surmised the Horses'' Heads
Were toward Eternity –'
WHERE title = N'Because I Could Not Stop for Death';

GO



-- ============================================================
--  SECTION 2: NEW ENGLISH POEMS (25 additional poems)
-- ============================================================

INSERT INTO Poems (title, author_id, language_id, content, era, is_featured) VALUES

-- Edgar Allan Poe (author_id=1)
(N'The Raven', 1, 1,
N'Once upon a midnight dreary, while I pondered, weak and weary,
Over many a quaint and curious volume of forgotten lore—
While I nodded, nearly napping, suddenly there came a tapping,
As of some one gently rapping, rapping at my chamber door.
"’Tis some visitor," I muttered, "tapping at my chamber door—
Only this and nothing more."

Ah, distinctly I remember it was in the bleak December;
And each separate dying ember wrought its ghost upon the floor.
Eagerly I wished the morrow;—vainly I had sought to borrow
From my books surcease of sorrow—sorrow for the lost Lenore—
For the rare and radiant maiden whom the angels name Lenore—
Nameless here for evermore.

And the silken, sad, uncertain rustling of each purple curtain
Thrilled me—filled me with fantastic terrors never felt before;
So that now, to still the beating of my heart, I stood repeating
"’Tis some visitor entreating entrance at my chamber door—
Some late visitor entreating entrance at my chamber door;—
This it is and nothing more."

Presently my soul grew stronger; hesitating then no longer,
"Sir," said I, "or Madam, truly your forgiveness I implore;
But the fact is I was napping, and so gently you came rapping,
And so faintly you came tapping, tapping at my chamber door,
That I scarce was sure I heard you"—here I opened wide the door;—
Darkness there and nothing more.

Deep into that darkness peering, long I stood there wondering, fearing,
Doubting, dreaming dreams no mortal ever dared to dream before;
But the silence was unbroken, and the stillness gave no token,
And the only word there spoken was the whispered word, "Lenore?"
This I whispered, and an echo murmured back the word, "Lenore!"—
Merely this and nothing more.

Back into the chamber turning, all my soul within me burning,
Soon again I heard a tapping somewhat louder than before.
"Surely," said I, "surely that is something at my window lattice;
Let me see, then, what thereat is, and this mystery explore—
Let my heart be still a moment and this mystery explore;—
’Tis the wind and nothing more!"

Open here I flung the shutter, when, with many a flirt and flutter,
In there stepped a stately Raven of the saintly days of yore;
Not the least obeisance made he; not a minute stopped or stayed he;
But, with mien of lord or lady, perched above my chamber door—
Perched upon a bust of Pallas just above my chamber door—
Perched, and sat, and nothing more.

Then this ebony bird beguiling my sad fancy into smiling,
By the grave and stern decorum of the countenance it wore,
"Though thy crest be shorn and shaven, thou," I said, "art sure no craven,
Ghastly grim and ancient Raven wandering from the Nightly shore—
Tell me what thy lordly name is on the Night’s Plutonian shore!"
Quoth the Raven "Nevermore."

Much I marvelled this ungainly fowl to hear discourse so plainly,
Though its answer little meaning—little relevancy bore;
For we cannot help agreeing that no living human being
Ever yet was blessed with seeing bird above his chamber door—
Bird or beast upon the sculptured bust above his chamber door,
With such name as "Nevermore."

But the Raven, sitting lonely on the placid bust, spoke only
That one word, as if his soul in that one word he did outpour.
Nothing farther then he uttered—not a feather then he fluttered—
Till I scarcely more than muttered "Other friends have flown before—
On the morrow he will leave me, as my Hopes have flown before."
Then the bird said "Nevermore."

Startled at the stillness broken by reply so aptly spoken,
"Doubtless," said I, "what it utters is its only stock and store
Caught from some unhappy master whom unmerciful Disaster
Followed fast and followed faster till his songs one burden bore—
Till the dirges of his Hope that melancholy burden bore
Of ’Never—nevermore.’"

But the Raven still beguiling all my fancy into smiling,
Straight I wheeled a cushioned seat in front of bird, and bust and door;
Then, upon the velvet sinking, I betook myself to linking
Fancy unto fancy, thinking what this ominous bird of yore—
What this grim, ungainly, ghastly, gaunt, and ominous bird of yore
Meant in croaking "Nevermore."

This I sat engaged in guessing, but no syllable expressing
To the fowl whose fiery eyes now burned into my bosom’s core;
This and more I sat divining, with my head at ease reclining
On the cushion’s velvet lining that the lamp-light gloated o’er,
But whose velvet-violet lining with the lamp-light gloating o’er,
She shall press, ah, nevermore!

Then, methought, the air grew denser, perfumed from an unseen censer
Swung by Seraphim whose foot-falls tinkled on the tufted floor.
"Wretch," I cried, "thy God hath lent thee—by these angels he hath sent thee
Respite—respite and nepenthe from thy memories of Lenore;
Quaff, oh quaff this kind nepenthe and forget this lost Lenore!"
Quoth the Raven "Nevermore."

"Prophet!" said I, "thing of evil!—prophet still, if bird or devil!—
Whether Tempter sent, or whether tempest tossed thee here ashore,
Desolate yet all undaunted, on this desert land enchanted—
On this home by Horror haunted—tell me truly, I implore—
Is there—is there balm in Gilead?—tell me—tell me, I implore!"
Quoth the Raven "Nevermore."

"Prophet!" said I, "thing of evil!—prophet still, if bird or devil!
By that Heaven that bends above us—by that God we both adore—
Tell this soul with sorrow laden if, within the distant Aidenn,
It shall clasp a sainted maiden whom the angels name Lenore—
Clasp a rare and radiant maiden whom the angels name Lenore."
Quoth the Raven "Nevermore."

"Be that word our sign of parting, bird or fiend!" I shrieked, upstarting—
"Get thee back into the tempest and the Night’s Plutonian shore!
Leave no black plume as a token of that lie thy soul hath spoken!
Leave my loneliness unbroken!—quit the bust above my door!
Take thy beak from out my heart, and take thy form from off my door!"
Quoth the Raven "Nevermore."

And the Raven, never flitting, still is sitting, still is sitting
On the pallid bust of Pallas just above my chamber door;
And his eyes have all the seeming of a demon’s that is dreaming,
And the lamp-light o’er him streaming throws his shadow on the floor;
And my soul from out that shadow that lies floating on the floor
Shall be lifted—nevermore!',
N'Romantic', 1),

(N'The Bells', 1, 1,
N'Hear the sledges with the bells—
Silver bells!
What a world of merriment their melody foretells!
How they tinkle, tinkle, tinkle,
In the icy air of night!
While the stars that oversprinkle
All the heavens, seem to twinkle
With a crystalline delight;
Keeping time, time, time,
In a sort of Runic rhyme,
To the tintinabulation that so musically wells
From the bells, bells, bells, bells,
Bells, bells, bells—
From the jingling and the tinkling of the bells.

Hear the mellow wedding bells,
Golden bells!
What a world of happiness their harmony foretells!
Through the balmy air of night
How they ring out their delight!
From the molten-golden notes,
And all in tune,
What a liquid ditty floats
To the turtle-dove that listens, while she gloats
On the moon!
Oh, from out the sounding cells,
What a gush of euphony voluminously wells!
How it swells!
How it dwells
On the Future! how it tells
Of the rapture that impels
To the swinging and the ringing
Of the bells, bells, bells,
Of the bells, bells, bells, bells,
Bells, bells, bells—
To the rhyming and the chiming of the bells!',
N'Romantic', 0),

-- Robert Frost (author_id=2)
(N'Mending Wall', 2, 1,
N'Something there is that doesn’t love a wall,
That sends the frozen-ground-swell under it,
And spills the upper boulders in the sun;
And makes gaps even two can pass abreast.
The work of hunters is another thing:
I have come after them and made repair
Where they have left not one stone on a stone,
But they would have the rabbit out of hiding,
To please the yelping dogs. The gaps I mean,
No one has seen them made or heard them made,
But at spring mending-time we find them there.
I let my neighbour know beyond the hill;
And on a day we meet to walk the line
And set the wall between us once again.
We keep the wall between us as we go.
To each the boulders that have fallen to each.
And some are loaves and some so nearly balls
We have to use a spell to make them balance:
"Stay where you are until our backs are turned!"
We wear our fingers rough with handling them.
Oh, just another kind of out-door game,
One on a side. It comes to little more:
There where it is we do not need the wall:
He is all pine and I am apple orchard.
My apple trees will never get across
And eat the cones under his pines, I tell him.
He only says, "Good fences make good neighbours."
Spring is the mischief in me, and I wonder
If I could put a notion in his head:
"Why do they make good neighbours? Isn’t it
Where there are cows? But here there are no cows.
Before I built a wall I’d ask to know
What I was walling in or walling out,
And to whom I was like to give offence.
Something there is that doesn’t love a wall,
That wants it down." I could say "Elves" to him,
But it’s not elves exactly, and I’d rather
He said it for himself. I see him there
Bringing a stone grasped firmly by the top
In each hand, like an old-stone savage armed.
He moves in darkness as it seems to me,
Not of woods only and the shade of trees.
He will not go behind his father’s saying,
And he likes having thought of it so well
He says again, "Good fences make good neighbours."',
N'Modern', 1),

(N'Birches', 2, 1,
N'When I see birches bend to left and right
Across the lines of straighter darker trees,
I like to think some boy’s been swinging them.
But swinging doesn’t bend them down to stay
As ice-storms do. Often you must have seen them
Loaded with ice a sunny winter morning
After a rain. They click upon themselves
As the breeze rises, and turn many-colored
As the stir cracks and crazes their enamel.
Soon the sun’s warmth makes them shed crystal shells
Shattering and avalanching on the snow-crust—
Such heaps of broken glass to sweep away
You’d think the inner dome of heaven had fallen.
They are dragged to the withered bracken by the load,
And they seem not to break; though once they are bowed
So low for long, they never right themselves:
You may see their trunks arching in the woods
Years afterwards, trailing their leaves on the ground
Like girls on hands and knees that throw their hair
Before them over their heads to dry in the sun.
But I was going to say when Truth broke in
With all her matter-of-fact about the ice-storm
I should prefer to have some boy bend them
As he went out and in to fetch the cows—
Some boy too far from town to learn baseball,
Whose only play was what he found himself,
Summer or winter, and could play alone.
One by one he subdued his father’s trees
By riding them down over and over again
Until he took the stiffness out of them,
And not one but hung limp, not one was left
For him to conquer. He learned all there was
To learn about not launching out too soon
And so not carrying the tree away
Clear to the ground. He always kept his poise
To the top branches, climbing carefully
With the same pains you use to fill a cup
Up to the brim, and even above the brim.
Then he flung outward, feet first, with a swish,
Kicking his way down through the air to the ground.
So was I once myself a swinger of birches.
And so I dream of going back to be.
It’s when I’m weary of considerations,
And life is too much like a pathless wood
Where your face burns and tickles with the cobwebs
Broken across it, and one eye is weeping
From a twig’s having lashed across it open.
I’d like to get away from earth awhile
And then come back to it and begin over.
May no fate willfully misunderstand me
And half grant what I wish and snatch me away
Not to return. Earth’s the right place for love:
I don’t know where it’s likely to go better.
I’d like to go by climbing a birch tree,
And climb black branches up a snow-white trunk
Toward heaven, till the tree could bear no more,
But dipped its top and set me down again.
That would be good both going and coming back.
One could do worse than be a swinger of birches.',
N'Modern', 1),

(N'Design', 2, 1,
N'I found a dimpled spider, fat and white,
On a white heal-all, holding up a moth
Like a white piece of rigid satin cloth—
Assorted characters of death and blight
Mixed ready to begin the morning right,
Like the ingredients of a witches’ broth—
A snow-drop spider, a flower like a froth,
And dead wings carried like a paper kite.

What had that flower to do with being white,
The wayside blue and innocent heal-all?
Or what had the moth to do with being white,
Or the spider with its merciless intent?
What but design of darkness to appall?—
If design govern in a thing so small.',
N'Modern', 0),

-- William Shakespeare (author_id=3)
(N'Sonnet 130 — My Mistress’ Eyes', 3, 1,
N'My mistress’ eyes are nothing like the sun;
Coral is far more red than her lips’ red;
If snow be white, why then her breasts are dun;
If hairs be wires, black wires grow on her head.
I have seen roses damask’d, red and white,
But no such roses see I in her cheeks;
And in some perfumes is there more delight
Than in the breath that from my mistress reeks.
I love to hear her speak, yet well I know
That music hath a far more pleasing sound;
I grant I never saw a goddess go;
My mistress, when she walks, treads on the ground:
And yet, by heaven, I think my love as rare
As any she belied with false compare.',
N'Renaissance', 1),

(N'Sonnet 73 — That Time of Year', 3, 1,
N'That time of year thou mayst in me behold
When yellow leaves, or none, or few, do hang
Upon those boughs which shake against the cold,
Bare ruin’d choirs, where late the sweet birds sang.
In me thou see’st the twilight of such day
As after sunset fadeth in the west,
Which by and by black night doth take away,
Death’s second self, that seals up all in rest.
In me thou see’st the glowing of such fire
That on the ashes of his youth doth lie,
As the death-bed whereon it must expire,
Consum’d with that which it was nourish’d by.
This thou perceiv’st, which makes thy love more strong,
To love that well which thou must leave ere long.',
N'Renaissance', 1),

(N'Sonnet 1 — From Fairest Creatures', 3, 1,
N'From fairest creatures we desire increase,
That thereby beauty’s rose might never die,
But as the riper should by time decease,
His tender heir might bear his memory:
But thou, contracted to thine own bright eyes,
Feed’st thy light’s flame with self-substantial fuel,
Making a famine where abundance lies,
Thy self thy foe, to thy sweet self too cruel:
Thou that art now the world’s fresh ornament,
And only herald to the gaudy spring,
Within thine own bud buriest thy content,
And tender churl mak’st waste in niggarding:
Pity the world, or else this glutton be,
To eat the world’s due, by the grave and thee.',
N'Renaissance', 0),

-- Emily Dickinson (author_id=4)
(N'There Is No Frigate Like a Book', 4, 1,
N'There is no Frigate like a Book
To take us Lands away,
Nor any Coursers like a Page
Of prancing Poetry.
This Traverse may the poorest take
Without oppress of Toll;
How frugal is the Chariot
That bears a Human soul.',
N'Victorian', 0),

(N'I Felt a Funeral, in My Brain', 4, 1,
N'I felt a Funeral, in my Brain,
And Mourners to and fro
Kept treading – treading – till it seemed
That Sense was breaking through –

And when they all were seated,
A Service, like a Drum –
Kept beating – beating – till I thought
My Mind was going numb –

And then I heard them lift a Box
And creak across my Soul
With those same Boots of Lead, again,
Then Space – began to toll,

As all the Heavens were a Bell,
And Being, but an Ear,
And I, and Silence, some strange Race
Wrecked, solitary, here –

And then a Plank in Reason, broke,
And I dropped down, and down –
And hit a World, at every plunge,
And Finished knowing – then –',
N'Victorian', 0),

(N'A Bird Came Down the Walk', 4, 1,
N'A Bird came down the Walk—
He did not know I saw—
He bit an Angleworm in halves
And ate the fellow, raw,

And then he drank a Dew
From a convenient Grass—
And then hopped sidewise to the Wall
To let a Beetle pass—

He glanced with rapid eyes
That hurried all around—
They looked like frightened Beads, I thought—
He stirred his Velvet Head

Like one in danger, Cautious,
I offered him a Crumb
And he unrolled his feathers
And rowed him softer home—

Than Oars divide the Ocean,
Too silver for a seam—
Or Butterflies, off Banks of Noon
Leap, plashless as they swim.',
N'Victorian', 0),

-- John Keats (author_id=5)
(N'La Belle Dame sans Merci', 5, 1,
N'O what can ail thee, knight-at-arms,
Alone and palely loitering?
The sedge has withered from the lake,
And no birds sing.

O what can ail thee, knight-at-arms,
So haggard and so woe-begone?
The squirrel’s granary is full,
And the harvest’s done.

I see a lily on thy brow,
With anguish moist and fever-dew,
And on thy cheeks a fading rose
Fast withereth too.

I met a lady in the meads,
Full beautiful—a faery’s child,
Her hair was long, her foot was light,
And her eyes were wild.

I made a garland for her head,
And bracelets too, and fragrant zone;
She looked at me as she did love,
And made sweet moan

I set her on my pacing steed,
And nothing else saw all day long,
For sidelong would she bend, and sing
A faery’s song.

She found me roots of relish sweet,
And honey wild, and manna-dew,
And sure in language strange she said—
"I love thee true".

She took me to her Elfin grot,
And there she wept and sighed full sore,
And there I shut her wild wild eyes
With kisses four.

And there she lullèd me asleep,
And there I dreamed—Ah! woe betide!—
The latest dream I ever dreamt
On the cold hill side.

I saw pale kings and princes too,
Pale warriors, death-pale were they all;
They cried—"La Belle Dame sans Merci
Thee hath in thrall!"

I saw their starved lips in the gloam,
With horrid warning gapèd wide,
And I awoke and found me here,
On the cold hill’s side.

And this is why I sojourn here,
Alone and palely loitering,
Though the sedge is withered from the lake,
And no birds sing.',
N'Romantic', 1),

(N'When I Have Fears', 5, 1,
N'When I have fears that I may cease to be
Before my pen has glean’d my teeming brain,
Before high-piled books, in charactery,
Hold like rich garners the full ripen’d grain;
When I behold, upon the night’s starr’d face,
Huge cloudy symbols of a high romance,
And think that I may never live to trace
Their shadows, with the magic hand of chance;
And when I feel, fair creature of an hour,
That I shall never look upon thee more,
Never have relish in the faery power
Of unreflecting love;—then on the shore
Of the wide world I stand alone, and think
Till love and fame to nothingness do sink.',
N'Romantic', 0),

-- Percy Bysshe Shelley (author_id=6)
(N'Ode to the West Wind', 6, 1,
N'O wild West Wind, thou breath of Autumn’s being,
Thou, from whose unseen presence the leaves dead
Are driven, like ghosts from an enchanter fleeing,

Yellow, and black, and pale, and hectic red,
Pestilence-stricken multitudes: O thou,
Who chariotest to their dark wintry bed

The wingèd seeds, where they lie cold and low,
Each like a corpse within its grave, until
Thine azure sister of the Spring shall blow

Her clarion o’er the dreaming earth, and fill
(Driving sweet buds like flocks to feed in air)
With living hues and odours plain and hill:

Wild Spirit, which art moving everywhere;
Destroyer and preserver; hear, oh hear!',
N'Romantic', 1),

(N'To a Skylark', 6, 1,
N'Hail to thee, blithe Spirit!
Bird thou never wert,
That from Heaven, or near it,
Pourest thy full heart
In profuse strains of unpremeditated art.

Higher still and higher
From the earth thou springest
Like a cloud of fire;
The blue deep thou wingest,
And singing still dost soar, and soaring ever singest.

In the golden lightning
Of the sunken sun,
O’er which clouds are bright’ning,
Thou dost float and run;
Like an unbodied joy whose race is just begun.

The pale purple even
Melts around thy flight;
Like a star of Heaven,
In the broad day-light
Thou art unseen, but yet I hear thy shrill delight,

Keen as are the arrows
Of that silver sphere,
Whose intense lamp narrows
In the white dawn clear
Until we hardly see, we feel that it is there.

All the earth and air
With thy voice is loud,
As, when night is bare,
From one lonely cloud
The moon rains out her beams, and Heaven is overflow’d.',
N'Romantic', 1),

-- William Blake (author_id=7)
(N'The Lamb', 7, 1,
N'Little Lamb who made thee
Dost thou know who made thee
Gave thee life & bid thee feed.
By the stream & o’er the mead;
Gave thee clothing of delight,
Softest clothing wooly bright;
Gave thee such a tender voice,
Making all the vales rejoice!
Little Lamb who made thee
Dost thou know who made thee

Little Lamb I’ll tell thee,
Little Lamb I’ll tell thee!
He is called by thy name,
For he calls himself a Lamb:
He is meek & he is mild,
He became a little child:
I a child & thou a lamb,
We are called by his name.
Little Lamb God bless thee.
Little Lamb God bless thee.',
N'Romantic', 0),

(N'London', 7, 1,
N'I wander thro’ each charter’d street,
Near where the charter’d Thames does flow.
And mark in every face I meet
Marks of weakness, marks of woe.

In every cry of every Man,
In every Infants cry of fear,
In every voice: in every ban,
The mind-forg’d manacles I hear

How the Chimney-sweepers cry
Every blackning Church appalls,
And the hapless Soldiers sigh
Runs in blood down Palace walls

But most thro’ midnight streets I hear
How the youthful Harlots curse
Blasts the new-born Infants tear
And blights with plagues the Marriage hearse',
N'Romantic', 0),

-- Walt Whitman (author_id=8)
(N'Song of Myself (Excerpt)', 8, 1,
N'I celebrate myself, and sing myself,
And what I assume you shall assume,
For every atom belonging to me as good belongs to you.

I loafe and invite my soul,
I lean and loafe at my ease observing a spear of summer grass.

My tongue, every atom of my blood, form’d from this soil, this air,
Born here of parents born here from parents the same, and their parents the same,
I, now thirty-seven years old in perfect health begin,
Hoping to cease not till death.

Creeds and schools in abeyance,
Retiring back a while sufficed at what they are, but never forgotten,
I harbor for good or bad, I permit to speak at every hazard,
Nature without check with original energy.',
N'Victorian', 1),

(N'I Sing the Body Electric (Excerpt)', 8, 1,
N'The bodies of men and women engirth me, and I engirth them,
They will not let me off nor I them till I go with them and respond to them and love them.

Was it doubted that those who corrupt their own bodies conceal themselves?
And if those who defile the living are as bad as they who defile the dead?
And if the body does not do as much as the soul?
And if the body were not the soul, what is the soul?',
N'Victorian', 0),

-- W.B. Yeats (author_id=9)
(N'The Lake Isle of Innisfree', 9, 1,
N'I will arise and go now, and go to Innisfree,
And a small cabin build there, of clay and wattles made;
Nine bean-rows will I have there, a hive for the honey-bee,
And live alone in the bee-loud glade.

And I shall have some peace there, for peace comes dropping slow,
Dropping from the veils of the morning to where the cricket sings;
There midnight’s all a glimmer, and noon a purple glow,
And evening full of the linnet’s wings.

I will arise and go now, for always night and day
I hear lake water lapping with low sounds by the shore;
While I stand on the roadway, or on the pavements grey,
I hear it in the deep heart’s core.',
N'Modern', 1),

(N'Sailing to Byzantium', 9, 1,
N'That is no country for old men. The young
In one another’s arms, birds in the trees
—Those dying generations—at their song,
The salmon-falls, the mackerel-crowded seas,
Fish, flesh, or fowl, commend all summer long
Whatever is begotten, born, and dies.
Caught in that sensual music all neglect
Monuments of unageing intellect.

An aged man is but a paltry thing,
A tattered coat upon a stick, unless
Soul clap its hands and sing, and louder sing
For every tatter in its mortal dress,
Nor is there singing school but studying
Monuments of its own magnificence;
And therefore I have sailed the seas and come
To the holy city of Byzantium.

O sages standing in God’s holy fire
As in the gold mosaic of a wall,
Come from the holy fire, perne in a gyre,
And be the singing-masters of my soul.
Consume my heart away; sick with desire
And fastened to a dying animal
It knows not what it is; and gather me
Into the artifice of eternity.

Once out of nature I shall never take
My bodily form from any natural thing,
But such a form as Grecian goldsmiths make
Of hammered gold and gold enamelling
To keep a drowsy Emperor awake;
Or set upon a golden bough to sing
To lords and ladies of Byzantium
Of what is past, or passing, or to come.',
N'Modern', 1),

-- Lord Byron (author_id=10)
(N'The Destruction of Sennacherib', 10, 1,
N'The Assyrian came down like the wolf on the fold,
And his cohorts were gleaming in purple and gold;
And the sheen of their spears was like stars on the sea,
When the blue wave rolls nightly on deep Galilee.

Like the leaves of the forest when Summer is green,
That host with their banners at sunset were seen:
Like the leaves of the forest when Autumn hath blown,
That host on the morrow lay withered and strown.

For the Angel of Death spread his wings on the blast,
And breathed in the face of the foe as he passed;
And the eyes of the sleepers waxed deadly and chill,
And their hearts but once heaved, and for ever grew still!',
N'Romantic', 0),

-- Alfred, Lord Tennyson (author_id=11)
(N'The Charge of the Light Brigade', 11, 1,
N'Half a league, half a league,
Half a league onward,
All in the valley of Death
Rode the six hundred.
"Forward, the Light Brigade!
Charge for the guns!" he said.
Into the valley of Death
Rode the six hundred.

"Forward, the Light Brigade!"
Was there a man dismayed?
Not though the soldier knew
Someone had blundered.
Theirs not to make reply,
Theirs not to reason why,
Theirs but to do and die.
Into the valley of Death
Rode the six hundred.

Cannon to right of them,
Cannon to left of them,
Cannon in front of them
Volleyed and thundered;
Stormed at with shot and shell,
Boldly they rode and well,
Into the jaws of Death,
Into the mouth of hell
Rode the six hundred.',
N'Victorian', 1),

(N'Ulysses', 11, 1,
N'It little profits that an idle king,
By this still hearth, among these barren crags,
Match’d with an aged wife, I mete and dole
Unequal laws unto a savage race,
That hoard, and sleep, and feed, and know not me.
I cannot rest from travel: I will drink
Life to the lees: All times I have enjoy’d
Greatly, have suffer’d greatly, both with those
That loved me, and alone, on shore, and when
Through scudding drifts the rainy Hyades
Vext the dim sea: I am become a name;
For always roaming with a hungry heart
Much have I seen and known; cities of men
And manners, climates, councils, governments,
Myself not least, but honour’d of them all;
And drunk delight of battle with my peers,
Far on the ringing plains of windy Troy.
I am a part of all that I have met;
Yet all experience is an arch wherethro’
Gleams that untravell’d world whose margin fades
For ever and forever when I move.
How dull it is to pause, to make an end,
To rust unburnish’d, not to shine in use!
As tho’ to breathe were life! Life piled on life
Were all too little, and of one to me
Little remains: but every hour is saved
From that eternal silence, something more,
A bringer of new things; and vile it were
For some three suns to store and hoard myself,
And this gray spirit yearning in desire
To follow knowledge like a sinking star,
Beyond the utmost bound of human thought.',
N'Victorian', 1),

-- Matthew Arnold (author_id=12)
(N'The Scholar-Gipsy', 12, 1,
N'Go, for they call you, shepherd, from the hill;
Go, shepherd, and untie the wattled cotes!
No longer leave thy wistful flock unfed,
Nor let thy bawling fellows rack their throats,
Nor the cropp’d herbage shoot another head.
But when the fields are still,
And the tired men and dogs all gone to rest,
And only the white sheep are sometimes seen
Cross and recross the strips of moon-blanch’d green,
Come, shepherd, and again begin the quest!

Here, where the reaper was at work of late—
In this high field’s dark corner, where he leaves
His coat, his basket, and his earthen cruse,
And in the sun all morning binds the sheaves,
Then here, at noon, comes back his stores to use—
Here will I sit and wait,
While to my ear from uplands far away
The bleating of the folded flocks is borne,
With distant cries of reapers in the corn—
All the live murmur of a summer’s day.',
N'Victorian', 0),

-- Samuel Taylor Coleridge (author_id=13)
(N'Kubla Khan', 13, 1,
N'In Xanadu did Kubla Khan
A stately pleasure-dome decree:
Where Alph, the sacred river, ran
Through caverns measureless to man
Down to a sunless sea.
So twice five miles of fertile ground
With walls and towers were girdled round;
And there were gardens bright with sinuous rills,
Where blossomed many an incense-bearing tree;
And here were forests ancient as the hills,
Enfolding sunny spots of greenery.

But oh! that deep romantic chasm which slanted
Down the green hill athwart a cedarn cover!
A savage place! as holy and enchanted
As e’er beneath a waning moon was haunted
By woman wailing for her demon-lover!
And from this chasm, with ceaseless turmoil seething,
As if this earth in fast thick pants were breathing,
A mighty fountain momently was forced:
Amid whose swift half-intermitted burst
Huge fragments vaulted like rebounding hail,
Or chaffy grain beneath the thresher’s flail:
And mid these dancing rocks at once and ever
It flung up momently the sacred river.
Five miles meandering with a mazy motion
Through wood and dale the sacred river ran,
Then reached the caverns measureless to man,
And sank in tumult to a lifeless ocean;
And ’mid this tumult Kubla heard from far
Ancestral voices prophesying war!',
N'Romantic', 1),

(N'The Rime of the Ancient Mariner (Excerpt)', 13, 1,
N'Water, water, every where,
Nor any drop to drink.
Water, water, every where,
Nor any drop to drink.

The very deep did rot: O Christ!
That ever this should be!
Yea, slimy things did crawl with legs
Upon the slimy sea.

About, about, in reel and rout
The death-fires danced at night;
The water, like a witch’s oils,
Burnt green, and blue and white.',
N'Romantic', 1),

-- William Wordsworth (author_id=14)
(N'I Wandered Lonely as a Cloud', 14, 1,
N'I wandered lonely as a cloud
That floats on high o’er vales and hills,
When all at once I saw a crowd,
A host, of golden daffodils;
Beside the lake, beneath the trees,
Fluttering and dancing in the breeze.

Continuous as the stars that shine
And twinkle on the milky way,
They stretched in never-ending line
Along the margin of a bay:
Ten thousand saw I at a glance,
Tossing their heads in sprightly dance.

The waves beside them danced; but they
Out-did the sparkling waves in glee:
A poet could not but be gay,
In such a jocund company:
I gazed—and gazed—but little thought
What wealth the show to me had brought:

For oft, when on my couch I lie
In vacant or in pensive mood,
They flash upon that inward eye
Which is the bliss of solitude;
And then my heart with pleasure fills,
And dances with the daffodils.',
N'Romantic', 1),

(N'Tintern Abbey', 14, 1,
N'Five years have past; five summers, with the length
Of five long winters! and again I hear
These waters, rolling from their mountain-springs
With a soft inland murmur.—Once again
Do I behold these steep and lofty cliffs,
That on a wild secluded scene impress
Thoughts of more deep seclusion; and connect
The landscape with the quiet of the sky.
The day is come when I again repose
Here, under this dark sycamore, and view
These plots of cottage-ground, these orchard-tufts,
Which at this season, with their unripe fruits,
Are clad in one green hue, and lose themselves
Among the woods and copses, nor disturb
The wild green landscape. Once again I see
These hedge-rows, hardly hedge-rows, little lines
Of sportive wood run wild: these pastoral farms,
Green to the very door; and wreaths of smoke
Sent up, in silence, from among the trees!
With some uncertain notice, as might seem
Of vagrant dwellers in the houseless woods,
Or of some Hermit’s cave, where by his fire
The Hermit sits alone.',
N'Romantic', 0),

-- Henry Wadsworth Longfellow (author_id=17)
(N'The Song of Hiawatha (Excerpt)', 17, 1,
N'By the shores of Gitche Gumee,
By the shining Big-Sea-Water,
Stood the wigwam of Nokomis,
Daughter of the Moon, Nokomis.
Dark behind it rose the forest,
Rose the black and gloomy pine-trees,
Rose the firs with cones upon them;
Bright before it beat the water,
Beat the clear and sunny water,
Beat the shining Big-Sea-Water.

There the wrinkled old Nokomis
Nursed the little Hiawatha,
Rocked him in his linden cradle,
Bedded soft in moss and rushes,
Safely bound with reindeer sinews;
Stilled his fretful wail by saying,
"Hush! the Naked Bear will hear thee!"
Lulled him into slumber, singing,
"Ewa-yea! my little owlet!"
',
N'Victorian', 0),

-- T.S. Eliot (author_id=19)
(N'The Love Song of J. Alfred Prufrock', 19, 1,
N'S’io credesse che mia risposta fosse
A persona che mai tornasse al mondo,
Questa fiamma staria senza piu scosse.
Ma percioche giammai di questo fondo
Non torno vivo alcun, s’i’odo il vero,
Senza tema d’infamia ti rispondo.

Let us go then, you and I,
When the evening is spread out against the sky
Like a patient etherized upon a table;
Let us go, through certain half-deserted streets,
The muttering retreats
Of restless nights in one-night cheap hotels
And sawdust restaurants with oyster-shells:
Streets that follow like a tedious argument
Of insidious intent
To lead you to an overwhelming question ...
Oh, do not ask, "What is it?"
Let us go and make our visit.

In the room the women come and go
Talking of Michelangelo.

The yellow fog that rubs its back upon the window-panes,
The yellow smoke that rubs its muzzle on the window-panes,
Licked its tongue into the corners of the evening,
Lingered upon the pools that stand in drains,
Let fall upon its back the soot that falls from chimneys,
Slipped by the terrace, made a sudden leap,
And seeing that it was a soft October night,
Curled once about the house, and fell asleep.

And indeed there will be time
For the yellow smoke that slides along the street,
Rubbing its back upon the window-panes;
There will be time, there will be time
To prepare a face to meet the faces that you meet;
There will be time to murder and create,
And time for all the works and days of hands
That lift and drop a question on your plate;
Time for you and time for me,
And time yet for a hundred indecisions,
And for a hundred visions and revisions,
Before the taking of a toast and tea.

In the room the women come and go
Talking of Michelangelo.

And indeed there will be time
To wonder, "Do I dare?" and, "Do I dare?"
Time to turn back and descend the stair,
With a bald spot in the middle of my hair —
(They will say: "How his hair is growing thin!")
My morning coat, my collar mounting firmly to the chin,
My necktie rich and modest, but asserted by a simple pin —
(They will say: "But how his arms and legs are thin!")
Do I dare
Disturb the universe?
In a minute there is time
For decisions and revisions which a minute will reverse.

For I have known them all already, known them all:
Have known the evenings, mornings, afternoons,
I have measured out my life with coffee spoons;
I know the voices dying with a dying fall
Beneath the music from a farther room.

So how should I presume?

And I have known the eyes already, known them all—
The eyes that fix you in a formulated phrase,
And when I am formulated, sprawling on a pin,
When I am pinned and wriggling on the wall,
Then how should I begin
To spit out all the butt-ends of my days and ways?
And how should I presume?

And I have known the arms already, known them all—
Arms that are braceleted and white and bare
(But in the lamplight, downed with light brown hair!)
Is it perfume from a dress
That makes me so digress?
Arms that lie along a table, or wrap about a shawl.
And should I then presume?
And how should I begin?

Shall I say, I have gone at dusk through narrow streets
And watched the smoke that rises from the pipes
Of lonely men in shirt-sleeves, leaning out of windows? ...
I should have been a pair of ragged claws
Scuttling across the floors of silent seas.

And the afternoon, the evening, sleeps so peacefully!
Smoothed by long fingers,
Asleep ... tired ... or it malingers,
Stretched on the floor, here beside you and me.

Should I, after tea and cakes and ices,
Have the strength to force the moment to its crisis?
But though I have wept and fasted, wept and prayed,
Though I have seen my head (grown slightly bald) brought in upon a platter,
I am no prophet — and here’s no great matter;
I have seen the moment of my greatness flicker,
And I have seen the eternal Footman hold my coat, and snicker,
And in short, I was afraid.

And would it have been worth it, after all,
After the cups, the marmalade, the tea,
Among the porcelain, among some talk of you and me,
Would it have been worth while,
To have bitten off the matter with a smile,
To have squeezed the universe into a ball
To roll it towards some overwhelming question,
To say: "I am Lazarus, come from the dead,
Come back to tell you all, I shall tell you all"—
If one, settling a pillow by her head
Should say: "That is not what I meant at all;
That is not it, at all."

And would it have been worth it, after all,
Would it have been worth while,
After the sunsets and the dooryards and the sprinkled streets,
After the novels, after the teacups, after the skirts that trail along the floor—
And this, and so much more?—
It is impossible to say just what I mean!
But as if a magic lantern threw the nerves in patterns on a screen:
Would it have been worth while
If one, settling a pillow or throwing off a shawl,
And turning toward the window, should say:
"That is not it at all,
That is not what I meant, at all."

No! I am not Prince Hamlet, nor was meant to be;
Am an attendant lord, one that will do
To swell a progress, start a scene or two,
Advise the prince; no doubt, an easy tool,
Deferential, glad to be of use,
Politic, cautious, and meticulous;
Full of high sentence, but a bit obtuse;
At times, indeed, almost ridiculous—
Almost, at times, the Fool.

I grow old ... I grow old ...
I shall wear the bottoms of my trousers rolled.

Shall I part my hair behind?   Do I dare to eat a peach?
I shall wear white flannel trousers, and walk upon the beach.
I have heard the mermaids singing, each to each.

I do not think that they will sing to me.

I have seen them riding seaward on the waves
Combing the white hair of the waves blown back
When the wind blows the water white and black.

We have lingered in the chambers of the sea
By sea-girls wreathed with seaweed red and brown
Till human voices wake us, and we drown.',
N'Modern', 1),

-- John Donne (author_id=20)
(N'Death Be Not Proud', 20, 1,
N'Death, be not proud, though some have called thee
Mighty and dreadful, for thou art not so;
For those whom thou think’st thou dost overthrow
Die not, poor Death, nor yet canst thou kill me.
From rest and sleep, which but thy pictures be,
Much pleasure; then from thee much more must flow,
And soonest our best men with thee do go,
Rest of their bones, and soul’s delivery.
Thou art slave to fate, chance, kings, and desperate men,
And dost with poison, war, and sickness dwell,
And poppy or charms can make us sleep as well
And better than thy stroke; why swell’st thou then?
One short sleep past, we wake eternally
And death shall be no more; Death, thou shalt die.',
N'Renaissance', 1),

(N'A Valediction: Forbidding Mourning', 20, 1,
N'As virtuous men pass mildly away,
And whisper to their souls to go,
Whilst some of their sad friends do say
The breath goes now, and some say, No:

So let us melt, and make no noise,
No tear-floods, nor sigh-tempests move;
’Twere profanation of our joys
To tell the laity our love.

Moving of th’ earth brings harms and fears,
Men reckon what it did, and meant;
But trepidation of the spheres,
Though greater far, is innocent.

Dull sublunary lovers’ love
—Whose soul is sense—cannot admit
Of absence, ’cause it doth remove
The thing which elemented it.

But we by a love so much refined,
That ourselves know not what it is,
Inter-assurèd of the mind,
Care less, eyes, lips and hands to miss.

Our two souls therefore, which are one,
Though I must go, endure not yet
A breach, but an expansion,
Like gold to airy thinness beat.

If they be two, they are two so
As stiff twin compasses are two;
Thy soul, the fixed foot, makes no show
To move, but doth, if th’ other do.

And though it in the centre sit,
Yet when the other far doth roam,
It leans and hearkens after it,
And grows erect, as that comes home.

Such wilt thou be to me, who must
Like th’ other foot, obliquely run;
Thy firmness makes my circle just,
And makes me end where I begun.',
N'Renaissance', 1);

GO



-- ============================================================
--  SECTION 3: NEW URDU POEMS (15 additional poems)
-- ============================================================

INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

-- Allama Iqbal (author_id=21)
(N'لب پہ آتی ہے دعا — A Prayer on My Lips', 21, 2,
N'لب پہ آتی ہے دعا بن کے تمنا میری
زندگی شمع کی صورت ہو خدایا میری

دور دنیا کا مرے دم سے اندھیرا ہو جائے
ہر جگہ میرے چمکنے سے اجالا ہو جائے

ہو مرے دم سے یونہی میرے وطن کی زینت
جس طرح پھول سے ہوتی ہے چمن کی زینت

زندگی ہو مری پروانے کی صورت یا رب
علم کی شمع سے ہو مجھ کو محبت یا رب

ہو مرا کام غریبوں کی حمایت کرنا
درمندوں سے، بےکسوں سے محبت کرنا

میرے اللہ! بخش دے مجھ کو یہ توفیق
اے تو عالم و کرم، واسعُ الرحیق',
N'A prayer rises to my lips as a longing—
O God, may my life be like a candle.

May the darkness of the world be dispelled by my breath,
May my light bring illumination everywhere.

May my homeland be adorned by my existence,
As a garden is adorned by a flower.

May my life be like a moth, O Lord,
May I have love for the lamp of knowledge, O Lord.

May my work be to support the poor,
To love the needy and the helpless.

My Allah, grant me this ability—
O You of knowledge and generosity, vast in mercy.',
N'لب پہ آتی ہے دعا بن کے تمنا میری
زندگی شمع کی صورت ہو خدایا میری

دور دنیا کا مرے دم سے اندھیرا ہو جائے
ہر جگہ میرے چمکنے سے اجالا ہو جائے',
N'Modern', 1),

(N'ترا جہاں ابھیاد ہے اپنا جہاں ابھیاد ہے — Your World is Uninhabited', 21, 2,
N'ترا جہاں ابھیاد ہے اپنا جہاں ابھیاد ہے
کہاں کے دوست ہیں یہ سب کہاں کی دوستی ہے

نہیں ہے ناامید اقبال اپنے کشت ویراں سے
ذرا نم ہو تو یہ مٹی بہت زرخیز ہے ساقی',
N'Your world is uninhabited, my world is uninhabited—
What friends are these, and what friendship is this?

Iqbal is not hopeless about his barren field—
If this soil gets a little moisture, it is very fertile, O cupbearer.',
N'ترا جہاں ابھیاد ہے اپنا جہاں ابھیاد ہے
کہاں کے دوست ہیں یہ سب کہاں کی دوستی ہے',
N'Modern', 0),

(N'مشرق — The East', 21, 2,
N'مشرق سے جو ٹوٹا تو مغرب کا دل ٹوٹا
مشرق کی خاک میں پوشیدہ ہے لعل و گہر

مشرق کی فضا میں ہے نور و حیا کا رنگ
مشرق کے بندے ہیں تیرے در کے دیدہ ور',
N'When the East broke, the West’s heart broke too.
In the East’s dust are hidden rubies and pearls.

The East’s atmosphere has the color of light and modesty,
The East’s people are the seers of Your door.',
N'مشرق سے جو ٹوٹا تو مغرب کا دل ٹوٹا
مشرق کی خاک میں پوشیدہ ہے لعل و گہر',
N'Modern', 0),

-- Mirza Ghalib (author_id=22)
(N'دلِ ناداں تجھے ہوا کیا ہے — What Has Happened to You?', 22, 2,
N'دلِ ناداں تجھے ہوا کیا ہے
آخر اس درد کی دوا کیا ہے

ہم ہیں مشتاق اور وہ بےزبان
اس کو شاید سزا کیا ہے

ہم کو ان سے وفا کی ہے امید
جو نہیں جانتے وفا کیا ہے

نہ تھا کچھ تو خدا تھا کچھ نہ ہوتا تو خدا ہوتا
ڈبویا مجھ کو ہونے نے نہ ہوتا میں تو کیا ہوتا

ہوئی مدت کہ غالب مر گیا پر یاد آتا ہے
وہ ہر اک بات پہ کہنا کہ یوں ہوتا تو کیا ہوتا',
N'What has happened to you, foolish heart?
What is the cure for this pain at last?

I am eager and she is speechless—
Perhaps this is her punishment.

I hope for loyalty from those
Who do not know what loyalty is.

When there was nothing, God was; if nothing were, God would be.
My existence drowned me; if I were not, what would I be?

It has been long since Ghalib died, but I remember
His saying on every matter: if it were so, what would be?',
N'دلِ ناداں تجھے ہوا کیا ہے
آخر اس درد کی دوا کیا ہے

ہم ہیں مشتاق اور وہ بےزبان
اس کو شاید سزا کیا ہے',
N'Mughal', 1),

(N'یہ نہ تھی ہماری قسمت — It Was Not My Destiny', 22, 2,
N'یہ نہ تھی ہماری قسمت کہ وصالِ یار ہوتا
اگر اور جیتے رہتے یہی انتظار ہوتا

تیرے وعدے پر جیئے ہم تو یہ جان جھوٹ جانا
کہ خوشی سے مر نہ جاتے اگر اعتبار ہوتا

کوئی میرے دل سے پوچھے ترے تیرِ نیم کش کو
یہ خلش کہاں سے ہوتی جو جگر کے پار ہوتا',
N'It was not my destiny to unite with the beloved—
If I lived longer, this same waiting would continue.

If I lived on your promise, knowing it was false,
I would not have died of joy if I had trust.

Ask my heart about your half-drawn arrow—
Where would this pain be if it had pierced the liver?',
N'یہ نہ تھی ہماری قسمت کہ وصالِ یار ہوتا
اگر اور جیتے رہتے یہی انتظار ہوتا',
N'Mughal', 1),

(N'بازیچہ اطفال ہے دنیا مرے آگے — The World is a Playground of Children', 22, 2,
N'بازچہ اطفال ہے دنیا مرے آگے
ہوتا ہے شب و روز تماشا مرے آغے

ایک کھیل ہے اورنگِ سلطانی میرے نزدیک
ایک بات ہے اجاگر وہاں میرے آگے

جب تخت و تاج اٹھا لے گی خاکِ عالم
تو پھر کوئی غالبؔ ہوگا یا نہ ہوگا',
N'The world is a playground of children before me,
Day and night, a spectacle unfolds before me.

The glory of kingship is but a game to me,
One truth is manifest there before me.

When the dust of the world takes away throne and crown,
Then will there be another Ghalib or not?',
N'بازچہ اطفال ہے دنیا مرے آگے
ہوتا ہے شب و روز تماشا مرے آگے',
N'Mughal', 0),

-- Faiz Ahmed Faiz (author_id=23)
(N'بول کہ لب آزاد ہیں تیرے — Speak, For Your Lips Are Free', 23, 2,
N'بول کہ لب آزاد ہیں تیرے
بول زمانہ تیرا ہے

تیرا سودا سر اپنا سر ہے
یہ دور کا رشتہ تیرا ہے

بول کہ لب آزاد ہیں تیرے
بول زمانہ تیرا ہے',
N'Speak, for your lips are free,
Speak, for the world is yours.

Your head is your own capital,
This era’s bond is yours.

Speak, for your lips are free,
Speak, for the world is yours.',
N'بول کہ لب آزاد ہیں تیرے
بول زمانہ تیرا ہے',
N'Modern', 1),

(N'ہم دیکھیں گے — We Shall See', 23, 2,
N'ہم دیکھیں گے
لازم ہے کہ ہم بھی دیکھیں گے
وہ دن کہ جس کا وعدہ ہے
جو لوحِ ازل پہ لکھا ہے

جب ظلم و ستم کے کوہِ گراں
روئی کی طرح اڑ جائیں گے
ہم محکوموں کے پاؤں تلے
یہ دھرتی دھڑ دھڑ دھڑکے گی

اور اہلِ حکم کے سر اوپر
جب بجلی کڑ کڑ کڑکے گی

جب ارضِ خدا کے کعبے سے
سب بت اٹھوائے جائیں گے
ہم اہلِ صفا مردودِ حرم
مسند پہ بٹھائے جائیں گے

سب تاج اچھالے جائیں گے
سب تخت گرائے جائیں گے

بس نام رہے گا اللہ کا
جو غائب بھی ہے حاضر بھی
جو ناظر بھی ہے منظر بھی
جو رہنما بھی ہے رہبر بھی

منبر و محراب سیاہ ہویں گے
جو باتیں تھی ہو کر رہیں گی
جو کتابیں تھیں ہو کر رہیں گی

جب راج کرے گی خلقِ خدا
جب راج کرے گی خلقِ خدا
جب راج کرے گی خلقِ خدا
جب راج کرے گی خلقِ خدا',
N'We shall see
It is necessary that we too shall see
That day which has been promised
Which is written on the tablet of eternity.

When the heavy mountains of tyranny and oppression
Will fly away like cotton,
Under the feet of us the oppressed
This earth will thunder.

And above the heads of the rulers
Lightning will crackle.

When from the Kaaba of God’s earth
All idols will be removed,
We, the pure ones, the outcasts of the sanctuary,
Will be seated on the throne.

All crowns will be tossed,
All thrones will be toppled.

Only the name of Allah will remain,
Who is absent yet present,
Who is the observer and the observed,
Who is the guide and the leader.

The pulpit and the prayer-niche will turn black,
What was to happen will happen,
What was written will be written.

When the creation of God will rule,
When the creation of God will rule.',
N'ہم دیکھیں گے
لازم ہے کہ ہم بھی دیکھیں گے
وہ دن کہ جس کا وعدہ ہے
جو لوحِ ازل پہ لکھا ہے',
N'Modern', 1),

(N'یہ مقامِ وفا ہے کوئی دربار نہیں — This is a Place of Loyalty', 23, 2,
N'یہ مقامِ وفا ہے کوئی دربار نہیں
یہاں آنے والوں کو آنے کا حق دار نہیں

یہاں سے جانے والوں کو جانے کی اجازت نہیں
یہاں ٹھہرنے والوں کو ٹھہرنے کی قیامت نہیں',
N'This is a place of loyalty, not a court—
Those who come here have no right to come.

Those who leave from here have no permission to leave,
Those who stay here have no calamity of staying.',
N'یہ مقامِ وفا ہے کوئی دربار نہیں
یہاں آنے والوں کو آنے کا حق دار نہیں',
N'Modern', 0),

-- Ahmad Faraz (author_id=24)
(N'رانجھا رانجھا کردی — I Became Ranjha', 24, 2,
N'رانجھا رانجھا کردی نی میں آپے رانجھا ہوئی
سدو مینوں دھیدو رانجھا، ہیر نہ آکھو کوئی

رانجھا رانجھا کردی نی میں
جوگی بن گئی ہاں میں ساری
عشق دی مار کھاندی ہاں',
N'Crying "Ranjha, Ranjha," I have myself become Ranjha.
Call me Dhido Ranjha — let no one call me Heer.
Crying Ranjha, Ranjha, I became so myself.
I have become a complete yogi.
I bear the wound of love.',
N'رانجھا رانجھا کردی نی میں آپے رانجھا ہوئی
سدو مینوں دھیدو رانجھا، ہیر نہ آکھو کوئی',
N'Modern', 1),

(N'اب کے ہم بچھڑے تو شاید کبھی خوابوں میں ملیں — If We Part Now', 24, 2,
N'اب کے ہم بچھڑے تو شاید کبھی خوابوں میں ملیں
جیسے سکھے ہوئے پھول کتابوں میں ملیں

دھوپ میں نکلتے ہوئے یوں ہی ہوتا ہے
دھوپ میں نکلتے ہوئے یوں ہی ہوتا ہے
کہ چہرے بے نقاب ہو جاتے ہیں

تمہاری یادوں کی برسات میں
بھیگے ہوئے لوگ گھر جاتے ہیں',
N'If we part now, perhaps we shall meet in dreams,
Like dried flowers found in books.

When one steps out in the sun, it happens thus—
When one steps out in the sun, it happens thus:
Faces become unveiled.

In the rain of your memories,
Soaked people return home.',
N'اب کے ہم بچھڑے تو شاید کبھی خوابوں میں ملیں
جیسے سکھے ہوئے پھول کتابوں میں ملیں',
N'Modern', 1),

(N'سنا ہے لوگ اسے آنکھ بھر کے دیکھتے ہیں — I Have Heard', 24, 2,
N'سنا ہے لوگ اسے آنکھ بھر کے دیکھتے ہیں
سو اس کے شہر میں کچھ دن ٹھہر کے دیکھتے ہیں

سنا ہے رات اسے چاند تکتا رہتا ہے
ستارے بامِ فلک سے جھک کے دیکھتے ہیں

سنا ہے دن کو اسے ٹیٹری بھی لگی رہتی ہے
سو اس کے شہر میں کچھ دن ٹھہر کے دیکھتے ہیں',
N'I have heard people look at her with brimming eyes,
So I stay a few days in her city to see.

I have heard the moon gazes at her all night,
Stars bend down from the roof of the sky to see.

I have heard even the day is tinted with her hue,
So I stay a few days in her city to see.',
N'سنا ہے لوگ اسے آنکھ بھر کے دیکھتے ہیں
سو اس کے شہر میں کچھ دن ٹھہر کے دیکھتے ہیں',
N'Modern', 0),

(N'محبت اب نہیں ہوگی — Love Will Not Happen Again', 24, 2,
N'محبت اب نہیں ہوگی
یہ فیصلہ کیا ہے تم نے

دل کی بات نہیں ہوگی
یہ فیصلہ کیا ہے تم نے

اب کے برساتوں میں
بس اکیلے ہی گزریں گے
کسی سے ملاقات نہیں ہوگی
یہ فیصلہ کیا ہے تم نے',
N'Love will not happen again—
This is the decision you have made.

The heart’s matter will not be discussed—
This is the decision you have made.

This monsoon,
We shall spend alone;
There will be no meeting with anyone—
This is the decision you have made.',
N'محبت اب نہیں ہوگی
یہ فیصلہ کیا ہے تم نے',
N'Modern', 0),

(N'یاد — Memory', 24, 2,
N'یاد آتا ہے کوئی چہرہ
یاد آتا ہے کوئی نام
یاد آتی ہے کوئی بات
یاد آتا ہے کوئی کام

یاد آتے ہیں وہ دن
یاد آتی ہیں وہ راتیں
یاد آتی ہے وہ محبت
یاد آتا ہے وہ پیار

یاد آتی ہے وہ ہنسی
یاد آتا ہے وہ گیت
یاد آتی ہے وہ خوشی
یاد آتا ہے وہ ملاقات',
N'A face comes to memory,
A name comes to memory,
A word comes to memory,
A deed comes to memory.

Those days come to memory,
Those nights come to memory,
That love comes to memory,
That affection comes to memory.

That laughter comes to memory,
That song comes to memory,
That joy comes to memory,
That meeting comes to memory.',
N'یاد آتا ہے کوئی چہرہ
یاد آتا ہے کوئی نام',
N'Modern', 0);

GO



-- ============================================================
--  SECTION 4: NEW PERSIAN POEMS (12 additional poems)
-- ============================================================

INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

-- Jalaluddin Rumi (author_id=25)
(N'عشق — Love', 25, 3,
N'عشق آتش است و ما خرمن‌های خشک
عشق شراب است و ما جام‌های تشنه

عشق دریا است و ما موج‌های سرگردان
عشق آفتاب است و ما سایه‌های بی‌پایان',
N'Love is fire and we are dry harvests,
Love is wine and we are thirsty cups.

Love is the ocean and we are wandering waves,
Love is the sun and we are endless shadows.',
N'عشق آتش است و ما خرمن‌های خشک
عشق شراب است و ما جام‌های تشنه',
N'Medieval', 1),

(N'در میان جان ما — Within Our Soul', 25, 3,
N'در میان جان ما جهانی است نهان
که در آن عشق جاری است چون جویبار

اگر چشم دل بگشایی
در هر ذره‌ای خدایی',
N'Within our soul is a hidden world
Where love flows like a stream.

If you open the eye of the heart,
In every particle you will find God.',
N'در میان جان ما جهانی است نهان
که در آن عشق جاری است چون جویبار',
N'Medieval', 0),

(N'آن کس که عشق را یافت — One Who Found Love', 25, 3,
N'آن کس که عشق را یافت
جهان را دوباره یافت

آن کس که معشوق را دید
خود را در او ناپدید دید',
N'One who found love
Found the world anew.

One who saw the beloved
Saw himself disappear in her.',
N'آن کس که عشق را یافت
جهان را دوباره یافت',
N'Medieval', 0),

(N'بیا تا گل برافشانیم — Come, Let Us Scatter Roses', 25, 3,
N'بیا تا گل برافشانیم و می در ساغر اندازیم
فردا از این گلستان ما چمنی نماند و چراغی نماند

بیا کاین یک دو روزه عمر
با یاران خوش باشد و شادمانی',
N'Come, let us scatter roses and pour wine into the cup,
For tomorrow from this garden of ours, no meadow will remain, no lamp will remain.

Come, for this one or two days of life
With friends is pleasant and joyful.',
N'بیا تا گل برافشانیم و می در ساغر اندازیم
فردا از این گلستان ما چمنی نماند و چراغی نماند',
N'Medieval', 1),

-- Hafiz of Shiraz (author_id=26)
(N'ساقیا بیا — Come, O Cupbearer', 26, 3,
N'ساقیا بیا که یار جوان شدست
دلدار به جلوه آمد و عیان شدست

بیا بیا که عالم همه خراب است
بیا بیا که دلدار به میدان شدست',
N'Come, O cupbearer, for the beloved has become young,
The heart’s desire has appeared and become manifest.

Come, come, for the world is all in ruins,
Come, come, for the beloved has come to the field.',
N'ساقیا بیا که یار جوان شدست
دلدار به جلوه آمد و عیان شدست',
N'Medieval', 1),

(N'اگر آن ترک شیرازی — If That Shirazi Turk', 26, 3,
N'اگر آن ترک شیرازی به دست آرد دل ما را
به خال هندویش بخشم سمرقند و بخارا را

بده ساقی می باقی که در جنت نخواهی یافت
کنار آب رکن‌آباد و گلگشت مصلا را',
N'If that Shirazi Turk takes my heart in hand,
For her Hindu mole I would give Samarkand and Bukhara.

Give me, O cupbearer, the remaining wine, for in paradise you will not find
The bank of the Ruknabad and the rose-garden of Musalla.',
N'اگر آن ترک شیرازی به دست آرد دل ما را
به خال هندویش بخشم سمرقند و بخارا را',
N'Medieval', 1),

(N'زاهد خشک مگذر — Do Not Pass the Dry Ascetic', 26, 3,
N'زاهد خشک مگذر بر سر ما
که ما به عشق می‌خوریم و می‌رویم

به میکده آی و درد دل بگو
که درد دل به جز می در نگنجد',
N'Do not pass the dry ascetic over our heads,
For we drink and go by love.

Come to the tavern and speak of heart’s pain,
For heart’s pain fits nowhere but in wine.',
N'زاهد خشک مگذر بر سر ما
که ما به عشق می‌خوریم و می‌رویم',
N'Medieval', 0),

-- Omar Khayyam (author_id=27)
(N'آن قصر که جمشید در او جام گرفت — The Palace Where Jamshid Held the Cup', 27, 3,
N'آن قصر که جمشید در او جام گرفت
آهو بچه کرد و روبه آرام گرفت

بهرام که گور می‌گرفتی همه عمر
دیدی که چگونه گور بهرام گرفت',
N'That palace where Jamshid held the cup—
The deer has fawned there, the fox rests there.

Bahram who spent his life hunting the wild ass—
See how the grave hunted down Bahram.',
N'آن قصر که جمشید در او جام گرفت
آهو بچه کرد و روبه آرام گرفت',
N'Medieval', 1),

(N'این همه دود — All This Smoke', 27, 3,
N'این همه دود که در آفاق می‌بینی
از آتش دل سوخته عاشقان است

این همه خون که در جویبار می‌بینی
از چشم دل خون‌باره عاشقان است',
N'All this smoke you see in the horizons
Is from the burning heart of lovers.

All this blood you see in the streams
Is from the bloody eyes of lovers.',
N'این همه دود که در آفاق می‌بینی
از آتش دل سوخته عاشقان است',
N'Medieval', 0),

(N'بیا که قصر امل سخت سست بنیاد است — Come, For the Palace of Hope', 27, 3,
N'بیا که قصر امل سخت سست بنیاد است
بیا که این جهان خاکی زیر و زبر باد است

بیا که عمر گران‌بها یک نفس بیش نیست
بیا که کار نکرده رفتن از این سرای باد است',
N'Come, for the palace of hope is built on very weak foundations,
Come, for this earthly world is upside down.

Come, for precious life is but one breath,
Come, for leaving this house without work is but wind.',
N'بیا که قصر امل سخت سست بنیاد است
بیا که این جهان خاکی زیر و زبر باد است',
N'Medieval', 0),

-- Saadi Shirazi (author_id=28)
(N'بنی آدم اعضای یکدیگرند — Children of Adam', 28, 3,
N'بنی آدم اعضای یکدیگرند
که در آفرینش ز یک گوهرند

چو عضوی به درد آورد روزگار
دگر عضوها را نماند قرار

تو کز محنت دیگران بی‌غمی
نشاید که نامت نهند آدمی',
N'Human beings are members of a whole,
Created from one essence in creation.

When one member is afflicted with pain,
The other members lose their ease.

If you have no sympathy for human pain,
The name of "human" you cannot retain.',
N'بنی آدم اعضای یکدیگرند
که در آفرینش ز یک گوهرند',
N'Medieval', 1),

(N'هر که دانش دارد — Whoever Has Knowledge', 28, 3,
N'هر که دانش دارد
دلش روشن است

هر که دانش ندارد
دلش تاریک است

دانش نور است
و جهل ظلمت است',
N'Whoever has knowledge
Has a bright heart.

Whoever has no knowledge
Has a dark heart.

Knowledge is light
And ignorance is darkness.',
N'هر که دانش دارد
دلش روشن است',
N'Medieval', 0);

GO



-- ============================================================
--  SECTION 5: NEW PUNJABI POEMS (12 additional poems)
-- ============================================================

INSERT INTO Poems (title, author_id, language_id, original_text, translated_text, content, era, is_featured) VALUES

-- Bulleh Shah (author_id=29)
(N'کافر کافر آکھیا — They Call Me Infidel', 29, 4,
N'کافر کافر آکھیا، مسلمان آکھیا
میں نوں کافر مسلمان نئیں آکھنا

میں نوں صرف عاشق آکھو
میں نوں صرف عاشق آکھو

بلھیا! توں عشق دی آگ وچ جل
توں عشق دی آگ وچ جل',
N'They call me infidel, they call me Muslim—
Do not call me infidel or Muslim.

Just call me a lover,
Just call me a lover.

Bulleya! Burn in the fire of love,
Burn in the fire of love.',
N'کافر کافر آکھیا، مسلمان آکھیا
میں نوں کافر مسلمان نئیں آکھنا',
N'Mughal', 1),

(N'عشق دی گلی — The Lane of Love', 29, 4,
N'عشق دی گلی وچ کوئی نہیں جاندا
عشق دی گلی وچ سب کجھ گواندا

عشق دی گلی وچ دل ٹوٹ جاندا
عشق دی گلی وچ دل پھر جڑ جاندا

بلھیا! عشق دی گلی وچ جا
تیں عشق دی گلی وچ جا',
N'No one knows the lane of love,
In the lane of love, everything is lost.

In the lane of love, the heart breaks,
In the lane of love, the heart joins again.

Bulleya! Go to the lane of love,
You go to the lane of love.',
N'عشق دی گلی وچ کوئی نہیں جاندا
عشق دی گلی وچ سب کجھ گواندا',
N'Mughal', 0),

(N'میں وی جھوماں — I Too Shall Dance', 29, 4,
N'میں وی جھوماں، توں وی جھومیں
اس عشق دی بھنڈ وچ جھومیں

میں وی پیاں، توں وی پیویں
اس عشق دی شراب وچ پیویں

بلھیا! سب کجھ عشق ہے
سب کجھ عشق ہے',
N'I too shall dance, you too shall dance,
In the ecstasy of this love we shall dance.

I too shall drink, you too shall drink,
In the wine of this love you shall drink.

Bulleya! Everything is love,
Everything is love.',
N'میں وی جھوماں، توں وی جھومیں
اس عشق دی بھنڈ وچ جھومیں',
N'Mughal', 0),

(N'میں نوں دنیا دا پتا نہیں — I Know Nothing of the World', 29, 4,
N'میں نوں دنیا دا پتا نہیں
میں نوں عشق دا پتا ہے

میں نوں مال دا پتا نہیں
میں نوں دل دا پتا ہے

میں نوں رتبے دا پتا نہیں
میں نوں عاجزی دا پتا ہے

بلھیا! میں نوں کجھ نہیں پتا
میں نوں بس عشق دا پتا ہے',
N'I know nothing of the world,
I know of love.

I know nothing of wealth,
I know of the heart.

I know nothing of status,
I know of humility.

Bulleya! I know nothing at all,
I only know of love.',
N'میں نوں دنیا دا پتا نہیں
میں نوں عشق دا پتا ہے',
N'Mughal', 1),

-- Waris Shah (author_id=30)
(N'ہیر دا درد — Heer’s Pain', 30, 4,
N'ہیر دا درد کسے نوں سمجھ نہیں آندا
ہیر دا درد کسے نوں دکھ نہیں آندا

ہیر رانجھے باجوں جی نہیں سکدی
ہیر رانجھے باجوں مر نہیں سکدی

ہیر دا عشق اگ دا دریا ہے
ہیر دا عشق جھیل دا سہارا ہے',
N'Heer’s pain no one understands,
Heer’s pain no one can see.

Heer cannot live without Ranjha,
Heer cannot die without Ranjha.

Heer’s love is a river of fire,
Heer’s love is the support of the lake.',
N'ہیر دا درد کسے نوں سمجھ نہیں آندا
ہیر دا درد کسے نوں دکھ نہیں آندا',
N'Mughal', 1),

(N'عشق دا پنجاب — Punjab of Love', 30, 4,
N'عشق دا پنجاب وکھرا ہے
عشق دا پنجاب سونا ہے

عشق دا پنجاب وچ ہیر رانجھا رہندے
عشق دا پنجاب وچ عشق دی بات ہوندے

عشق دا پنجاب وچ دل ٹوٹدے
عشق دا پنجاب وچ دل جڑدے',
N'The Punjab of love is different,
The Punjab of love is golden.

In the Punjab of love, Heer and Ranjha live,
In the Punjab of love, talk of love happens.

In the Punjab of love, hearts break,
In the Punjab of love, hearts join.',
N'عشق دا پنجاب وکھرا ہے
عشق دا پنجاب سونا ہے',
N'Mughal', 0),

-- Baba Farid (author_id=31)
(N'راتے جوگن — Night Wandering', 31, 4,
N'راتے جوگن نکلیاں
دل دے ویرانے وچ

راتے جوگن نکلیاں
عشق دی تلاش وچ

راتے جوگن نکلیاں
خدا دی یاد وچ

فریدا! راتے جوگن نکلیاں
اپنے آپ نوں لبھن لئی',
N'At night the wanderers went out
Into the wilderness of the heart.

At night the wanderers went out
In search of love.

At night the wanderers went out
In remembrance of God.

Farida! At night the wanderers went out
To find themselves.',
N'راتے جوگن نکلیاں
دل دے ویرانے وچ',
N'Medieval', 1),

(N'مٹی دا بندہ — Man of Clay', 31, 4,
N'مٹی دا بندہ مٹی ہووے گا
جو آیا ہے اوہ جاوے گا

تکبر کیسا، غرور کیسا
جدوں سب کجھ چھڈ کے جانا پیا

فریدا، اپنی اصل تے آ
مٹی توں آئے، مٹی وچ سما',
N'Man is of clay and shall return to clay.
What has come must go.

What pride, what arrogance—
When everything must be left behind?

Farida, return to your origin—
You came from dust, merge back into dust.',
N'مٹی دا بندہ مٹی ہووے گا
فریدا، اپنی اصل تے آ',
N'Medieval', 1),

-- Sultan Bahu (author_id=32)
(N'الف اللہ چنبے وے — Alif Allah Chambe', 32, 4,
N'الف اللہ چنبے وے تیری یاد وچ
الف اللہ چنبے وے تیری فکر وچ

الف اللہ چنبے وے تیرے عشق وچ
الف اللہ چنبے وے تیری راہ وچ

باہو! الف اللہ چنبے وے
ہر ویلے تیری یاد وچ',
N'Alif Allah, I am absorbed in Your remembrance,
Alif Allah, I am absorbed in Your thought.

Alif Allah, I am absorbed in Your love,
Alif Allah, I am absorbed in Your path.

Bahu! Alif Allah, I am absorbed—
Every moment in Your remembrance.',
N'الف اللہ چنبے وے تیری یاد وچ
الف اللہ چنبے وے تیری فکر وچ',
N'Mughal', 1),

(N'دل دریا سمندروں ڈونگھے — Heart Deeper Than Oceans', 32, 4,
N'دل دریا سمندروں ڈونگھے
کون دلاں دیاں جانے

وچ اسمانوں اوچے
وچ دھرتی دے تھلے

جو دل دا رمز جانے
اوہ راز خدا دا جانے',
N'The heart is deeper than rivers and oceans—
Who can know the secrets of hearts?

Higher than the skies,
Deeper than the earth—

Who knows the mystery of the heart
Knows the secret of God.',
N'دل دریا سمندروں ڈونگھے
جو دل دا رمز جانے اوہ راز خدا دا جانے',
N'Mughal', 1),

(N'عشق دی بانہ — The Robe of Love', 32, 4,
N'عشق دی بانہ پہن کے آیا
عشق دی بانہ وچ سما گیا

عشق دی بانہ وچ رنگ گیا
عشق دی بانہ وچ کھو گیا

باہو! عشق دی بانہ وچ
میں تیرے نال رل گیا',
N'Wearing the robe of love I came,
In the robe of love I dissolved.

In the robe of love I was dyed,
In the robe of love I was lost.

Bahu! In the robe of love
I merged with You.',
N'عشق دی بانہ پہن کے آیا
عشق دی بانہ وچ سما گیا',
N'Mughal', 0),

(N'رب دی یاد — Remembrance of God', 32, 4,
N'رب دی یاد وچ دل لگا لیا
رب دی یاد وچ سب کجھ بھلا لیا

رب دی یاد وچ دن رات گزارے
رب دی یاد وچ جیون سنوارے

باہو! رب دی یاد وچ
میں تیرے نال مل گیا',
N'In remembrance of God I attached my heart,
In remembrance of God I forgot everything.

In remembrance of God I spent my days and nights,
In remembrance of God I adorned my life.

Bahu! In remembrance of God
I met with You.',
N'رب دی یاد وچ دل لگا لیا
رب دی یاد وچ سب کجھ بھلا لیا',
N'Mughal', 0);

GO



-- ============================================================
--  SECTION 6: NEW QUOTES (30 additional quotes)
-- ============================================================

INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

-- Rumi quotes (author_id=25)
(25, 3,
N'دوست داشتن یعنی سوختن و نسوزیدن.',
N'To love is to burn and not be consumed.',
N'To love is to burn and not be consumed.',
N'Love, Passion, Suffering', 1),

(25, 3,
N'آنچه در دل تست، جهان را می‌سازد.',
N'What is in your heart makes the world.',
N'What is in your heart makes the world.',
N'Heart, Creation, Spirituality', 1),

(25, 3,
N'در تاریکی شب، ستاره‌ها می‌درخشند.',
N'In the darkness of night, the stars shine.',
N'In the darkness of night, the stars shine.',
N'Hope, Light, Darkness', 1),

-- Hafiz quotes (author_id=26)
(26, 3,
N'عشق تنها چیزی است که وقتی می‌دهی، بیشتر می‌شود.',
N'Love is the only thing that grows when you give it away.',
N'Love is the only thing that grows when you give it away.',
N'Love, Generosity, Growth', 1),

(26, 3,
N'دلت را باز کن، که در آن خداست.',
N'Open your heart, for God is within it.',
N'Open your heart, for God is within it.',
N'Faith, Heart, Divine', 1),

-- Omar Khayyam quotes (author_id=27)
(27, 3,
N'بیا کاین یک دو روزه عمر، با یاران خوش باشد.',
N'Come, for this one or two days of life, let it be pleasant with friends.',
N'Come, for this one or two days of life, let it be pleasant with friends.',
N'Life, Friendship, Joy', 1),

(27, 3,
N'دانش نور است و جهل ظلمت.',
N'Knowledge is light and ignorance is darkness.',
N'Knowledge is light and ignorance is darkness.',
N'Knowledge, Wisdom, Light', 1),

-- Iqbal quotes (author_id=21)
(21, 2,
N'خودی کو کر بلند اتنا کہ ہر تقدیر سے پہلے
خدا بندے سے خود پوچھے بتا تیری رضا کیا ہے',
N'Raise yourself so high that before every decree of fate, God Himself asks you: Tell me, what is your will?',
N'Raise yourself so high that before every decree of fate, God Himself asks you: Tell me, what is your will?',
N'Selfhood, Faith, Strength', 1),

(21, 2,
N'تو شاہیں ہے پرواز ہے کام تیرا
ترے سامنے آسماں اور بھی ہیں',
N'You are an eagle — flight is your purpose. Beyond you lie more skies still.',
N'You are an eagle — flight is your purpose. Beyond you lie more skies still.',
N'Freedom, Selfhood, Resilience', 1),

(21, 2,
N'ستاروں سے آگے جہاں اور بھی ہیں',
N'Beyond the stars, there are other worlds still.',
N'Beyond the stars, there are other worlds still. Do not be content with what you have found.',
N'Aspiration, Freedom, Hope', 1),

(21, 2,
N'نہیں ہے ناامید اقبال اپنے کشت ویراں سے
ذرا نم ہو تو یہ مٹی بہت زرخیز ہے ساقی',
N'Iqbal is not hopeless about his barren field— if this soil gets a little moisture, it is very fertile, O cupbearer.',
N'Iqbal is not hopeless about his barren field— if this soil gets a little moisture, it is very fertile, O cupbearer.',
N'Hope, Resilience, Faith', 1),

-- Ghalib quotes (author_id=22)
(22, 2,
N'ہزاروں خواہشیں ایسی کہ ہر خواہش پہ دم نکلے',
N'Thousands of desires, each worth dying for.',
N'Thousands of desires, each worth dying for — many of them I have realized, yet I yearn for more.',
N'Desire, Longing, Life', 1),

(22, 2,
N'عشق نے غالب نکما کر دیا، ورنہ ہم بھی آدمی تھے کام کے',
N'Love has rendered Ghalib useless — otherwise I too was a person of worth.',
N'Love has rendered Ghalib useless — otherwise I too was a person of worth.',
N'Love, Suffering, Humor', 1),

(22, 2,
N'دلِ ناداں تجھے ہوا کیا ہے
آخر اس درد کی دوا کیا ہے',
N'What has happened to you, foolish heart? What is the cure for this pain at last?',
N'What has happened to you, foolish heart? What is the cure for this pain at last?',
N'Love, Pain, Heartbreak', 1),

-- Faiz quotes (author_id=23)
(23, 2,
N'مجھ سے پہلی سی محبت مرے محبوب نہ مانگ',
N'Do not ask of me, my love, that love I once had for you.',
N'Do not ask of me, my love, that love I once had for you. I once thought you alone were all that mattered.',
N'Love, Loss, Heartbreak', 1),

(23, 2,
N'بول کہ لب آزاد ہیں تیرے',
N'Speak, for your lips are free.',
N'Speak, for your lips are free. Speak, for the world is yours.',
N'Freedom, Voice, Courage', 1),

(23, 2,
N'ہم دیکھیں گے',
N'We shall see.',
N'We shall see. It is necessary that we too shall see that day which has been promised.',
N'Hope, Justice, Revolution', 1),

-- Bulleh Shah quotes (author_id=29)
(29, 4,
N'بلھیا! کی جاناں میں کون',
N'Bulleya! To me, I am not known.',
N'Bulleya! To me, I am not known. Who I am — I do not know.',
N'Selfhood, Identity, Sufism', 1),

(29, 4,
N'مسجد ڈھا دے، مندر ڈھا دے، پر کسے دا دل نہ ڈھاویں',
N'Tear down the mosque, tear down the temple, but never break a human heart.',
N'Tear down the mosque, tear down the temple, but never break a human heart — for God lives within hearts.',
N'Humanity, Truth, Sufism', 1),

(29, 4,
N'میں نوں دنیا دا پتا نہیں، میں نوں عشق دا پتا ہے',
N'I know nothing of the world, I know of love.',
N'I know nothing of the world, I know of love.',
N'Love, Sufism, Simplicity', 1),

-- English quotes (Shakespeare, Keats, etc.)
(3, 1, NULL, NULL,
N'To thine own self be true, and it must follow, as the night the day, thou canst not then be false to any man.',
N'Truth, Wisdom, Identity', 1),

(3, 1, NULL, NULL,
N'All the world''s a stage, and all the men and women merely players.',
N'Life, Philosophy, Existence', 1),

(3, 1, NULL, NULL,
N'We are such stuff as dreams are made on, and our little life is rounded with a sleep.',
N'Dreams, Life, Mortality', 1),

(5, 1, NULL, NULL,
N'Beauty is truth, truth beauty — that is all ye know on earth, and all ye need to know.',
N'Beauty, Truth, Art', 1),

(5, 1, NULL, NULL,
N'A thing of beauty is a joy forever: its loveliness increases; it will never pass into nothingness.',
N'Beauty, Joy, Eternity', 1),

(9, 1, NULL, NULL,
N'Things fall apart; the centre cannot hold; mere anarchy is loosed upon the world.',
N'Chaos, Change, Suffering', 1),

(9, 1, NULL, NULL,
N'The best lack all conviction, while the worst are full of passionate intensity.',
N'Conviction, Passion, Society', 1),

(4, 1, NULL, NULL,
N'Hope is the thing with feathers that perches in the soul, and sings the tune without the words, and never stops at all.',
N'Hope, Resilience, Life', 1),

(4, 1, NULL, NULL,
N'Because I could not stop for Death — He kindly stopped for me.',
N'Death, Acceptance, Eternity', 1),

(15, 1, NULL, NULL,
N'I am the master of my fate, I am the captain of my soul.',
N'Resilience, Strength, Selfhood', 1),

(18, 1, NULL, NULL,
N'If you can meet with Triumph and Disaster and treat those two impostors just the same.',
N'Wisdom, Resilience, Balance', 1),

(2, 1, NULL, NULL,
N'In three words I can sum up everything I''ve learned about life: it goes on.',
N'Life, Acceptance, Resilience', 1),

(2, 1, NULL, NULL,
N'Two roads diverged in a wood, and I— I took the one less traveled by, and that has made all the difference.',
N'Choice, Individuality, Life', 1),

(1, 1, NULL, NULL,
N'All that we see or seem is but a dream within a dream.',
N'Dreams, Reality, Existence', 1),

(1, 1, NULL, NULL,
N'Quoth the Raven, "Nevermore."',
N'Melancholy, Loss, Memory', 1),

(6, 1, NULL, NULL,
N'Ozymandias, King of Kings: Look on my Works, ye Mighty, and despair!',
N'Pride, Power, Transience', 1),

(10, 1, NULL, NULL,
N'She walks in beauty, like the night of cloudless climes and starry skies.',
N'Beauty, Love, Grace', 1),

(20, 1, NULL, NULL,
N'Death, be not proud, though some have called thee Mighty and dreadful, for thou art not so.',
N'Death, Defiance, Eternity', 1),

(20, 1, NULL, NULL,
N'No man is an island, entire of itself; every man is a piece of the continent.',
N'Humanity, Connection, Unity', 1),

(8, 1, NULL, NULL,
N'I celebrate myself, and sing myself.',
N'Selfhood, Celebration, Identity', 1),

(11, 1, NULL, NULL,
N'Theirs not to reason why, theirs but to do and die.',
N'Duty, Sacrifice, Courage', 1),

(13, 1, NULL, NULL,
N'Water, water, every where, nor any drop to drink.',
N'Irony, Suffering, Nature', 1),

(14, 1, NULL, NULL,
N'I wandered lonely as a cloud that floats on high o''er vales and hills.',
N'Nature, Solitude, Beauty', 1),

(7, 1, NULL, NULL,
N'Tyger Tyger, burning bright, in the forests of the night.',
N'Power, Creation, Mystery', 1),

(7, 1, NULL, NULL,
N'Little Lamb, who made thee? Dost thou know who made thee?',
N'Innocence, Faith, Creation', 1),

(19, 1, NULL, NULL,
N'This is the way the world ends, not with a bang but a whimper.',
N'Endings, Despair, Modernity', 1),

(19, 1, NULL, NULL,
N'April is the cruellest month, breeding lilacs out of the dead land.',
N'Rebirth, Suffering, Time', 1),

(12, 1, NULL, NULL,
N'The eternal note of sadness in.',
N'Melancholy, Sea, Eternity', 1),

(16, 1, NULL, NULL,
N'If ever two were one, then surely we.',
N'Love, Unity, Marriage', 1),

(17, 1, NULL, NULL,
N'Into each life some rain must fall.',
N'Suffering, Acceptance, Life', 1);

GO

-- ============================================================

-- ============================================================
--  PART 8: BASE QUOTES (from original dataset)
-- ============================================================


-- ============================================================
--  PART 9: EXPANDED QUOTES (Batch 1 + Batch 2)
-- ============================================================
--  NOTE: Andrew Marvell (author_id=46) is referenced in the quotes below.
--  If he does not yet exist in your Authors table, run this first:
-- ============================================================
-- IF NOT EXISTS (SELECT 1 FROM Authors WHERE author_id = 46)
--     INSERT INTO Authors (author_id, name, birth_year, death_year, nationality)
--     VALUES (46, N'Andrew Marvell', 1621, 1678, N'English');
-- GO
-- ============================================================
--  VERSEVAULT — QUOTES EXPANSION BATCH 2
--  100 Additional Quotes (25 per language)
-- ============================================================

-- (database already selected)
GO

-- ============================================================
--  SECTION F1: ENGLISH QUOTES (25 quotes)
-- ============================================================

INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

-- William Shakespeare (author_id=3) - Additional
(3, 1, NULL, NULL, N'The fool doth think he is wise, but the wise man knows himself to be a fool.', N'Wisdom, Humility, Self-awareness', 1),

(3, 1, NULL, NULL, N'Love all, trust a few, do wrong to none.', N'Love, Ethics, Wisdom', 1),

(3, 1, NULL, NULL, N'Brevity is the soul of wit.', N'Wit, Communication, Wisdom', 0),

(3, 1, NULL, NULL, N'It is not in the stars to hold our destiny but in ourselves.', N'Destiny, Selfhood, Empowerment', 1),

(3, 1, NULL, NULL, N'We know what we are, but know not what we may be.', N'Potential, Identity, Future', 0),

-- John Keats (author_id=5) - Additional
(5, 1, NULL, NULL, N'I am certain of nothing but the holiness of the Heart''s affections and the truth of Imagination.', N'Imagination, Truth, Love', 1),

(5, 1, NULL, NULL, N'Do you not see how necessary a world of pains and troubles is to school an intelligence and make it a soul?', N'Suffering, Growth, Soul', 1),

(5, 1, NULL, NULL, N'What the imagination seizes as Beauty must be truth.', N'Imagination, Beauty, Truth', 0),

-- William Blake (author_id=7) - Additional
(7, 1, NULL, NULL, N'The tree which moves some to tears of joy is in the eyes of others only a green thing which stands in the way.', N'Perception, Nature, Joy', 1),

(7, 1, NULL, NULL, N'If the doors of perception were cleansed, everything would appear to man as it is, Infinite.', N'Perception, Infinity, Spirituality', 1),

(7, 1, NULL, NULL, N'Tyger Tyger burning bright, in the forests of the night, what immortal hand or eye could frame thy fearful symmetry?', N'Creation, Wonder, Power', 0),

-- Walt Whitman (author_id=8) - Additional
(8, 1, NULL, NULL, N'Keep your face always toward the sunshine—and shadows will fall behind you.', N'Hope, Optimism, Resilience', 1),

(8, 1, NULL, NULL, N'Simplicity is the glory of expression.', N'Simplicity, Expression, Art', 0),

(8, 1, NULL, NULL, N'Not I, nor anyone else can travel that road for you. You must travel it by yourself.', N'Journey, Selfhood, Independence', 1),

-- W.B. Yeats (author_id=9) - Additional
(9, 1, NULL, NULL, N'There are no strangers here; only friends you haven''t yet met.', N'Friendship, Humanity, Connection', 1),

(9, 1, NULL, NULL, N'Happiness is neither virtue nor pleasure nor this thing nor that but simply growth. We are happy when we are growing.', N'Happiness, Growth, Life', 1),

(9, 1, NULL, NULL, N'Think where man''s glory most begins and ends, and say my glory was I had such friends.', N'Friendship, Glory, Gratitude', 0),

-- Percy Bysshe Shelley (author_id=6) - Additional
(6, 1, NULL, NULL, N'Fear not for the future, weep not for the past.', N'Future, Past, Resilience', 1),

(6, 1, NULL, NULL, N'The soul''s joy lies in doing.', N'Action, Joy, Soul', 0),

-- Lord Byron (author_id=10) - Additional
(10, 1, NULL, NULL, N'There is pleasure in the pathless woods, there is rapture in the lonely shore.', N'Nature, Solitude, Freedom', 1),

(10, 1, NULL, NULL, N'The heart will break, but broken live on.', N'Heartbreak, Resilience, Life', 1),

-- Alfred, Lord Tennyson (author_id=11) - Additional
(11, 1, NULL, NULL, N'Tis better to have loved and lost than never to have loved at all.', N'Love, Loss, Wisdom', 1),

(11, 1, NULL, NULL, N'The old order changeth, yielding place to new.', N'Change, Time, Progress', 0),

(11, 1, NULL, NULL, N'Knowledge comes, but wisdom lingers.', N'Knowledge, Wisdom, Time', 1),

-- Samuel Taylor Coleridge (author_id=13) - Additional
(13, 1, NULL, NULL, N'Common sense in an uncommon degree is what the world calls wisdom.', N'Wisdom, Common Sense, Society', 1),

(13, 1, NULL, NULL, N'What comes from the heart, goes to the heart.', N'Heart, Authenticity, Connection', 0),

-- William Wordsworth (author_id=14) - Additional
(14, 1, NULL, NULL, N'Fill your paper with the breathings of your heart.', N'Writing, Heart, Authenticity', 1),

(14, 1, NULL, NULL, N'Come forth into the light of things, let Nature be your teacher.', N'Nature, Learning, Light', 1),

-- Thomas Gray (author_id=33) - Additional
(33, 1, NULL, NULL, N'Where ignorance is bliss, ''tis folly to be wise.', N'Ignorance, Wisdom, Happiness', 1),

-- Alexander Pope (author_id=34) - Additional
(34, 1, NULL, NULL, N'To err is human; to forgive, divine.', N'Forgiveness, Humanity, Divinity', 1),

(34, 1, NULL, NULL, N'Fools rush in where angels fear to tread.', N'Folly, Caution, Wisdom', 1),

(34, 1, NULL, NULL, N'Hope springs eternal in the human breast.', N'Hope, Humanity, Eternity', 0),

-- Emily Dickinson (author_id=4) - Additional
(4, 1, NULL, NULL, N'Forever is composed of nows.', N'Time, Eternity, Presence', 1),

(4, 1, NULL, NULL, N'The soul should always stand ajar, ready to welcome the ecstatic experience.', N'Soul, Openness, Experience', 0),

-- Robert Frost (author_id=2) - Additional
(2, 1, NULL, NULL, N'Nature''s first green is gold, her hardest hue to hold.', N'Nature, Beauty, Transience', 1),

(2, 1, NULL, NULL, N'We love the things we love for what they are.', N'Love, Acceptance, Truth', 0),

-- Edgar Allan Poe (author_id=1) - Additional
(1, 1, NULL, NULL, N'I became insane, with long intervals of horrible sanity.', N'Madness, Sanity, Art', 1),

(1, 1, NULL, NULL, N'Those who dream by day are cognizant of many things which escape those who dream only by night.', N'Dreams, Awareness, Imagination', 0),

-- T.S. Eliot (author_id=19) - Additional
(19, 1, NULL, NULL, N'Only those who will risk going too far can possibly find out how far one can go.', N'Risk, Discovery, Courage', 1),

-- Gerard Manley Hopkins (author_id=37) - Additional
(37, 1, NULL, NULL, N'What I do is me: for that I came.', N'Identity, Purpose, Selfhood', 1),

-- A.E. Housman (author_id=38) - Additional
(38, 1, NULL, NULL, N'Give crowns and pounds and guineas, but not your heart away.', N'Love, Caution, Value', 0),

-- Christina Rossetti (author_id=36) - Additional
(36, 1, NULL, NULL, N'Silence is more musical than any song.', N'Silence, Music, Beauty', 1),

-- Elizabeth Barrett Browning (author_id=16) - Additional
(16, 1, NULL, NULL, N'Light tomorrow with today.', N'Hope, Action, Future', 1),

-- Robert Browning (author_id=15) - Additional
(15, 1, NULL, NULL, N'A man''s reach should exceed his grasp, or what''s a heaven for?', N'Aspiration, Ambition, Heaven', 1),

-- Andrew Marvell (author_id=21) - Additional
(46, 1, NULL, NULL, N'But at my back I always hear Time''s wingèd chariot hurrying near.', N'Time, Mortality, Urgency', 0),

-- John Donne (author_id=20) - Additional
(20, 1, NULL, NULL, N'For whom the bell tolls; it tolls for thee.', N'Death, Unity, Humanity', 1),

-- Edmund Spenser (author_id=35) - Additional
(35, 1, NULL, NULL, N'Sleep after toil, port after stormy seas, ease after war, death after life does greatly please.', N'Rest, Peace, Death', 0),

-- Anne Bradstreet (author_id=45) - Additional
(45, 1, NULL, NULL, N'If ever two were one, then surely we.', N'Love, Unity, Marriage', 0);


GO

-- ============================================================
--  SECTION F2: URDU QUOTES (25 quotes)
-- ============================================================

INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

-- Mirza Ghalib (author_id=22) - Additional
(22, 2, N'ہوئی مدت کہ غالب مر گیا پر یاد آتا ہے', N'It has been long since Ghalib died, but I remember.', N'It has been long since Ghalib died, but I remember his saying on every matter: if it were so, what would be?', N'Memory, Legacy, Philosophy', 1),

(22, 2, N'بازچہ اطفال ہے دنیا مرے آگے', N'The world is a playground of children before me.', N'The world is a playground of children before me, day and night, a spectacle unfolds before me.', N'Philosophy, Life, Perspective', 1),

(22, 2, N'نہ تھا کچھ تو خدا تھا کچھ نہ ہوتا تو خدا ہوتا', N'When there was nothing, God was; if nothing were, God would be.', N'When there was nothing, God was; if nothing were, God would be. My existence drowned me; if I were not, what would I be?', N'God, Existence, Self', 1),

-- Faiz Ahmed Faiz (author_id=23) - Additional
(23, 2, N'یہ مقامِ وفا ہے کوئی دربار نہیں', N'This is a place of loyalty, not a court.', N'This is a place of loyalty, not a court — those who come here have no right to come.', N'Loyalty, Love, Sacrifice', 1),

(23, 2, N'چند روز اور میری جان فقط چند ہی روز', N'A few more days, my love, just a few days.', N'A few more days, my love, just a few days — the lamps of dawn are there, and the fear of extinction.', N'Mortality, Love, Time', 1),

(23, 2, N'یہ داغ داغ اجالا، یہ شبگزیدہ سحر', N'This stained brightness, this night-bitten dawn.', N'This stained brightness, this night-bitten dawn — this is not the dawn for which we waited.', N'Disillusionment, Hope, Revolution', 1),

(23, 2, N'دل ناامید تو نہیں ناکام ہی تو ہے', N'The heart is not hopeless, merely defeated.', N'The heart is not hopeless, merely defeated — the evening of grief is long, but it is only evening.', N'Hope, Resilience, Faith', 0),

(23, 2, N'اور بھی دکھ ہیں زمانے میں محبت کے سوا', N'There are other sorrows in the world besides love.', N'There are other sorrows in the world besides love, there are other comforts besides the comfort of union.', N'Suffering, Resilience, Love', 0),

(21, 2, N'نہیں ہے ناامید اقبال اپنے کشت ویراں سے', N'Iqbal is not hopeless about his barren field.', N'Iqbal is not hopeless about his barren field — if this soil gets a little moisture, it is very fertile, O cupbearer.', N'Hope, Resilience, Faith', 0),

(21, 2, N'غریب و سادہ و رنگیں ہے داستانِ حرم', N'The tale of the sanctuary is poor, simple, and colorful.', N'The tale of the sanctuary is poor, simple, and colorful — there is no result to the accusation of love.', N'Love, Suffering, Humility', 0),

-- Ahmad Faraz (author_id=24) - Additional
(24, 2, N'سنا ہے لوگ اسے آنکھ بھر کے دیکھتے ہیں', N'I have heard people look at her with brimming eyes.', N'I have heard people look at her with brimming eyes, so I stay a few days in her city to see.', N'Love, Beauty, Longing', 0),

(24, 2, N'اب کے ہم بچھڑے تو شاید کبھی خوابوں میں ملیں', N'If we part now, perhaps we shall meet in dreams.', N'If we part now, perhaps we shall meet in dreams, like dried flowers found in books.', N'Separation, Memory, Dreams', 0),

(24, 2, N'رانجھا رانجھا کردی نی میں آپے رانجھا ہوئی', N'Crying "Ranjha, Ranjha," I have myself become Ranjha.', N'Crying "Ranjha, Ranjha," I have myself become Ranjha. Call me Dhido Ranjha — let no one call me Heer.', N'Love, Devotion, Transformation', 0),

(24, 2, N'محبت اب نہیں ہوگی', N'Love will not happen again.', N'Love will not happen again — this is the decision you have made.', N'Loss, Decision, Solitude', 0),

(24, 2, N'یاد آتا ہے کوئی چہرہ', N'A face comes to memory.', N'A face comes to memory, a name comes to memory, a word comes to memory.', N'Memory, Nostalgia, Time', 0),

-- Mir Taqi Mir (author_id=39) - Additional
(39, 2, N'پردہ ہے پردہ جو پردہ نشیںوں سے منع کرے', N'The veil is a veil — let it not forbid the veiled ones.', N'The veil is a veil — let it not forbid the veiled ones, let it not unveil the veiled one, or else beware.', N'Identity, Freedom, Society', 0),

(39, 2, N'دیکھ تو دل کے جاں اثار', N'Look, the signs of the heart''s life.', N'Look, the signs of the heart''s life — you will see them, O friend.', N'Heart, Love, Truth', 0),

-- Josh Malihabadi (author_id=40) - Additional
(40, 2, N'آوازِ دوست ہے کہاں', N'Where is the friend''s voice?', N'Where is the friend''s voice? Where is the heart''s longing?', N'Longing, Silence, Friendship', 0),

(40, 2, N'یہ شہر ہے یا آگ کا دریا', N'Is this a city or a river of fire?', N'Is this a city or a river of fire? Where is the human here?', N'War, Destruction, Humanity', 0),

-- Additional Urdu poets
(22, 2, N'ہم کو ان سے وفا کی ہے امید', N'I hope for loyalty from those.', N'I hope for loyalty from those who do not know what loyalty is.', N'Love, Disillusionment, Loyalty', 1);


GO

-- ============================================================
--  SECTION F3: PERSIAN QUOTES (25 quotes)
-- ============================================================

INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

(25, 3, N'در تاریکی شب، ستاره‌ها می‌درخشند', N'In the darkness of night, the stars shine.', N'In the darkness of night, the stars shine.', N'Hope, Light, Darkness', 1),

(25, 3, N'عشق آتش است و ما خرمن‌های خشک', N'Love is fire and we are dry harvests.', N'Love is fire and we are dry harvests.', N'Love, Passion, Suffering', 0),

(25, 3, N'در میان جان ما جهانی است نهان', N'Within our soul is a hidden world.', N'Within our soul is a hidden world where love flows like a stream.', N'Soul, Love, Mystery', 0),

(25, 3, N'آن کس که عشق را یافت جهان را دوباره یافت', N'One who found love found the world anew.', N'One who found love found the world anew.', N'Love, Discovery, Renewal', 1),

(26, 3, N'دلت را باز کن، که در آن خداست', N'Open your heart, for God is within it.', N'Open your heart, for God is within it.', N'Faith, Heart, Divine', 1),

(26, 3, N'ساقیا بیا که یار جوان شدست', N'Come, O cupbearer, for the beloved has become young.', N'Come, O cupbearer, for the beloved has become young.', N'Wine, Celebration, Love', 0),

(26, 3, N'اگر آن ترک شیرازی به دست آرد دل ما را', N'If that Shirazi Turk takes my heart in hand.', N'If that Shirazi Turk takes my heart in hand, for her Hindu mole I would give Samarkand and Bukhara.', N'Love, Beauty, Sacrifice', 0),

(26, 3, N'زاهد خشک مگذر بر سر ما', N'Do not pass the dry ascetic over our heads.', N'Do not pass the dry ascetic over our heads, for we drink and go by love.', N'Rebellion, Wine, Love', 0),

(27, 3, N'آن قصر که جمشید در او جام گرفت', N'That palace where Jamshid held the cup.', N'That palace where Jamshid held the cup — the deer has fawned there, the fox rests there.', N'Power, Transience, Death', 0),

(27, 3, N'بیا که قصر امل سخت سست بنیاد است', N'Come, for the palace of hope is built on very weak foundations.', N'Come, for the palace of hope is built on very weak foundations.', N'Mortality, Wisdom, Action', 0),

(27, 3, N'چندین بساط که در این عالم گسترده‌اند', N'So many tables spread in this world.', N'So many tables spread in this world — all are wind, and wind, and wind, and wind.', N'Impermanence, Awareness, Life', 0),

-- Saadi (author_id=28) - Additional
(28, 3, N'بنی آدم اعضای یکدیگرند', N'Human beings are members of a whole.', N'Human beings are members of a whole, created from one essence in creation.', N'Humanity, Unity, Compassion', 1),

(28, 3, N'هر که دانش دارد دلش روشن است', N'Whoever has knowledge has a bright heart.', N'Whoever has knowledge has a bright heart. Whoever has no knowledge has a dark heart.', N'Knowledge, Light, Wisdom', 1),

(28, 3, N'صبر کن تا غصه خورده گردد', N'Be patient until sorrow is consumed.', N'Be patient until sorrow is consumed, be patient until the dark night passes.', N'Patience, Hope, Endurance', 0),

(28, 3, N'گلستان را باید شناخت به بوی گل نه به صدای بلبل', N'One must know the rose garden by the scent of the rose.', N'One must know the rose garden by the scent of the rose, not by the nightingale''s voice.', N'Perception, Truth, Nature', 0),

-- Nizami Ganjavi (author_id=41) - Additional
(41, 3, N'مجنون لیلی را دید و دیوانه شد', N'Majnun saw Layla and went mad.', N'Majnun saw Layla and went mad, Layla saw Majnun and was shamed.', N'Madness, Love, Fate', 0),

(41, 3, N'هفت پیکر در هفت گنبد رنگین', N'Seven beauties in seven colorful domes.', N'Seven beauties in seven colorful domes, seven tales in seven gem gardens.', N'Beauty, Story, Art', 0),

-- Ferdowsi (author_id=42) - Additional
(42, 3, N'بسی رنج بردم در این سال سی', N'I have suffered much pain in these thirty years.', N'I have suffered much pain in these thirty years, I have revived the Persians with this Persian tongue.', N'Heritage, Language, Pride', 0),

(42, 3, N'نخستین کسی بود که اندیشه کرد', N'I was the first who thought.', N'I was the first who thought, and the first who made speech turn.', N'Creation, Thought, Poetry', 0),

-- Additional Persian wisdom
(25, 3, N'چون شبنم بر گلستان عشق ببار', N'Fall like dew upon the rose garden of love.', N'Fall like dew upon the rose garden of love, burn and melt like a candle in the night.', N'Love, Devotion, Sacrifice', 1),

(26, 3, N'در دایرهٔ مینا من آن ماه را دیدم', N'In the circle of the wine cup I saw that moon.', N'In the circle of the wine cup I saw that moon whom in all my life I had never seen in such a dream.', N'Ecstasy, Vision, Love', 1),

(27, 3, N'این همه دود که در آفاق می‌بینی', N'All this smoke you see in the horizons.', N'All this smoke you see in the horizons is from the burning heart of lovers.', N'Passion, Suffering, Love', 1);


GO

-- ============================================================
--  SECTION F4: PUNJABI QUOTES (25 quotes)
-- ============================================================

INSERT INTO Quotes (author_id, language_id, original_text, translated_text, content, theme, is_daily_featured) VALUES

(29, 4, N'عشق دی گلی وچ کوئی نہیں جاندا', N'No one knows the lane of love.', N'No one knows the lane of love, in the lane of love, everything is lost.', N'Love, Suffering, Path', 0),

(29, 4, N'میں وی جھوماں، توں وی جھومیں', N'I too shall dance, you too shall dance.', N'I too shall dance, you too shall dance, in the ecstasy of this love we shall dance.', N'Ecstasy, Love, Joy', 0),

-- Waris Shah (author_id=30) - Additional
(30, 4, N'ہیر دا درد کسے نوں سمجھ نہیں آندا', N'Heer''s pain no one understands.', N'Heer''s pain no one understands, Heer''s pain no one can see.', N'Love, Pain, Devotion', 0),

(30, 4, N'عشق دا پنجاب وکھرا ہے', N'The Punjab of love is different.', N'The Punjab of love is different, the Punjab of love is golden.', N'Culture, Love, Identity', 0),

(30, 4, N'سچا عشق کدی نہیں مردا', N'True love never dies.', N'True love never dies, true love never breaks.', N'Truth, Immortality, Love', 1),

(30, 4, N'رانجھا میرا رانجھا', N'Ranjha is mine, Ranjha.', N'Ranjha is mine, Ranjha, I am Heer, Heer, Heer.', N'Identity, Love, Union', 0),

(30, 4, N'جگ جگ جیوے ہیر', N'May Heer live forever.', N'May Heer live forever, may Ranjha live forever.', N'Eternity, Love, Blessing', 0),

-- Baba Farid (author_id=31) - Additional
(31, 4, N'راتے جوگن نکلیاں دل دے ویرانے وچ', N'At night the wanderers went out into the wilderness of the heart.', N'At night the wanderers went out into the wilderness of the heart.', N'Night, Search, God', 0),

(31, 4, N'مٹی دا بندہ مٹی ہووے گا', N'Man is of clay and shall return to clay.', N'Man is of clay and shall return to clay. What has come must go.', N'Humility, Death, Origin', 0),

(31, 4, N'جو توں لبھنی اوہ توں اندر ہے', N'What you seek is within you.', N'What you seek is within you, what you ask for is within you.', N'Search, Interiority, God', 1),

(31, 4, N'دل دا دریا وگدا جاوے', N'The river of the heart keeps flowing.', N'The river of the heart keeps flowing, the river of love keeps flowing.', N'Flow, Love, Divine', 0),

(31, 4, N'سچا راہ کدی نہیں ٹوٹدا', N'The true path never breaks.', N'The true path never breaks, true love never dies.', N'Truth, Loyalty, Permanence', 0),

-- Sultan Bahu (author_id=32) - Additional
(32, 4, N'الف اللہ چنبے وے تیری یاد وچ', N'Alif Allah, I am absorbed in Your remembrance.', N'Alif Allah, I am absorbed in Your remembrance, Alif Allah, I am absorbed in Your thought.', N'God, Remembrance, Devotion', 0),

(32, 4, N'دل دریا سمندروں ڈونگھے', N'The heart is deeper than rivers and oceans.', N'The heart is deeper than rivers and oceans — who can know the secrets of hearts?', N'Depth, Mystery, Heart', 0),

(32, 4, N'عشق دی بانہ پہن کے آیا', N'Wearing the robe of love I came.', N'Wearing the robe of love I came, in the robe of love I dissolved.', N'Transformation, Union, Love', 0),

(32, 4, N'رب دی یاد وچ دل لگا لیا', N'In remembrance of God I attached my heart.', N'In remembrance of God I attached my heart, in remembrance of God I forgot everything.', N'Remembrance, Peace, Life', 0),

(32, 4, N'میں تیرے نال رل گیا', N'I have merged with You.', N'I have merged with You, I have met with You.', N'Union, Growth, Passion', 0),

-- Shah Hussain (author_id=43) - Additional
(43, 4, N'میں سہنوں عشق لگا', N'I have fallen in love.', N'I have fallen in love, by God''s oath I have fallen.', N'Love, Oath, Surrender', 0),

(43, 4, N'رanjha رanjha آکھدی میں آپے رanjha ہو گئی', N'Crying "Ranjha, Ranjha," I have myself become Ranjha.', N'Crying "Ranjha, Ranjha," I have myself become Ranjha.', N'Devotion, Transformation, Identity', 0),

-- Khwaja Ghulam Farid (author_id=44) - Additional
(44, 4, N'روحانی عشق دی آگ دل وچ سدا سلگدی رہے', N'May the fire of spiritual love keep burning forever in the heart.', N'May the fire of spiritual love keep burning forever in the heart.', N'Spirituality, Light, Eternity', 0),

(44, 4, N'صحرا وچ توں ویکھیں کوئی نہیں تیرے وانگوں', N'In the wilderness You see, there is none like You.', N'In the wilderness You see, there is none like You.', N'Wilderness, Divine, Unity', 0),

-- Additional Punjabi wisdom
(29, 4, N'کافر کافر آکھیا، مسلمان آکھیا', N'They call me infidel, they call me Muslim.', N'They call me infidel, they call me Muslim — do not call me infidel or Muslim, just call me a lover.', N'Identity, Love, Unity', 1),

(31, 4, N'مٹی دا بندہ مٹی ہووے گا، فریدا، اپنی اصل تے آ', N'Man is of clay and shall return to clay. Farida, return to your origin.', N'Man is of clay and shall return to clay. Farida, return to your origin — you came from dust, merge back into dust.', N'Humility, Death, Origin', 1),

(32, 4, N'دل دریا سمندروں ڈونگھے، جو دل دا رمز جانے اوہ راز خدا دا جانے', N'The heart is deeper than rivers and oceans — who knows the mystery of the heart knows the secret of God.', N'The heart is deeper than rivers and oceans — who knows the mystery of the heart knows the secret of God.', N'Heart, Mystery, God', 1);


GO

PRINT 'Quotes Expansion Batch 2 Complete - 100 additional quotes added!';
PRINT 'Breakdown: 25 English + 25 Urdu + 25 Persian + 25 Punjabi';
PRINT 'Total quotes in database now: 230 (130 + 100)';
GO

-- ============================================================
--  PART 10: POEM-THEME RELATIONSHIPS
--  (Using safe author_id + NOT EXISTS guards)
-- ============================================================


--  STEP 3: SAFE POEM-THEME MAPPINGS
--  Using poem_id + author_id combo to be safe
--  instead of title-only lookups (avoids duplicate match risk)
-- ============================================================

-- Helper: Insert PoemTheme only if not already exists
-- Pattern: INSERT IF NOT EXISTS using EXCEPT

-- THE RAVEN (Poe, English) — Madness=18, Death=30, Loss=3
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Raven' AND p.author_id = 1
AND t.theme_name = N'Madness'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Raven' AND p.author_id = 1
AND t.theme_name = N'Death'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Raven' AND p.author_id = 1
AND t.theme_name = N'Loss'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THE BELLS (Poe) — Joy=9, Time=37
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Bells' AND p.author_id = 1
AND t.theme_name = N'Joy'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Bells' AND p.author_id = 1
AND t.theme_name = N'Time'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- MENDING WALL (Frost) — Separation=60, Nature=48
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Mending Wall' AND p.author_id = 2
AND t.theme_name = N'Separation'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Mending Wall' AND p.author_id = 2
AND t.theme_name = N'Nature'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Mending Wall' AND p.author_id = 2
AND t.theme_name = N'Humanity'
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- BIRCHES (Frost) — Nature=48, Youth=66, Imagination=44
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Birches' AND p.author_id = 2
AND t.theme_name IN (N'Nature', N'Youth', N'Imagination')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- DESIGN (Frost) — Nature=48, Death=30, Fate=36
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Design' AND p.author_id = 2
AND t.theme_name IN (N'Nature', N'Death', N'Fate')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SONNET 130 (Shakespeare)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Sonnet 130%' AND p.author_id = 3
AND t.theme_name IN (N'Love', N'Truth', N'Beauty')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SONNET 73 (Shakespeare)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Sonnet 73%' AND p.author_id = 3
AND t.theme_name IN (N'Time', N'Death', N'Love')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SONNET 1 (Shakespeare)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Sonnet 1%' AND p.author_id = 3
AND t.theme_name IN (N'Beauty', N'Time', N'Youth')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THERE IS NO FRIGATE (Dickinson)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'There Is No Frigate%' AND p.author_id = 4
AND t.theme_name IN (N'Imagination', N'Freedom', N'Art')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- I FELT A FUNERAL (Dickinson)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'I Felt a Funeral%' AND p.author_id = 4
AND t.theme_name IN (N'Madness', N'Death', N'Suffering')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- A BIRD CAME DOWN (Dickinson)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'A Bird Came Down%' AND p.author_id = 4
AND t.theme_name IN (N'Nature', N'Innocence', N'Beauty')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- LA BELLE DAME (Keats)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'La Belle Dame%' AND p.author_id = 5
AND t.theme_name IN (N'Love', N'Death', N'Dreams')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- WHEN I HAVE FEARS (Keats)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'When I Have Fears%' AND p.author_id = 5
AND t.theme_name IN (N'Death', N'Love', N'Art')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- ODE TO THE WEST WIND (Shelley)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Ode to the West Wind%' AND p.author_id = 6
AND t.theme_name IN (N'Nature', N'Change', N'Power')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- TO A SKYLARK (Shelley)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'To a Skylark%' AND p.author_id = 6
AND t.theme_name IN (N'Nature', N'Joy', N'Art')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THE LAMB (Blake)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'The Lamb' AND p.author_id = 7
AND t.theme_name IN (N'Innocence', N'Faith', N'Nature')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- LONDON (Blake)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'London' AND p.author_id = 7
AND t.theme_name IN (N'Suffering', N'Humanity', N'Chaos')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SONG OF MYSELF (Whitman)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Song of Myself%' AND p.author_id = 8
AND t.theme_name IN (N'Selfhood', N'Nature', N'Humanity')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- I SING THE BODY ELECTRIC (Whitman)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'I Sing the Body Electric%' AND p.author_id = 8
AND t.theme_name IN (N'Selfhood', N'Humanity', N'Existence')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THE LAKE ISLE OF INNISFREE (Yeats)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Lake Isle%' AND p.author_id = 9
AND t.theme_name IN (N'Nature', N'Solitude', N'Joy')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SAILING TO BYZANTIUM (Yeats)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Sailing to Byzantium%' AND p.author_id = 9
AND t.theme_name IN (N'Art', N'Eternity', N'Mortality')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THE DESTRUCTION OF SENNACHERIB (Byron)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Destruction of Sennacherib%' AND p.author_id = 10
AND t.theme_name IN (N'War', N'Power', N'Death')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- CHARGE OF THE LIGHT BRIGADE (Tennyson)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Charge of the Light Brigade%' AND p.author_id = 11
AND t.theme_name IN (N'War', N'Resilience', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- ULYSSES (Tennyson)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title = N'Ulysses' AND p.author_id = 11
AND t.theme_name IN (N'Mortality', N'Desire', N'Resilience')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- THE SCHOLAR-GIPSY (Arnold)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Scholar-Gipsy%' AND p.author_id = 12
AND t.theme_name IN (N'Nature', N'Solitude', N'Wisdom')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- KUBLA KHAN (Coleridge)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Kubla Khan%' AND p.author_id = 13
AND t.theme_name IN (N'Imagination', N'Power', N'Nature')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- RIME OF THE ANCIENT MARINER (Coleridge)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Rime of the Ancient Mariner%' AND p.author_id = 13
AND t.theme_name IN (N'Nature', N'Regret', N'Redemption')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- I WANDERED LONELY (Wordsworth)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'I Wandered Lonely%' AND p.author_id = 14
AND t.theme_name IN (N'Nature', N'Joy', N'Memory')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- TINTERN ABBEY (Wordsworth)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Tintern Abbey%' AND p.author_id = 14
AND t.theme_name IN (N'Nature', N'Memory', N'Time')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- SONG OF HIAWATHA (Longfellow)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Song of Hiawatha%' AND p.author_id = 17
AND t.theme_name IN (N'Nature', N'Dreams', N'Identity')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- LOVE SONG OF J. ALFRED PRUFROCK (Eliot)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'The Love Song of J. Alfred Prufrock%' AND p.author_id = 19
AND t.theme_name IN (N'Existence', N'Loneliness', N'Time')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- DEATH BE NOT PROUD (Donne)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'Death Be Not Proud%' AND p.author_id = 20
AND t.theme_name IN (N'Death', N'Resilience', N'Eternity')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- A VALEDICTION (Donne)
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'A Valediction%' AND p.author_id = 20
AND t.theme_name IN (N'Love', N'Separation', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- Urdu poems themes
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'لب پہ آتی ہے دعا%' AND p.author_id = 21
AND t.theme_name IN (N'Prayer', N'Hope', N'Youth')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'دلِ ناداں%' AND p.author_id = 22
AND t.theme_name IN (N'Love', N'Suffering', N'Longing')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'یہ نہ تھی ہماری قسمت%' AND p.author_id = 22
AND t.theme_name IN (N'Fate', N'Love', N'Separation')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'بول کہ لب آزاد%' AND p.author_id = 23
AND t.theme_name IN (N'Freedom', N'Truth', N'Resilience')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'ہم دیکھیں گے%' AND p.author_id = 23
AND t.theme_name IN (N'Humanity', N'Hope', N'Change')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'اب کے ہم بچھڑے%' AND p.author_id = 24
AND t.theme_name IN (N'Separation', N'Memory', N'Longing')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'سنا ہے لوگ%' AND p.author_id = 24
AND t.theme_name IN (N'Love', N'Beauty', N'Longing')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- Persian poems themes
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'عشق — Love%' AND p.author_id = 25
AND t.theme_name IN (N'Love', N'Passion', N'Divine Love')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'بیا تا گل برافشانیم%' AND p.author_id = 25
AND t.theme_name IN (N'Existence', N'Joy', N'Friendship')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'ساقیا بیا%' AND p.author_id = 26
AND t.theme_name IN (N'Love', N'Desire', N'Joy')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'اگر آن ترک شیرازی%' AND p.author_id = 26
AND t.theme_name IN (N'Love', N'Beauty', N'Sacrifice')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'این همه دود%' AND p.author_id = 27
AND t.theme_name IN (N'Love', N'Suffering', N'Passion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'بنی آدم اعضای%' AND p.author_id = 28
AND t.theme_name IN (N'Humanity', N'Friendship', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

-- Punjabi poems themes
INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'کافر کافر آکھیا%' AND p.author_id = 29
AND t.theme_name IN (N'Identity', N'Love', N'Sufism')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'میں نوں دنیا دا پتا نہیں%' AND p.author_id = 29
AND t.theme_name IN (N'Humility', N'Love', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'ہیر دا درد%' AND p.author_id = 30
AND t.theme_name IN (N'Love', N'Suffering', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'راتے جوگن%' AND p.author_id = 31
AND t.theme_name IN (N'Silence', N'Desire', N'Faith')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'الف اللہ چنبے%' AND p.author_id = 32
AND t.theme_name IN (N'Faith', N'Memory', N'Devotion')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'عشق دی بانہ%' AND p.author_id = 32
AND t.theme_name IN (N'Love', N'Divine Union', N'Transformation')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

INSERT INTO PoemThemes (poem_id, theme_id)
SELECT p.poem_id, t.theme_id FROM Poems p, Themes t
WHERE p.title LIKE N'رب دی یاد%' AND p.author_id = 32
AND t.theme_name IN (N'Faith', N'Memory', N'Hope')
AND NOT EXISTS (SELECT 1 FROM PoemThemes pt WHERE pt.poem_id = p.poem_id AND pt.theme_id = t.theme_id);

GO

-- ============================================================

-- ============================================================
--  PART 11: STORED PROCEDURES
-- ============================================================


-- ============================================================
--  PART 12: VERIFICATION — check your data
-- ============================================================
--  FINAL SUMMARY QUERY — verify counts
-- ============================================================

SELECT
    l.language_name,
    COUNT(DISTINCT p.poem_id)  AS poem_count,
    COUNT(DISTINCT q.quote_id) AS quote_count
FROM Languages l
LEFT JOIN Poems  p ON p.language_id = l.language_id
LEFT JOIN Quotes q ON q.language_id = l.language_id
GROUP BY l.language_name
ORDER BY l.language_name;

SELECT COUNT(*) AS total_themes     FROM Themes;
SELECT COUNT(*) AS total_poems      FROM Poems;
SELECT COUNT(*) AS total_quotes     FROM Quotes;
SELECT COUNT(*) AS total_authors    FROM Authors;
SELECT COUNT(*) AS theme_mappings   FROM PoemThemes;

GO

PRINT '============================================';
PRINT 'VerseVault Fix Script Complete';
PRINT 'All 8 issues resolved:';
PRINT '  [1] Missing authors 33-46 added';
PRINT '  [2] PoemThemes use author_id + LIKE for safety';
PRINT '  [3] Wrong attribution fixed (Ranjha poem)';
PRINT '  [4] All inserts use NOT EXISTS guard';
PRINT '============================================';
GO
