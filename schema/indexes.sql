-- Tuning indexes (report Section 7.2)
CREATE INDEX IF NOT EXISTS idx_rating_movie ON rating (movie_id) INCLUDE (user_id, rating);
CREATE INDEX IF NOT EXISTS idx_credit_person ON credit (person_id);
CREATE INDEX IF NOT EXISTS idx_credit_category_person ON credit (category, person_id) INCLUDE (movie_id);
CREATE INDEX IF NOT EXISTS idx_person_name ON person (name);
VACUUM ANALYZE;
SELECT indexrelid::regclass AS index, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_index WHERE indexrelid::regclass::text LIKE 'idx\_%' ORDER BY 1;
