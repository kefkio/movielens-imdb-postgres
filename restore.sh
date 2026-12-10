#!/bin/sh
# macOS / WSL version of restore.cmd. Run from the cis556-movies folder.
set -e
for t in users genre movie person movie_genre credit rating tag; do
  [ -f data/dumps/${t}_export.sql ] || { echo "MISSING data/dumps/${t}_export.sql"; exit 1; }
done
if [ "$(docker compose exec -T db psql -U cis556_movies -d moviedb -tAX -c "select to_regclass('public.movie') is not null")" = "t" ]; then
  echo "Database already has tables. Start fresh first:  docker compose down -v && docker compose up -d"
  exit 1
fi
for t in users genre movie person movie_genre credit rating tag; do
  echo "Loading $t ..."
  docker compose exec -T db psql -U cis556_movies -d moviedb -v ON_ERROR_STOP=1 -q < data/dumps/${t}_export.sql
done
echo "Applying final-schema fixes ..."
docker compose exec -T db psql -U cis556_movies -d moviedb -v ON_ERROR_STOP=1 -q < sql/rebuild_from_dumps.sql
echo DONE
