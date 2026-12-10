-- Final schema (reference copy, generated from the live database with pg_dump --schema-only).
-- Restore still loads data/dumps/*.sql + sql/rebuild_from_dumps.sql; tuning indexes are in schema/indexes.sql.

--
--

--
-- Name: credit; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.credit (
    movie_id integer NOT NULL,
    ordering integer NOT NULL,
    person_id text NOT NULL,
    category text NOT NULL,
    job text,
    CONSTRAINT credit_ordering_pos CHECK ((ordering > 0))
);

--
-- Name: credit_character; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.credit_character (
    movie_id integer NOT NULL,
    ordering integer NOT NULL,
    character_name text NOT NULL
);

--
-- Name: genre; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.genre (
    genre_id integer NOT NULL,
    genre_name text NOT NULL
);

--
-- Name: genre_genre_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.genre ALTER COLUMN genre_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.genre_genre_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

--
-- Name: movie; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movie (
    movie_id integer NOT NULL,
    imdb_id text NOT NULL,
    title text NOT NULL,
    release_year integer,
    runtime_minutes integer,
    title_type text,
    imdb_avg_rating numeric(3,1),
    imdb_num_votes integer,
    CONSTRAINT movie_imdb_id_format CHECK ((imdb_id ~ '^tt[0-9]+$'::text)),
    CONSTRAINT movie_imdb_rating_rng CHECK (((imdb_avg_rating IS NULL) OR ((imdb_avg_rating >= (1)::numeric) AND (imdb_avg_rating <= (10)::numeric)))),
    CONSTRAINT movie_imdb_votes_pos CHECK (((imdb_num_votes IS NULL) OR (imdb_num_votes >= 0))),
    CONSTRAINT movie_runtime_pos CHECK (((runtime_minutes IS NULL) OR (runtime_minutes > 0))),
    CONSTRAINT movie_year_range CHECK (((release_year IS NULL) OR ((release_year >= 1870) AND (release_year <= 2100))))
);

--
-- Name: movie_genre; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movie_genre (
    movie_id integer NOT NULL,
    genre_id integer NOT NULL
);

--
-- Name: person; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.person (
    person_id text NOT NULL,
    name text NOT NULL,
    birth_year integer,
    death_year integer,
    CONSTRAINT person_id_format CHECK ((person_id ~ '^nm[0-9]+$'::text)),
    CONSTRAINT person_years_ok CHECK (((death_year IS NULL) OR (birth_year IS NULL) OR (death_year >= birth_year)))
);

--
-- Name: rating; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rating (
    user_id integer NOT NULL,
    movie_id integer NOT NULL,
    rating numeric(2,1) NOT NULL,
    rated_at timestamp without time zone NOT NULL,
    CONSTRAINT rating_value_chk CHECK (((rating >= 0.5) AND (rating <= 5.0) AND ((rating * (2)::numeric) = trunc((rating * (2)::numeric)))))
);

--
-- Name: tag; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tag (
    user_id integer NOT NULL,
    movie_id integer NOT NULL,
    tag_text text NOT NULL,
    tagged_at timestamp without time zone NOT NULL
);

--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id integer NOT NULL
);

--
-- Name: credit_character credit_character_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_character
    ADD CONSTRAINT credit_character_pkey PRIMARY KEY (movie_id, ordering, character_name);

--
-- Name: credit credit_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit
    ADD CONSTRAINT credit_pkey PRIMARY KEY (movie_id, ordering);

--
-- Name: genre genre_genre_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre
    ADD CONSTRAINT genre_genre_name_key UNIQUE (genre_name);

--
-- Name: genre genre_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genre
    ADD CONSTRAINT genre_pkey PRIMARY KEY (genre_id);

--
-- Name: movie_genre movie_genre_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movie_genre
    ADD CONSTRAINT movie_genre_pkey PRIMARY KEY (movie_id, genre_id);

--
-- Name: movie movie_imdb_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movie
    ADD CONSTRAINT movie_imdb_id_key UNIQUE (imdb_id);

--
-- Name: movie movie_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movie
    ADD CONSTRAINT movie_pkey PRIMARY KEY (movie_id);

--
-- Name: person person_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.person
    ADD CONSTRAINT person_pkey PRIMARY KEY (person_id);

--
-- Name: rating rating_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT rating_pkey PRIMARY KEY (user_id, movie_id);

--
-- Name: tag tag_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tag
    ADD CONSTRAINT tag_pkey PRIMARY KEY (user_id, movie_id, tag_text);

--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);

--
--
--
--
--
-- Name: rating_year_expr; Type: STATISTICS; Schema: public; Owner: -
--

CREATE STATISTICS public.rating_year_expr ON (EXTRACT(year FROM rated_at)::integer) FROM public.rating;

--
-- Name: credit_character credit_character_movie_id_ordering_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit_character
    ADD CONSTRAINT credit_character_movie_id_ordering_fkey FOREIGN KEY (movie_id, ordering) REFERENCES public.credit(movie_id, ordering) ON DELETE CASCADE;

--
-- Name: credit credit_movie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit
    ADD CONSTRAINT credit_movie_id_fkey FOREIGN KEY (movie_id) REFERENCES public.movie(movie_id) ON DELETE CASCADE;

--
-- Name: credit credit_person_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.credit
    ADD CONSTRAINT credit_person_id_fkey FOREIGN KEY (person_id) REFERENCES public.person(person_id) ON DELETE CASCADE;

--
-- Name: movie_genre movie_genre_genre_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movie_genre
    ADD CONSTRAINT movie_genre_genre_id_fkey FOREIGN KEY (genre_id) REFERENCES public.genre(genre_id) ON DELETE CASCADE;

--
-- Name: movie_genre movie_genre_movie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movie_genre
    ADD CONSTRAINT movie_genre_movie_id_fkey FOREIGN KEY (movie_id) REFERENCES public.movie(movie_id) ON DELETE CASCADE;

--
-- Name: rating rating_movie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT rating_movie_id_fkey FOREIGN KEY (movie_id) REFERENCES public.movie(movie_id) ON DELETE CASCADE;

--
-- Name: rating rating_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rating
    ADD CONSTRAINT rating_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;

--
-- Name: tag tag_movie_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tag
    ADD CONSTRAINT tag_movie_id_fkey FOREIGN KEY (movie_id) REFERENCES public.movie(movie_id) ON DELETE CASCADE;

--
-- Name: tag tag_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tag
    ADD CONSTRAINT tag_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;

--
--

