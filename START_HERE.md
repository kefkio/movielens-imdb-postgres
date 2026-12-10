# CIS 556 Movies - fresh start

Needs: Docker Desktop running. Windows: use Command Prompt in this folder.

1. Put the 8 files from tables.zip into `data\dumps\` (users_export.sql ... tag_export.sql).
2. Start the database:      docker compose up -d
3. Restore the data:        restore.cmd        (macOS/WSL: ./restore.sh)   ~3-5 minutes
4. Open SQL prompt:         docker compose exec db psql -U cis556_movies -d moviedb
5. Baseline timings (before indexes). Run each query file; add EXPLAIN (ANALYZE, BUFFERS) in front of the SELECT/WITH to see the plan and "Execution Time":
   docker compose exec -T db psql -U cis556_movies -d moviedb -v target_user=1 < queries\q03_similar_users.sql
   (Q5 needs -v movie_id=1, Q6 needs -v "person_name=Tom Hanks"; the others need no -v)
6. Add indexes:             docker compose exec -T db psql -U cis556_movies -d moviedb < schema\indexes.sql
7. Re-run the queries and compare.

Start over from nothing:  docker compose down -v   (deletes the database volume), then step 2.
Known data problems in these dumps (credit has no directors; some characters missing)
are being fixed by a data reload. When the new files arrive: put them in data\dumps\,
run  docker compose down -v  then  docker compose up -d , then steps 3 and 6 again.
(Restore refuses to run on a database that already has tables.)
Until directors are loaded, Q2 returns 0 rows: leave it out of the timing comparison.
Q6 picks the person with the most credits when several share the name.
Final table definitions are in schema\create_tables.sql (reference copy; restore uses the dumps).
