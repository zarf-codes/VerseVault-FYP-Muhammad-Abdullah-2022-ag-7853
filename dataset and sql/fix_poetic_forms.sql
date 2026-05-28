-- ============================================================
--  VERSEVAULT — Fix Missing Poetic Forms for Existing Poems
--  This script backfills the poetic_form values for all
--  classic/older poems so they appear perfectly in the app.
-- ============================================================
USE poetry_archive;
GO

-- 1. Ensure the poetic_form column exists on the Poems table
IF NOT EXISTS (
    SELECT * FROM sys.columns 
    WHERE object_id = OBJECT_ID('Poems') AND name = 'poetic_form'
)
BEGIN
    ALTER TABLE Poems ADD poetic_form NVARCHAR(100) NULL;
    PRINT 'Added poetic_form column to Poems table.';
END
ELSE
BEGIN
    PRINT 'poetic_form column already exists.';
END
GO

-- 2. Update poetic forms for English Poems
PRINT 'Updating English poems...';
UPDATE Poems SET poetic_form = N'Sonnet' WHERE title LIKE '%Sonnet%';
UPDATE Poems SET poetic_form = N'Ode' WHERE title LIKE '%Ode%';
UPDATE Poems SET poetic_form = N'Lyric' WHERE title IN (
    N'A Dream Within a Dream', 
    N'I Heard a Fly Buzz — When I Died', 
    N'She Walks in Beauty', 
    N'Invictus', 
    N'Stopping by Woods on a Snowy Evening', 
    N'Fire and Ice', 
    N'Nothing Gold Can Stay', 
    N'When You Are Old', 
    N'The Tyger'
);
UPDATE Poems SET poetic_form = N'Free Verse' WHERE title IN (N'The Road Not Taken', N'The Waste Land (Excerpt)');
UPDATE Poems SET poetic_form = N'Elegy' WHERE title = N'O Captain! My Captain!';
UPDATE Poems SET poetic_form = N'Sonnet' WHERE title IN (N'Ozymandias', N'Bright Star');
UPDATE Poems SET poetic_form = N'Didactic' WHERE title = N'If—';
UPDATE Poems SET poetic_form = N'Ballad' WHERE title = N'Annabel Lee';
UPDATE Poems SET poetic_form = N'Lyric' WHERE title = N'Dover Beach';

-- 3. Update poetic forms for Urdu Poems
PRINT 'Updating Urdu poems...';
UPDATE Poems SET poetic_form = N'Nazm' WHERE title LIKE N'%شکوہ%' OR title LIKE N'%شاہین%' OR title LIKE N'%دعا%' OR title LIKE N'%مسجدِ قرطبہ%';
UPDATE Poems SET poetic_form = N'Ghazal' WHERE title LIKE N'%ہزاروں خواہشیں%' OR title LIKE N'%مجھ سے پہلی سی محبت%' OR title LIKE N'%رنجش ہی سہی%' OR title LIKE N'%آنے والا پل%' OR title LIKE N'%گلوں میں رنگ بھرے%';

-- 4. Update poetic forms for Persian Poems
PRINT 'Updating Persian poems...';
UPDATE Poems SET poetic_form = N'Masnavi' WHERE title LIKE N'%نی نامه%';
UPDATE Poems SET poetic_form = N'Ghazal' WHERE title LIKE N'%آفتاب%' OR title LIKE N'%چراغ دل%' OR title LIKE N'%میخانه%';
UPDATE Poems SET poetic_form = N'Rubai' WHERE title LIKE N'%انگشتِ قضا%' OR title LIKE N'%جام می%';

-- 5. Update poetic forms for Punjabi Poems
PRINT 'Updating Punjabi poems...';
UPDATE Poems SET poetic_form = N'Kafi' WHERE title LIKE N'%بلھیا کی جاناں%' OR title LIKE N'%تیرے عشق نچایا%' OR title LIKE N'%رانجھا رانجھا کردی%';
UPDATE Poems SET poetic_form = N'Sufi Verse' WHERE title LIKE N'%مسجد ڈھا دے%' OR title LIKE N'%پڑھ پڑھ عالم%' OR title LIKE N'%اک الف%' OR title LIKE N'%مٹی دا بندہ%' OR title LIKE N'%دل دریا سمندروں%' OR title LIKE N'%ہیر%' OR title LIKE N'%آبیات%' OR title LIKE N'%نہ میں مومن%';

PRINT 'All poetic forms updated successfully!';
GO
