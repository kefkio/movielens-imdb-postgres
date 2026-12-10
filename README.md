# Movie Database: PostgreSQL Design and Query Tuning

A PostgreSQL 16 database built from MovieLens ratings and IMDb movie and cast data. It holds about 25 million ratings from 162,541 users on 62,140 movies. We wrote a set of analytical queries against it and timed them before and after adding indexes.

Group project for CIS 556.

## Schema

```mermaid
erDiagram
    users ||--o{ rating : gives
    movie ||--o{ rating : receives
    users ||--o{ tag : writes
    movie ||--o{ tag : has
    movie ||--o{ movie_genre : has
    genre ||--o{ movie_genre : classifies
    movie ||--o{ credit : has
    person ||--o{ credit : earns
    credit ||--o{ credit_character : plays
```

Full definitions are in [schema/create_tables.sql](schema/create_tables.sql). The source data stored character names as array text in one column; [sql/rebuild_from_dumps.sql](sql/rebuild_from_dumps.sql) moves them into `credit_character` to satisfy first normal form.

## Queries

| Query | Question |
|---|---|
| [Q1](queries/q01_top_rated_per_genre.sql) | What are the top 10 movies in each genre (at least 100 ratings)? |
| [Q2](queries/q02_most_active_directors.sql) | Which directors have made the most movies? |
| [Q3](queries/q03_similar_users.sql) | Which users rate movies most like a given user? |
| [Q4a](queries/q04a_rating_trend_by_year.sql), [Q4b](queries/q04b_rating_trend_by_decade.sql) | How do ratings change by rating year and by release decade? |
| [Q5](queries/q05_movie_details.sql) | What are the full details for one movie? |
| [Q6](queries/q06_person_filmography.sql) | What is one person's filmography? |
| [Q7](queries/q07_movielens_vs_imdb.sql) | Where do MovieLens and IMDb audiences disagree most? |

## Index tuning results

Median of five timed runs, after one warm-up run. The indexes are in [schema/indexes.sql](schema/indexes.sql).

| Query | Before | After | Main index |
|---|---:|---:|---|
| Q5 movie details | 2,265 ms | 21 ms | `rating (movie_id)` |
| Q6 filmography (Tom Hanks) | 1,425 ms | 4 ms | `person (name)`, `credit (person_id)` |
| Q3 similar users | 1,615 ms | 469 ms | `rating (movie_id)` covering `user_id, rating` |
| Q1 top rated per genre | 3,751 ms | 4,408 ms | no gain |
| Q4a trend by year | 4,560 ms | 4,764 ms | no gain |
| Q4b trend by decade | 4,547 ms | 5,002 ms | no gain |
| Q7 MovieLens vs IMDb | 3,768 ms | 3,814 ms | no gain |

The indexes helped the queries that only need a small part of the data. Q1, Q4a, Q4b and Q7 aggregate most or all of the ratings table, so they did not get faster. A materialized view of per-movie rating stats would be the next thing to try for Q1 and Q7.

Q6 was later revised to handle people who share a name; its timings are from the earlier version. Raw timings are in [results/](results/).

## Known limitation

The current credit data has cast entries but no directors, so Q2 runs but returns no rows. It is left out of the results above.

## Running it

The data is not included because of its size and the source licenses, so a fresh clone needs the eight table dumps in `data/dumps/` before it can be restored. With those in place and Docker running:

```sh
docker compose up -d
./restore.sh        # restore.cmd on Windows
docker compose exec -T db psql -U cis556_movies -d moviedb < schema/indexes.sql
docker compose exec -T db psql -U cis556_movies -d moviedb -v movie_id=1 < queries/q05_movie_details.sql
```

[START_HERE.md](START_HERE.md) has the full Windows walkthrough, including the before/after benchmark.

## Data sources

- [MovieLens](https://grouplens.org/datasets/movielens/), GroupLens Research
- [IMDb Non-Commercial Datasets](https://developer.imdb.com/non-commercial-datasets/)
