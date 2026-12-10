@echo off
REM Restores the 8 table dumps into the running database, then applies the final-schema fixes.
REM Run from the cis556-movies folder, with Docker Desktop running and "docker compose up -d" done.
for %%T in (users genre movie person movie_genre credit rating tag) do (
  if not exist data\dumps\%%T_export.sql (
    echo MISSING data\dumps\%%T_export.sql
    exit /b 1
  )
)
docker compose exec -T db psql -U cis556_movies -d moviedb -tAX -c "select to_regclass('public.movie') is not null" | findstr /x "t" >nul
if not errorlevel 1 (
  echo Database already has tables. Start fresh first:  docker compose down -v  then  docker compose up -d
  exit /b 1
)
for %%T in (users genre movie person movie_genre credit rating tag) do (
  echo Loading %%T ...
  docker compose exec -T db psql -U cis556_movies -d moviedb -v ON_ERROR_STOP=1 -q < data\dumps\%%T_export.sql
  if errorlevel 1 (
    echo FAILED on %%T
    exit /b 1
  )
)
echo Applying final-schema fixes ...
docker compose exec -T db psql -U cis556_movies -d moviedb -v ON_ERROR_STOP=1 -q < sql\rebuild_from_dumps.sql
echo DONE
