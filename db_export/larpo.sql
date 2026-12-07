--
-- PostgreSQL database dump
--

\restrict usIQOnk0RV2geVhM2pqUFHbBCT0tadUqJ8MyrjfMbzJR4MgQwCA8BWmt2AlwXG0

-- Dumped from database version 16.14
-- Dumped by pg_dump version 16.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.user_challenges DROP CONSTRAINT IF EXISTS user_challenges_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_challenges DROP CONSTRAINT IF EXISTS user_challenges_challenge_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_badges DROP CONSTRAINT IF EXISTS user_badges_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_badges DROP CONSTRAINT IF EXISTS user_badges_badge_id_fkey;
ALTER TABLE IF EXISTS ONLY public.runs DROP CONSTRAINT IF EXISTS runs_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.runner_sessions DROP CONSTRAINT IF EXISTS runner_sessions_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_run_id_fkey;
ALTER TABLE IF EXISTS ONLY public.pois DROP CONSTRAINT IF EXISTS pois_course_id_fkey;
ALTER TABLE IF EXISTS ONLY public.live_positions DROP CONSTRAINT IF EXISTS live_positions_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_friend_id_fkey;
ALTER TABLE IF EXISTS ONLY public.feedback_submissions DROP CONSTRAINT IF EXISTS feedback_submissions_runner_id_fkey;
DROP INDEX IF EXISTS public.runs_user_started_idx;
DROP INDEX IF EXISTS public.runner_sessions_user_idx;
DROP INDEX IF EXISTS public.run_points_run_seq_idx;
DROP INDEX IF EXISTS public.run_points_run_recorded_idx;
DROP INDEX IF EXISTS public.pois_course_idx;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_bib_number_key;
ALTER TABLE IF EXISTS ONLY public.user_challenges DROP CONSTRAINT IF EXISTS user_challenges_pkey;
ALTER TABLE IF EXISTS ONLY public.user_badges DROP CONSTRAINT IF EXISTS user_badges_pkey;
ALTER TABLE IF EXISTS ONLY public.schema_migrations DROP CONSTRAINT IF EXISTS schema_migrations_pkey;
ALTER TABLE IF EXISTS ONLY public.runs DROP CONSTRAINT IF EXISTS runs_pkey;
ALTER TABLE IF EXISTS ONLY public.runner_sessions DROP CONSTRAINT IF EXISTS runner_sessions_pkey;
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_run_id_seq_key;
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_pkey;
ALTER TABLE IF EXISTS ONLY public.pois DROP CONSTRAINT IF EXISTS pois_pkey;
ALTER TABLE IF EXISTS ONLY public.live_positions DROP CONSTRAINT IF EXISTS live_positions_pkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_pkey;
ALTER TABLE IF EXISTS ONLY public.feedback_submissions DROP CONSTRAINT IF EXISTS feedback_submissions_pkey;
ALTER TABLE IF EXISTS ONLY public.courses DROP CONSTRAINT IF EXISTS courses_pkey;
ALTER TABLE IF EXISTS ONLY public.challenges DROP CONSTRAINT IF EXISTS challenges_pkey;
ALTER TABLE IF EXISTS ONLY public.challenges DROP CONSTRAINT IF EXISTS challenges_code_key;
ALTER TABLE IF EXISTS ONLY public.badges DROP CONSTRAINT IF EXISTS badges_pkey;
ALTER TABLE IF EXISTS ONLY public.badges DROP CONSTRAINT IF EXISTS badges_code_key;
ALTER TABLE IF EXISTS public.run_points ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.pois ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.challenges ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.badges ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_challenges;
DROP TABLE IF EXISTS public.user_badges;
DROP TABLE IF EXISTS public.schema_migrations;
DROP TABLE IF EXISTS public.runs;
DROP TABLE IF EXISTS public.runner_sessions;
DROP SEQUENCE IF EXISTS public.run_points_id_seq;
DROP TABLE IF EXISTS public.run_points;
DROP SEQUENCE IF EXISTS public.pois_id_seq;
DROP TABLE IF EXISTS public.pois;
DROP TABLE IF EXISTS public.live_positions;
DROP TABLE IF EXISTS public.friendships;
DROP TABLE IF EXISTS public.feedback_submissions;
DROP TABLE IF EXISTS public.courses;
DROP SEQUENCE IF EXISTS public.challenges_id_seq;
DROP TABLE IF EXISTS public.challenges;
DROP SEQUENCE IF EXISTS public.badges_id_seq;
DROP TABLE IF EXISTS public.badges;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: badges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.badges (
    id integer NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    description text NOT NULL,
    xp_reward integer DEFAULT 50 NOT NULL
);


--
-- Name: badges_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.badges_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: badges_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.badges_id_seq OWNED BY public.badges.id;


--
-- Name: challenges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenges (
    id integer NOT NULL,
    code text NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    metric text NOT NULL,
    target_value double precision NOT NULL,
    xp_reward integer NOT NULL,
    week_start date NOT NULL,
    week_end date NOT NULL,
    CONSTRAINT challenges_metric_check CHECK ((metric = ANY (ARRAY['distance_m'::text, 'runs'::text, 'long_run_m'::text])))
);


--
-- Name: challenges_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.challenges_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: challenges_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.challenges_id_seq OWNED BY public.challenges.id;


--
-- Name: courses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courses (
    id text NOT NULL,
    name text NOT NULL,
    official_distance_m double precision,
    measured_distance_m double precision NOT NULL,
    geojson jsonb NOT NULL
);


--
-- Name: feedback_submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feedback_submissions (
    runner_id uuid NOT NULL,
    submission_id uuid NOT NULL,
    category text NOT NULL,
    message text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT feedback_submissions_category_check CHECK ((category = ANY (ARRAY['bug'::text, 'suggestion'::text]))),
    CONSTRAINT feedback_submissions_message_check CHECK (((char_length(btrim(message)) >= 1) AND (char_length(btrim(message)) <= 1000)))
);


--
-- Name: friendships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friendships (
    user_id uuid NOT NULL,
    friend_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT friendships_check CHECK ((user_id <> friend_id))
);


--
-- Name: live_positions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.live_positions (
    user_id uuid NOT NULL,
    lat double precision NOT NULL,
    lng double precision NOT NULL,
    speed_mps double precision,
    heading double precision,
    distance_m double precision DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: pois; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pois (
    id integer NOT NULL,
    course_id text NOT NULL,
    name text NOT NULL,
    kind text NOT NULL,
    lat double precision NOT NULL,
    lng double precision NOT NULL,
    km double precision,
    description text DEFAULT ''::text NOT NULL,
    CONSTRAINT pois_kind_check CHECK ((kind = ANY (ARRAY['start'::text, 'finish'::text, 'km'::text, 'water'::text, 'viewing'::text])))
);


--
-- Name: pois_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pois_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pois_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pois_id_seq OWNED BY public.pois.id;


--
-- Name: run_points; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.run_points (
    id bigint NOT NULL,
    run_id uuid NOT NULL,
    seq integer NOT NULL,
    lat double precision NOT NULL,
    lng double precision NOT NULL,
    altitude_m double precision,
    speed_mps double precision,
    recorded_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: run_points_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.run_points_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: run_points_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.run_points_id_seq OWNED BY public.run_points.id;


--
-- Name: runner_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.runner_sessions (
    token_hash text NOT NULL,
    user_id uuid NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '30 days'::interval) NOT NULL
);


--
-- Name: runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    status text NOT NULL,
    category text NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    ended_at timestamp with time zone,
    moving_time_s integer DEFAULT 0 NOT NULL,
    distance_m double precision DEFAULT 0 NOT NULL,
    steps integer DEFAULT 0 NOT NULL,
    avg_pace_sec_per_km double precision,
    avg_speed_mps double precision,
    is_demo boolean DEFAULT false NOT NULL,
    spectator_sharing_since timestamp with time zone,
    title text,
    CONSTRAINT runs_category_check CHECK ((category = ANY (ARRAY['5k'::text, '10k'::text, 'half'::text, 'marathon'::text, 'custom'::text]))),
    CONSTRAINT runs_status_check CHECK ((status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text]))),
    CONSTRAINT runs_title_check CHECK (((title IS NULL) OR ((char_length(title) >= 1) AND (char_length(title) <= 80))))
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    id text NOT NULL,
    applied_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_badges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_badges (
    user_id uuid NOT NULL,
    badge_id integer NOT NULL,
    earned_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_challenges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_challenges (
    user_id uuid NOT NULL,
    challenge_id integer NOT NULL,
    progress double precision DEFAULT 0 NOT NULL,
    completed_at timestamp with time zone
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    bib_number text NOT NULL,
    xp integer DEFAULT 0 NOT NULL,
    level integer DEFAULT 1 NOT NULL,
    total_distance_m double precision DEFAULT 0 NOT NULL,
    is_simulated boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    password_hash text
);


--
-- Name: badges id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badges ALTER COLUMN id SET DEFAULT nextval('public.badges_id_seq'::regclass);


--
-- Name: challenges id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges ALTER COLUMN id SET DEFAULT nextval('public.challenges_id_seq'::regclass);


--
-- Name: pois id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pois ALTER COLUMN id SET DEFAULT nextval('public.pois_id_seq'::regclass);


--
-- Name: run_points id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_points ALTER COLUMN id SET DEFAULT nextval('public.run_points_id_seq'::regclass);


--
-- Data for Name: badges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.badges (id, code, name, description, xp_reward) FROM stdin;
1	first_run	Prvi korak	Završi prvu trku.	40
2	first_5k	Prvih 5K	Pretrči bar 5 km u jednoj trci.	80
3	first_10k	Dvocifreno	Pretrči bar 10 km u jednoj trci.	100
4	half_hero	Polumaratonac	Završi polumaraton ili pretrči bar 21,1 km.	150
5	marathon_finisher	Maratonac	Završi maratonsku trku ili pretrči 42,2 km.	250
6	pace_pr	Lični rekord tempa	Završi trku od bar 1 km bržim tempom nego ikad pre.	80
7	streak_3	Serija	Trči tri kalendarska dana zaredom.	70
8	social	Ekipa	Dodaj bar tri prijatelja.	40
\.


--
-- Data for Name: challenges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.challenges (id, code, title, description, metric, target_value, xp_reward, week_start, week_end) FROM stdin;
1	rolling_km	Nedeljni kilometri	Pretrči 15 km u poslednjih 7 dana.	distance_m	15000	120	2026-12-01	2026-12-07
2	rolling_runs	Tri treninga	Završi tri trke u poslednjih 7 dana.	runs	3	80	2026-12-01	2026-12-07
3	rolling_long	Duži izlazak	Jedna trka od bar 5 km u poslednjih 7 dana.	long_run_m	5000	80	2026-12-01	2026-12-07
\.


--
-- Data for Name: courses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.courses (id, name, official_distance_m, measured_distance_m, geojson) FROM stdin;
marathon	Maraton	42195	43609	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.461618, 44.815788], [20.465569, 44.815217], [20.470665, 44.812419], [20.472126, 44.813381], [20.480281, 44.804106], [20.480116, 44.803531], [20.471604, 44.807046], [20.466769, 44.803089], [20.466589, 44.802678], [20.465573, 44.802594], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.454124, 44.810985], [20.452615, 44.81009], [20.451881, 44.809013], [20.451222, 44.805825], [20.450445, 44.804526], [20.449249, 44.80356], [20.447264, 44.802473], [20.445064, 44.800668], [20.442911, 44.798484], [20.442802, 44.797554], [20.443119, 44.797019], [20.443469, 44.796893], [20.437791, 44.795339], [20.433083, 44.794524], [20.427561, 44.792874], [20.427029, 44.79297], [20.426814, 44.793193], [20.425187, 44.801378], [20.423644, 44.802862], [20.413681, 44.808001], [20.411388, 44.806905], [20.410083, 44.806652], [20.408775, 44.806679], [20.407606, 44.806915], [20.405168, 44.807892], [20.404528, 44.807981], [20.404114, 44.808375], [20.400451, 44.809994], [20.408436, 44.819046], [20.408371, 44.819363], [20.409789, 44.820983], [20.410277, 44.821102], [20.412208, 44.823254], [20.412994, 44.824388], [20.412899, 44.8247], [20.413347, 44.824863], [20.414109, 44.824075], [20.415121, 44.823449], [20.430031, 44.816555], [20.434048, 44.814911], [20.434677, 44.814849], [20.437266, 44.817753], [20.421303, 44.824953], [20.420283, 44.825854], [20.419494, 44.82828], [20.412192, 44.827418], [20.410156, 44.833376], [20.418389, 44.834289], [20.41797, 44.836284], [20.417435, 44.83721], [20.412406, 44.843202], [20.409955, 44.845626], [20.405284, 44.842172], [20.408255, 44.839227], [20.409824, 44.839503], [20.411763, 44.838708], [20.410756, 44.837167], [20.409366, 44.835841], [20.413336, 44.824572], [20.41194, 44.82482], [20.408742, 44.82597], [20.401639, 44.818134], [20.400988, 44.817889], [20.400691, 44.817564], [20.398944, 44.818373], [20.398504, 44.818337], [20.398506, 44.818027], [20.404868, 44.815099], [20.40289, 44.812934], [20.402313, 44.813022], [20.396483, 44.815683], [20.394711, 44.816168], [20.393073, 44.814199], [20.391084, 44.812953], [20.388931, 44.812211], [20.386752, 44.811862], [20.386705, 44.812026], [20.387152, 44.812079], [20.386705, 44.812026], [20.386752, 44.811862], [20.384687, 44.811422], [20.376223, 44.807871], [20.378481, 44.805229], [20.381674, 44.806532], [20.381678, 44.806902], [20.384395, 44.808068], [20.386992, 44.804873], [20.387806, 44.803443], [20.39337, 44.804262], [20.399279, 44.80462], [20.399189, 44.807395], [20.399768, 44.809416], [20.403822, 44.813753], [20.412201, 44.809974], [20.412661, 44.810065], [20.41333, 44.810814], [20.413684, 44.810797], [20.425474, 44.805408], [20.426036, 44.805311], [20.433231, 44.813047], [20.433385, 44.813423], [20.432764, 44.813719], [20.433397, 44.814421], [20.433325, 44.814672], [20.432074, 44.815244], [20.432341, 44.815524], [20.435219, 44.81472], [20.437745, 44.814401], [20.439391, 44.814611], [20.443185, 44.814498], [20.452638, 44.815018], [20.452981, 44.814954], [20.45338, 44.814284], [20.45494, 44.813011], [20.453537, 44.812255], [20.451564, 44.81391], [20.450344, 44.815615], [20.449671, 44.818228], [20.449781, 44.819776], [20.44863, 44.820945], [20.446586, 44.822448], [20.446041, 44.824566], [20.446279, 44.825785], [20.447299, 44.826654], [20.451375, 44.827738], [20.452169, 44.827663], [20.465363, 44.820456], [20.467129, 44.818351], [20.468877, 44.816828], [20.463463, 44.816532], [20.462538, 44.81676], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461], [20.460295, 44.816222]]}
half	Polumaraton	21097.5	20973	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.461618, 44.815788], [20.465569, 44.815217], [20.470665, 44.812419], [20.472126, 44.813381], [20.478746, 44.805901], [20.476945, 44.804733], [20.471604, 44.807046], [20.466769, 44.803089], [20.466589, 44.802678], [20.465661, 44.802573], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.454124, 44.810985], [20.452615, 44.81009], [20.451881, 44.809013], [20.451222, 44.805825], [20.450445, 44.804526], [20.449249, 44.80356], [20.447264, 44.802473], [20.445064, 44.800668], [20.442911, 44.798484], [20.442802, 44.797554], [20.443119, 44.797019], [20.443469, 44.796893], [20.437791, 44.795339], [20.433083, 44.794524], [20.42746, 44.792863], [20.426823, 44.793153], [20.425187, 44.801378], [20.424623, 44.801745], [20.423957, 44.802618], [20.415712, 44.806932], [20.407401, 44.810981], [20.407123, 44.811273], [20.40303, 44.812869], [20.408436, 44.819046], [20.408371, 44.819363], [20.409789, 44.820983], [20.413409, 44.824021], [20.427978, 44.817499], [20.434362, 44.814935], [20.436437, 44.814496], [20.438048, 44.814397], [20.439391, 44.814611], [20.443185, 44.814498], [20.452638, 44.815018], [20.452981, 44.814954], [20.45338, 44.814284], [20.454172, 44.813717], [20.453972, 44.81377], [20.452582, 44.813186], [20.451564, 44.81391], [20.450188, 44.815938], [20.449642, 44.818488], [20.449781, 44.819776], [20.44863, 44.820945], [20.446586, 44.822448], [20.446041, 44.824566], [20.446279, 44.825785], [20.447299, 44.826654], [20.451764, 44.827762], [20.464528, 44.820969], [20.465713, 44.820204], [20.466139, 44.819681], [20.466991, 44.818485], [20.466731, 44.818523], [20.466442, 44.818238], [20.466043, 44.816647], [20.463365, 44.816532], [20.462538, 44.81676], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461], [20.460295, 44.816222]]}
10k	10K	10000	9990	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.461618, 44.815788], [20.465569, 44.815217], [20.470665, 44.812419], [20.472126, 44.813381], [20.480281, 44.804106], [20.480116, 44.803531], [20.471604, 44.807046], [20.466769, 44.803089], [20.466589, 44.802678], [20.465661, 44.802573], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.456258, 44.809476], [20.452487, 44.813293], [20.451564, 44.81391], [20.450344, 44.815615], [20.449671, 44.818228], [20.449781, 44.819776], [20.44863, 44.820945], [20.446586, 44.822448], [20.446041, 44.824566], [20.446107, 44.825454], [20.446457, 44.825986], [20.447646, 44.826839], [20.451375, 44.827738], [20.452169, 44.827663], [20.465635, 44.820289], [20.466122, 44.81994], [20.466991, 44.818485], [20.466731, 44.818523], [20.466442, 44.818238], [20.466043, 44.816647], [20.463365, 44.816532], [20.462538, 44.81676], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461], [20.460295, 44.816222]]}
5k	5K	5000	5000	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.461618, 44.815788], [20.465569, 44.815217], [20.470665, 44.812419], [20.472126, 44.813381], [20.480281, 44.804106], [20.480116, 44.803531], [20.471604, 44.807046], [20.466769, 44.803089], [20.466589, 44.802678], [20.465573, 44.802594], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.456061, 44.809619]]}
\.


--
-- Data for Name: feedback_submissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.feedback_submissions (runner_id, submission_id, category, message, created_at) FROM stdin;
\.


--
-- Data for Name: friendships; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.friendships (user_id, friend_id, created_at) FROM stdin;
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	2026-12-07 21:55:18.660355+01
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	2026-12-07 21:55:18.660355+01
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	747d74de-f4ec-4357-8064-7b8b8874f170	2026-12-07 21:55:18.660523+01
747d74de-f4ec-4357-8064-7b8b8874f170	a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	2026-12-07 21:55:18.660523+01
\.


--
-- Data for Name: live_positions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.live_positions (user_id, lat, lng, speed_mps, heading, distance_m, updated_at) FROM stdin;
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	44.807871	20.376223	4.9	0	28000	2026-12-07 21:55:18.653801+01
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	44.824075	20.414109	3.9	0	15000	2026-12-07 21:55:18.654837+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	44.794524	20.433083	3.3	0	8000	2026-12-07 21:55:18.657011+01
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	44.835841	20.409366	3.5	0	21000	2026-12-07 21:55:18.65798+01
980bf9f3-139f-47c9-b5db-56d2e197ae80	44.81009	20.452615	3.7	0	4500	2026-12-07 21:55:18.658512+01
4090e997-d33a-4df6-9366-fc98a6793b90	44.806915	20.407606	3.4	0	11000	2026-12-07 21:55:18.660195+01
\.


--
-- Data for Name: pois; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pois (id, course_id, name, kind, lat, lng, km, description) FROM stdin;
1	marathon	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
2	marathon	Cilj — Trg Republike	finish	44.8162216	20.4602953	43.6	Cilj je opet na Trgu Republike.
3	marathon	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
4	marathon	Kilometar 2	km	44.806502332731554	20.478173752809237	2	Oznaka na 2. kilometru izmerene staze.
5	marathon	Kilometar 3	km	44.80633893635428	20.473315786817057	3	Oznaka na 3. kilometru izmerene staze.
6	marathon	Kilometar 4	km	44.80337170371582	20.46429375734939	4	Oznaka na 4. kilometru izmerene staze.
7	marathon	Kilometar 5	km	44.80962050875243	20.456059993159396	5	Oznaka na 5. kilometru izmerene staze.
8	marathon	Kilometar 6	km	44.80468080763012	20.450537434407988	6	Oznaka na 6. kilometru izmerene staze.
9	marathon	Kilometar 7	km	44.79777762736776	20.442828274979373	7	Oznaka na 7. kilometru izmerene staze.
10	marathon	Kilometar 8	km	44.794464667534186	20.432884434014404	8	Oznaka na 8. kilometru izmerene staze.
11	marathon	Kilometar 9	km	44.79738594850915	20.425980369154303	9	Oznaka na 9. kilometru izmerene staze.
12	marathon	Kilometar 10	km	44.80469522088345	20.420089817499676	10	Oznaka na 10. kilometru izmerene staze.
13	marathon	Kilometar 11	km	44.80666538872798	20.40944862280984	11	Oznaka na 11. kilometru izmerene staze.
14	marathon	Kilometar 12	km	44.81139343082011	20.401685593631438	12	Oznaka na 12. kilometru izmerene staze.
15	marathon	Kilometar 13	km	44.81901713191152	20.408410283298924	13	Oznaka na 13. kilometru izmerene staze.
16	marathon	Kilometar 14	km	44.823470874050535	20.415085543825857	14	Oznaka na 14. kilometru izmerene staze.
17	marathon	Kilometar 15	km	44.818556428236235	20.425703105060133	15	Oznaka na 15. kilometru izmerene staze.
18	marathon	Kilometar 16	km	44.81619147161762	20.4358736709226	16	Oznaka na 16. kilometru izmerene staze.
19	marathon	Kilometar 17	km	44.82158711973138	20.428764191908762	17	Oznaka na 17. kilometru izmerene staze.
20	marathon	Kilometar 18	km	44.82737944796999	20.419786513832893	18	Oznaka na 18. kilometru izmerene staze.
21	marathon	Kilometar 19	km	44.830158444698405	20.41125560907761	19	Oznaka na 19. kilometru izmerene staze.
22	marathon	Kilometar 20	km	44.834253963693115	20.41807319376156	20	Oznaka na 20. kilometru izmerene staze.
23	marathon	Kilometar 21	km	44.84215022517327	20.413288851471627	21	Oznaka na 21. kilometru izmerene staze.
24	marathon	Kilometar 22	km	44.842170765740335	20.4052860482424	22	Oznaka na 22. kilometru izmerene staze.
25	marathon	Kilometar 23	km	44.83641154612141	20.409963895610822	23	Oznaka na 23. kilometru izmerene staze.
26	marathon	Kilometar 24	km	44.82780578370291	20.412196662844742	24	Oznaka na 24. kilometru izmerene staze.
27	marathon	Kilometar 25	km	44.82420674902338	20.40714385974117	25	Oznaka na 25. kilometru izmerene staze.
28	marathon	Kilometar 26	km	44.81803599645031	20.39967179142605	26	Oznaka na 26. kilometru izmerene staze.
29	marathon	Kilometar 27	km	44.813107623559745	20.403048586471108	27	Oznaka na 27. kilometru izmerene staze.
30	marathon	Kilometar 28	km	44.81435744582541	20.39320481018894	28	Oznaka na 28. kilometru izmerene staze.
31	marathon	Kilometar 29	km	44.81084340475691	20.383307909578146	29	Oznaka na 29. kilometru izmerene staze.
32	marathon	Kilometar 30	km	44.805260265329	20.378558666087834	30	Oznaka na 30. kilometru izmerene staze.
33	marathon	Kilometar 31	km	44.80475028456794	20.38706128727143	31	Oznaka na 31. kilometru izmerene staze.
34	marathon	Kilometar 32	km	44.804564096712205	20.39835693018768	32	Oznaka na 32. kilometru izmerene staze.
35	marathon	Kilometar 33	km	44.812331536238815	20.402493511124476	33	Oznaka na 33. kilometru izmerene staze.
36	marathon	Kilometar 34	km	44.810039785975896	20.412532229548855	34	Oznaka na 34. kilometru izmerene staze.
37	marathon	Kilometar 35	km	44.8065944163889	20.422878615082904	35	Oznaka na 35. kilometru izmerene staze.
38	marathon	Kilometar 36	km	44.81064616593387	20.430998057000892	36	Oznaka na 36. kilometru izmerene staze.
39	marathon	Kilometar 37	km	44.81462917761297	20.435937162243846	37	Oznaka na 37. kilometru izmerene staze.
40	marathon	Kilometar 38	km	44.81479277771658	20.448540196923727	38	Oznaka na 38. kilometru izmerene staze.
41	marathon	Kilometar 39	km	44.81390571692424	20.451569524151747	39	Oznaka na 39. kilometru izmerene staze.
42	marathon	Kilometar 40	km	44.82198386985465	20.447217076058227	40	Oznaka na 40. kilometru izmerene staze.
43	marathon	Kilometar 41	km	44.82755354471942	20.452368475400352	41	Oznaka na 41. kilometru izmerene staze.
44	marathon	Kilometar 42	km	44.82206670720244	20.46241463246929	42	Oznaka na 42. kilometru izmerene staze.
45	marathon	Kilometar 43	km	44.81667851986446	20.46615025853552	43	Oznaka na 43. kilometru izmerene staze.
46	marathon	Okrepna stanica 1	water	44.80591927670007	20.4743320368039	2.9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
47	marathon	Okrepna stanica 2	water	44.80624596292095	20.45130924906946	5.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
48	marathon	Okrepna stanica 3	water	44.794907681650464	20.42647309156498	8.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
49	marathon	Okrepna stanica 4	water	44.80910229288138	20.40246829846597	11.6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
50	marathon	Okrepna stanica 5	water	44.82083421056825	20.420776522701864	14.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
51	marathon	Okrepna stanica 6	water	44.82372684008342	20.42402027684557	17.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
52	marathon	Okrepna stanica 7	water	44.837125739184316	20.41748368200474	20.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
53	marathon	Okrepna stanica 8	water	44.83428084609466	20.40991520677515	23.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
54	marathon	Okrepna stanica 9	water	44.81789392849211	20.398794369971124	26.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
55	marathon	Okrepna stanica 10	water	44.81051227546674	20.382518657958954	29.1	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
56	marathon	Okrepna stanica 11	water	44.80454848509377	20.39809888651074	32	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
57	marathon	Okrepna stanica 12	water	44.80714577036348	20.421672380554728	34.9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
58	marathon	Okrepna stanica 13	water	44.81464967833848	20.445936895362202	37.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
59	marathon	Okrepna stanica 14	water	44.827056753677574	20.448813882975497	40.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
60	marathon	Trg Republike	viewing	44.8162216	20.4602953	43.6	Start, cilj i glavna gledališna zona.
61	marathon	Savski trg	viewing	44.808451	20.457228	4.8	Prolazak pored Savskog trga, oko 5. km na zvaničnom opisu.
62	marathon	Beogradski sajam	viewing	44.795339	20.437791	7.6	Deonica uz sajam, pre Mostа na Adi.
63	marathon	Most na Adi	viewing	44.793193	20.426814	8.5	Most je jedna od najotvorenijih tačaka za gledaoce.
64	marathon	Ušće	viewing	44.8217441	20.4328414	16.2	Kej i park Ušće, Novi Beograd. Tačka je orijentir blizu staze (565 m).
65	marathon	Slavija	viewing	44.802594	20.465573	3.9	Trg Slavija, blizu izlaska iz centra.
66	marathon	Palata Srbije	viewing	44.8196	20.4258	15.4	Kružni tok kod opštine Novi Beograd. Tačka je orijentir blizu staze (475 m).
67	marathon	Zemun, Glavna	viewing	44.8456259	20.4099553	21.5	Prolazak kroz Zemun.
68	marathon	Brankov most	viewing	44.8144984	20.4431848	37.6	Povratak u stari deo grada.
69	marathon	Kalemegdan	viewing	44.8209448	20.4486302	39.8	Završnica uz tvrđavu.
70	marathon	Tašmajdan	viewing	44.8070459	20.4716038	3.2	Park pored Takovske, rani deo staze.
71	half	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
72	half	Cilj — Trg Republike	finish	44.8162216	20.4602953	21	Cilj je opet na Trgu Republike.
73	half	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
74	half	Kilometar 2	km	44.80651496632879	20.478202300188958	2	Oznaka na 2. kilometru izmerene staze.
75	half	Kilometar 3	km	44.80546068986931	20.469666823925625	3	Oznaka na 3. kilometru izmerene staze.
76	half	Kilometar 4	km	44.80565764749016	20.460555800180813	4	Oznaka na 4. kilometru izmerene staze.
77	half	Kilometar 5	km	44.80993737143892	20.45251086306701	5	Oznaka na 5. kilometru izmerene staze.
78	half	Kilometar 6	km	44.802269817082056	20.44701686896354	6	Oznaka na 6. kilometru izmerene staze.
79	half	Kilometar 7	km	44.79602287985272	20.440289216358156	7	Oznaka na 7. kilometru izmerene staze.
80	half	Kilometar 8	km	44.793119733690254	20.42832912314286	8	Oznaka na 8. kilometru izmerene staze.
81	half	Kilometar 9	km	44.80086460349227	20.425288817603327	9	Oznaka na 9. kilometru izmerene staze.
82	half	Kilometar 10	km	44.8067366547205	20.41608572066559	10	Oznaka na 10. kilometru izmerene staze.
83	half	Kilometar 11	km	44.811831018805826	20.40569138847777	11	Oznaka na 11. kilometru izmerene staze.
84	half	Kilometar 12	km	44.81867901910616	20.408114621647798	12	Oznaka na 12. kilometru izmerene staze.
85	half	Kilometar 13	km	44.82276313440168	20.416218455259628	13	Oznaka na 13. kilometru izmerene staze.
86	half	Kilometar 14	km	44.817963352124565	20.426940432023812	14	Oznaka na 14. kilometru izmerene staze.
87	half	Kilometar 15	km	44.81444893103962	20.43837237940077	15	Oznaka na 15. kilometru izmerene staze.
88	half	Kilometar 16	km	44.81492786558107	20.450997750920262	16	Oznaka na 16. kilometru izmerene staze.
89	half	Kilometar 17	km	44.81740022917118	20.449875125179403	17	Oznaka na 17. kilometru izmerene staze.
90	half	Kilometar 18	km	44.82549122226568	20.446221618147217	18	Oznaka na 18. kilometru izmerene staze.
91	half	Kilometar 19	km	44.82523466867514	20.456512686650054	19	Oznaka na 19. kilometru izmerene staze.
92	half	Kilometar 20	km	44.819551315315096	20.4662310359305	20	Oznaka na 20. kilometru izmerene staze.
93	half	Okrepna stanica 1	water	44.80548708685949	20.469699078538078	3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
94	half	Okrepna stanica 2	water	44.8023226671764	20.44708128294433	6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
95	half	Okrepna stanica 3	water	44.800760824672246	20.425309463846226	9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
96	half	Okrepna stanica 4	water	44.818560289913734	20.40801072711822	12	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
97	half	Okrepna stanica 5	water	44.814410710821726	20.4381321073568	15	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
98	half	Okrepna stanica 6	water	44.82528358955519	20.44618106248818	18	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
99	10k	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
100	10k	Cilj — Trg Republike	finish	44.8162216	20.4602953	10	Cilj je opet na Trgu Republike.
101	10k	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
102	10k	Kilometar 2	km	44.806502332731554	20.478173752809237	2	Oznaka na 2. kilometru izmerene staze.
103	10k	Kilometar 3	km	44.80633893635428	20.473315786817057	3	Oznaka na 3. kilometru izmerene staze.
104	10k	Kilometar 4	km	44.803386185574624	20.464315149343875	4	Oznaka na 4. kilometru izmerene staze.
105	10k	Kilometar 5	km	44.80963925582479	20.45609672451126	5	Oznaka na 5. kilometru izmerene staze.
106	10k	Kilometar 6	km	44.81730680008347	20.449908535227596	6	Oznaka na 6. kilometru izmerene staze.
107	10k	Kilometar 7	km	44.82540450094872	20.446103525451054	7	Oznaka na 7. kilometru izmerene staze.
108	10k	Kilometar 8	km	44.82534279278616	20.456405263770705	8	Oznaka na 8. kilometru izmerene staze.
109	10k	Kilometar 9	km	44.81972644667994	20.466249678205465	9	Oznaka na 9. kilometru izmerene staze.
110	10k	Okrepna stanica 1	water	44.80586573734574	20.47016175343412	3.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
111	10k	Okrepna stanica 2	water	44.82240057760654	20.44665035795138	6.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
112	5k	Start — Trg Republike	start	44.816222	20.460295	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
113	5k	Cilj — Trg Republike	finish	44.80961939332574	20.456061379673226	5	Cilj je opet na Trgu Republike.
114	5k	Kilometar 1	km	44.81277783953018	20.471209973548433	1	Oznaka na 1. kilometru izmerene staze.
115	5k	Kilometar 2	km	44.8065028890584	20.478173546601482	2	Oznaka na 2. kilometru izmerene staze.
116	5k	Kilometar 3	km	44.80633859051019	20.47331707811587	3	Oznaka na 3. kilometru izmerene staze.
117	5k	Kilometar 4	km	44.80337073814907	20.464295345607415	4	Oznaka na 4. kilometru izmerene staze.
118	5k	Okrepna stanica 1	water	44.80407669103772	20.478794542784335	2.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
\.


--
-- Data for Name: run_points; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.run_points (id, run_id, seq, lat, lng, altitude_m, speed_mps, recorded_at) FROM stdin;
1	0024456d-381a-4bb4-8a01-32d855601498	0	44.816222	20.460295	\N	2.777953435781921	2026-12-05 18:15:00+01
2	0024456d-381a-4bb4-8a01-32d855601498	1	44.815217	20.465569	\N	2.777953435781921	2026-12-05 18:18:06.833+01
3	0024456d-381a-4bb4-8a01-32d855601498	2	44.812419	20.470665	\N	2.777953435781921	2026-12-05 18:21:13.666+01
4	0024456d-381a-4bb4-8a01-32d855601498	3	44.813381	20.472126	\N	2.777953435781921	2026-12-05 18:24:20.5+01
5	0024456d-381a-4bb4-8a01-32d855601498	4	44.804106	20.480281	\N	2.777953435781921	2026-12-05 18:27:27.333+01
6	0024456d-381a-4bb4-8a01-32d855601498	5	44.807046	20.471604	\N	2.777953435781921	2026-12-05 18:30:34.166+01
7	0024456d-381a-4bb4-8a01-32d855601498	6	44.80674956097153	20.471241785518668	\N	2.777953435781921	2026-12-05 18:33:41+01
8	28514fcb-5534-4f6b-ae98-a21285319f4b	0	44.816222	20.460295	\N	2.777846335305549	2026-12-06 19:15:00+01
9	28514fcb-5534-4f6b-ae98-a21285319f4b	1	44.815217	20.465569	\N	2.777846335305549	2026-12-06 19:18:37.571+01
10	28514fcb-5534-4f6b-ae98-a21285319f4b	2	44.812419	20.470665	\N	2.777846335305549	2026-12-06 19:22:15.142+01
11	28514fcb-5534-4f6b-ae98-a21285319f4b	3	44.813381	20.472126	\N	2.777846335305549	2026-12-06 19:25:52.714+01
12	28514fcb-5534-4f6b-ae98-a21285319f4b	4	44.804106	20.480281	\N	2.777846335305549	2026-12-06 19:29:30.285+01
13	28514fcb-5534-4f6b-ae98-a21285319f4b	5	44.807046	20.471604	\N	2.777846335305549	2026-12-06 19:33:07.857+01
14	28514fcb-5534-4f6b-ae98-a21285319f4b	6	44.803089	20.466769	\N	2.777846335305549	2026-12-06 19:36:45.428+01
15	28514fcb-5534-4f6b-ae98-a21285319f4b	7	44.80571136005021	20.46044526323805	\N	2.777846335305549	2026-12-06 19:40:23+01
16	956482c9-ce48-46f1-b495-33902a44683f	0	44.816222	20.460295	\N	3.9527397019330026	2026-11-17 08:15:00+01
17	956482c9-ce48-46f1-b495-33902a44683f	1	44.815217	20.465569	\N	3.9527397019330026	2026-11-17 08:16:49.867+01
18	956482c9-ce48-46f1-b495-33902a44683f	2	44.812419	20.470665	\N	3.9527397019330026	2026-11-17 08:18:39.734+01
19	956482c9-ce48-46f1-b495-33902a44683f	3	44.813381	20.472126	\N	3.9527397019330026	2026-11-17 08:20:29.602+01
20	956482c9-ce48-46f1-b495-33902a44683f	4	44.804106	20.480281	\N	3.9527397019330026	2026-11-17 08:22:19.469+01
21	956482c9-ce48-46f1-b495-33902a44683f	5	44.807046	20.471604	\N	3.9527397019330026	2026-11-17 08:24:09.336+01
22	956482c9-ce48-46f1-b495-33902a44683f	6	44.803089	20.466769	\N	3.9527397019330026	2026-11-17 08:25:59.204+01
23	956482c9-ce48-46f1-b495-33902a44683f	7	44.807846	20.456934	\N	3.9527397019330026	2026-11-17 08:27:49.071+01
24	956482c9-ce48-46f1-b495-33902a44683f	8	44.810985	20.454124	\N	3.9527397019330026	2026-11-17 08:29:38.938+01
25	956482c9-ce48-46f1-b495-33902a44683f	9	44.81009	20.452615	\N	3.9527397019330026	2026-11-17 08:31:28.806+01
26	956482c9-ce48-46f1-b495-33902a44683f	10	44.805825	20.451222	\N	3.9527397019330026	2026-11-17 08:33:18.673+01
27	956482c9-ce48-46f1-b495-33902a44683f	11	44.804526	20.450445	\N	3.9527397019330026	2026-11-17 08:35:08.54+01
28	956482c9-ce48-46f1-b495-33902a44683f	12	44.80356	20.449249	\N	3.9527397019330026	2026-11-17 08:36:58.408+01
29	956482c9-ce48-46f1-b495-33902a44683f	13	44.802473	20.447264	\N	3.9527397019330026	2026-11-17 08:38:48.275+01
30	956482c9-ce48-46f1-b495-33902a44683f	14	44.800668	20.445064	\N	3.9527397019330026	2026-11-17 08:40:38.142+01
31	956482c9-ce48-46f1-b495-33902a44683f	15	44.798484	20.442911	\N	3.9527397019330026	2026-11-17 08:42:28.01+01
32	956482c9-ce48-46f1-b495-33902a44683f	16	44.797019	20.443119	\N	3.9527397019330026	2026-11-17 08:44:17.877+01
33	956482c9-ce48-46f1-b495-33902a44683f	17	44.795339	20.437791	\N	3.9527397019330026	2026-11-17 08:46:07.744+01
34	956482c9-ce48-46f1-b495-33902a44683f	18	44.794524	20.433083	\N	3.9527397019330026	2026-11-17 08:47:57.612+01
35	956482c9-ce48-46f1-b495-33902a44683f	19	44.792874	20.427561	\N	3.9527397019330026	2026-11-17 08:49:47.479+01
36	956482c9-ce48-46f1-b495-33902a44683f	20	44.801378	20.425187	\N	3.9527397019330026	2026-11-17 08:51:37.346+01
37	956482c9-ce48-46f1-b495-33902a44683f	21	44.802862	20.423644	\N	3.9527397019330026	2026-11-17 08:53:27.214+01
38	956482c9-ce48-46f1-b495-33902a44683f	22	44.808001	20.413681	\N	3.9527397019330026	2026-11-17 08:55:17.081+01
39	956482c9-ce48-46f1-b495-33902a44683f	23	44.806905	20.411388	\N	3.9527397019330026	2026-11-17 08:57:06.948+01
40	956482c9-ce48-46f1-b495-33902a44683f	24	44.806679	20.408775	\N	3.9527397019330026	2026-11-17 08:58:56.816+01
41	956482c9-ce48-46f1-b495-33902a44683f	25	44.807892	20.405168	\N	3.9527397019330026	2026-11-17 09:00:46.683+01
42	956482c9-ce48-46f1-b495-33902a44683f	26	44.809994	20.400451	\N	3.9527397019330026	2026-11-17 09:02:36.551+01
43	956482c9-ce48-46f1-b495-33902a44683f	27	44.819046	20.408436	\N	3.9527397019330026	2026-11-17 09:04:26.418+01
44	956482c9-ce48-46f1-b495-33902a44683f	28	44.820983	20.409789	\N	3.9527397019330026	2026-11-17 09:06:16.285+01
45	956482c9-ce48-46f1-b495-33902a44683f	29	44.823254	20.412208	\N	3.9527397019330026	2026-11-17 09:08:06.153+01
46	956482c9-ce48-46f1-b495-33902a44683f	30	44.824388	20.412994	\N	3.9527397019330026	2026-11-17 09:09:56.02+01
47	956482c9-ce48-46f1-b495-33902a44683f	31	44.824075	20.414109	\N	3.9527397019330026	2026-11-17 09:11:45.887+01
48	956482c9-ce48-46f1-b495-33902a44683f	32	44.816555	20.430031	\N	3.9527397019330026	2026-11-17 09:13:35.755+01
49	956482c9-ce48-46f1-b495-33902a44683f	33	44.814911	20.434048	\N	3.9527397019330026	2026-11-17 09:15:25.622+01
50	956482c9-ce48-46f1-b495-33902a44683f	34	44.817753	20.437266	\N	3.9527397019330026	2026-11-17 09:17:15.489+01
51	956482c9-ce48-46f1-b495-33902a44683f	35	44.824953	20.421303	\N	3.9527397019330026	2026-11-17 09:19:05.357+01
52	956482c9-ce48-46f1-b495-33902a44683f	36	44.82828	20.419494	\N	3.9527397019330026	2026-11-17 09:20:55.224+01
53	956482c9-ce48-46f1-b495-33902a44683f	37	44.827418	20.412192	\N	3.9527397019330026	2026-11-17 09:22:45.091+01
54	956482c9-ce48-46f1-b495-33902a44683f	38	44.833376	20.410156	\N	3.9527397019330026	2026-11-17 09:24:34.959+01
55	956482c9-ce48-46f1-b495-33902a44683f	39	44.834289	20.418389	\N	3.9527397019330026	2026-11-17 09:26:24.826+01
56	956482c9-ce48-46f1-b495-33902a44683f	40	44.836284	20.41797	\N	3.9527397019330026	2026-11-17 09:28:14.693+01
57	956482c9-ce48-46f1-b495-33902a44683f	41	44.843202	20.412406	\N	3.9527397019330026	2026-11-17 09:30:04.561+01
58	956482c9-ce48-46f1-b495-33902a44683f	42	44.845626	20.409955	\N	3.9527397019330026	2026-11-17 09:31:54.428+01
59	956482c9-ce48-46f1-b495-33902a44683f	43	44.842172	20.405284	\N	3.9527397019330026	2026-11-17 09:33:44.295+01
60	956482c9-ce48-46f1-b495-33902a44683f	44	44.839227	20.408255	\N	3.9527397019330026	2026-11-17 09:35:34.163+01
61	956482c9-ce48-46f1-b495-33902a44683f	45	44.838708	20.411763	\N	3.9527397019330026	2026-11-17 09:37:24.03+01
62	956482c9-ce48-46f1-b495-33902a44683f	46	44.837167	20.410756	\N	3.9527397019330026	2026-11-17 09:39:13.897+01
63	956482c9-ce48-46f1-b495-33902a44683f	47	44.835841	20.409366	\N	3.9527397019330026	2026-11-17 09:41:03.765+01
64	956482c9-ce48-46f1-b495-33902a44683f	48	44.824572	20.413336	\N	3.9527397019330026	2026-11-17 09:42:53.632+01
65	956482c9-ce48-46f1-b495-33902a44683f	49	44.82597	20.408742	\N	3.9527397019330026	2026-11-17 09:44:43.5+01
66	956482c9-ce48-46f1-b495-33902a44683f	50	44.818134	20.401639	\N	3.9527397019330026	2026-11-17 09:46:33.367+01
67	956482c9-ce48-46f1-b495-33902a44683f	51	44.818373	20.398944	\N	3.9527397019330026	2026-11-17 09:48:23.234+01
68	956482c9-ce48-46f1-b495-33902a44683f	52	44.815099	20.404868	\N	3.9527397019330026	2026-11-17 09:50:13.102+01
69	956482c9-ce48-46f1-b495-33902a44683f	53	44.812934	20.40289	\N	3.9527397019330026	2026-11-17 09:52:02.969+01
70	956482c9-ce48-46f1-b495-33902a44683f	54	44.815683	20.396483	\N	3.9527397019330026	2026-11-17 09:53:52.836+01
71	956482c9-ce48-46f1-b495-33902a44683f	55	44.816168	20.394711	\N	3.9527397019330026	2026-11-17 09:55:42.704+01
72	956482c9-ce48-46f1-b495-33902a44683f	56	44.814199	20.393073	\N	3.9527397019330026	2026-11-17 09:57:32.571+01
73	956482c9-ce48-46f1-b495-33902a44683f	57	44.812953	20.391084	\N	3.9527397019330026	2026-11-17 09:59:22.438+01
74	956482c9-ce48-46f1-b495-33902a44683f	58	44.812211	20.388931	\N	3.9527397019330026	2026-11-17 10:01:12.306+01
75	956482c9-ce48-46f1-b495-33902a44683f	59	44.811862	20.386752	\N	3.9527397019330026	2026-11-17 10:03:02.173+01
76	956482c9-ce48-46f1-b495-33902a44683f	60	44.811422	20.384687	\N	3.9527397019330026	2026-11-17 10:04:52.04+01
77	956482c9-ce48-46f1-b495-33902a44683f	61	44.807871	20.376223	\N	3.9527397019330026	2026-11-17 10:06:41.908+01
78	956482c9-ce48-46f1-b495-33902a44683f	62	44.805229	20.378481	\N	3.9527397019330026	2026-11-17 10:08:31.775+01
79	956482c9-ce48-46f1-b495-33902a44683f	63	44.806532	20.381674	\N	3.9527397019330026	2026-11-17 10:10:21.642+01
80	956482c9-ce48-46f1-b495-33902a44683f	64	44.808068	20.384395	\N	3.9527397019330026	2026-11-17 10:12:11.51+01
81	956482c9-ce48-46f1-b495-33902a44683f	65	44.804873	20.386992	\N	3.9527397019330026	2026-11-17 10:14:01.377+01
82	956482c9-ce48-46f1-b495-33902a44683f	66	44.803443	20.387806	\N	3.9527397019330026	2026-11-17 10:15:51.244+01
83	956482c9-ce48-46f1-b495-33902a44683f	67	44.804262	20.39337	\N	3.9527397019330026	2026-11-17 10:17:41.112+01
84	956482c9-ce48-46f1-b495-33902a44683f	68	44.80462	20.399279	\N	3.9527397019330026	2026-11-17 10:19:30.979+01
85	956482c9-ce48-46f1-b495-33902a44683f	69	44.807395	20.399189	\N	3.9527397019330026	2026-11-17 10:21:20.846+01
86	956482c9-ce48-46f1-b495-33902a44683f	70	44.809416	20.399768	\N	3.9527397019330026	2026-11-17 10:23:10.714+01
87	956482c9-ce48-46f1-b495-33902a44683f	71	44.813753	20.403822	\N	3.9527397019330026	2026-11-17 10:25:00.581+01
88	956482c9-ce48-46f1-b495-33902a44683f	72	44.809974	20.412201	\N	3.9527397019330026	2026-11-17 10:26:50.448+01
89	956482c9-ce48-46f1-b495-33902a44683f	73	44.810797	20.413684	\N	3.9527397019330026	2026-11-17 10:28:40.316+01
90	956482c9-ce48-46f1-b495-33902a44683f	74	44.805408	20.425474	\N	3.9527397019330026	2026-11-17 10:30:30.183+01
91	956482c9-ce48-46f1-b495-33902a44683f	75	44.813047	20.433231	\N	3.9527397019330026	2026-11-17 10:32:20.051+01
92	956482c9-ce48-46f1-b495-33902a44683f	76	44.814421	20.433397	\N	3.9527397019330026	2026-11-17 10:34:09.918+01
93	956482c9-ce48-46f1-b495-33902a44683f	77	44.815244	20.432074	\N	3.9527397019330026	2026-11-17 10:35:59.785+01
94	956482c9-ce48-46f1-b495-33902a44683f	78	44.81472	20.435219	\N	3.9527397019330026	2026-11-17 10:37:49.653+01
95	956482c9-ce48-46f1-b495-33902a44683f	79	44.814401	20.437745	\N	3.9527397019330026	2026-11-17 10:39:39.52+01
96	956482c9-ce48-46f1-b495-33902a44683f	80	44.814498	20.443185	\N	3.9527397019330026	2026-11-17 10:41:29.387+01
97	956482c9-ce48-46f1-b495-33902a44683f	81	44.815018	20.452638	\N	3.9527397019330026	2026-11-17 10:43:19.255+01
98	956482c9-ce48-46f1-b495-33902a44683f	82	44.813011	20.45494	\N	3.9527397019330026	2026-11-17 10:45:09.122+01
99	956482c9-ce48-46f1-b495-33902a44683f	83	44.81391	20.451564	\N	3.9527397019330026	2026-11-17 10:46:58.989+01
100	956482c9-ce48-46f1-b495-33902a44683f	84	44.815615	20.450344	\N	3.9527397019330026	2026-11-17 10:48:48.857+01
101	956482c9-ce48-46f1-b495-33902a44683f	85	44.818228	20.449671	\N	3.9527397019330026	2026-11-17 10:50:38.724+01
102	956482c9-ce48-46f1-b495-33902a44683f	86	44.819776	20.449781	\N	3.9527397019330026	2026-11-17 10:52:28.591+01
103	956482c9-ce48-46f1-b495-33902a44683f	87	44.820945	20.44863	\N	3.9527397019330026	2026-11-17 10:54:18.459+01
104	956482c9-ce48-46f1-b495-33902a44683f	88	44.822448	20.446586	\N	3.9527397019330026	2026-11-17 10:56:08.326+01
105	956482c9-ce48-46f1-b495-33902a44683f	89	44.824566	20.446041	\N	3.9527397019330026	2026-11-17 10:57:58.193+01
106	956482c9-ce48-46f1-b495-33902a44683f	90	44.826654	20.447299	\N	3.9527397019330026	2026-11-17 10:59:48.061+01
107	956482c9-ce48-46f1-b495-33902a44683f	91	44.827738	20.451375	\N	3.9527397019330026	2026-11-17 11:01:37.928+01
108	956482c9-ce48-46f1-b495-33902a44683f	92	44.820456	20.465363	\N	3.9527397019330026	2026-11-17 11:03:27.795+01
109	956482c9-ce48-46f1-b495-33902a44683f	93	44.818351	20.467129	\N	3.9527397019330026	2026-11-17 11:05:17.663+01
110	956482c9-ce48-46f1-b495-33902a44683f	94	44.816828	20.468877	\N	3.9527397019330026	2026-11-17 11:07:07.53+01
111	956482c9-ce48-46f1-b495-33902a44683f	95	44.816532	20.463463	\N	3.9527397019330026	2026-11-17 11:08:57.397+01
112	956482c9-ce48-46f1-b495-33902a44683f	96	44.815727	20.462305	\N	3.9527397019330026	2026-11-17 11:10:47.265+01
113	956482c9-ce48-46f1-b495-33902a44683f	97	44.816461	20.460646	\N	3.9527397019330026	2026-11-17 11:12:37.132+01
114	956482c9-ce48-46f1-b495-33902a44683f	98	44.816222	20.460295	\N	3.9527397019330026	2026-11-17 11:14:27+01
115	ef32f1ba-a402-4319-bbdb-c0212bec7718	0	44.816222	20.460295	\N	3.817071333605547	2026-11-19 09:15:00+01
116	ef32f1ba-a402-4319-bbdb-c0212bec7718	1	44.815217	20.465569	\N	3.817071333605547	2026-11-19 09:16:43.903+01
117	ef32f1ba-a402-4319-bbdb-c0212bec7718	2	44.812419	20.470665	\N	3.817071333605547	2026-11-19 09:18:27.807+01
118	ef32f1ba-a402-4319-bbdb-c0212bec7718	3	44.813381	20.472126	\N	3.817071333605547	2026-11-19 09:20:11.711+01
119	ef32f1ba-a402-4319-bbdb-c0212bec7718	4	44.805901	20.478746	\N	3.817071333605547	2026-11-19 09:21:55.615+01
120	ef32f1ba-a402-4319-bbdb-c0212bec7718	5	44.804733	20.476945	\N	3.817071333605547	2026-11-19 09:23:39.519+01
121	ef32f1ba-a402-4319-bbdb-c0212bec7718	6	44.807046	20.471604	\N	3.817071333605547	2026-11-19 09:25:23.423+01
122	ef32f1ba-a402-4319-bbdb-c0212bec7718	7	44.803089	20.466769	\N	3.817071333605547	2026-11-19 09:27:07.326+01
123	ef32f1ba-a402-4319-bbdb-c0212bec7718	8	44.807846	20.456934	\N	3.817071333605547	2026-11-19 09:28:51.23+01
124	ef32f1ba-a402-4319-bbdb-c0212bec7718	9	44.810985	20.454124	\N	3.817071333605547	2026-11-19 09:30:35.134+01
125	ef32f1ba-a402-4319-bbdb-c0212bec7718	10	44.81009	20.452615	\N	3.817071333605547	2026-11-19 09:32:19.038+01
126	ef32f1ba-a402-4319-bbdb-c0212bec7718	11	44.805825	20.451222	\N	3.817071333605547	2026-11-19 09:34:02.942+01
127	ef32f1ba-a402-4319-bbdb-c0212bec7718	12	44.804526	20.450445	\N	3.817071333605547	2026-11-19 09:35:46.846+01
128	ef32f1ba-a402-4319-bbdb-c0212bec7718	13	44.80356	20.449249	\N	3.817071333605547	2026-11-19 09:37:30.75+01
129	ef32f1ba-a402-4319-bbdb-c0212bec7718	14	44.802473	20.447264	\N	3.817071333605547	2026-11-19 09:39:14.653+01
130	ef32f1ba-a402-4319-bbdb-c0212bec7718	15	44.800668	20.445064	\N	3.817071333605547	2026-11-19 09:40:58.557+01
131	ef32f1ba-a402-4319-bbdb-c0212bec7718	16	44.798484	20.442911	\N	3.817071333605547	2026-11-19 09:42:42.461+01
132	ef32f1ba-a402-4319-bbdb-c0212bec7718	17	44.797019	20.443119	\N	3.817071333605547	2026-11-19 09:44:26.365+01
133	ef32f1ba-a402-4319-bbdb-c0212bec7718	18	44.795339	20.437791	\N	3.817071333605547	2026-11-19 09:46:10.269+01
134	ef32f1ba-a402-4319-bbdb-c0212bec7718	19	44.794524	20.433083	\N	3.817071333605547	2026-11-19 09:47:54.173+01
135	ef32f1ba-a402-4319-bbdb-c0212bec7718	20	44.792863	20.42746	\N	3.817071333605547	2026-11-19 09:49:38.076+01
136	ef32f1ba-a402-4319-bbdb-c0212bec7718	21	44.801378	20.425187	\N	3.817071333605547	2026-11-19 09:51:21.98+01
137	ef32f1ba-a402-4319-bbdb-c0212bec7718	22	44.802618	20.423957	\N	3.817071333605547	2026-11-19 09:53:05.884+01
138	ef32f1ba-a402-4319-bbdb-c0212bec7718	23	44.806932	20.415712	\N	3.817071333605547	2026-11-19 09:54:49.788+01
139	ef32f1ba-a402-4319-bbdb-c0212bec7718	24	44.810981	20.407401	\N	3.817071333605547	2026-11-19 09:56:33.692+01
140	ef32f1ba-a402-4319-bbdb-c0212bec7718	25	44.812869	20.40303	\N	3.817071333605547	2026-11-19 09:58:17.596+01
141	ef32f1ba-a402-4319-bbdb-c0212bec7718	26	44.819046	20.408436	\N	3.817071333605547	2026-11-19 10:00:01.5+01
142	ef32f1ba-a402-4319-bbdb-c0212bec7718	27	44.820983	20.409789	\N	3.817071333605547	2026-11-19 10:01:45.403+01
143	ef32f1ba-a402-4319-bbdb-c0212bec7718	28	44.824021	20.413409	\N	3.817071333605547	2026-11-19 10:03:29.307+01
144	ef32f1ba-a402-4319-bbdb-c0212bec7718	29	44.817499	20.427978	\N	3.817071333605547	2026-11-19 10:05:13.211+01
145	ef32f1ba-a402-4319-bbdb-c0212bec7718	30	44.814935	20.434362	\N	3.817071333605547	2026-11-19 10:06:57.115+01
146	ef32f1ba-a402-4319-bbdb-c0212bec7718	31	44.814496	20.436437	\N	3.817071333605547	2026-11-19 10:08:41.019+01
147	ef32f1ba-a402-4319-bbdb-c0212bec7718	32	44.814611	20.439391	\N	3.817071333605547	2026-11-19 10:10:24.923+01
148	ef32f1ba-a402-4319-bbdb-c0212bec7718	33	44.814498	20.443185	\N	3.817071333605547	2026-11-19 10:12:08.826+01
149	ef32f1ba-a402-4319-bbdb-c0212bec7718	34	44.815018	20.452638	\N	3.817071333605547	2026-11-19 10:13:52.73+01
150	ef32f1ba-a402-4319-bbdb-c0212bec7718	35	44.813717	20.454172	\N	3.817071333605547	2026-11-19 10:15:36.634+01
151	ef32f1ba-a402-4319-bbdb-c0212bec7718	36	44.813186	20.452582	\N	3.817071333605547	2026-11-19 10:17:20.538+01
152	ef32f1ba-a402-4319-bbdb-c0212bec7718	37	44.815938	20.450188	\N	3.817071333605547	2026-11-19 10:19:04.442+01
153	ef32f1ba-a402-4319-bbdb-c0212bec7718	38	44.818488	20.449642	\N	3.817071333605547	2026-11-19 10:20:48.346+01
154	ef32f1ba-a402-4319-bbdb-c0212bec7718	39	44.819776	20.449781	\N	3.817071333605547	2026-11-19 10:22:32.25+01
155	ef32f1ba-a402-4319-bbdb-c0212bec7718	40	44.820945	20.44863	\N	3.817071333605547	2026-11-19 10:24:16.153+01
156	ef32f1ba-a402-4319-bbdb-c0212bec7718	41	44.822448	20.446586	\N	3.817071333605547	2026-11-19 10:26:00.057+01
157	ef32f1ba-a402-4319-bbdb-c0212bec7718	42	44.824566	20.446041	\N	3.817071333605547	2026-11-19 10:27:43.961+01
158	ef32f1ba-a402-4319-bbdb-c0212bec7718	43	44.826654	20.447299	\N	3.817071333605547	2026-11-19 10:29:27.865+01
159	ef32f1ba-a402-4319-bbdb-c0212bec7718	44	44.827762	20.451764	\N	3.817071333605547	2026-11-19 10:31:11.769+01
160	ef32f1ba-a402-4319-bbdb-c0212bec7718	45	44.820969	20.464528	\N	3.817071333605547	2026-11-19 10:32:55.673+01
161	ef32f1ba-a402-4319-bbdb-c0212bec7718	46	44.819681	20.466139	\N	3.817071333605547	2026-11-19 10:34:39.576+01
162	ef32f1ba-a402-4319-bbdb-c0212bec7718	47	44.818485	20.466991	\N	3.817071333605547	2026-11-19 10:36:23.48+01
163	ef32f1ba-a402-4319-bbdb-c0212bec7718	48	44.816647	20.466043	\N	3.817071333605547	2026-11-19 10:38:07.384+01
164	ef32f1ba-a402-4319-bbdb-c0212bec7718	49	44.816532	20.463365	\N	3.817071333605547	2026-11-19 10:39:51.288+01
165	ef32f1ba-a402-4319-bbdb-c0212bec7718	50	44.815727	20.462305	\N	3.817071333605547	2026-11-19 10:41:35.192+01
166	ef32f1ba-a402-4319-bbdb-c0212bec7718	51	44.816461	20.460646	\N	3.817071333605547	2026-11-19 10:43:19.096+01
167	ef32f1ba-a402-4319-bbdb-c0212bec7718	52	44.816222	20.460295	\N	3.817071333605547	2026-11-19 10:45:03+01
168	60f5abd8-d73c-42bd-9d01-4e2d180793c7	0	44.816222	20.460295	\N	4.200070131101369	2026-12-01 17:15:00+01
169	60f5abd8-d73c-42bd-9d01-4e2d180793c7	1	44.815217	20.465569	\N	4.200070131101369	2026-12-01 17:17:22.875+01
170	60f5abd8-d73c-42bd-9d01-4e2d180793c7	2	44.812419	20.470665	\N	4.200070131101369	2026-12-01 17:19:45.75+01
171	60f5abd8-d73c-42bd-9d01-4e2d180793c7	3	44.813381	20.472126	\N	4.200070131101369	2026-12-01 17:22:08.625+01
172	60f5abd8-d73c-42bd-9d01-4e2d180793c7	4	44.804106	20.480281	\N	4.200070131101369	2026-12-01 17:24:31.5+01
173	60f5abd8-d73c-42bd-9d01-4e2d180793c7	5	44.807046	20.471604	\N	4.200070131101369	2026-12-01 17:26:54.375+01
174	60f5abd8-d73c-42bd-9d01-4e2d180793c7	6	44.803089	20.466769	\N	4.200070131101369	2026-12-01 17:29:17.25+01
175	60f5abd8-d73c-42bd-9d01-4e2d180793c7	7	44.807846	20.456934	\N	4.200070131101369	2026-12-01 17:31:40.125+01
176	60f5abd8-d73c-42bd-9d01-4e2d180793c7	8	44.809619	20.456061	\N	4.200070131101369	2026-12-01 17:34:03+01
177	24386920-e361-4142-b8eb-5055e69bc56d	0	44.816222	20.460295	\N	3.448385221522024	2026-11-29 18:15:00+01
178	24386920-e361-4142-b8eb-5055e69bc56d	1	44.815217	20.465569	\N	3.448385221522024	2026-11-29 18:16:56.833+01
179	24386920-e361-4142-b8eb-5055e69bc56d	2	44.812419	20.470665	\N	3.448385221522024	2026-11-29 18:18:53.666+01
180	24386920-e361-4142-b8eb-5055e69bc56d	3	44.813381	20.472126	\N	3.448385221522024	2026-11-29 18:20:50.5+01
181	24386920-e361-4142-b8eb-5055e69bc56d	4	44.804106	20.480281	\N	3.448385221522024	2026-11-29 18:22:47.333+01
182	24386920-e361-4142-b8eb-5055e69bc56d	5	44.807046	20.471604	\N	3.448385221522024	2026-11-29 18:24:44.166+01
183	24386920-e361-4142-b8eb-5055e69bc56d	6	44.803089	20.466769	\N	3.448385221522024	2026-11-29 18:26:41+01
184	24386920-e361-4142-b8eb-5055e69bc56d	7	44.807846	20.456934	\N	3.448385221522024	2026-11-29 18:28:37.833+01
185	24386920-e361-4142-b8eb-5055e69bc56d	8	44.809476	20.456258	\N	3.448385221522024	2026-11-29 18:30:34.666+01
186	24386920-e361-4142-b8eb-5055e69bc56d	9	44.813293	20.452487	\N	3.448385221522024	2026-11-29 18:32:31.5+01
187	24386920-e361-4142-b8eb-5055e69bc56d	10	44.815615	20.450344	\N	3.448385221522024	2026-11-29 18:34:28.333+01
188	24386920-e361-4142-b8eb-5055e69bc56d	11	44.818228	20.449671	\N	3.448385221522024	2026-11-29 18:36:25.166+01
189	24386920-e361-4142-b8eb-5055e69bc56d	12	44.819776	20.449781	\N	3.448385221522024	2026-11-29 18:38:22+01
190	24386920-e361-4142-b8eb-5055e69bc56d	13	44.820945	20.44863	\N	3.448385221522024	2026-11-29 18:40:18.833+01
191	24386920-e361-4142-b8eb-5055e69bc56d	14	44.822448	20.446586	\N	3.448385221522024	2026-11-29 18:42:15.666+01
192	24386920-e361-4142-b8eb-5055e69bc56d	15	44.824566	20.446041	\N	3.448385221522024	2026-11-29 18:44:12.5+01
193	24386920-e361-4142-b8eb-5055e69bc56d	16	44.825986	20.446457	\N	3.448385221522024	2026-11-29 18:46:09.333+01
194	24386920-e361-4142-b8eb-5055e69bc56d	17	44.827738	20.451375	\N	3.448385221522024	2026-11-29 18:48:06.166+01
195	24386920-e361-4142-b8eb-5055e69bc56d	18	44.820289	20.465635	\N	3.448385221522024	2026-11-29 18:50:03+01
196	24386920-e361-4142-b8eb-5055e69bc56d	19	44.818485	20.466991	\N	3.448385221522024	2026-11-29 18:51:59.833+01
197	24386920-e361-4142-b8eb-5055e69bc56d	20	44.816647	20.466043	\N	3.448385221522024	2026-11-29 18:53:56.666+01
198	24386920-e361-4142-b8eb-5055e69bc56d	21	44.816532	20.463365	\N	3.448385221522024	2026-11-29 18:55:53.5+01
199	24386920-e361-4142-b8eb-5055e69bc56d	22	44.815727	20.462305	\N	3.448385221522024	2026-11-29 18:57:50.333+01
200	24386920-e361-4142-b8eb-5055e69bc56d	23	44.816461	20.460646	\N	3.448385221522024	2026-11-29 18:59:47.166+01
201	24386920-e361-4142-b8eb-5055e69bc56d	24	44.816222	20.460295	\N	3.448385221522024	2026-11-29 19:01:44+01
202	26d0c173-64b0-483f-967b-025b88020a4b	0	44.816222	20.460295	\N	3.1746343704843083	2026-11-07 08:15:00+01
203	26d0c173-64b0-483f-967b-025b88020a4b	1	44.815217	20.465569	\N	3.1746343704843083	2026-11-07 08:17:16.795+01
204	26d0c173-64b0-483f-967b-025b88020a4b	2	44.812419	20.470665	\N	3.1746343704843083	2026-11-07 08:19:33.591+01
205	26d0c173-64b0-483f-967b-025b88020a4b	3	44.813381	20.472126	\N	3.1746343704843083	2026-11-07 08:21:50.387+01
206	26d0c173-64b0-483f-967b-025b88020a4b	4	44.804106	20.480281	\N	3.1746343704843083	2026-11-07 08:24:07.183+01
207	26d0c173-64b0-483f-967b-025b88020a4b	5	44.807046	20.471604	\N	3.1746343704843083	2026-11-07 08:26:23.979+01
208	26d0c173-64b0-483f-967b-025b88020a4b	6	44.803089	20.466769	\N	3.1746343704843083	2026-11-07 08:28:40.775+01
209	26d0c173-64b0-483f-967b-025b88020a4b	7	44.807846	20.456934	\N	3.1746343704843083	2026-11-07 08:30:57.571+01
210	26d0c173-64b0-483f-967b-025b88020a4b	8	44.810985	20.454124	\N	3.1746343704843083	2026-11-07 08:33:14.367+01
211	26d0c173-64b0-483f-967b-025b88020a4b	9	44.81009	20.452615	\N	3.1746343704843083	2026-11-07 08:35:31.163+01
212	26d0c173-64b0-483f-967b-025b88020a4b	10	44.805825	20.451222	\N	3.1746343704843083	2026-11-07 08:37:47.959+01
213	26d0c173-64b0-483f-967b-025b88020a4b	11	44.804526	20.450445	\N	3.1746343704843083	2026-11-07 08:40:04.755+01
214	26d0c173-64b0-483f-967b-025b88020a4b	12	44.80356	20.449249	\N	3.1746343704843083	2026-11-07 08:42:21.551+01
215	26d0c173-64b0-483f-967b-025b88020a4b	13	44.802473	20.447264	\N	3.1746343704843083	2026-11-07 08:44:38.346+01
216	26d0c173-64b0-483f-967b-025b88020a4b	14	44.800668	20.445064	\N	3.1746343704843083	2026-11-07 08:46:55.142+01
217	26d0c173-64b0-483f-967b-025b88020a4b	15	44.798484	20.442911	\N	3.1746343704843083	2026-11-07 08:49:11.938+01
218	26d0c173-64b0-483f-967b-025b88020a4b	16	44.797019	20.443119	\N	3.1746343704843083	2026-11-07 08:51:28.734+01
219	26d0c173-64b0-483f-967b-025b88020a4b	17	44.795339	20.437791	\N	3.1746343704843083	2026-11-07 08:53:45.53+01
220	26d0c173-64b0-483f-967b-025b88020a4b	18	44.794524	20.433083	\N	3.1746343704843083	2026-11-07 08:56:02.326+01
221	26d0c173-64b0-483f-967b-025b88020a4b	19	44.792874	20.427561	\N	3.1746343704843083	2026-11-07 08:58:19.122+01
222	26d0c173-64b0-483f-967b-025b88020a4b	20	44.801378	20.425187	\N	3.1746343704843083	2026-11-07 09:00:35.918+01
223	26d0c173-64b0-483f-967b-025b88020a4b	21	44.802862	20.423644	\N	3.1746343704843083	2026-11-07 09:02:52.714+01
224	26d0c173-64b0-483f-967b-025b88020a4b	22	44.808001	20.413681	\N	3.1746343704843083	2026-11-07 09:05:09.51+01
225	26d0c173-64b0-483f-967b-025b88020a4b	23	44.806905	20.411388	\N	3.1746343704843083	2026-11-07 09:07:26.306+01
226	26d0c173-64b0-483f-967b-025b88020a4b	24	44.806679	20.408775	\N	3.1746343704843083	2026-11-07 09:09:43.102+01
227	26d0c173-64b0-483f-967b-025b88020a4b	25	44.807892	20.405168	\N	3.1746343704843083	2026-11-07 09:11:59.897+01
228	26d0c173-64b0-483f-967b-025b88020a4b	26	44.809994	20.400451	\N	3.1746343704843083	2026-11-07 09:14:16.693+01
229	26d0c173-64b0-483f-967b-025b88020a4b	27	44.819046	20.408436	\N	3.1746343704843083	2026-11-07 09:16:33.489+01
230	26d0c173-64b0-483f-967b-025b88020a4b	28	44.820983	20.409789	\N	3.1746343704843083	2026-11-07 09:18:50.285+01
231	26d0c173-64b0-483f-967b-025b88020a4b	29	44.823254	20.412208	\N	3.1746343704843083	2026-11-07 09:21:07.081+01
232	26d0c173-64b0-483f-967b-025b88020a4b	30	44.824388	20.412994	\N	3.1746343704843083	2026-11-07 09:23:23.877+01
233	26d0c173-64b0-483f-967b-025b88020a4b	31	44.824075	20.414109	\N	3.1746343704843083	2026-11-07 09:25:40.673+01
234	26d0c173-64b0-483f-967b-025b88020a4b	32	44.816555	20.430031	\N	3.1746343704843083	2026-11-07 09:27:57.469+01
235	26d0c173-64b0-483f-967b-025b88020a4b	33	44.814911	20.434048	\N	3.1746343704843083	2026-11-07 09:30:14.265+01
236	26d0c173-64b0-483f-967b-025b88020a4b	34	44.817753	20.437266	\N	3.1746343704843083	2026-11-07 09:32:31.061+01
237	26d0c173-64b0-483f-967b-025b88020a4b	35	44.824953	20.421303	\N	3.1746343704843083	2026-11-07 09:34:47.857+01
238	26d0c173-64b0-483f-967b-025b88020a4b	36	44.82828	20.419494	\N	3.1746343704843083	2026-11-07 09:37:04.653+01
239	26d0c173-64b0-483f-967b-025b88020a4b	37	44.827418	20.412192	\N	3.1746343704843083	2026-11-07 09:39:21.448+01
240	26d0c173-64b0-483f-967b-025b88020a4b	38	44.833376	20.410156	\N	3.1746343704843083	2026-11-07 09:41:38.244+01
241	26d0c173-64b0-483f-967b-025b88020a4b	39	44.834289	20.418389	\N	3.1746343704843083	2026-11-07 09:43:55.04+01
242	26d0c173-64b0-483f-967b-025b88020a4b	40	44.836284	20.41797	\N	3.1746343704843083	2026-11-07 09:46:11.836+01
243	26d0c173-64b0-483f-967b-025b88020a4b	41	44.843202	20.412406	\N	3.1746343704843083	2026-11-07 09:48:28.632+01
244	26d0c173-64b0-483f-967b-025b88020a4b	42	44.845626	20.409955	\N	3.1746343704843083	2026-11-07 09:50:45.428+01
245	26d0c173-64b0-483f-967b-025b88020a4b	43	44.842172	20.405284	\N	3.1746343704843083	2026-11-07 09:53:02.224+01
246	26d0c173-64b0-483f-967b-025b88020a4b	44	44.839227	20.408255	\N	3.1746343704843083	2026-11-07 09:55:19.02+01
247	26d0c173-64b0-483f-967b-025b88020a4b	45	44.838708	20.411763	\N	3.1746343704843083	2026-11-07 09:57:35.816+01
248	26d0c173-64b0-483f-967b-025b88020a4b	46	44.837167	20.410756	\N	3.1746343704843083	2026-11-07 09:59:52.612+01
249	26d0c173-64b0-483f-967b-025b88020a4b	47	44.835841	20.409366	\N	3.1746343704843083	2026-11-07 10:02:09.408+01
250	26d0c173-64b0-483f-967b-025b88020a4b	48	44.824572	20.413336	\N	3.1746343704843083	2026-11-07 10:04:26.204+01
251	26d0c173-64b0-483f-967b-025b88020a4b	49	44.82597	20.408742	\N	3.1746343704843083	2026-11-07 10:06:43+01
252	26d0c173-64b0-483f-967b-025b88020a4b	50	44.818134	20.401639	\N	3.1746343704843083	2026-11-07 10:08:59.795+01
253	26d0c173-64b0-483f-967b-025b88020a4b	51	44.818373	20.398944	\N	3.1746343704843083	2026-11-07 10:11:16.591+01
254	26d0c173-64b0-483f-967b-025b88020a4b	52	44.815099	20.404868	\N	3.1746343704843083	2026-11-07 10:13:33.387+01
255	26d0c173-64b0-483f-967b-025b88020a4b	53	44.812934	20.40289	\N	3.1746343704843083	2026-11-07 10:15:50.183+01
256	26d0c173-64b0-483f-967b-025b88020a4b	54	44.815683	20.396483	\N	3.1746343704843083	2026-11-07 10:18:06.979+01
257	26d0c173-64b0-483f-967b-025b88020a4b	55	44.816168	20.394711	\N	3.1746343704843083	2026-11-07 10:20:23.775+01
258	26d0c173-64b0-483f-967b-025b88020a4b	56	44.814199	20.393073	\N	3.1746343704843083	2026-11-07 10:22:40.571+01
259	26d0c173-64b0-483f-967b-025b88020a4b	57	44.812953	20.391084	\N	3.1746343704843083	2026-11-07 10:24:57.367+01
260	26d0c173-64b0-483f-967b-025b88020a4b	58	44.812211	20.388931	\N	3.1746343704843083	2026-11-07 10:27:14.163+01
261	26d0c173-64b0-483f-967b-025b88020a4b	59	44.811862	20.386752	\N	3.1746343704843083	2026-11-07 10:29:30.959+01
262	26d0c173-64b0-483f-967b-025b88020a4b	60	44.811422	20.384687	\N	3.1746343704843083	2026-11-07 10:31:47.755+01
263	26d0c173-64b0-483f-967b-025b88020a4b	61	44.807871	20.376223	\N	3.1746343704843083	2026-11-07 10:34:04.551+01
264	26d0c173-64b0-483f-967b-025b88020a4b	62	44.805229	20.378481	\N	3.1746343704843083	2026-11-07 10:36:21.346+01
265	26d0c173-64b0-483f-967b-025b88020a4b	63	44.806532	20.381674	\N	3.1746343704843083	2026-11-07 10:38:38.142+01
266	26d0c173-64b0-483f-967b-025b88020a4b	64	44.808068	20.384395	\N	3.1746343704843083	2026-11-07 10:40:54.938+01
267	26d0c173-64b0-483f-967b-025b88020a4b	65	44.804873	20.386992	\N	3.1746343704843083	2026-11-07 10:43:11.734+01
268	26d0c173-64b0-483f-967b-025b88020a4b	66	44.803443	20.387806	\N	3.1746343704843083	2026-11-07 10:45:28.53+01
269	26d0c173-64b0-483f-967b-025b88020a4b	67	44.804262	20.39337	\N	3.1746343704843083	2026-11-07 10:47:45.326+01
270	26d0c173-64b0-483f-967b-025b88020a4b	68	44.80462	20.399279	\N	3.1746343704843083	2026-11-07 10:50:02.122+01
271	26d0c173-64b0-483f-967b-025b88020a4b	69	44.807395	20.399189	\N	3.1746343704843083	2026-11-07 10:52:18.918+01
272	26d0c173-64b0-483f-967b-025b88020a4b	70	44.809416	20.399768	\N	3.1746343704843083	2026-11-07 10:54:35.714+01
273	26d0c173-64b0-483f-967b-025b88020a4b	71	44.813753	20.403822	\N	3.1746343704843083	2026-11-07 10:56:52.51+01
274	26d0c173-64b0-483f-967b-025b88020a4b	72	44.809974	20.412201	\N	3.1746343704843083	2026-11-07 10:59:09.306+01
275	26d0c173-64b0-483f-967b-025b88020a4b	73	44.810797	20.413684	\N	3.1746343704843083	2026-11-07 11:01:26.102+01
276	26d0c173-64b0-483f-967b-025b88020a4b	74	44.805408	20.425474	\N	3.1746343704843083	2026-11-07 11:03:42.897+01
277	26d0c173-64b0-483f-967b-025b88020a4b	75	44.813047	20.433231	\N	3.1746343704843083	2026-11-07 11:05:59.693+01
278	26d0c173-64b0-483f-967b-025b88020a4b	76	44.814421	20.433397	\N	3.1746343704843083	2026-11-07 11:08:16.489+01
279	26d0c173-64b0-483f-967b-025b88020a4b	77	44.815244	20.432074	\N	3.1746343704843083	2026-11-07 11:10:33.285+01
280	26d0c173-64b0-483f-967b-025b88020a4b	78	44.81472	20.435219	\N	3.1746343704843083	2026-11-07 11:12:50.081+01
281	26d0c173-64b0-483f-967b-025b88020a4b	79	44.814401	20.437745	\N	3.1746343704843083	2026-11-07 11:15:06.877+01
282	26d0c173-64b0-483f-967b-025b88020a4b	80	44.814498	20.443185	\N	3.1746343704843083	2026-11-07 11:17:23.673+01
283	26d0c173-64b0-483f-967b-025b88020a4b	81	44.815018	20.452638	\N	3.1746343704843083	2026-11-07 11:19:40.469+01
284	26d0c173-64b0-483f-967b-025b88020a4b	82	44.813011	20.45494	\N	3.1746343704843083	2026-11-07 11:21:57.265+01
285	26d0c173-64b0-483f-967b-025b88020a4b	83	44.81391	20.451564	\N	3.1746343704843083	2026-11-07 11:24:14.061+01
286	26d0c173-64b0-483f-967b-025b88020a4b	84	44.815615	20.450344	\N	3.1746343704843083	2026-11-07 11:26:30.857+01
287	26d0c173-64b0-483f-967b-025b88020a4b	85	44.818228	20.449671	\N	3.1746343704843083	2026-11-07 11:28:47.653+01
288	26d0c173-64b0-483f-967b-025b88020a4b	86	44.819776	20.449781	\N	3.1746343704843083	2026-11-07 11:31:04.448+01
289	26d0c173-64b0-483f-967b-025b88020a4b	87	44.820945	20.44863	\N	3.1746343704843083	2026-11-07 11:33:21.244+01
290	26d0c173-64b0-483f-967b-025b88020a4b	88	44.822448	20.446586	\N	3.1746343704843083	2026-11-07 11:35:38.04+01
291	26d0c173-64b0-483f-967b-025b88020a4b	89	44.824566	20.446041	\N	3.1746343704843083	2026-11-07 11:37:54.836+01
292	26d0c173-64b0-483f-967b-025b88020a4b	90	44.826654	20.447299	\N	3.1746343704843083	2026-11-07 11:40:11.632+01
293	26d0c173-64b0-483f-967b-025b88020a4b	91	44.827738	20.451375	\N	3.1746343704843083	2026-11-07 11:42:28.428+01
294	26d0c173-64b0-483f-967b-025b88020a4b	92	44.820456	20.465363	\N	3.1746343704843083	2026-11-07 11:44:45.224+01
295	26d0c173-64b0-483f-967b-025b88020a4b	93	44.818351	20.467129	\N	3.1746343704843083	2026-11-07 11:47:02.02+01
296	26d0c173-64b0-483f-967b-025b88020a4b	94	44.816828	20.468877	\N	3.1746343704843083	2026-11-07 11:49:18.816+01
297	26d0c173-64b0-483f-967b-025b88020a4b	95	44.816532	20.463463	\N	3.1746343704843083	2026-11-07 11:51:35.612+01
298	26d0c173-64b0-483f-967b-025b88020a4b	96	44.815727	20.462305	\N	3.1746343704843083	2026-11-07 11:53:52.408+01
299	26d0c173-64b0-483f-967b-025b88020a4b	97	44.816461	20.460646	\N	3.1746343704843083	2026-11-07 11:56:09.204+01
300	26d0c173-64b0-483f-967b-025b88020a4b	98	44.816222	20.460295	\N	3.1746343704843083	2026-11-07 11:58:26+01
301	dffc0abc-de20-4738-a649-b929bdd497c5	0	44.816222	20.460295	\N	3.246794146012401	2026-11-25 09:15:00+01
302	dffc0abc-de20-4738-a649-b929bdd497c5	1	44.815217	20.465569	\N	3.246794146012401	2026-11-25 09:17:02.153+01
303	dffc0abc-de20-4738-a649-b929bdd497c5	2	44.812419	20.470665	\N	3.246794146012401	2026-11-25 09:19:04.307+01
304	dffc0abc-de20-4738-a649-b929bdd497c5	3	44.813381	20.472126	\N	3.246794146012401	2026-11-25 09:21:06.461+01
305	dffc0abc-de20-4738-a649-b929bdd497c5	4	44.805901	20.478746	\N	3.246794146012401	2026-11-25 09:23:08.615+01
306	dffc0abc-de20-4738-a649-b929bdd497c5	5	44.804733	20.476945	\N	3.246794146012401	2026-11-25 09:25:10.769+01
307	dffc0abc-de20-4738-a649-b929bdd497c5	6	44.807046	20.471604	\N	3.246794146012401	2026-11-25 09:27:12.923+01
308	dffc0abc-de20-4738-a649-b929bdd497c5	7	44.803089	20.466769	\N	3.246794146012401	2026-11-25 09:29:15.076+01
309	dffc0abc-de20-4738-a649-b929bdd497c5	8	44.807846	20.456934	\N	3.246794146012401	2026-11-25 09:31:17.23+01
310	dffc0abc-de20-4738-a649-b929bdd497c5	9	44.810985	20.454124	\N	3.246794146012401	2026-11-25 09:33:19.384+01
311	dffc0abc-de20-4738-a649-b929bdd497c5	10	44.81009	20.452615	\N	3.246794146012401	2026-11-25 09:35:21.538+01
312	dffc0abc-de20-4738-a649-b929bdd497c5	11	44.805825	20.451222	\N	3.246794146012401	2026-11-25 09:37:23.692+01
313	dffc0abc-de20-4738-a649-b929bdd497c5	12	44.804526	20.450445	\N	3.246794146012401	2026-11-25 09:39:25.846+01
314	dffc0abc-de20-4738-a649-b929bdd497c5	13	44.80356	20.449249	\N	3.246794146012401	2026-11-25 09:41:28+01
315	dffc0abc-de20-4738-a649-b929bdd497c5	14	44.802473	20.447264	\N	3.246794146012401	2026-11-25 09:43:30.153+01
316	dffc0abc-de20-4738-a649-b929bdd497c5	15	44.800668	20.445064	\N	3.246794146012401	2026-11-25 09:45:32.307+01
317	dffc0abc-de20-4738-a649-b929bdd497c5	16	44.798484	20.442911	\N	3.246794146012401	2026-11-25 09:47:34.461+01
318	dffc0abc-de20-4738-a649-b929bdd497c5	17	44.797019	20.443119	\N	3.246794146012401	2026-11-25 09:49:36.615+01
319	dffc0abc-de20-4738-a649-b929bdd497c5	18	44.795339	20.437791	\N	3.246794146012401	2026-11-25 09:51:38.769+01
320	dffc0abc-de20-4738-a649-b929bdd497c5	19	44.794524	20.433083	\N	3.246794146012401	2026-11-25 09:53:40.923+01
321	dffc0abc-de20-4738-a649-b929bdd497c5	20	44.792863	20.42746	\N	3.246794146012401	2026-11-25 09:55:43.076+01
322	dffc0abc-de20-4738-a649-b929bdd497c5	21	44.801378	20.425187	\N	3.246794146012401	2026-11-25 09:57:45.23+01
323	dffc0abc-de20-4738-a649-b929bdd497c5	22	44.802618	20.423957	\N	3.246794146012401	2026-11-25 09:59:47.384+01
324	dffc0abc-de20-4738-a649-b929bdd497c5	23	44.806932	20.415712	\N	3.246794146012401	2026-11-25 10:01:49.538+01
325	dffc0abc-de20-4738-a649-b929bdd497c5	24	44.810981	20.407401	\N	3.246794146012401	2026-11-25 10:03:51.692+01
326	dffc0abc-de20-4738-a649-b929bdd497c5	25	44.812869	20.40303	\N	3.246794146012401	2026-11-25 10:05:53.846+01
327	dffc0abc-de20-4738-a649-b929bdd497c5	26	44.819046	20.408436	\N	3.246794146012401	2026-11-25 10:07:56+01
328	dffc0abc-de20-4738-a649-b929bdd497c5	27	44.820983	20.409789	\N	3.246794146012401	2026-11-25 10:09:58.153+01
329	dffc0abc-de20-4738-a649-b929bdd497c5	28	44.824021	20.413409	\N	3.246794146012401	2026-11-25 10:12:00.307+01
330	dffc0abc-de20-4738-a649-b929bdd497c5	29	44.817499	20.427978	\N	3.246794146012401	2026-11-25 10:14:02.461+01
331	dffc0abc-de20-4738-a649-b929bdd497c5	30	44.814935	20.434362	\N	3.246794146012401	2026-11-25 10:16:04.615+01
332	dffc0abc-de20-4738-a649-b929bdd497c5	31	44.814496	20.436437	\N	3.246794146012401	2026-11-25 10:18:06.769+01
333	dffc0abc-de20-4738-a649-b929bdd497c5	32	44.814611	20.439391	\N	3.246794146012401	2026-11-25 10:20:08.923+01
334	dffc0abc-de20-4738-a649-b929bdd497c5	33	44.814498	20.443185	\N	3.246794146012401	2026-11-25 10:22:11.076+01
335	dffc0abc-de20-4738-a649-b929bdd497c5	34	44.815018	20.452638	\N	3.246794146012401	2026-11-25 10:24:13.23+01
336	dffc0abc-de20-4738-a649-b929bdd497c5	35	44.813717	20.454172	\N	3.246794146012401	2026-11-25 10:26:15.384+01
337	dffc0abc-de20-4738-a649-b929bdd497c5	36	44.813186	20.452582	\N	3.246794146012401	2026-11-25 10:28:17.538+01
338	dffc0abc-de20-4738-a649-b929bdd497c5	37	44.815938	20.450188	\N	3.246794146012401	2026-11-25 10:30:19.692+01
339	dffc0abc-de20-4738-a649-b929bdd497c5	38	44.818488	20.449642	\N	3.246794146012401	2026-11-25 10:32:21.846+01
340	dffc0abc-de20-4738-a649-b929bdd497c5	39	44.819776	20.449781	\N	3.246794146012401	2026-11-25 10:34:24+01
341	dffc0abc-de20-4738-a649-b929bdd497c5	40	44.820945	20.44863	\N	3.246794146012401	2026-11-25 10:36:26.153+01
342	dffc0abc-de20-4738-a649-b929bdd497c5	41	44.822448	20.446586	\N	3.246794146012401	2026-11-25 10:38:28.307+01
343	dffc0abc-de20-4738-a649-b929bdd497c5	42	44.824566	20.446041	\N	3.246794146012401	2026-11-25 10:40:30.461+01
344	dffc0abc-de20-4738-a649-b929bdd497c5	43	44.826654	20.447299	\N	3.246794146012401	2026-11-25 10:42:32.615+01
345	dffc0abc-de20-4738-a649-b929bdd497c5	44	44.827762	20.451764	\N	3.246794146012401	2026-11-25 10:44:34.769+01
346	dffc0abc-de20-4738-a649-b929bdd497c5	45	44.820969	20.464528	\N	3.246794146012401	2026-11-25 10:46:36.923+01
347	dffc0abc-de20-4738-a649-b929bdd497c5	46	44.819681	20.466139	\N	3.246794146012401	2026-11-25 10:48:39.076+01
348	dffc0abc-de20-4738-a649-b929bdd497c5	47	44.818485	20.466991	\N	3.246794146012401	2026-11-25 10:50:41.23+01
349	dffc0abc-de20-4738-a649-b929bdd497c5	48	44.816647	20.466043	\N	3.246794146012401	2026-11-25 10:52:43.384+01
350	dffc0abc-de20-4738-a649-b929bdd497c5	49	44.816532	20.463365	\N	3.246794146012401	2026-11-25 10:54:45.538+01
351	dffc0abc-de20-4738-a649-b929bdd497c5	50	44.815727	20.462305	\N	3.246794146012401	2026-11-25 10:56:47.692+01
352	dffc0abc-de20-4738-a649-b929bdd497c5	51	44.816461	20.460646	\N	3.246794146012401	2026-11-25 10:58:49.846+01
353	dffc0abc-de20-4738-a649-b929bdd497c5	52	44.816222	20.460295	\N	3.246794146012401	2026-11-25 11:00:52+01
354	7f9c8daa-3c48-44ec-922d-c4c66b27121c	0	44.816222	20.460295	\N	3.7593423334760097	2026-12-03 07:15:00+01
355	7f9c8daa-3c48-44ec-922d-c4c66b27121c	1	44.815217	20.465569	\N	3.7593423334760097	2026-12-03 07:17:39.625+01
356	7f9c8daa-3c48-44ec-922d-c4c66b27121c	2	44.812419	20.470665	\N	3.7593423334760097	2026-12-03 07:20:19.25+01
357	7f9c8daa-3c48-44ec-922d-c4c66b27121c	3	44.813381	20.472126	\N	3.7593423334760097	2026-12-03 07:22:58.875+01
358	7f9c8daa-3c48-44ec-922d-c4c66b27121c	4	44.804106	20.480281	\N	3.7593423334760097	2026-12-03 07:25:38.5+01
359	7f9c8daa-3c48-44ec-922d-c4c66b27121c	5	44.807046	20.471604	\N	3.7593423334760097	2026-12-03 07:28:18.125+01
360	7f9c8daa-3c48-44ec-922d-c4c66b27121c	6	44.803089	20.466769	\N	3.7593423334760097	2026-12-03 07:30:57.75+01
361	7f9c8daa-3c48-44ec-922d-c4c66b27121c	7	44.807846	20.456934	\N	3.7593423334760097	2026-12-03 07:33:37.375+01
362	7f9c8daa-3c48-44ec-922d-c4c66b27121c	8	44.809619	20.456061	\N	3.7593423334760097	2026-12-03 07:36:17+01
363	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	0	44.816222	20.460295	\N	3.597257067932773	2026-10-28 08:15:00+01
364	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	1	44.815217	20.465569	\N	3.597257067932773	2026-10-28 08:17:00.724+01
365	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	2	44.812419	20.470665	\N	3.597257067932773	2026-10-28 08:19:01.448+01
366	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	3	44.813381	20.472126	\N	3.597257067932773	2026-10-28 08:21:02.173+01
367	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	4	44.804106	20.480281	\N	3.597257067932773	2026-10-28 08:23:02.897+01
368	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	5	44.807046	20.471604	\N	3.597257067932773	2026-10-28 08:25:03.622+01
369	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	6	44.803089	20.466769	\N	3.597257067932773	2026-10-28 08:27:04.346+01
370	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	7	44.807846	20.456934	\N	3.597257067932773	2026-10-28 08:29:05.071+01
371	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	8	44.810985	20.454124	\N	3.597257067932773	2026-10-28 08:31:05.795+01
372	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	9	44.81009	20.452615	\N	3.597257067932773	2026-10-28 08:33:06.52+01
373	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	10	44.805825	20.451222	\N	3.597257067932773	2026-10-28 08:35:07.244+01
374	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	11	44.804526	20.450445	\N	3.597257067932773	2026-10-28 08:37:07.969+01
375	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	12	44.80356	20.449249	\N	3.597257067932773	2026-10-28 08:39:08.693+01
376	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	13	44.802473	20.447264	\N	3.597257067932773	2026-10-28 08:41:09.418+01
377	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	14	44.800668	20.445064	\N	3.597257067932773	2026-10-28 08:43:10.142+01
378	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	15	44.798484	20.442911	\N	3.597257067932773	2026-10-28 08:45:10.867+01
379	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	16	44.797019	20.443119	\N	3.597257067932773	2026-10-28 08:47:11.591+01
380	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	17	44.795339	20.437791	\N	3.597257067932773	2026-10-28 08:49:12.316+01
381	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	18	44.794524	20.433083	\N	3.597257067932773	2026-10-28 08:51:13.04+01
382	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	19	44.792874	20.427561	\N	3.597257067932773	2026-10-28 08:53:13.765+01
383	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	20	44.801378	20.425187	\N	3.597257067932773	2026-10-28 08:55:14.489+01
384	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	21	44.802862	20.423644	\N	3.597257067932773	2026-10-28 08:57:15.214+01
385	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	22	44.808001	20.413681	\N	3.597257067932773	2026-10-28 08:59:15.938+01
386	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	23	44.806905	20.411388	\N	3.597257067932773	2026-10-28 09:01:16.663+01
387	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	24	44.806679	20.408775	\N	3.597257067932773	2026-10-28 09:03:17.387+01
388	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	25	44.807892	20.405168	\N	3.597257067932773	2026-10-28 09:05:18.112+01
389	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	26	44.809994	20.400451	\N	3.597257067932773	2026-10-28 09:07:18.836+01
390	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	27	44.819046	20.408436	\N	3.597257067932773	2026-10-28 09:09:19.561+01
391	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	28	44.820983	20.409789	\N	3.597257067932773	2026-10-28 09:11:20.285+01
392	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	29	44.823254	20.412208	\N	3.597257067932773	2026-10-28 09:13:21.01+01
393	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	30	44.824388	20.412994	\N	3.597257067932773	2026-10-28 09:15:21.734+01
394	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	31	44.824075	20.414109	\N	3.597257067932773	2026-10-28 09:17:22.459+01
395	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	32	44.816555	20.430031	\N	3.597257067932773	2026-10-28 09:19:23.183+01
396	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	33	44.814911	20.434048	\N	3.597257067932773	2026-10-28 09:21:23.908+01
397	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	34	44.817753	20.437266	\N	3.597257067932773	2026-10-28 09:23:24.632+01
398	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	35	44.824953	20.421303	\N	3.597257067932773	2026-10-28 09:25:25.357+01
399	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	36	44.82828	20.419494	\N	3.597257067932773	2026-10-28 09:27:26.081+01
400	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	37	44.827418	20.412192	\N	3.597257067932773	2026-10-28 09:29:26.806+01
401	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	38	44.833376	20.410156	\N	3.597257067932773	2026-10-28 09:31:27.53+01
402	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	39	44.834289	20.418389	\N	3.597257067932773	2026-10-28 09:33:28.255+01
403	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	40	44.836284	20.41797	\N	3.597257067932773	2026-10-28 09:35:28.979+01
404	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	41	44.843202	20.412406	\N	3.597257067932773	2026-10-28 09:37:29.704+01
405	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	42	44.845626	20.409955	\N	3.597257067932773	2026-10-28 09:39:30.428+01
406	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	43	44.842172	20.405284	\N	3.597257067932773	2026-10-28 09:41:31.153+01
407	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	44	44.839227	20.408255	\N	3.597257067932773	2026-10-28 09:43:31.877+01
408	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	45	44.838708	20.411763	\N	3.597257067932773	2026-10-28 09:45:32.602+01
409	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	46	44.837167	20.410756	\N	3.597257067932773	2026-10-28 09:47:33.326+01
410	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	47	44.835841	20.409366	\N	3.597257067932773	2026-10-28 09:49:34.051+01
411	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	48	44.824572	20.413336	\N	3.597257067932773	2026-10-28 09:51:34.775+01
412	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	49	44.82597	20.408742	\N	3.597257067932773	2026-10-28 09:53:35.5+01
413	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	50	44.818134	20.401639	\N	3.597257067932773	2026-10-28 09:55:36.224+01
414	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	51	44.818373	20.398944	\N	3.597257067932773	2026-10-28 09:57:36.948+01
415	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	52	44.815099	20.404868	\N	3.597257067932773	2026-10-28 09:59:37.673+01
416	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	53	44.812934	20.40289	\N	3.597257067932773	2026-10-28 10:01:38.397+01
417	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	54	44.815683	20.396483	\N	3.597257067932773	2026-10-28 10:03:39.122+01
418	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	55	44.816168	20.394711	\N	3.597257067932773	2026-10-28 10:05:39.846+01
419	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	56	44.814199	20.393073	\N	3.597257067932773	2026-10-28 10:07:40.571+01
420	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	57	44.812953	20.391084	\N	3.597257067932773	2026-10-28 10:09:41.295+01
421	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	58	44.812211	20.388931	\N	3.597257067932773	2026-10-28 10:11:42.02+01
422	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	59	44.811862	20.386752	\N	3.597257067932773	2026-10-28 10:13:42.744+01
423	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	60	44.811422	20.384687	\N	3.597257067932773	2026-10-28 10:15:43.469+01
424	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	61	44.807871	20.376223	\N	3.597257067932773	2026-10-28 10:17:44.193+01
425	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	62	44.805229	20.378481	\N	3.597257067932773	2026-10-28 10:19:44.918+01
426	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	63	44.806532	20.381674	\N	3.597257067932773	2026-10-28 10:21:45.642+01
427	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	64	44.808068	20.384395	\N	3.597257067932773	2026-10-28 10:23:46.367+01
428	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	65	44.804873	20.386992	\N	3.597257067932773	2026-10-28 10:25:47.091+01
429	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	66	44.803443	20.387806	\N	3.597257067932773	2026-10-28 10:27:47.816+01
430	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	67	44.804262	20.39337	\N	3.597257067932773	2026-10-28 10:29:48.54+01
431	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	68	44.80462	20.399279	\N	3.597257067932773	2026-10-28 10:31:49.265+01
432	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	69	44.807395	20.399189	\N	3.597257067932773	2026-10-28 10:33:49.989+01
433	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	70	44.809416	20.399768	\N	3.597257067932773	2026-10-28 10:35:50.714+01
434	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	71	44.813753	20.403822	\N	3.597257067932773	2026-10-28 10:37:51.438+01
435	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	72	44.809974	20.412201	\N	3.597257067932773	2026-10-28 10:39:52.163+01
436	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	73	44.810797	20.413684	\N	3.597257067932773	2026-10-28 10:41:52.887+01
437	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	74	44.805408	20.425474	\N	3.597257067932773	2026-10-28 10:43:53.612+01
438	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	75	44.813047	20.433231	\N	3.597257067932773	2026-10-28 10:45:54.336+01
439	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	76	44.814421	20.433397	\N	3.597257067932773	2026-10-28 10:47:55.061+01
440	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	77	44.815244	20.432074	\N	3.597257067932773	2026-10-28 10:49:55.785+01
441	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	78	44.81472	20.435219	\N	3.597257067932773	2026-10-28 10:51:56.51+01
442	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	79	44.814401	20.437745	\N	3.597257067932773	2026-10-28 10:53:57.234+01
443	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	80	44.814498	20.443185	\N	3.597257067932773	2026-10-28 10:55:57.959+01
444	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	81	44.815018	20.452638	\N	3.597257067932773	2026-10-28 10:57:58.683+01
445	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	82	44.813011	20.45494	\N	3.597257067932773	2026-10-28 10:59:59.408+01
446	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	83	44.81391	20.451564	\N	3.597257067932773	2026-10-28 11:02:00.132+01
447	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	84	44.815615	20.450344	\N	3.597257067932773	2026-10-28 11:04:00.857+01
448	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	85	44.818228	20.449671	\N	3.597257067932773	2026-10-28 11:06:01.581+01
449	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	86	44.819776	20.449781	\N	3.597257067932773	2026-10-28 11:08:02.306+01
450	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	87	44.820945	20.44863	\N	3.597257067932773	2026-10-28 11:10:03.03+01
451	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	88	44.822448	20.446586	\N	3.597257067932773	2026-10-28 11:12:03.755+01
452	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	89	44.824566	20.446041	\N	3.597257067932773	2026-10-28 11:14:04.479+01
453	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	90	44.826654	20.447299	\N	3.597257067932773	2026-10-28 11:16:05.204+01
454	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	91	44.827738	20.451375	\N	3.597257067932773	2026-10-28 11:18:05.928+01
455	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	92	44.820456	20.465363	\N	3.597257067932773	2026-10-28 11:20:06.653+01
456	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	93	44.818351	20.467129	\N	3.597257067932773	2026-10-28 11:22:07.377+01
457	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	94	44.816828	20.468877	\N	3.597257067932773	2026-10-28 11:24:08.102+01
458	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	95	44.816532	20.463463	\N	3.597257067932773	2026-10-28 11:26:08.826+01
459	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	96	44.815727	20.462305	\N	3.597257067932773	2026-10-28 11:28:09.551+01
460	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	97	44.816461	20.460646	\N	3.597257067932773	2026-10-28 11:30:10.275+01
461	ccf6f6eb-dbe0-4c79-9537-48d805a873e2	98	44.816222	20.460295	\N	3.597257067932773	2026-10-28 11:32:11+01
462	b321157d-08b9-4a55-b983-8f7eae7a3c16	0	44.816222	20.460295	\N	3.0301699032114557	2026-11-28 18:15:00+01
463	b321157d-08b9-4a55-b983-8f7eae7a3c16	1	44.815217	20.465569	\N	3.0301699032114557	2026-11-28 18:17:12.958+01
464	b321157d-08b9-4a55-b983-8f7eae7a3c16	2	44.812419	20.470665	\N	3.0301699032114557	2026-11-28 18:19:25.916+01
465	b321157d-08b9-4a55-b983-8f7eae7a3c16	3	44.813381	20.472126	\N	3.0301699032114557	2026-11-28 18:21:38.875+01
466	b321157d-08b9-4a55-b983-8f7eae7a3c16	4	44.804106	20.480281	\N	3.0301699032114557	2026-11-28 18:23:51.833+01
467	b321157d-08b9-4a55-b983-8f7eae7a3c16	5	44.807046	20.471604	\N	3.0301699032114557	2026-11-28 18:26:04.791+01
468	b321157d-08b9-4a55-b983-8f7eae7a3c16	6	44.803089	20.466769	\N	3.0301699032114557	2026-11-28 18:28:17.75+01
469	b321157d-08b9-4a55-b983-8f7eae7a3c16	7	44.807846	20.456934	\N	3.0301699032114557	2026-11-28 18:30:30.708+01
470	b321157d-08b9-4a55-b983-8f7eae7a3c16	8	44.809476	20.456258	\N	3.0301699032114557	2026-11-28 18:32:43.666+01
471	b321157d-08b9-4a55-b983-8f7eae7a3c16	9	44.813293	20.452487	\N	3.0301699032114557	2026-11-28 18:34:56.625+01
472	b321157d-08b9-4a55-b983-8f7eae7a3c16	10	44.815615	20.450344	\N	3.0301699032114557	2026-11-28 18:37:09.583+01
473	b321157d-08b9-4a55-b983-8f7eae7a3c16	11	44.818228	20.449671	\N	3.0301699032114557	2026-11-28 18:39:22.541+01
474	b321157d-08b9-4a55-b983-8f7eae7a3c16	12	44.819776	20.449781	\N	3.0301699032114557	2026-11-28 18:41:35.5+01
475	b321157d-08b9-4a55-b983-8f7eae7a3c16	13	44.820945	20.44863	\N	3.0301699032114557	2026-11-28 18:43:48.458+01
476	b321157d-08b9-4a55-b983-8f7eae7a3c16	14	44.822448	20.446586	\N	3.0301699032114557	2026-11-28 18:46:01.416+01
477	b321157d-08b9-4a55-b983-8f7eae7a3c16	15	44.824566	20.446041	\N	3.0301699032114557	2026-11-28 18:48:14.375+01
478	b321157d-08b9-4a55-b983-8f7eae7a3c16	16	44.825986	20.446457	\N	3.0301699032114557	2026-11-28 18:50:27.333+01
479	b321157d-08b9-4a55-b983-8f7eae7a3c16	17	44.827738	20.451375	\N	3.0301699032114557	2026-11-28 18:52:40.291+01
480	b321157d-08b9-4a55-b983-8f7eae7a3c16	18	44.820289	20.465635	\N	3.0301699032114557	2026-11-28 18:54:53.25+01
481	b321157d-08b9-4a55-b983-8f7eae7a3c16	19	44.818485	20.466991	\N	3.0301699032114557	2026-11-28 18:57:06.208+01
482	b321157d-08b9-4a55-b983-8f7eae7a3c16	20	44.816647	20.466043	\N	3.0301699032114557	2026-11-28 18:59:19.166+01
483	b321157d-08b9-4a55-b983-8f7eae7a3c16	21	44.816532	20.463365	\N	3.0301699032114557	2026-11-28 19:01:32.125+01
484	b321157d-08b9-4a55-b983-8f7eae7a3c16	22	44.815727	20.462305	\N	3.0301699032114557	2026-11-28 19:03:45.083+01
485	b321157d-08b9-4a55-b983-8f7eae7a3c16	23	44.816461	20.460646	\N	3.0301699032114557	2026-11-28 19:05:58.041+01
486	b321157d-08b9-4a55-b983-8f7eae7a3c16	24	44.816222	20.460295	\N	3.0301699032114557	2026-11-28 19:08:11+01
\.


--
-- Data for Name: runner_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.runner_sessions (token_hash, user_id, expires_at) FROM stdin;
\.


--
-- Data for Name: runs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.runs (id, user_id, status, category, started_at, ended_at, moving_time_s, distance_m, steps, avg_pace_sec_per_km, avg_speed_mps, is_demo, spectator_sharing_since, title) FROM stdin;
0024456d-381a-4bb4-8a01-32d855601498	a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	completed	custom	2026-12-05 18:15:00+01	2026-12-05 18:33:41+01	1121	3114.085801511533	3214	360	2.777953435781921	f	\N	\N
28514fcb-5534-4f6b-ae98-a21285319f4b	a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	completed	custom	2026-12-06 19:15:00+01	2026-12-06 19:40:23+01	1523	4230.659968670351	4366	360	2.777846335305549	f	\N	\N
956482c9-ce48-46f1-b495-33902a44683f	c203d59a-61fd-4ff6-9bb4-31bd31c302f7	completed	marathon	2026-11-17 08:15:00+01	2026-11-17 11:14:27+01	10767	42559.14837071264	30865	253	3.9527397019330026	f	\N	\N
ef32f1ba-a402-4319-bbdb-c0212bec7718	41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	completed	half	2026-11-19 09:15:00+01	2026-11-19 10:45:03+01	5403	20623.63641547077	15489	262	3.817071333605547	f	\N	\N
60f5abd8-d73c-42bd-9d01-4e2d180793c7	ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	completed	5k	2026-12-01 17:15:00+01	2026-12-01 17:34:03+01	1143	4800.680159848865	3277	238	4.200070131101369	f	\N	\N
24386920-e361-4142-b8eb-5055e69bc56d	747d74de-f4ec-4357-8064-7b8b8874f170	completed	10k	2026-11-29 18:15:00+01	2026-11-29 19:01:44+01	2804	9669.272161147755	8038	290	3.448385221522024	f	\N	\N
26d0c173-64b0-483f-967b-025b88020a4b	cb362296-f0c6-4fd4-a6fa-6975977bdf93	completed	marathon	2026-11-07 08:15:00+01	2026-11-07 11:58:26+01	13406	42559.14837071264	38431	315	3.1746343704843083	f	\N	\N
dffc0abc-de20-4738-a649-b929bdd497c5	3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	completed	half	2026-11-25 09:15:00+01	2026-11-25 11:00:52+01	6352	20623.63641547077	18209	308	3.246794146012401	f	\N	\N
7f9c8daa-3c48-44ec-922d-c4c66b27121c	980bf9f3-139f-47c9-b5db-56d2e197ae80	completed	5k	2026-12-03 07:15:00+01	2026-12-03 07:36:17+01	1277	4800.680159848865	3661	266	3.7593423334760097	f	\N	\N
ccf6f6eb-dbe0-4c79-9537-48d805a873e2	1be1c44b-665b-4fd8-a74b-f7b842c00e1e	completed	marathon	2026-10-28 08:15:00+01	2026-10-28 11:32:11+01	11831	42559.14837071264	33916	278	3.597257067932773	f	\N	\N
b321157d-08b9-4a55-b983-8f7eae7a3c16	4090e997-d33a-4df6-9366-fc98a6793b90	completed	10k	2026-11-28 18:15:00+01	2026-11-28 19:08:11+01	3191	9669.272161147755	9148	330	3.0301699032114557	f	\N	\N
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.schema_migrations (id, applied_at) FROM stdin;
001_init.sql	2026-12-07 21:55:18.634031+01
002_runner_auth.sql	2026-12-07 21:55:18.639333+01
003_spectator_sharing.sql	2026-12-07 21:55:18.640348+01
004_run_titles.sql	2026-12-07 21:55:18.640846+01
005_feedback.sql	2026-12-07 21:55:18.641217+01
\.


--
-- Data for Name: user_badges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_badges (user_id, badge_id, earned_at) FROM stdin;
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	1	2026-12-05 18:33:41+01
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	1	2026-11-17 11:14:27+01
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	2	2026-11-17 11:14:27+01
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	3	2026-11-17 11:14:27+01
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	4	2026-11-17 11:14:27+01
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	5	2026-11-17 11:14:27+01
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	1	2026-11-19 10:45:03+01
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	2	2026-11-19 10:45:03+01
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	3	2026-11-19 10:45:03+01
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	4	2026-11-19 10:45:03+01
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	1	2026-12-01 17:34:03+01
747d74de-f4ec-4357-8064-7b8b8874f170	1	2026-11-29 19:01:44+01
747d74de-f4ec-4357-8064-7b8b8874f170	2	2026-11-29 19:01:44+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	1	2026-11-07 11:58:26+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	2	2026-11-07 11:58:26+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	3	2026-11-07 11:58:26+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	4	2026-11-07 11:58:26+01
cb362296-f0c6-4fd4-a6fa-6975977bdf93	5	2026-11-07 11:58:26+01
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	1	2026-11-25 11:00:52+01
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	2	2026-11-25 11:00:52+01
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	3	2026-11-25 11:00:52+01
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	4	2026-11-25 11:00:52+01
980bf9f3-139f-47c9-b5db-56d2e197ae80	1	2026-12-03 07:36:17+01
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	1	2026-10-28 11:32:11+01
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	2	2026-10-28 11:32:11+01
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	3	2026-10-28 11:32:11+01
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	4	2026-10-28 11:32:11+01
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	5	2026-10-28 11:32:11+01
4090e997-d33a-4df6-9366-fc98a6793b90	1	2026-11-28 19:08:11+01
4090e997-d33a-4df6-9366-fc98a6793b90	2	2026-11-28 19:08:11+01
\.


--
-- Data for Name: user_challenges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_challenges (user_id, challenge_id, progress, completed_at) FROM stdin;
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	1	7344.745770181884	\N
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	2	2	\N
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	3	4230.659968670351	\N
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	1	0	\N
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	2	0	\N
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	3	0	\N
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	1	0	\N
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	2	0	\N
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	3	0	\N
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	1	4800.680159848865	\N
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	2	1	\N
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	3	4800.680159848865	\N
747d74de-f4ec-4357-8064-7b8b8874f170	1	0	\N
747d74de-f4ec-4357-8064-7b8b8874f170	2	0	\N
747d74de-f4ec-4357-8064-7b8b8874f170	3	0	\N
cb362296-f0c6-4fd4-a6fa-6975977bdf93	1	0	\N
cb362296-f0c6-4fd4-a6fa-6975977bdf93	2	0	\N
cb362296-f0c6-4fd4-a6fa-6975977bdf93	3	0	\N
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	1	0	\N
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	2	0	\N
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	3	0	\N
980bf9f3-139f-47c9-b5db-56d2e197ae80	1	4800.680159848865	\N
980bf9f3-139f-47c9-b5db-56d2e197ae80	2	1	\N
980bf9f3-139f-47c9-b5db-56d2e197ae80	3	4800.680159848865	\N
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	1	0	\N
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	2	0	\N
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	3	0	\N
4090e997-d33a-4df6-9366-fc98a6793b90	1	0	\N
4090e997-d33a-4df6-9366-fc98a6793b90	2	0	\N
4090e997-d33a-4df6-9366-fc98a6793b90	3	0	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, bib_number, xp, level, total_distance_m, is_simulated, created_at, password_hash) FROM stdin;
a6bfbfe8-520a-4a62-bbd4-d4c0c3c90647	Ana Petrović	1042	113	1	7344.745770181884	f	2026-12-07 21:55:18.649767+01	\N
c203d59a-61fd-4ff6-9bb4-31bd31c302f7	Marko Jović	7	1046	6	42559.14837071264	t	2026-12-07 21:55:18.65239+01	\N
41f7aa8e-8375-47d1-a83c-cf59ec7cd0fe	Jelena Ilić	221	576	3	20623.63641547077	t	2026-12-07 21:55:18.654058+01	\N
ff5cc4e2-047e-4051-93d0-5ce0b74c2ec0	Stefan Nikolić	88	88	1	4800.680159848865	f	2026-12-07 21:55:18.654949+01	\N
747d74de-f4ec-4357-8064-7b8b8874f170	Mia Kovač	315	217	2	9669.272161147755	f	2026-12-07 21:55:18.655366+01	\N
cb362296-f0c6-4fd4-a6fa-6975977bdf93	Luka Stojanović	1001	1046	6	42559.14837071264	t	2026-12-07 21:55:18.655861+01	\N
3fa583d0-cb59-4dbf-a6b8-f8f8095b198c	Sara Novak	77	576	3	20623.63641547077	t	2026-12-07 21:55:18.657174+01	\N
980bf9f3-139f-47c9-b5db-56d2e197ae80	Nikola Đorđević	256	88	1	4800.680159848865	t	2026-12-07 21:55:18.658102+01	\N
1be1c44b-665b-4fd8-a74b-f7b842c00e1e	Petar Ilić	512	1046	6	42559.14837071264	f	2026-12-07 21:55:18.658624+01	\N
4090e997-d33a-4df6-9366-fc98a6793b90	Ivana Marković	640	217	2	9669.272161147755	t	2026-12-07 21:55:18.659737+01	\N
\.


--
-- Name: badges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.badges_id_seq', 16, true);


--
-- Name: challenges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.challenges_id_seq', 30, true);


--
-- Name: pois_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pois_id_seq', 118, true);


--
-- Name: run_points_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.run_points_id_seq', 486, true);


--
-- Name: badges badges_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badges
    ADD CONSTRAINT badges_code_key UNIQUE (code);


--
-- Name: badges badges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.badges
    ADD CONSTRAINT badges_pkey PRIMARY KEY (id);


--
-- Name: challenges challenges_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges
    ADD CONSTRAINT challenges_code_key UNIQUE (code);


--
-- Name: challenges challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenges
    ADD CONSTRAINT challenges_pkey PRIMARY KEY (id);


--
-- Name: courses courses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courses
    ADD CONSTRAINT courses_pkey PRIMARY KEY (id);


--
-- Name: feedback_submissions feedback_submissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_submissions
    ADD CONSTRAINT feedback_submissions_pkey PRIMARY KEY (runner_id, submission_id);


--
-- Name: friendships friendships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_pkey PRIMARY KEY (user_id, friend_id);


--
-- Name: live_positions live_positions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.live_positions
    ADD CONSTRAINT live_positions_pkey PRIMARY KEY (user_id);


--
-- Name: pois pois_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pois
    ADD CONSTRAINT pois_pkey PRIMARY KEY (id);


--
-- Name: run_points run_points_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_points
    ADD CONSTRAINT run_points_pkey PRIMARY KEY (id);


--
-- Name: run_points run_points_run_id_seq_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_points
    ADD CONSTRAINT run_points_run_id_seq_key UNIQUE (run_id, seq);


--
-- Name: runner_sessions runner_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.runner_sessions
    ADD CONSTRAINT runner_sessions_pkey PRIMARY KEY (token_hash);


--
-- Name: runs runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.runs
    ADD CONSTRAINT runs_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (id);


--
-- Name: user_badges user_badges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_pkey PRIMARY KEY (user_id, badge_id);


--
-- Name: user_challenges user_challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenges
    ADD CONSTRAINT user_challenges_pkey PRIMARY KEY (user_id, challenge_id);


--
-- Name: users users_bib_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_bib_number_key UNIQUE (bib_number);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: pois_course_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pois_course_idx ON public.pois USING btree (course_id, kind);


--
-- Name: run_points_run_recorded_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX run_points_run_recorded_idx ON public.run_points USING btree (run_id, recorded_at DESC);


--
-- Name: run_points_run_seq_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX run_points_run_seq_idx ON public.run_points USING btree (run_id, seq);


--
-- Name: runner_sessions_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX runner_sessions_user_idx ON public.runner_sessions USING btree (user_id);


--
-- Name: runs_user_started_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX runs_user_started_idx ON public.runs USING btree (user_id, started_at DESC);


--
-- Name: feedback_submissions feedback_submissions_runner_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_submissions
    ADD CONSTRAINT feedback_submissions_runner_id_fkey FOREIGN KEY (runner_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: friendships friendships_friend_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_friend_id_fkey FOREIGN KEY (friend_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: friendships friendships_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friendships
    ADD CONSTRAINT friendships_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: live_positions live_positions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.live_positions
    ADD CONSTRAINT live_positions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: pois pois_course_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pois
    ADD CONSTRAINT pois_course_id_fkey FOREIGN KEY (course_id) REFERENCES public.courses(id) ON DELETE CASCADE;


--
-- Name: run_points run_points_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.run_points
    ADD CONSTRAINT run_points_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.runs(id) ON DELETE CASCADE;


--
-- Name: runner_sessions runner_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.runner_sessions
    ADD CONSTRAINT runner_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: runs runs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.runs
    ADD CONSTRAINT runs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_badges user_badges_badge_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_badge_id_fkey FOREIGN KEY (badge_id) REFERENCES public.badges(id) ON DELETE CASCADE;


--
-- Name: user_badges user_badges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_badges
    ADD CONSTRAINT user_badges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_challenges user_challenges_challenge_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenges
    ADD CONSTRAINT user_challenges_challenge_id_fkey FOREIGN KEY (challenge_id) REFERENCES public.challenges(id) ON DELETE CASCADE;


--
-- Name: user_challenges user_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenges
    ADD CONSTRAINT user_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict usIQOnk0RV2geVhM2pqUFHbBCT0tadUqJ8MyrjfMbzJR4MgQwCA8BWmt2AlwXG0

