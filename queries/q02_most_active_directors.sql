-- Q2. Most active directors
-- Directors ranked by number of movies directed, with the average IMDb
-- rating of those movies (each movie counted once, even if the person has
-- more than one director credit on it).
-- NOTE: the current credit dumps contain no 'director' rows, so this returns
-- 0 rows until the reloaded credit data arrives. Do not use its timings yet.
-- Index ideas: credit(category, person_id), credit(movie_id)
WITH directed AS (
    SELECT DISTINCT c.person_id, c.movie_id
    FROM credit c
    WHERE c.category = 'director'
)
SELECT p.person_id,
       p.name,
       COUNT(*)                                     AS movies_directed,
       ROUND(AVG(m.imdb_avg_rating)::numeric, 2)    AS avg_imdb_rating
FROM directed d
JOIN person p ON p.person_id = d.person_id
JOIN movie m  ON m.movie_id  = d.movie_id
GROUP BY p.person_id, p.name
ORDER BY movies_directed DESC, avg_imdb_rating DESC NULLS LAST
LIMIT 20;
