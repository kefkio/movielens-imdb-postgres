# Movie Database: PostgreSQL Design and Query Tuning

A PostgreSQL 16 database built from MovieLens ratings and IMDb movie and cast data. It holds about 25 million ratings from 162,541 users on 62,294 movies, with 372,652 people and 1.1 million cast and crew credits. Analytical queries were written against it and timed before and after adding indexes.

Course project for CIS 556 Database Systems, Fall 2026.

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

Full definitions are in [schema/create_tables.sql](schema/create_tables.sql). The source data stored character names as array text in one column; [sql/rebuild_from_dumps.sql](sql/rebuild_from_dumps.sql) moves them into `credit_character` to satisfy first normal form. All nine tables are in BCNF.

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

Median of five timed runs after one warm-up run, JIT off, on an 8-CPU Linux VM with 31 GB RAM (PostgreSQL 16.4, shared_buffers 512 MB, work_mem 64 MB). The indexes are in [schema/indexes.sql](schema/indexes.sql).

| Query | Before | After | Speedup |
|---|---:|---:|---:|
| Q1 top rated per genre | 31,869 ms | 30,112 ms | 1.1x |
| Q2 most active directors | 1,313 ms | 2,449 ms | 0.5x |
| Q3 similar users | 27,735 ms | 4,229 ms | 6.6x |
| Q4a trend by year | 34,857 ms | 100,959 ms | 0.3x |
| Q4b trend by decade | 53,111 ms | 53,747 ms | 1.0x |
| Q5 movie details | 3,723 ms | 335 ms | 11.1x |
| Q6 filmography | 1,169 ms | 1.1 ms | about 1,000x |
| Q7 MovieLens vs IMDb | 27,954 ms | 29,392 ms | 1.0x |

The indexes helped the queries that only need a small part of the data (Q3, Q5, Q6). Q1, Q4b and Q7 aggregate most or all of the ratings table, so they did not get faster. Q4a and Q2 got slower. On one machine, Q4a's slowdown was a poor estimate of the number of groups, which made the planner sort on disk; `CREATE STATISTICS` on the grouping expression restored the fast plan. The Q2 plans have not been analyzed yet. A materialized view of per-movie rating stats would be the next thing to try for Q1 and Q7. Raw timings are in [results/](results/).

## Running it

The data is not included because of its size and the source licenses, so a fresh clone needs the eight table dumps in `data/dumps/` before it can be restored. With those in place and Docker running:

```sh
docker compose up -d
./restore.sh        # restore.cmd on Windows
docker compose exec -T db psql -U cis556_movies -d moviedb < schema/indexes.sql
docker compose exec -T db psql -U cis556_movies -d moviedb -v movie_id=1 < queries/q05_movie_details.sql
```

[START_HERE.md](START_HERE.md) has the full Windows walkthrough, including the before/after benchmark. If port 5432 is in use, set `POSTGRES_PORT=5433` in `.env`.

## Limitations

- Movies without an IMDb match are not in the database.
- Credits come from IMDb's `title.principals`, which lists the top-billed people for each title and not the complete crew.
- All timings come from one machine and one configuration, so read them as relative differences, not absolute numbers.

## Data sources

- [MovieLens](https://grouplens.org/datasets/movielens/), GroupLens Research
- [IMDb Non-Commercial Datasets](https://developer.imdb.com/non-commercial-datasets/)
