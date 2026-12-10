-- Q6 (final schema). Filmography of one person
-- Names are not unique (e.g. 14 people are named "Tom Hanks"), so the name is
-- resolved to the single person_id with the most credits (ties: lowest id).
-- Parameter: -v "person_name=Tom Hanks"
WITH target AS (
    SELECT p.person_id, p.name
    FROM person p
    WHERE p.name = :'person_name'
    ORDER BY (SELECT COUNT(*) FROM credit c WHERE c.person_id = p.person_id) DESC,
             p.person_id
    LIMIT 1
)
SELECT t.person_id, t.name, m.release_year, m.title, c.category,
       STRING_AGG(cc.character_name, ', ' ORDER BY cc.character_name) AS characters
FROM target t
JOIN credit c ON c.person_id = t.person_id
JOIN movie m  ON m.movie_id  = c.movie_id
LEFT JOIN credit_character cc ON cc.movie_id = c.movie_id AND cc.ordering = c.ordering
GROUP BY t.person_id, t.name, m.release_year, m.title, c.category, c.movie_id, c.ordering
ORDER BY m.release_year, m.title;
