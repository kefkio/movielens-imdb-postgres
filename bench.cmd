@echo off
REM Usage: bench.cmd before    (or: bench.cmd after)
REM For each query: 6 runs (the first is a warm-up, the other 5 are timed). Times go to results\LABEL\timings.txt
set LABEL=%1
if "%LABEL%"=="" set LABEL=before
set OUT=results\%LABEL%\timings.txt
if not exist results\%LABEL% mkdir results\%LABEL%
echo Timings %LABEL% > %OUT%
call :run Q1 q01_top_rated_per_genre.sql x 1
call :run Q2 q02_most_active_directors.sql x 1
call :run Q3 q03_similar_users.sql target_user 1
call :run Q4a q04a_rating_trend_by_year.sql x 1
call :run Q4b q04b_rating_trend_by_decade.sql x 1
call :run Q5 q05_movie_details.sql movie_id 1
call :run Q6_Nolan q06_person_filmography.sql person_name "Christopher Nolan"
call :run Q6_Hanks q06_person_filmography.sql person_name "Tom Hanks"
call :run Q7 q07_movielens_vs_imdb.sql x 1
echo.
echo DONE. Results are in %OUT%
goto :eof

:run
echo Running %1 ...
echo %1 >> %OUT%
for /L %%i in (1,1,6) do (
  (echo \timing on& type queries\%2) | docker compose exec -T db psql -U cis556_movies -d moviedb -X -q -o /dev/null -v "%3=%~4" | findstr "Time:" >> %OUT%
)
goto :eof