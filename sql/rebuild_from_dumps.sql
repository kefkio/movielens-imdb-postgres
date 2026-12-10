-- Steps applied to the restored dumps (old schema -> final schema)
-- Safe to run more than once, and a no-op on dumps that already use the
-- final schema (no credit.characters column).
-- 1. credit.job holds the literal text '\N' in every row; make it a real NULL
UPDATE credit SET job = NULL WHERE job = '\N';
-- 2. 1NF: credit.characters (text like {"Fred Hopps"}) -> credit_character
CREATE TABLE IF NOT EXISTS credit_character (
  movie_id integer NOT NULL, ordering integer NOT NULL, character_name text NOT NULL,
  PRIMARY KEY (movie_id, ordering, character_name),
  FOREIGN KEY (movie_id, ordering) REFERENCES credit(movie_id, ordering) ON DELETE CASCADE);
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_schema = 'public' AND table_name = 'credit'
               AND column_name = 'characters') THEN
    INSERT INTO credit_character
    SELECT DISTINCT movie_id, ordering, c FROM credit, unnest(characters::text[]) AS c
    WHERE characters IS NOT NULL AND c <> ''
    ON CONFLICT DO NOTHING;
    ALTER TABLE credit DROP COLUMN characters;
  END IF;
END $$;
VACUUM ANALYZE;
