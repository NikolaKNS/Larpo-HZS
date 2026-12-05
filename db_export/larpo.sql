--
-- PostgreSQL database dump
--

\restrict SJtoGSD62yNDcOmnyfDe8aXOtNff781a7hG5hoax9HOBr3gIHi40zs9QUYg0MD1

-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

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
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_run_id_fkey;
ALTER TABLE IF EXISTS ONLY public.pois DROP CONSTRAINT IF EXISTS pois_course_id_fkey;
ALTER TABLE IF EXISTS ONLY public.live_positions DROP CONSTRAINT IF EXISTS live_positions_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_friend_id_fkey;
DROP INDEX IF EXISTS public.runs_user_started_idx;
DROP INDEX IF EXISTS public.run_points_run_seq_idx;
DROP INDEX IF EXISTS public.pois_course_idx;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_bib_number_key;
ALTER TABLE IF EXISTS ONLY public.user_challenges DROP CONSTRAINT IF EXISTS user_challenges_pkey;
ALTER TABLE IF EXISTS ONLY public.user_badges DROP CONSTRAINT IF EXISTS user_badges_pkey;
ALTER TABLE IF EXISTS ONLY public.schema_migrations DROP CONSTRAINT IF EXISTS schema_migrations_pkey;
ALTER TABLE IF EXISTS ONLY public.runs DROP CONSTRAINT IF EXISTS runs_pkey;
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_run_id_seq_key;
ALTER TABLE IF EXISTS ONLY public.run_points DROP CONSTRAINT IF EXISTS run_points_pkey;
ALTER TABLE IF EXISTS ONLY public.pois DROP CONSTRAINT IF EXISTS pois_pkey;
ALTER TABLE IF EXISTS ONLY public.live_positions DROP CONSTRAINT IF EXISTS live_positions_pkey;
ALTER TABLE IF EXISTS ONLY public.friendships DROP CONSTRAINT IF EXISTS friendships_pkey;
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
DROP SEQUENCE IF EXISTS public.run_points_id_seq;
DROP TABLE IF EXISTS public.run_points;
DROP SEQUENCE IF EXISTS public.pois_id_seq;
DROP TABLE IF EXISTS public.pois;
DROP TABLE IF EXISTS public.live_positions;
DROP TABLE IF EXISTS public.friendships;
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
    CONSTRAINT runs_category_check CHECK ((category = ANY (ARRAY['5k'::text, '10k'::text, 'half'::text, 'marathon'::text, 'custom'::text]))),
    CONSTRAINT runs_status_check CHECK ((status = ANY (ARRAY['active'::text, 'paused'::text, 'completed'::text])))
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
    created_at timestamp with time zone DEFAULT now() NOT NULL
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
1	rolling_km	Nedeljni kilometri	Pretrči 15 km u poslednjih 7 dana.	distance_m	15000	120	2026-11-29	2026-12-05
2	rolling_runs	Tri treninga	Završi tri trke u poslednjih 7 dana.	runs	3	80	2026-11-29	2026-12-05
3	rolling_long	Duži izlazak	Jedna trka od bar 5 km u poslednjih 7 dana.	long_run_m	5000	80	2026-11-29	2026-12-05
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
-- Data for Name: friendships; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.friendships (user_id, friend_id, created_at) FROM stdin;
4251a15d-0b58-484b-b08d-0f3a5508de28	171e9bad-b19f-40f7-937d-5f8fbd360a1a	2026-12-05 19:20:05.129875+00
171e9bad-b19f-40f7-937d-5f8fbd360a1a	4251a15d-0b58-484b-b08d-0f3a5508de28	2026-12-05 19:20:05.129875+00
4251a15d-0b58-484b-b08d-0f3a5508de28	400fe935-820c-40e2-85c5-dcac95f123b8	2026-12-05 19:20:05.130331+00
400fe935-820c-40e2-85c5-dcac95f123b8	4251a15d-0b58-484b-b08d-0f3a5508de28	2026-12-05 19:20:05.130331+00
\.


--
-- Data for Name: live_positions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.live_positions (user_id, lat, lng, speed_mps, heading, distance_m, updated_at) FROM stdin;
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	44.807871	20.376223	4.9	0	28000	2026-12-05 19:20:05.110585+00
3efcb372-f70b-4749-b38f-a16a79a236d2	44.824075	20.414109	3.9	0	15000	2026-12-05 19:20:05.113086+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	44.794524	20.433083	3.3	0	8000	2026-12-05 19:20:05.119754+00
4d452807-1574-4452-9ba6-936bd9e0d09e	44.835841	20.409366	3.5	0	21000	2026-12-05 19:20:05.122543+00
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	44.81009	20.452615	3.7	0	4500	2026-12-05 19:20:05.124577+00
8246fd32-4310-4cd6-8af2-136425176ef9	44.806915	20.407606	3.4	0	11000	2026-12-05 19:20:05.129554+00
\.


--
-- Data for Name: pois; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pois (id, course_id, name, kind, lat, lng, km, description) FROM stdin;
281	marathon	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
282	marathon	Cilj — Trg Republike	finish	44.8162216	20.4602953	43.6	Cilj je opet na Trgu Republike.
283	marathon	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
284	marathon	Kilometar 2	km	44.806502332731554	20.478173752809237	2	Oznaka na 2. kilometru izmerene staze.
285	marathon	Kilometar 3	km	44.80633893635428	20.473315786817057	3	Oznaka na 3. kilometru izmerene staze.
286	marathon	Kilometar 4	km	44.80337170371582	20.46429375734939	4	Oznaka na 4. kilometru izmerene staze.
287	marathon	Kilometar 5	km	44.80962050875243	20.456059993159396	5	Oznaka na 5. kilometru izmerene staze.
288	marathon	Kilometar 6	km	44.80468080763012	20.450537434407988	6	Oznaka na 6. kilometru izmerene staze.
289	marathon	Kilometar 7	km	44.79777762736776	20.442828274979373	7	Oznaka na 7. kilometru izmerene staze.
290	marathon	Kilometar 8	km	44.794464667534186	20.432884434014404	8	Oznaka na 8. kilometru izmerene staze.
291	marathon	Kilometar 9	km	44.79738594850915	20.425980369154303	9	Oznaka na 9. kilometru izmerene staze.
292	marathon	Kilometar 10	km	44.80469522088345	20.420089817499676	10	Oznaka na 10. kilometru izmerene staze.
293	marathon	Kilometar 11	km	44.80666538872798	20.40944862280984	11	Oznaka na 11. kilometru izmerene staze.
294	marathon	Kilometar 12	km	44.81139343082011	20.401685593631438	12	Oznaka na 12. kilometru izmerene staze.
295	marathon	Kilometar 13	km	44.81901713191152	20.408410283298924	13	Oznaka na 13. kilometru izmerene staze.
296	marathon	Kilometar 14	km	44.823470874050535	20.415085543825857	14	Oznaka na 14. kilometru izmerene staze.
297	marathon	Kilometar 15	km	44.818556428236235	20.425703105060133	15	Oznaka na 15. kilometru izmerene staze.
298	marathon	Kilometar 16	km	44.81619147161762	20.4358736709226	16	Oznaka na 16. kilometru izmerene staze.
299	marathon	Kilometar 17	km	44.82158711973138	20.428764191908762	17	Oznaka na 17. kilometru izmerene staze.
300	marathon	Kilometar 18	km	44.82737944796999	20.419786513832893	18	Oznaka na 18. kilometru izmerene staze.
301	marathon	Kilometar 19	km	44.830158444698405	20.41125560907761	19	Oznaka na 19. kilometru izmerene staze.
302	marathon	Kilometar 20	km	44.834253963693115	20.41807319376156	20	Oznaka na 20. kilometru izmerene staze.
303	marathon	Kilometar 21	km	44.84215022517327	20.413288851471627	21	Oznaka na 21. kilometru izmerene staze.
304	marathon	Kilometar 22	km	44.842170765740335	20.4052860482424	22	Oznaka na 22. kilometru izmerene staze.
305	marathon	Kilometar 23	km	44.83641154612141	20.409963895610822	23	Oznaka na 23. kilometru izmerene staze.
306	marathon	Kilometar 24	km	44.82780578370291	20.412196662844742	24	Oznaka na 24. kilometru izmerene staze.
307	marathon	Kilometar 25	km	44.82420674902338	20.40714385974117	25	Oznaka na 25. kilometru izmerene staze.
308	marathon	Kilometar 26	km	44.81803599645031	20.39967179142605	26	Oznaka na 26. kilometru izmerene staze.
309	marathon	Kilometar 27	km	44.813107623559745	20.403048586471108	27	Oznaka na 27. kilometru izmerene staze.
310	marathon	Kilometar 28	km	44.81435744582541	20.39320481018894	28	Oznaka na 28. kilometru izmerene staze.
311	marathon	Kilometar 29	km	44.81084340475691	20.383307909578146	29	Oznaka na 29. kilometru izmerene staze.
312	marathon	Kilometar 30	km	44.805260265329	20.378558666087834	30	Oznaka na 30. kilometru izmerene staze.
313	marathon	Kilometar 31	km	44.80475028456794	20.38706128727143	31	Oznaka na 31. kilometru izmerene staze.
314	marathon	Kilometar 32	km	44.804564096712205	20.39835693018768	32	Oznaka na 32. kilometru izmerene staze.
315	marathon	Kilometar 33	km	44.812331536238815	20.402493511124476	33	Oznaka na 33. kilometru izmerene staze.
316	marathon	Kilometar 34	km	44.810039785975896	20.412532229548855	34	Oznaka na 34. kilometru izmerene staze.
317	marathon	Kilometar 35	km	44.8065944163889	20.422878615082904	35	Oznaka na 35. kilometru izmerene staze.
318	marathon	Kilometar 36	km	44.81064616593387	20.430998057000892	36	Oznaka na 36. kilometru izmerene staze.
319	marathon	Kilometar 37	km	44.81462917761297	20.435937162243846	37	Oznaka na 37. kilometru izmerene staze.
320	marathon	Kilometar 38	km	44.81479277771658	20.448540196923727	38	Oznaka na 38. kilometru izmerene staze.
321	marathon	Kilometar 39	km	44.81390571692424	20.451569524151747	39	Oznaka na 39. kilometru izmerene staze.
322	marathon	Kilometar 40	km	44.82198386985465	20.447217076058227	40	Oznaka na 40. kilometru izmerene staze.
323	marathon	Kilometar 41	km	44.82755354471942	20.452368475400352	41	Oznaka na 41. kilometru izmerene staze.
324	marathon	Kilometar 42	km	44.82206670720244	20.46241463246929	42	Oznaka na 42. kilometru izmerene staze.
325	marathon	Kilometar 43	km	44.81667851986446	20.46615025853552	43	Oznaka na 43. kilometru izmerene staze.
326	marathon	Okrepna stanica 1	water	44.80591927670007	20.4743320368039	2.9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
327	marathon	Okrepna stanica 2	water	44.80624596292095	20.45130924906946	5.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
328	marathon	Okrepna stanica 3	water	44.794907681650464	20.42647309156498	8.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
329	marathon	Okrepna stanica 4	water	44.80910229288138	20.40246829846597	11.6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
330	marathon	Okrepna stanica 5	water	44.82083421056825	20.420776522701864	14.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
331	marathon	Okrepna stanica 6	water	44.82372684008342	20.42402027684557	17.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
332	marathon	Okrepna stanica 7	water	44.837125739184316	20.41748368200474	20.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
333	marathon	Okrepna stanica 8	water	44.83428084609466	20.40991520677515	23.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
334	marathon	Okrepna stanica 9	water	44.81789392849211	20.398794369971124	26.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
335	marathon	Okrepna stanica 10	water	44.81051227546674	20.382518657958954	29.1	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
336	marathon	Okrepna stanica 11	water	44.80454848509377	20.39809888651074	32	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
337	marathon	Okrepna stanica 12	water	44.80714577036348	20.421672380554728	34.9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
338	marathon	Okrepna stanica 13	water	44.81464967833848	20.445936895362202	37.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
339	marathon	Okrepna stanica 14	water	44.827056753677574	20.448813882975497	40.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
340	marathon	Trg Republike	viewing	44.8162216	20.4602953	43.6	Start, cilj i glavna gledališna zona.
341	marathon	Savski trg	viewing	44.808451	20.457228	4.8	Prolazak pored Savskog trga, oko 5. km na zvaničnom opisu.
342	marathon	Beogradski sajam	viewing	44.795339	20.437791	7.6	Deonica uz sajam, pre Mostа na Adi.
343	marathon	Most na Adi	viewing	44.793193	20.426814	8.5	Most je jedna od najotvorenijih tačaka za gledaoce.
344	marathon	Ušće	viewing	44.8217441	20.4328414	16.2	Kej i park Ušće, Novi Beograd. Tačka je orijentir blizu staze (565 m).
345	marathon	Slavija	viewing	44.802594	20.465573	3.9	Trg Slavija, blizu izlaska iz centra.
346	marathon	Palata Srbije	viewing	44.8196	20.4258	15.4	Kružni tok kod opštine Novi Beograd. Tačka je orijentir blizu staze (475 m).
347	marathon	Zemun, Glavna	viewing	44.8456259	20.4099553	21.5	Prolazak kroz Zemun.
348	marathon	Brankov most	viewing	44.8144984	20.4431848	37.6	Povratak u stari deo grada.
349	marathon	Kalemegdan	viewing	44.8209448	20.4486302	39.8	Završnica uz tvrđavu.
350	marathon	Tašmajdan	viewing	44.8070459	20.4716038	3.2	Park pored Takovske, rani deo staze.
351	half	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
352	half	Cilj — Trg Republike	finish	44.8162216	20.4602953	21	Cilj je opet na Trgu Republike.
353	half	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
354	half	Kilometar 2	km	44.80651496632879	20.478202300188958	2	Oznaka na 2. kilometru izmerene staze.
355	half	Kilometar 3	km	44.80546068986931	20.469666823925625	3	Oznaka na 3. kilometru izmerene staze.
356	half	Kilometar 4	km	44.80565764749016	20.460555800180813	4	Oznaka na 4. kilometru izmerene staze.
357	half	Kilometar 5	km	44.80993737143892	20.45251086306701	5	Oznaka na 5. kilometru izmerene staze.
358	half	Kilometar 6	km	44.802269817082056	20.44701686896354	6	Oznaka na 6. kilometru izmerene staze.
359	half	Kilometar 7	km	44.79602287985272	20.440289216358156	7	Oznaka na 7. kilometru izmerene staze.
360	half	Kilometar 8	km	44.793119733690254	20.42832912314286	8	Oznaka na 8. kilometru izmerene staze.
361	half	Kilometar 9	km	44.80086460349227	20.425288817603327	9	Oznaka na 9. kilometru izmerene staze.
362	half	Kilometar 10	km	44.8067366547205	20.41608572066559	10	Oznaka na 10. kilometru izmerene staze.
363	half	Kilometar 11	km	44.811831018805826	20.40569138847777	11	Oznaka na 11. kilometru izmerene staze.
364	half	Kilometar 12	km	44.81867901910616	20.408114621647798	12	Oznaka na 12. kilometru izmerene staze.
365	half	Kilometar 13	km	44.82276313440168	20.416218455259628	13	Oznaka na 13. kilometru izmerene staze.
366	half	Kilometar 14	km	44.817963352124565	20.426940432023812	14	Oznaka na 14. kilometru izmerene staze.
367	half	Kilometar 15	km	44.81444893103962	20.43837237940077	15	Oznaka na 15. kilometru izmerene staze.
368	half	Kilometar 16	km	44.81492786558107	20.450997750920262	16	Oznaka na 16. kilometru izmerene staze.
369	half	Kilometar 17	km	44.81740022917118	20.449875125179403	17	Oznaka na 17. kilometru izmerene staze.
370	half	Kilometar 18	km	44.82549122226568	20.446221618147217	18	Oznaka na 18. kilometru izmerene staze.
371	half	Kilometar 19	km	44.82523466867514	20.456512686650054	19	Oznaka na 19. kilometru izmerene staze.
372	half	Kilometar 20	km	44.819551315315096	20.4662310359305	20	Oznaka na 20. kilometru izmerene staze.
373	half	Okrepna stanica 1	water	44.80548708685949	20.469699078538078	3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
374	half	Okrepna stanica 2	water	44.8023226671764	20.44708128294433	6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
375	half	Okrepna stanica 3	water	44.800760824672246	20.425309463846226	9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
376	half	Okrepna stanica 4	water	44.818560289913734	20.40801072711822	12	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
377	half	Okrepna stanica 5	water	44.814410710821726	20.4381321073568	15	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
378	half	Okrepna stanica 6	water	44.82528358955519	20.44618106248818	18	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
379	10k	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
380	10k	Cilj — Trg Republike	finish	44.8162216	20.4602953	10	Cilj je opet na Trgu Republike.
381	10k	Kilometar 1	km	44.812777696665776	20.471210013375643	1	Oznaka na 1. kilometru izmerene staze.
382	10k	Kilometar 2	km	44.806502332731554	20.478173752809237	2	Oznaka na 2. kilometru izmerene staze.
383	10k	Kilometar 3	km	44.80633893635428	20.473315786817057	3	Oznaka na 3. kilometru izmerene staze.
384	10k	Kilometar 4	km	44.803386185574624	20.464315149343875	4	Oznaka na 4. kilometru izmerene staze.
385	10k	Kilometar 5	km	44.80963925582479	20.45609672451126	5	Oznaka na 5. kilometru izmerene staze.
386	10k	Kilometar 6	km	44.81730680008347	20.449908535227596	6	Oznaka na 6. kilometru izmerene staze.
387	10k	Kilometar 7	km	44.82540450094872	20.446103525451054	7	Oznaka na 7. kilometru izmerene staze.
388	10k	Kilometar 8	km	44.82534279278616	20.456405263770705	8	Oznaka na 8. kilometru izmerene staze.
389	10k	Kilometar 9	km	44.81972644667994	20.466249678205465	9	Oznaka na 9. kilometru izmerene staze.
390	10k	Okrepna stanica 1	water	44.80586573734574	20.47016175343412	3.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
391	10k	Okrepna stanica 2	water	44.82240057760654	20.44665035795138	6.7	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
392	5k	Start — Trg Republike	start	44.816222	20.460295	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
393	5k	Cilj — Trg Republike	finish	44.80961939332574	20.456061379673226	5	Cilj je opet na Trgu Republike.
394	5k	Kilometar 1	km	44.81277783953018	20.471209973548433	1	Oznaka na 1. kilometru izmerene staze.
395	5k	Kilometar 2	km	44.8065028890584	20.478173546601482	2	Oznaka na 2. kilometru izmerene staze.
396	5k	Kilometar 3	km	44.80633859051019	20.47331707811587	3	Oznaka na 3. kilometru izmerene staze.
397	5k	Kilometar 4	km	44.80337073814907	20.464295345607415	4	Oznaka na 4. kilometru izmerene staze.
398	5k	Okrepna stanica 1	water	44.80407669103772	20.478794542784335	2.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
\.


--
-- Data for Name: run_points; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.run_points (id, run_id, seq, lat, lng, altitude_m, speed_mps, recorded_at) FROM stdin;
1489	a71ec810-0269-4427-abc5-ea5186a9c126	0	44.816222	20.460295	\N	2.777953435781921	2026-12-03 17:15:00+00
1490	a71ec810-0269-4427-abc5-ea5186a9c126	1	44.815217	20.465569	\N	2.777953435781921	2026-12-03 17:18:06.833+00
1491	a71ec810-0269-4427-abc5-ea5186a9c126	2	44.812419	20.470665	\N	2.777953435781921	2026-12-03 17:21:13.666+00
1492	a71ec810-0269-4427-abc5-ea5186a9c126	3	44.813381	20.472126	\N	2.777953435781921	2026-12-03 17:24:20.5+00
1493	a71ec810-0269-4427-abc5-ea5186a9c126	4	44.804106	20.480281	\N	2.777953435781921	2026-12-03 17:27:27.333+00
1494	a71ec810-0269-4427-abc5-ea5186a9c126	5	44.807046	20.471604	\N	2.777953435781921	2026-12-03 17:30:34.166+00
1495	a71ec810-0269-4427-abc5-ea5186a9c126	6	44.80674956097153	20.471241785518668	\N	2.777953435781921	2026-12-03 17:33:41+00
1496	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	0	44.816222	20.460295	\N	2.777846335305549	2026-12-04 18:15:00+00
1497	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	1	44.815217	20.465569	\N	2.777846335305549	2026-12-04 18:18:37.571+00
1498	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	2	44.812419	20.470665	\N	2.777846335305549	2026-12-04 18:22:15.142+00
1499	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	3	44.813381	20.472126	\N	2.777846335305549	2026-12-04 18:25:52.714+00
1500	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	4	44.804106	20.480281	\N	2.777846335305549	2026-12-04 18:29:30.285+00
1501	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	5	44.807046	20.471604	\N	2.777846335305549	2026-12-04 18:33:07.857+00
1502	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	6	44.803089	20.466769	\N	2.777846335305549	2026-12-04 18:36:45.428+00
1503	c05bd5cb-8215-4ccf-98f8-48c36ab6b780	7	44.80571136005021	20.46044526323805	\N	2.777846335305549	2026-12-04 18:40:23+00
1504	d677fb63-0ec9-44bd-92a7-47dd77d94750	0	44.816222	20.460295	\N	3.9527397019330026	2026-11-15 07:15:00+00
1505	d677fb63-0ec9-44bd-92a7-47dd77d94750	1	44.815217	20.465569	\N	3.9527397019330026	2026-11-15 07:16:49.867+00
1506	d677fb63-0ec9-44bd-92a7-47dd77d94750	2	44.812419	20.470665	\N	3.9527397019330026	2026-11-15 07:18:39.734+00
1507	d677fb63-0ec9-44bd-92a7-47dd77d94750	3	44.813381	20.472126	\N	3.9527397019330026	2026-11-15 07:20:29.602+00
1508	d677fb63-0ec9-44bd-92a7-47dd77d94750	4	44.804106	20.480281	\N	3.9527397019330026	2026-11-15 07:22:19.469+00
1509	d677fb63-0ec9-44bd-92a7-47dd77d94750	5	44.807046	20.471604	\N	3.9527397019330026	2026-11-15 07:24:09.336+00
1510	d677fb63-0ec9-44bd-92a7-47dd77d94750	6	44.803089	20.466769	\N	3.9527397019330026	2026-11-15 07:25:59.204+00
1511	d677fb63-0ec9-44bd-92a7-47dd77d94750	7	44.807846	20.456934	\N	3.9527397019330026	2026-11-15 07:27:49.071+00
1512	d677fb63-0ec9-44bd-92a7-47dd77d94750	8	44.810985	20.454124	\N	3.9527397019330026	2026-11-15 07:29:38.938+00
1513	d677fb63-0ec9-44bd-92a7-47dd77d94750	9	44.81009	20.452615	\N	3.9527397019330026	2026-11-15 07:31:28.806+00
1514	d677fb63-0ec9-44bd-92a7-47dd77d94750	10	44.805825	20.451222	\N	3.9527397019330026	2026-11-15 07:33:18.673+00
1515	d677fb63-0ec9-44bd-92a7-47dd77d94750	11	44.804526	20.450445	\N	3.9527397019330026	2026-11-15 07:35:08.54+00
1516	d677fb63-0ec9-44bd-92a7-47dd77d94750	12	44.80356	20.449249	\N	3.9527397019330026	2026-11-15 07:36:58.408+00
1517	d677fb63-0ec9-44bd-92a7-47dd77d94750	13	44.802473	20.447264	\N	3.9527397019330026	2026-11-15 07:38:48.275+00
1518	d677fb63-0ec9-44bd-92a7-47dd77d94750	14	44.800668	20.445064	\N	3.9527397019330026	2026-11-15 07:40:38.142+00
1519	d677fb63-0ec9-44bd-92a7-47dd77d94750	15	44.798484	20.442911	\N	3.9527397019330026	2026-11-15 07:42:28.01+00
1520	d677fb63-0ec9-44bd-92a7-47dd77d94750	16	44.797019	20.443119	\N	3.9527397019330026	2026-11-15 07:44:17.877+00
1521	d677fb63-0ec9-44bd-92a7-47dd77d94750	17	44.795339	20.437791	\N	3.9527397019330026	2026-11-15 07:46:07.744+00
1522	d677fb63-0ec9-44bd-92a7-47dd77d94750	18	44.794524	20.433083	\N	3.9527397019330026	2026-11-15 07:47:57.612+00
1523	d677fb63-0ec9-44bd-92a7-47dd77d94750	19	44.792874	20.427561	\N	3.9527397019330026	2026-11-15 07:49:47.479+00
1524	d677fb63-0ec9-44bd-92a7-47dd77d94750	20	44.801378	20.425187	\N	3.9527397019330026	2026-11-15 07:51:37.346+00
1525	d677fb63-0ec9-44bd-92a7-47dd77d94750	21	44.802862	20.423644	\N	3.9527397019330026	2026-11-15 07:53:27.214+00
1526	d677fb63-0ec9-44bd-92a7-47dd77d94750	22	44.808001	20.413681	\N	3.9527397019330026	2026-11-15 07:55:17.081+00
1527	d677fb63-0ec9-44bd-92a7-47dd77d94750	23	44.806905	20.411388	\N	3.9527397019330026	2026-11-15 07:57:06.948+00
1528	d677fb63-0ec9-44bd-92a7-47dd77d94750	24	44.806679	20.408775	\N	3.9527397019330026	2026-11-15 07:58:56.816+00
1529	d677fb63-0ec9-44bd-92a7-47dd77d94750	25	44.807892	20.405168	\N	3.9527397019330026	2026-11-15 08:00:46.683+00
1530	d677fb63-0ec9-44bd-92a7-47dd77d94750	26	44.809994	20.400451	\N	3.9527397019330026	2026-11-15 08:02:36.551+00
1531	d677fb63-0ec9-44bd-92a7-47dd77d94750	27	44.819046	20.408436	\N	3.9527397019330026	2026-11-15 08:04:26.418+00
1532	d677fb63-0ec9-44bd-92a7-47dd77d94750	28	44.820983	20.409789	\N	3.9527397019330026	2026-11-15 08:06:16.285+00
1533	d677fb63-0ec9-44bd-92a7-47dd77d94750	29	44.823254	20.412208	\N	3.9527397019330026	2026-11-15 08:08:06.153+00
1534	d677fb63-0ec9-44bd-92a7-47dd77d94750	30	44.824388	20.412994	\N	3.9527397019330026	2026-11-15 08:09:56.02+00
1535	d677fb63-0ec9-44bd-92a7-47dd77d94750	31	44.824075	20.414109	\N	3.9527397019330026	2026-11-15 08:11:45.887+00
1536	d677fb63-0ec9-44bd-92a7-47dd77d94750	32	44.816555	20.430031	\N	3.9527397019330026	2026-11-15 08:13:35.755+00
1537	d677fb63-0ec9-44bd-92a7-47dd77d94750	33	44.814911	20.434048	\N	3.9527397019330026	2026-11-15 08:15:25.622+00
1538	d677fb63-0ec9-44bd-92a7-47dd77d94750	34	44.817753	20.437266	\N	3.9527397019330026	2026-11-15 08:17:15.489+00
1539	d677fb63-0ec9-44bd-92a7-47dd77d94750	35	44.824953	20.421303	\N	3.9527397019330026	2026-11-15 08:19:05.357+00
1540	d677fb63-0ec9-44bd-92a7-47dd77d94750	36	44.82828	20.419494	\N	3.9527397019330026	2026-11-15 08:20:55.224+00
1541	d677fb63-0ec9-44bd-92a7-47dd77d94750	37	44.827418	20.412192	\N	3.9527397019330026	2026-11-15 08:22:45.091+00
1542	d677fb63-0ec9-44bd-92a7-47dd77d94750	38	44.833376	20.410156	\N	3.9527397019330026	2026-11-15 08:24:34.959+00
1543	d677fb63-0ec9-44bd-92a7-47dd77d94750	39	44.834289	20.418389	\N	3.9527397019330026	2026-11-15 08:26:24.826+00
1544	d677fb63-0ec9-44bd-92a7-47dd77d94750	40	44.836284	20.41797	\N	3.9527397019330026	2026-11-15 08:28:14.693+00
1545	d677fb63-0ec9-44bd-92a7-47dd77d94750	41	44.843202	20.412406	\N	3.9527397019330026	2026-11-15 08:30:04.561+00
1546	d677fb63-0ec9-44bd-92a7-47dd77d94750	42	44.845626	20.409955	\N	3.9527397019330026	2026-11-15 08:31:54.428+00
1547	d677fb63-0ec9-44bd-92a7-47dd77d94750	43	44.842172	20.405284	\N	3.9527397019330026	2026-11-15 08:33:44.295+00
1548	d677fb63-0ec9-44bd-92a7-47dd77d94750	44	44.839227	20.408255	\N	3.9527397019330026	2026-11-15 08:35:34.163+00
1549	d677fb63-0ec9-44bd-92a7-47dd77d94750	45	44.838708	20.411763	\N	3.9527397019330026	2026-11-15 08:37:24.03+00
1550	d677fb63-0ec9-44bd-92a7-47dd77d94750	46	44.837167	20.410756	\N	3.9527397019330026	2026-11-15 08:39:13.897+00
1551	d677fb63-0ec9-44bd-92a7-47dd77d94750	47	44.835841	20.409366	\N	3.9527397019330026	2026-11-15 08:41:03.765+00
1552	d677fb63-0ec9-44bd-92a7-47dd77d94750	48	44.824572	20.413336	\N	3.9527397019330026	2026-11-15 08:42:53.632+00
1553	d677fb63-0ec9-44bd-92a7-47dd77d94750	49	44.82597	20.408742	\N	3.9527397019330026	2026-11-15 08:44:43.5+00
1554	d677fb63-0ec9-44bd-92a7-47dd77d94750	50	44.818134	20.401639	\N	3.9527397019330026	2026-11-15 08:46:33.367+00
1555	d677fb63-0ec9-44bd-92a7-47dd77d94750	51	44.818373	20.398944	\N	3.9527397019330026	2026-11-15 08:48:23.234+00
1556	d677fb63-0ec9-44bd-92a7-47dd77d94750	52	44.815099	20.404868	\N	3.9527397019330026	2026-11-15 08:50:13.102+00
1557	d677fb63-0ec9-44bd-92a7-47dd77d94750	53	44.812934	20.40289	\N	3.9527397019330026	2026-11-15 08:52:02.969+00
1558	d677fb63-0ec9-44bd-92a7-47dd77d94750	54	44.815683	20.396483	\N	3.9527397019330026	2026-11-15 08:53:52.836+00
1559	d677fb63-0ec9-44bd-92a7-47dd77d94750	55	44.816168	20.394711	\N	3.9527397019330026	2026-11-15 08:55:42.704+00
1560	d677fb63-0ec9-44bd-92a7-47dd77d94750	56	44.814199	20.393073	\N	3.9527397019330026	2026-11-15 08:57:32.571+00
1561	d677fb63-0ec9-44bd-92a7-47dd77d94750	57	44.812953	20.391084	\N	3.9527397019330026	2026-11-15 08:59:22.438+00
1562	d677fb63-0ec9-44bd-92a7-47dd77d94750	58	44.812211	20.388931	\N	3.9527397019330026	2026-11-15 09:01:12.306+00
1563	d677fb63-0ec9-44bd-92a7-47dd77d94750	59	44.811862	20.386752	\N	3.9527397019330026	2026-11-15 09:03:02.173+00
1564	d677fb63-0ec9-44bd-92a7-47dd77d94750	60	44.811422	20.384687	\N	3.9527397019330026	2026-11-15 09:04:52.04+00
1565	d677fb63-0ec9-44bd-92a7-47dd77d94750	61	44.807871	20.376223	\N	3.9527397019330026	2026-11-15 09:06:41.908+00
1566	d677fb63-0ec9-44bd-92a7-47dd77d94750	62	44.805229	20.378481	\N	3.9527397019330026	2026-11-15 09:08:31.775+00
1567	d677fb63-0ec9-44bd-92a7-47dd77d94750	63	44.806532	20.381674	\N	3.9527397019330026	2026-11-15 09:10:21.642+00
1568	d677fb63-0ec9-44bd-92a7-47dd77d94750	64	44.808068	20.384395	\N	3.9527397019330026	2026-11-15 09:12:11.51+00
1569	d677fb63-0ec9-44bd-92a7-47dd77d94750	65	44.804873	20.386992	\N	3.9527397019330026	2026-11-15 09:14:01.377+00
1570	d677fb63-0ec9-44bd-92a7-47dd77d94750	66	44.803443	20.387806	\N	3.9527397019330026	2026-11-15 09:15:51.244+00
1571	d677fb63-0ec9-44bd-92a7-47dd77d94750	67	44.804262	20.39337	\N	3.9527397019330026	2026-11-15 09:17:41.112+00
1572	d677fb63-0ec9-44bd-92a7-47dd77d94750	68	44.80462	20.399279	\N	3.9527397019330026	2026-11-15 09:19:30.979+00
1573	d677fb63-0ec9-44bd-92a7-47dd77d94750	69	44.807395	20.399189	\N	3.9527397019330026	2026-11-15 09:21:20.846+00
1574	d677fb63-0ec9-44bd-92a7-47dd77d94750	70	44.809416	20.399768	\N	3.9527397019330026	2026-11-15 09:23:10.714+00
1575	d677fb63-0ec9-44bd-92a7-47dd77d94750	71	44.813753	20.403822	\N	3.9527397019330026	2026-11-15 09:25:00.581+00
1576	d677fb63-0ec9-44bd-92a7-47dd77d94750	72	44.809974	20.412201	\N	3.9527397019330026	2026-11-15 09:26:50.448+00
1577	d677fb63-0ec9-44bd-92a7-47dd77d94750	73	44.810797	20.413684	\N	3.9527397019330026	2026-11-15 09:28:40.316+00
1578	d677fb63-0ec9-44bd-92a7-47dd77d94750	74	44.805408	20.425474	\N	3.9527397019330026	2026-11-15 09:30:30.183+00
1579	d677fb63-0ec9-44bd-92a7-47dd77d94750	75	44.813047	20.433231	\N	3.9527397019330026	2026-11-15 09:32:20.051+00
1580	d677fb63-0ec9-44bd-92a7-47dd77d94750	76	44.814421	20.433397	\N	3.9527397019330026	2026-11-15 09:34:09.918+00
1581	d677fb63-0ec9-44bd-92a7-47dd77d94750	77	44.815244	20.432074	\N	3.9527397019330026	2026-11-15 09:35:59.785+00
1582	d677fb63-0ec9-44bd-92a7-47dd77d94750	78	44.81472	20.435219	\N	3.9527397019330026	2026-11-15 09:37:49.653+00
1583	d677fb63-0ec9-44bd-92a7-47dd77d94750	79	44.814401	20.437745	\N	3.9527397019330026	2026-11-15 09:39:39.52+00
1584	d677fb63-0ec9-44bd-92a7-47dd77d94750	80	44.814498	20.443185	\N	3.9527397019330026	2026-11-15 09:41:29.387+00
1585	d677fb63-0ec9-44bd-92a7-47dd77d94750	81	44.815018	20.452638	\N	3.9527397019330026	2026-11-15 09:43:19.255+00
1586	d677fb63-0ec9-44bd-92a7-47dd77d94750	82	44.813011	20.45494	\N	3.9527397019330026	2026-11-15 09:45:09.122+00
1587	d677fb63-0ec9-44bd-92a7-47dd77d94750	83	44.81391	20.451564	\N	3.9527397019330026	2026-11-15 09:46:58.989+00
1588	d677fb63-0ec9-44bd-92a7-47dd77d94750	84	44.815615	20.450344	\N	3.9527397019330026	2026-11-15 09:48:48.857+00
1589	d677fb63-0ec9-44bd-92a7-47dd77d94750	85	44.818228	20.449671	\N	3.9527397019330026	2026-11-15 09:50:38.724+00
1590	d677fb63-0ec9-44bd-92a7-47dd77d94750	86	44.819776	20.449781	\N	3.9527397019330026	2026-11-15 09:52:28.591+00
1591	d677fb63-0ec9-44bd-92a7-47dd77d94750	87	44.820945	20.44863	\N	3.9527397019330026	2026-11-15 09:54:18.459+00
1592	d677fb63-0ec9-44bd-92a7-47dd77d94750	88	44.822448	20.446586	\N	3.9527397019330026	2026-11-15 09:56:08.326+00
1593	d677fb63-0ec9-44bd-92a7-47dd77d94750	89	44.824566	20.446041	\N	3.9527397019330026	2026-11-15 09:57:58.193+00
1594	d677fb63-0ec9-44bd-92a7-47dd77d94750	90	44.826654	20.447299	\N	3.9527397019330026	2026-11-15 09:59:48.061+00
1595	d677fb63-0ec9-44bd-92a7-47dd77d94750	91	44.827738	20.451375	\N	3.9527397019330026	2026-11-15 10:01:37.928+00
1596	d677fb63-0ec9-44bd-92a7-47dd77d94750	92	44.820456	20.465363	\N	3.9527397019330026	2026-11-15 10:03:27.795+00
1597	d677fb63-0ec9-44bd-92a7-47dd77d94750	93	44.818351	20.467129	\N	3.9527397019330026	2026-11-15 10:05:17.663+00
1598	d677fb63-0ec9-44bd-92a7-47dd77d94750	94	44.816828	20.468877	\N	3.9527397019330026	2026-11-15 10:07:07.53+00
1599	d677fb63-0ec9-44bd-92a7-47dd77d94750	95	44.816532	20.463463	\N	3.9527397019330026	2026-11-15 10:08:57.397+00
1600	d677fb63-0ec9-44bd-92a7-47dd77d94750	96	44.815727	20.462305	\N	3.9527397019330026	2026-11-15 10:10:47.265+00
1601	d677fb63-0ec9-44bd-92a7-47dd77d94750	97	44.816461	20.460646	\N	3.9527397019330026	2026-11-15 10:12:37.132+00
1602	d677fb63-0ec9-44bd-92a7-47dd77d94750	98	44.816222	20.460295	\N	3.9527397019330026	2026-11-15 10:14:27+00
1603	4f9304d2-eade-474f-ae77-c948858a5eda	0	44.816222	20.460295	\N	3.817071333605547	2026-11-17 08:15:00+00
1604	4f9304d2-eade-474f-ae77-c948858a5eda	1	44.815217	20.465569	\N	3.817071333605547	2026-11-17 08:16:43.903+00
1605	4f9304d2-eade-474f-ae77-c948858a5eda	2	44.812419	20.470665	\N	3.817071333605547	2026-11-17 08:18:27.807+00
1606	4f9304d2-eade-474f-ae77-c948858a5eda	3	44.813381	20.472126	\N	3.817071333605547	2026-11-17 08:20:11.711+00
1607	4f9304d2-eade-474f-ae77-c948858a5eda	4	44.805901	20.478746	\N	3.817071333605547	2026-11-17 08:21:55.615+00
1608	4f9304d2-eade-474f-ae77-c948858a5eda	5	44.804733	20.476945	\N	3.817071333605547	2026-11-17 08:23:39.519+00
1609	4f9304d2-eade-474f-ae77-c948858a5eda	6	44.807046	20.471604	\N	3.817071333605547	2026-11-17 08:25:23.423+00
1610	4f9304d2-eade-474f-ae77-c948858a5eda	7	44.803089	20.466769	\N	3.817071333605547	2026-11-17 08:27:07.326+00
1611	4f9304d2-eade-474f-ae77-c948858a5eda	8	44.807846	20.456934	\N	3.817071333605547	2026-11-17 08:28:51.23+00
1612	4f9304d2-eade-474f-ae77-c948858a5eda	9	44.810985	20.454124	\N	3.817071333605547	2026-11-17 08:30:35.134+00
1613	4f9304d2-eade-474f-ae77-c948858a5eda	10	44.81009	20.452615	\N	3.817071333605547	2026-11-17 08:32:19.038+00
1614	4f9304d2-eade-474f-ae77-c948858a5eda	11	44.805825	20.451222	\N	3.817071333605547	2026-11-17 08:34:02.942+00
1615	4f9304d2-eade-474f-ae77-c948858a5eda	12	44.804526	20.450445	\N	3.817071333605547	2026-11-17 08:35:46.846+00
1616	4f9304d2-eade-474f-ae77-c948858a5eda	13	44.80356	20.449249	\N	3.817071333605547	2026-11-17 08:37:30.75+00
1617	4f9304d2-eade-474f-ae77-c948858a5eda	14	44.802473	20.447264	\N	3.817071333605547	2026-11-17 08:39:14.653+00
1618	4f9304d2-eade-474f-ae77-c948858a5eda	15	44.800668	20.445064	\N	3.817071333605547	2026-11-17 08:40:58.557+00
1619	4f9304d2-eade-474f-ae77-c948858a5eda	16	44.798484	20.442911	\N	3.817071333605547	2026-11-17 08:42:42.461+00
1620	4f9304d2-eade-474f-ae77-c948858a5eda	17	44.797019	20.443119	\N	3.817071333605547	2026-11-17 08:44:26.365+00
1621	4f9304d2-eade-474f-ae77-c948858a5eda	18	44.795339	20.437791	\N	3.817071333605547	2026-11-17 08:46:10.269+00
1622	4f9304d2-eade-474f-ae77-c948858a5eda	19	44.794524	20.433083	\N	3.817071333605547	2026-11-17 08:47:54.173+00
1623	4f9304d2-eade-474f-ae77-c948858a5eda	20	44.792863	20.42746	\N	3.817071333605547	2026-11-17 08:49:38.076+00
1624	4f9304d2-eade-474f-ae77-c948858a5eda	21	44.801378	20.425187	\N	3.817071333605547	2026-11-17 08:51:21.98+00
1625	4f9304d2-eade-474f-ae77-c948858a5eda	22	44.802618	20.423957	\N	3.817071333605547	2026-11-17 08:53:05.884+00
1626	4f9304d2-eade-474f-ae77-c948858a5eda	23	44.806932	20.415712	\N	3.817071333605547	2026-11-17 08:54:49.788+00
1627	4f9304d2-eade-474f-ae77-c948858a5eda	24	44.810981	20.407401	\N	3.817071333605547	2026-11-17 08:56:33.692+00
1628	4f9304d2-eade-474f-ae77-c948858a5eda	25	44.812869	20.40303	\N	3.817071333605547	2026-11-17 08:58:17.596+00
1629	4f9304d2-eade-474f-ae77-c948858a5eda	26	44.819046	20.408436	\N	3.817071333605547	2026-11-17 09:00:01.5+00
1630	4f9304d2-eade-474f-ae77-c948858a5eda	27	44.820983	20.409789	\N	3.817071333605547	2026-11-17 09:01:45.403+00
1631	4f9304d2-eade-474f-ae77-c948858a5eda	28	44.824021	20.413409	\N	3.817071333605547	2026-11-17 09:03:29.307+00
1632	4f9304d2-eade-474f-ae77-c948858a5eda	29	44.817499	20.427978	\N	3.817071333605547	2026-11-17 09:05:13.211+00
1633	4f9304d2-eade-474f-ae77-c948858a5eda	30	44.814935	20.434362	\N	3.817071333605547	2026-11-17 09:06:57.115+00
1634	4f9304d2-eade-474f-ae77-c948858a5eda	31	44.814496	20.436437	\N	3.817071333605547	2026-11-17 09:08:41.019+00
1635	4f9304d2-eade-474f-ae77-c948858a5eda	32	44.814611	20.439391	\N	3.817071333605547	2026-11-17 09:10:24.923+00
1636	4f9304d2-eade-474f-ae77-c948858a5eda	33	44.814498	20.443185	\N	3.817071333605547	2026-11-17 09:12:08.826+00
1637	4f9304d2-eade-474f-ae77-c948858a5eda	34	44.815018	20.452638	\N	3.817071333605547	2026-11-17 09:13:52.73+00
1638	4f9304d2-eade-474f-ae77-c948858a5eda	35	44.813717	20.454172	\N	3.817071333605547	2026-11-17 09:15:36.634+00
1639	4f9304d2-eade-474f-ae77-c948858a5eda	36	44.813186	20.452582	\N	3.817071333605547	2026-11-17 09:17:20.538+00
1640	4f9304d2-eade-474f-ae77-c948858a5eda	37	44.815938	20.450188	\N	3.817071333605547	2026-11-17 09:19:04.442+00
1641	4f9304d2-eade-474f-ae77-c948858a5eda	38	44.818488	20.449642	\N	3.817071333605547	2026-11-17 09:20:48.346+00
1642	4f9304d2-eade-474f-ae77-c948858a5eda	39	44.819776	20.449781	\N	3.817071333605547	2026-11-17 09:22:32.25+00
1643	4f9304d2-eade-474f-ae77-c948858a5eda	40	44.820945	20.44863	\N	3.817071333605547	2026-11-17 09:24:16.153+00
1644	4f9304d2-eade-474f-ae77-c948858a5eda	41	44.822448	20.446586	\N	3.817071333605547	2026-11-17 09:26:00.057+00
1645	4f9304d2-eade-474f-ae77-c948858a5eda	42	44.824566	20.446041	\N	3.817071333605547	2026-11-17 09:27:43.961+00
1646	4f9304d2-eade-474f-ae77-c948858a5eda	43	44.826654	20.447299	\N	3.817071333605547	2026-11-17 09:29:27.865+00
1647	4f9304d2-eade-474f-ae77-c948858a5eda	44	44.827762	20.451764	\N	3.817071333605547	2026-11-17 09:31:11.769+00
1648	4f9304d2-eade-474f-ae77-c948858a5eda	45	44.820969	20.464528	\N	3.817071333605547	2026-11-17 09:32:55.673+00
1649	4f9304d2-eade-474f-ae77-c948858a5eda	46	44.819681	20.466139	\N	3.817071333605547	2026-11-17 09:34:39.576+00
1650	4f9304d2-eade-474f-ae77-c948858a5eda	47	44.818485	20.466991	\N	3.817071333605547	2026-11-17 09:36:23.48+00
1651	4f9304d2-eade-474f-ae77-c948858a5eda	48	44.816647	20.466043	\N	3.817071333605547	2026-11-17 09:38:07.384+00
1652	4f9304d2-eade-474f-ae77-c948858a5eda	49	44.816532	20.463365	\N	3.817071333605547	2026-11-17 09:39:51.288+00
1653	4f9304d2-eade-474f-ae77-c948858a5eda	50	44.815727	20.462305	\N	3.817071333605547	2026-11-17 09:41:35.192+00
1654	4f9304d2-eade-474f-ae77-c948858a5eda	51	44.816461	20.460646	\N	3.817071333605547	2026-11-17 09:43:19.096+00
1655	4f9304d2-eade-474f-ae77-c948858a5eda	52	44.816222	20.460295	\N	3.817071333605547	2026-11-17 09:45:03+00
1656	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	0	44.816222	20.460295	\N	4.200070131101369	2026-11-29 16:15:00+00
1657	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	1	44.815217	20.465569	\N	4.200070131101369	2026-11-29 16:17:22.875+00
1658	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	2	44.812419	20.470665	\N	4.200070131101369	2026-11-29 16:19:45.75+00
1659	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	3	44.813381	20.472126	\N	4.200070131101369	2026-11-29 16:22:08.625+00
1660	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	4	44.804106	20.480281	\N	4.200070131101369	2026-11-29 16:24:31.5+00
1661	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	5	44.807046	20.471604	\N	4.200070131101369	2026-11-29 16:26:54.375+00
1662	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	6	44.803089	20.466769	\N	4.200070131101369	2026-11-29 16:29:17.25+00
1663	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	7	44.807846	20.456934	\N	4.200070131101369	2026-11-29 16:31:40.125+00
1664	f73bbb97-df1a-4f8e-960f-8ef71c72aa03	8	44.809619	20.456061	\N	4.200070131101369	2026-11-29 16:34:03+00
1665	64fee519-2ef7-46e3-aef2-74008e5a18ac	0	44.816222	20.460295	\N	3.448385221522024	2026-11-27 17:15:00+00
1666	64fee519-2ef7-46e3-aef2-74008e5a18ac	1	44.815217	20.465569	\N	3.448385221522024	2026-11-27 17:16:56.833+00
1667	64fee519-2ef7-46e3-aef2-74008e5a18ac	2	44.812419	20.470665	\N	3.448385221522024	2026-11-27 17:18:53.666+00
1668	64fee519-2ef7-46e3-aef2-74008e5a18ac	3	44.813381	20.472126	\N	3.448385221522024	2026-11-27 17:20:50.5+00
1669	64fee519-2ef7-46e3-aef2-74008e5a18ac	4	44.804106	20.480281	\N	3.448385221522024	2026-11-27 17:22:47.333+00
1670	64fee519-2ef7-46e3-aef2-74008e5a18ac	5	44.807046	20.471604	\N	3.448385221522024	2026-11-27 17:24:44.166+00
1671	64fee519-2ef7-46e3-aef2-74008e5a18ac	6	44.803089	20.466769	\N	3.448385221522024	2026-11-27 17:26:41+00
1672	64fee519-2ef7-46e3-aef2-74008e5a18ac	7	44.807846	20.456934	\N	3.448385221522024	2026-11-27 17:28:37.833+00
1673	64fee519-2ef7-46e3-aef2-74008e5a18ac	8	44.809476	20.456258	\N	3.448385221522024	2026-11-27 17:30:34.666+00
1674	64fee519-2ef7-46e3-aef2-74008e5a18ac	9	44.813293	20.452487	\N	3.448385221522024	2026-11-27 17:32:31.5+00
1675	64fee519-2ef7-46e3-aef2-74008e5a18ac	10	44.815615	20.450344	\N	3.448385221522024	2026-11-27 17:34:28.333+00
1676	64fee519-2ef7-46e3-aef2-74008e5a18ac	11	44.818228	20.449671	\N	3.448385221522024	2026-11-27 17:36:25.166+00
1677	64fee519-2ef7-46e3-aef2-74008e5a18ac	12	44.819776	20.449781	\N	3.448385221522024	2026-11-27 17:38:22+00
1678	64fee519-2ef7-46e3-aef2-74008e5a18ac	13	44.820945	20.44863	\N	3.448385221522024	2026-11-27 17:40:18.833+00
1679	64fee519-2ef7-46e3-aef2-74008e5a18ac	14	44.822448	20.446586	\N	3.448385221522024	2026-11-27 17:42:15.666+00
1680	64fee519-2ef7-46e3-aef2-74008e5a18ac	15	44.824566	20.446041	\N	3.448385221522024	2026-11-27 17:44:12.5+00
1681	64fee519-2ef7-46e3-aef2-74008e5a18ac	16	44.825986	20.446457	\N	3.448385221522024	2026-11-27 17:46:09.333+00
1682	64fee519-2ef7-46e3-aef2-74008e5a18ac	17	44.827738	20.451375	\N	3.448385221522024	2026-11-27 17:48:06.166+00
1683	64fee519-2ef7-46e3-aef2-74008e5a18ac	18	44.820289	20.465635	\N	3.448385221522024	2026-11-27 17:50:03+00
1684	64fee519-2ef7-46e3-aef2-74008e5a18ac	19	44.818485	20.466991	\N	3.448385221522024	2026-11-27 17:51:59.833+00
1685	64fee519-2ef7-46e3-aef2-74008e5a18ac	20	44.816647	20.466043	\N	3.448385221522024	2026-11-27 17:53:56.666+00
1686	64fee519-2ef7-46e3-aef2-74008e5a18ac	21	44.816532	20.463365	\N	3.448385221522024	2026-11-27 17:55:53.5+00
1687	64fee519-2ef7-46e3-aef2-74008e5a18ac	22	44.815727	20.462305	\N	3.448385221522024	2026-11-27 17:57:50.333+00
1688	64fee519-2ef7-46e3-aef2-74008e5a18ac	23	44.816461	20.460646	\N	3.448385221522024	2026-11-27 17:59:47.166+00
1689	64fee519-2ef7-46e3-aef2-74008e5a18ac	24	44.816222	20.460295	\N	3.448385221522024	2026-11-27 18:01:44+00
1690	33e6a7e6-2d25-4370-8b5b-026e79e980b6	0	44.816222	20.460295	\N	3.1746343704843083	2026-11-05 07:15:00+00
1691	33e6a7e6-2d25-4370-8b5b-026e79e980b6	1	44.815217	20.465569	\N	3.1746343704843083	2026-11-05 07:17:16.795+00
1692	33e6a7e6-2d25-4370-8b5b-026e79e980b6	2	44.812419	20.470665	\N	3.1746343704843083	2026-11-05 07:19:33.591+00
1693	33e6a7e6-2d25-4370-8b5b-026e79e980b6	3	44.813381	20.472126	\N	3.1746343704843083	2026-11-05 07:21:50.387+00
1694	33e6a7e6-2d25-4370-8b5b-026e79e980b6	4	44.804106	20.480281	\N	3.1746343704843083	2026-11-05 07:24:07.183+00
1695	33e6a7e6-2d25-4370-8b5b-026e79e980b6	5	44.807046	20.471604	\N	3.1746343704843083	2026-11-05 07:26:23.979+00
1696	33e6a7e6-2d25-4370-8b5b-026e79e980b6	6	44.803089	20.466769	\N	3.1746343704843083	2026-11-05 07:28:40.775+00
1697	33e6a7e6-2d25-4370-8b5b-026e79e980b6	7	44.807846	20.456934	\N	3.1746343704843083	2026-11-05 07:30:57.571+00
1698	33e6a7e6-2d25-4370-8b5b-026e79e980b6	8	44.810985	20.454124	\N	3.1746343704843083	2026-11-05 07:33:14.367+00
1699	33e6a7e6-2d25-4370-8b5b-026e79e980b6	9	44.81009	20.452615	\N	3.1746343704843083	2026-11-05 07:35:31.163+00
1700	33e6a7e6-2d25-4370-8b5b-026e79e980b6	10	44.805825	20.451222	\N	3.1746343704843083	2026-11-05 07:37:47.959+00
1701	33e6a7e6-2d25-4370-8b5b-026e79e980b6	11	44.804526	20.450445	\N	3.1746343704843083	2026-11-05 07:40:04.755+00
1702	33e6a7e6-2d25-4370-8b5b-026e79e980b6	12	44.80356	20.449249	\N	3.1746343704843083	2026-11-05 07:42:21.551+00
1703	33e6a7e6-2d25-4370-8b5b-026e79e980b6	13	44.802473	20.447264	\N	3.1746343704843083	2026-11-05 07:44:38.346+00
1704	33e6a7e6-2d25-4370-8b5b-026e79e980b6	14	44.800668	20.445064	\N	3.1746343704843083	2026-11-05 07:46:55.142+00
1705	33e6a7e6-2d25-4370-8b5b-026e79e980b6	15	44.798484	20.442911	\N	3.1746343704843083	2026-11-05 07:49:11.938+00
1706	33e6a7e6-2d25-4370-8b5b-026e79e980b6	16	44.797019	20.443119	\N	3.1746343704843083	2026-11-05 07:51:28.734+00
1707	33e6a7e6-2d25-4370-8b5b-026e79e980b6	17	44.795339	20.437791	\N	3.1746343704843083	2026-11-05 07:53:45.53+00
1708	33e6a7e6-2d25-4370-8b5b-026e79e980b6	18	44.794524	20.433083	\N	3.1746343704843083	2026-11-05 07:56:02.326+00
1709	33e6a7e6-2d25-4370-8b5b-026e79e980b6	19	44.792874	20.427561	\N	3.1746343704843083	2026-11-05 07:58:19.122+00
1710	33e6a7e6-2d25-4370-8b5b-026e79e980b6	20	44.801378	20.425187	\N	3.1746343704843083	2026-11-05 08:00:35.918+00
1711	33e6a7e6-2d25-4370-8b5b-026e79e980b6	21	44.802862	20.423644	\N	3.1746343704843083	2026-11-05 08:02:52.714+00
1712	33e6a7e6-2d25-4370-8b5b-026e79e980b6	22	44.808001	20.413681	\N	3.1746343704843083	2026-11-05 08:05:09.51+00
1713	33e6a7e6-2d25-4370-8b5b-026e79e980b6	23	44.806905	20.411388	\N	3.1746343704843083	2026-11-05 08:07:26.306+00
1714	33e6a7e6-2d25-4370-8b5b-026e79e980b6	24	44.806679	20.408775	\N	3.1746343704843083	2026-11-05 08:09:43.102+00
1715	33e6a7e6-2d25-4370-8b5b-026e79e980b6	25	44.807892	20.405168	\N	3.1746343704843083	2026-11-05 08:11:59.897+00
1716	33e6a7e6-2d25-4370-8b5b-026e79e980b6	26	44.809994	20.400451	\N	3.1746343704843083	2026-11-05 08:14:16.693+00
1717	33e6a7e6-2d25-4370-8b5b-026e79e980b6	27	44.819046	20.408436	\N	3.1746343704843083	2026-11-05 08:16:33.489+00
1718	33e6a7e6-2d25-4370-8b5b-026e79e980b6	28	44.820983	20.409789	\N	3.1746343704843083	2026-11-05 08:18:50.285+00
1719	33e6a7e6-2d25-4370-8b5b-026e79e980b6	29	44.823254	20.412208	\N	3.1746343704843083	2026-11-05 08:21:07.081+00
1720	33e6a7e6-2d25-4370-8b5b-026e79e980b6	30	44.824388	20.412994	\N	3.1746343704843083	2026-11-05 08:23:23.877+00
1721	33e6a7e6-2d25-4370-8b5b-026e79e980b6	31	44.824075	20.414109	\N	3.1746343704843083	2026-11-05 08:25:40.673+00
1722	33e6a7e6-2d25-4370-8b5b-026e79e980b6	32	44.816555	20.430031	\N	3.1746343704843083	2026-11-05 08:27:57.469+00
1723	33e6a7e6-2d25-4370-8b5b-026e79e980b6	33	44.814911	20.434048	\N	3.1746343704843083	2026-11-05 08:30:14.265+00
1724	33e6a7e6-2d25-4370-8b5b-026e79e980b6	34	44.817753	20.437266	\N	3.1746343704843083	2026-11-05 08:32:31.061+00
1725	33e6a7e6-2d25-4370-8b5b-026e79e980b6	35	44.824953	20.421303	\N	3.1746343704843083	2026-11-05 08:34:47.857+00
1726	33e6a7e6-2d25-4370-8b5b-026e79e980b6	36	44.82828	20.419494	\N	3.1746343704843083	2026-11-05 08:37:04.653+00
1727	33e6a7e6-2d25-4370-8b5b-026e79e980b6	37	44.827418	20.412192	\N	3.1746343704843083	2026-11-05 08:39:21.448+00
1728	33e6a7e6-2d25-4370-8b5b-026e79e980b6	38	44.833376	20.410156	\N	3.1746343704843083	2026-11-05 08:41:38.244+00
1729	33e6a7e6-2d25-4370-8b5b-026e79e980b6	39	44.834289	20.418389	\N	3.1746343704843083	2026-11-05 08:43:55.04+00
1730	33e6a7e6-2d25-4370-8b5b-026e79e980b6	40	44.836284	20.41797	\N	3.1746343704843083	2026-11-05 08:46:11.836+00
1731	33e6a7e6-2d25-4370-8b5b-026e79e980b6	41	44.843202	20.412406	\N	3.1746343704843083	2026-11-05 08:48:28.632+00
1732	33e6a7e6-2d25-4370-8b5b-026e79e980b6	42	44.845626	20.409955	\N	3.1746343704843083	2026-11-05 08:50:45.428+00
1733	33e6a7e6-2d25-4370-8b5b-026e79e980b6	43	44.842172	20.405284	\N	3.1746343704843083	2026-11-05 08:53:02.224+00
1734	33e6a7e6-2d25-4370-8b5b-026e79e980b6	44	44.839227	20.408255	\N	3.1746343704843083	2026-11-05 08:55:19.02+00
1735	33e6a7e6-2d25-4370-8b5b-026e79e980b6	45	44.838708	20.411763	\N	3.1746343704843083	2026-11-05 08:57:35.816+00
1736	33e6a7e6-2d25-4370-8b5b-026e79e980b6	46	44.837167	20.410756	\N	3.1746343704843083	2026-11-05 08:59:52.612+00
1737	33e6a7e6-2d25-4370-8b5b-026e79e980b6	47	44.835841	20.409366	\N	3.1746343704843083	2026-11-05 09:02:09.408+00
1738	33e6a7e6-2d25-4370-8b5b-026e79e980b6	48	44.824572	20.413336	\N	3.1746343704843083	2026-11-05 09:04:26.204+00
1739	33e6a7e6-2d25-4370-8b5b-026e79e980b6	49	44.82597	20.408742	\N	3.1746343704843083	2026-11-05 09:06:43+00
1740	33e6a7e6-2d25-4370-8b5b-026e79e980b6	50	44.818134	20.401639	\N	3.1746343704843083	2026-11-05 09:08:59.795+00
1741	33e6a7e6-2d25-4370-8b5b-026e79e980b6	51	44.818373	20.398944	\N	3.1746343704843083	2026-11-05 09:11:16.591+00
1742	33e6a7e6-2d25-4370-8b5b-026e79e980b6	52	44.815099	20.404868	\N	3.1746343704843083	2026-11-05 09:13:33.387+00
1743	33e6a7e6-2d25-4370-8b5b-026e79e980b6	53	44.812934	20.40289	\N	3.1746343704843083	2026-11-05 09:15:50.183+00
1744	33e6a7e6-2d25-4370-8b5b-026e79e980b6	54	44.815683	20.396483	\N	3.1746343704843083	2026-11-05 09:18:06.979+00
1745	33e6a7e6-2d25-4370-8b5b-026e79e980b6	55	44.816168	20.394711	\N	3.1746343704843083	2026-11-05 09:20:23.775+00
1746	33e6a7e6-2d25-4370-8b5b-026e79e980b6	56	44.814199	20.393073	\N	3.1746343704843083	2026-11-05 09:22:40.571+00
1747	33e6a7e6-2d25-4370-8b5b-026e79e980b6	57	44.812953	20.391084	\N	3.1746343704843083	2026-11-05 09:24:57.367+00
1748	33e6a7e6-2d25-4370-8b5b-026e79e980b6	58	44.812211	20.388931	\N	3.1746343704843083	2026-11-05 09:27:14.163+00
1749	33e6a7e6-2d25-4370-8b5b-026e79e980b6	59	44.811862	20.386752	\N	3.1746343704843083	2026-11-05 09:29:30.959+00
1750	33e6a7e6-2d25-4370-8b5b-026e79e980b6	60	44.811422	20.384687	\N	3.1746343704843083	2026-11-05 09:31:47.755+00
1751	33e6a7e6-2d25-4370-8b5b-026e79e980b6	61	44.807871	20.376223	\N	3.1746343704843083	2026-11-05 09:34:04.551+00
1752	33e6a7e6-2d25-4370-8b5b-026e79e980b6	62	44.805229	20.378481	\N	3.1746343704843083	2026-11-05 09:36:21.346+00
1753	33e6a7e6-2d25-4370-8b5b-026e79e980b6	63	44.806532	20.381674	\N	3.1746343704843083	2026-11-05 09:38:38.142+00
1754	33e6a7e6-2d25-4370-8b5b-026e79e980b6	64	44.808068	20.384395	\N	3.1746343704843083	2026-11-05 09:40:54.938+00
1755	33e6a7e6-2d25-4370-8b5b-026e79e980b6	65	44.804873	20.386992	\N	3.1746343704843083	2026-11-05 09:43:11.734+00
1756	33e6a7e6-2d25-4370-8b5b-026e79e980b6	66	44.803443	20.387806	\N	3.1746343704843083	2026-11-05 09:45:28.53+00
1757	33e6a7e6-2d25-4370-8b5b-026e79e980b6	67	44.804262	20.39337	\N	3.1746343704843083	2026-11-05 09:47:45.326+00
1758	33e6a7e6-2d25-4370-8b5b-026e79e980b6	68	44.80462	20.399279	\N	3.1746343704843083	2026-11-05 09:50:02.122+00
1759	33e6a7e6-2d25-4370-8b5b-026e79e980b6	69	44.807395	20.399189	\N	3.1746343704843083	2026-11-05 09:52:18.918+00
1760	33e6a7e6-2d25-4370-8b5b-026e79e980b6	70	44.809416	20.399768	\N	3.1746343704843083	2026-11-05 09:54:35.714+00
1761	33e6a7e6-2d25-4370-8b5b-026e79e980b6	71	44.813753	20.403822	\N	3.1746343704843083	2026-11-05 09:56:52.51+00
1762	33e6a7e6-2d25-4370-8b5b-026e79e980b6	72	44.809974	20.412201	\N	3.1746343704843083	2026-11-05 09:59:09.306+00
1763	33e6a7e6-2d25-4370-8b5b-026e79e980b6	73	44.810797	20.413684	\N	3.1746343704843083	2026-11-05 10:01:26.102+00
1764	33e6a7e6-2d25-4370-8b5b-026e79e980b6	74	44.805408	20.425474	\N	3.1746343704843083	2026-11-05 10:03:42.897+00
1765	33e6a7e6-2d25-4370-8b5b-026e79e980b6	75	44.813047	20.433231	\N	3.1746343704843083	2026-11-05 10:05:59.693+00
1766	33e6a7e6-2d25-4370-8b5b-026e79e980b6	76	44.814421	20.433397	\N	3.1746343704843083	2026-11-05 10:08:16.489+00
1767	33e6a7e6-2d25-4370-8b5b-026e79e980b6	77	44.815244	20.432074	\N	3.1746343704843083	2026-11-05 10:10:33.285+00
1768	33e6a7e6-2d25-4370-8b5b-026e79e980b6	78	44.81472	20.435219	\N	3.1746343704843083	2026-11-05 10:12:50.081+00
1769	33e6a7e6-2d25-4370-8b5b-026e79e980b6	79	44.814401	20.437745	\N	3.1746343704843083	2026-11-05 10:15:06.877+00
1770	33e6a7e6-2d25-4370-8b5b-026e79e980b6	80	44.814498	20.443185	\N	3.1746343704843083	2026-11-05 10:17:23.673+00
1771	33e6a7e6-2d25-4370-8b5b-026e79e980b6	81	44.815018	20.452638	\N	3.1746343704843083	2026-11-05 10:19:40.469+00
1772	33e6a7e6-2d25-4370-8b5b-026e79e980b6	82	44.813011	20.45494	\N	3.1746343704843083	2026-11-05 10:21:57.265+00
1773	33e6a7e6-2d25-4370-8b5b-026e79e980b6	83	44.81391	20.451564	\N	3.1746343704843083	2026-11-05 10:24:14.061+00
1774	33e6a7e6-2d25-4370-8b5b-026e79e980b6	84	44.815615	20.450344	\N	3.1746343704843083	2026-11-05 10:26:30.857+00
1775	33e6a7e6-2d25-4370-8b5b-026e79e980b6	85	44.818228	20.449671	\N	3.1746343704843083	2026-11-05 10:28:47.653+00
1776	33e6a7e6-2d25-4370-8b5b-026e79e980b6	86	44.819776	20.449781	\N	3.1746343704843083	2026-11-05 10:31:04.448+00
1777	33e6a7e6-2d25-4370-8b5b-026e79e980b6	87	44.820945	20.44863	\N	3.1746343704843083	2026-11-05 10:33:21.244+00
1778	33e6a7e6-2d25-4370-8b5b-026e79e980b6	88	44.822448	20.446586	\N	3.1746343704843083	2026-11-05 10:35:38.04+00
1779	33e6a7e6-2d25-4370-8b5b-026e79e980b6	89	44.824566	20.446041	\N	3.1746343704843083	2026-11-05 10:37:54.836+00
1780	33e6a7e6-2d25-4370-8b5b-026e79e980b6	90	44.826654	20.447299	\N	3.1746343704843083	2026-11-05 10:40:11.632+00
1781	33e6a7e6-2d25-4370-8b5b-026e79e980b6	91	44.827738	20.451375	\N	3.1746343704843083	2026-11-05 10:42:28.428+00
1782	33e6a7e6-2d25-4370-8b5b-026e79e980b6	92	44.820456	20.465363	\N	3.1746343704843083	2026-11-05 10:44:45.224+00
1783	33e6a7e6-2d25-4370-8b5b-026e79e980b6	93	44.818351	20.467129	\N	3.1746343704843083	2026-11-05 10:47:02.02+00
1784	33e6a7e6-2d25-4370-8b5b-026e79e980b6	94	44.816828	20.468877	\N	3.1746343704843083	2026-11-05 10:49:18.816+00
1785	33e6a7e6-2d25-4370-8b5b-026e79e980b6	95	44.816532	20.463463	\N	3.1746343704843083	2026-11-05 10:51:35.612+00
1786	33e6a7e6-2d25-4370-8b5b-026e79e980b6	96	44.815727	20.462305	\N	3.1746343704843083	2026-11-05 10:53:52.408+00
1787	33e6a7e6-2d25-4370-8b5b-026e79e980b6	97	44.816461	20.460646	\N	3.1746343704843083	2026-11-05 10:56:09.204+00
1788	33e6a7e6-2d25-4370-8b5b-026e79e980b6	98	44.816222	20.460295	\N	3.1746343704843083	2026-11-05 10:58:26+00
1789	e0e4ed4d-6dec-4992-9546-b42308b1de8e	0	44.816222	20.460295	\N	3.246794146012401	2026-11-23 08:15:00+00
1790	e0e4ed4d-6dec-4992-9546-b42308b1de8e	1	44.815217	20.465569	\N	3.246794146012401	2026-11-23 08:17:02.153+00
1791	e0e4ed4d-6dec-4992-9546-b42308b1de8e	2	44.812419	20.470665	\N	3.246794146012401	2026-11-23 08:19:04.307+00
1792	e0e4ed4d-6dec-4992-9546-b42308b1de8e	3	44.813381	20.472126	\N	3.246794146012401	2026-11-23 08:21:06.461+00
1793	e0e4ed4d-6dec-4992-9546-b42308b1de8e	4	44.805901	20.478746	\N	3.246794146012401	2026-11-23 08:23:08.615+00
1794	e0e4ed4d-6dec-4992-9546-b42308b1de8e	5	44.804733	20.476945	\N	3.246794146012401	2026-11-23 08:25:10.769+00
1795	e0e4ed4d-6dec-4992-9546-b42308b1de8e	6	44.807046	20.471604	\N	3.246794146012401	2026-11-23 08:27:12.923+00
1796	e0e4ed4d-6dec-4992-9546-b42308b1de8e	7	44.803089	20.466769	\N	3.246794146012401	2026-11-23 08:29:15.076+00
1797	e0e4ed4d-6dec-4992-9546-b42308b1de8e	8	44.807846	20.456934	\N	3.246794146012401	2026-11-23 08:31:17.23+00
1798	e0e4ed4d-6dec-4992-9546-b42308b1de8e	9	44.810985	20.454124	\N	3.246794146012401	2026-11-23 08:33:19.384+00
1799	e0e4ed4d-6dec-4992-9546-b42308b1de8e	10	44.81009	20.452615	\N	3.246794146012401	2026-11-23 08:35:21.538+00
1800	e0e4ed4d-6dec-4992-9546-b42308b1de8e	11	44.805825	20.451222	\N	3.246794146012401	2026-11-23 08:37:23.692+00
1801	e0e4ed4d-6dec-4992-9546-b42308b1de8e	12	44.804526	20.450445	\N	3.246794146012401	2026-11-23 08:39:25.846+00
1802	e0e4ed4d-6dec-4992-9546-b42308b1de8e	13	44.80356	20.449249	\N	3.246794146012401	2026-11-23 08:41:28+00
1803	e0e4ed4d-6dec-4992-9546-b42308b1de8e	14	44.802473	20.447264	\N	3.246794146012401	2026-11-23 08:43:30.153+00
1804	e0e4ed4d-6dec-4992-9546-b42308b1de8e	15	44.800668	20.445064	\N	3.246794146012401	2026-11-23 08:45:32.307+00
1805	e0e4ed4d-6dec-4992-9546-b42308b1de8e	16	44.798484	20.442911	\N	3.246794146012401	2026-11-23 08:47:34.461+00
1806	e0e4ed4d-6dec-4992-9546-b42308b1de8e	17	44.797019	20.443119	\N	3.246794146012401	2026-11-23 08:49:36.615+00
1807	e0e4ed4d-6dec-4992-9546-b42308b1de8e	18	44.795339	20.437791	\N	3.246794146012401	2026-11-23 08:51:38.769+00
1808	e0e4ed4d-6dec-4992-9546-b42308b1de8e	19	44.794524	20.433083	\N	3.246794146012401	2026-11-23 08:53:40.923+00
1809	e0e4ed4d-6dec-4992-9546-b42308b1de8e	20	44.792863	20.42746	\N	3.246794146012401	2026-11-23 08:55:43.076+00
1810	e0e4ed4d-6dec-4992-9546-b42308b1de8e	21	44.801378	20.425187	\N	3.246794146012401	2026-11-23 08:57:45.23+00
1811	e0e4ed4d-6dec-4992-9546-b42308b1de8e	22	44.802618	20.423957	\N	3.246794146012401	2026-11-23 08:59:47.384+00
1812	e0e4ed4d-6dec-4992-9546-b42308b1de8e	23	44.806932	20.415712	\N	3.246794146012401	2026-11-23 09:01:49.538+00
1813	e0e4ed4d-6dec-4992-9546-b42308b1de8e	24	44.810981	20.407401	\N	3.246794146012401	2026-11-23 09:03:51.692+00
1814	e0e4ed4d-6dec-4992-9546-b42308b1de8e	25	44.812869	20.40303	\N	3.246794146012401	2026-11-23 09:05:53.846+00
1815	e0e4ed4d-6dec-4992-9546-b42308b1de8e	26	44.819046	20.408436	\N	3.246794146012401	2026-11-23 09:07:56+00
1816	e0e4ed4d-6dec-4992-9546-b42308b1de8e	27	44.820983	20.409789	\N	3.246794146012401	2026-11-23 09:09:58.153+00
1817	e0e4ed4d-6dec-4992-9546-b42308b1de8e	28	44.824021	20.413409	\N	3.246794146012401	2026-11-23 09:12:00.307+00
1818	e0e4ed4d-6dec-4992-9546-b42308b1de8e	29	44.817499	20.427978	\N	3.246794146012401	2026-11-23 09:14:02.461+00
1819	e0e4ed4d-6dec-4992-9546-b42308b1de8e	30	44.814935	20.434362	\N	3.246794146012401	2026-11-23 09:16:04.615+00
1820	e0e4ed4d-6dec-4992-9546-b42308b1de8e	31	44.814496	20.436437	\N	3.246794146012401	2026-11-23 09:18:06.769+00
1821	e0e4ed4d-6dec-4992-9546-b42308b1de8e	32	44.814611	20.439391	\N	3.246794146012401	2026-11-23 09:20:08.923+00
1822	e0e4ed4d-6dec-4992-9546-b42308b1de8e	33	44.814498	20.443185	\N	3.246794146012401	2026-11-23 09:22:11.076+00
1823	e0e4ed4d-6dec-4992-9546-b42308b1de8e	34	44.815018	20.452638	\N	3.246794146012401	2026-11-23 09:24:13.23+00
1824	e0e4ed4d-6dec-4992-9546-b42308b1de8e	35	44.813717	20.454172	\N	3.246794146012401	2026-11-23 09:26:15.384+00
1825	e0e4ed4d-6dec-4992-9546-b42308b1de8e	36	44.813186	20.452582	\N	3.246794146012401	2026-11-23 09:28:17.538+00
1826	e0e4ed4d-6dec-4992-9546-b42308b1de8e	37	44.815938	20.450188	\N	3.246794146012401	2026-11-23 09:30:19.692+00
1827	e0e4ed4d-6dec-4992-9546-b42308b1de8e	38	44.818488	20.449642	\N	3.246794146012401	2026-11-23 09:32:21.846+00
1828	e0e4ed4d-6dec-4992-9546-b42308b1de8e	39	44.819776	20.449781	\N	3.246794146012401	2026-11-23 09:34:24+00
1829	e0e4ed4d-6dec-4992-9546-b42308b1de8e	40	44.820945	20.44863	\N	3.246794146012401	2026-11-23 09:36:26.153+00
1830	e0e4ed4d-6dec-4992-9546-b42308b1de8e	41	44.822448	20.446586	\N	3.246794146012401	2026-11-23 09:38:28.307+00
1831	e0e4ed4d-6dec-4992-9546-b42308b1de8e	42	44.824566	20.446041	\N	3.246794146012401	2026-11-23 09:40:30.461+00
1832	e0e4ed4d-6dec-4992-9546-b42308b1de8e	43	44.826654	20.447299	\N	3.246794146012401	2026-11-23 09:42:32.615+00
1833	e0e4ed4d-6dec-4992-9546-b42308b1de8e	44	44.827762	20.451764	\N	3.246794146012401	2026-11-23 09:44:34.769+00
1834	e0e4ed4d-6dec-4992-9546-b42308b1de8e	45	44.820969	20.464528	\N	3.246794146012401	2026-11-23 09:46:36.923+00
1835	e0e4ed4d-6dec-4992-9546-b42308b1de8e	46	44.819681	20.466139	\N	3.246794146012401	2026-11-23 09:48:39.076+00
1836	e0e4ed4d-6dec-4992-9546-b42308b1de8e	47	44.818485	20.466991	\N	3.246794146012401	2026-11-23 09:50:41.23+00
1837	e0e4ed4d-6dec-4992-9546-b42308b1de8e	48	44.816647	20.466043	\N	3.246794146012401	2026-11-23 09:52:43.384+00
1838	e0e4ed4d-6dec-4992-9546-b42308b1de8e	49	44.816532	20.463365	\N	3.246794146012401	2026-11-23 09:54:45.538+00
1839	e0e4ed4d-6dec-4992-9546-b42308b1de8e	50	44.815727	20.462305	\N	3.246794146012401	2026-11-23 09:56:47.692+00
1840	e0e4ed4d-6dec-4992-9546-b42308b1de8e	51	44.816461	20.460646	\N	3.246794146012401	2026-11-23 09:58:49.846+00
1841	e0e4ed4d-6dec-4992-9546-b42308b1de8e	52	44.816222	20.460295	\N	3.246794146012401	2026-11-23 10:00:52+00
1842	360019bf-7efe-4e98-8f00-bb79df351c2e	0	44.816222	20.460295	\N	3.7593423334760097	2026-12-01 06:15:00+00
1843	360019bf-7efe-4e98-8f00-bb79df351c2e	1	44.815217	20.465569	\N	3.7593423334760097	2026-12-01 06:17:39.625+00
1844	360019bf-7efe-4e98-8f00-bb79df351c2e	2	44.812419	20.470665	\N	3.7593423334760097	2026-12-01 06:20:19.25+00
1845	360019bf-7efe-4e98-8f00-bb79df351c2e	3	44.813381	20.472126	\N	3.7593423334760097	2026-12-01 06:22:58.875+00
1846	360019bf-7efe-4e98-8f00-bb79df351c2e	4	44.804106	20.480281	\N	3.7593423334760097	2026-12-01 06:25:38.5+00
1847	360019bf-7efe-4e98-8f00-bb79df351c2e	5	44.807046	20.471604	\N	3.7593423334760097	2026-12-01 06:28:18.125+00
1848	360019bf-7efe-4e98-8f00-bb79df351c2e	6	44.803089	20.466769	\N	3.7593423334760097	2026-12-01 06:30:57.75+00
1849	360019bf-7efe-4e98-8f00-bb79df351c2e	7	44.807846	20.456934	\N	3.7593423334760097	2026-12-01 06:33:37.375+00
1850	360019bf-7efe-4e98-8f00-bb79df351c2e	8	44.809619	20.456061	\N	3.7593423334760097	2026-12-01 06:36:17+00
1851	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	0	44.816222	20.460295	\N	3.597257067932773	2026-10-26 07:15:00+00
1852	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	1	44.815217	20.465569	\N	3.597257067932773	2026-10-26 07:17:00.724+00
1853	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	2	44.812419	20.470665	\N	3.597257067932773	2026-10-26 07:19:01.448+00
1854	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	3	44.813381	20.472126	\N	3.597257067932773	2026-10-26 07:21:02.173+00
1855	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	4	44.804106	20.480281	\N	3.597257067932773	2026-10-26 07:23:02.897+00
1856	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	5	44.807046	20.471604	\N	3.597257067932773	2026-10-26 07:25:03.622+00
1857	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	6	44.803089	20.466769	\N	3.597257067932773	2026-10-26 07:27:04.346+00
1858	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	7	44.807846	20.456934	\N	3.597257067932773	2026-10-26 07:29:05.071+00
1859	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	8	44.810985	20.454124	\N	3.597257067932773	2026-10-26 07:31:05.795+00
1860	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	9	44.81009	20.452615	\N	3.597257067932773	2026-10-26 07:33:06.52+00
1861	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	10	44.805825	20.451222	\N	3.597257067932773	2026-10-26 07:35:07.244+00
1862	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	11	44.804526	20.450445	\N	3.597257067932773	2026-10-26 07:37:07.969+00
1863	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	12	44.80356	20.449249	\N	3.597257067932773	2026-10-26 07:39:08.693+00
1864	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	13	44.802473	20.447264	\N	3.597257067932773	2026-10-26 07:41:09.418+00
1865	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	14	44.800668	20.445064	\N	3.597257067932773	2026-10-26 07:43:10.142+00
1866	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	15	44.798484	20.442911	\N	3.597257067932773	2026-10-26 07:45:10.867+00
1867	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	16	44.797019	20.443119	\N	3.597257067932773	2026-10-26 07:47:11.591+00
1868	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	17	44.795339	20.437791	\N	3.597257067932773	2026-10-26 07:49:12.316+00
1869	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	18	44.794524	20.433083	\N	3.597257067932773	2026-10-26 07:51:13.04+00
1870	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	19	44.792874	20.427561	\N	3.597257067932773	2026-10-26 07:53:13.765+00
1871	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	20	44.801378	20.425187	\N	3.597257067932773	2026-10-26 07:55:14.489+00
1872	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	21	44.802862	20.423644	\N	3.597257067932773	2026-10-26 07:57:15.214+00
1873	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	22	44.808001	20.413681	\N	3.597257067932773	2026-10-26 07:59:15.938+00
1874	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	23	44.806905	20.411388	\N	3.597257067932773	2026-10-26 08:01:16.663+00
1875	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	24	44.806679	20.408775	\N	3.597257067932773	2026-10-26 08:03:17.387+00
1876	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	25	44.807892	20.405168	\N	3.597257067932773	2026-10-26 08:05:18.112+00
1877	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	26	44.809994	20.400451	\N	3.597257067932773	2026-10-26 08:07:18.836+00
1878	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	27	44.819046	20.408436	\N	3.597257067932773	2026-10-26 08:09:19.561+00
1879	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	28	44.820983	20.409789	\N	3.597257067932773	2026-10-26 08:11:20.285+00
1880	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	29	44.823254	20.412208	\N	3.597257067932773	2026-10-26 08:13:21.01+00
1881	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	30	44.824388	20.412994	\N	3.597257067932773	2026-10-26 08:15:21.734+00
1882	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	31	44.824075	20.414109	\N	3.597257067932773	2026-10-26 08:17:22.459+00
1883	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	32	44.816555	20.430031	\N	3.597257067932773	2026-10-26 08:19:23.183+00
1884	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	33	44.814911	20.434048	\N	3.597257067932773	2026-10-26 08:21:23.908+00
1885	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	34	44.817753	20.437266	\N	3.597257067932773	2026-10-26 08:23:24.632+00
1886	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	35	44.824953	20.421303	\N	3.597257067932773	2026-10-26 08:25:25.357+00
1887	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	36	44.82828	20.419494	\N	3.597257067932773	2026-10-26 08:27:26.081+00
1888	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	37	44.827418	20.412192	\N	3.597257067932773	2026-10-26 08:29:26.806+00
1889	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	38	44.833376	20.410156	\N	3.597257067932773	2026-10-26 08:31:27.53+00
1890	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	39	44.834289	20.418389	\N	3.597257067932773	2026-10-26 08:33:28.255+00
1891	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	40	44.836284	20.41797	\N	3.597257067932773	2026-10-26 08:35:28.979+00
1892	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	41	44.843202	20.412406	\N	3.597257067932773	2026-10-26 08:37:29.704+00
1893	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	42	44.845626	20.409955	\N	3.597257067932773	2026-10-26 08:39:30.428+00
1894	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	43	44.842172	20.405284	\N	3.597257067932773	2026-10-26 08:41:31.153+00
1895	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	44	44.839227	20.408255	\N	3.597257067932773	2026-10-26 08:43:31.877+00
1896	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	45	44.838708	20.411763	\N	3.597257067932773	2026-10-26 08:45:32.602+00
1897	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	46	44.837167	20.410756	\N	3.597257067932773	2026-10-26 08:47:33.326+00
1898	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	47	44.835841	20.409366	\N	3.597257067932773	2026-10-26 08:49:34.051+00
1899	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	48	44.824572	20.413336	\N	3.597257067932773	2026-10-26 08:51:34.775+00
1900	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	49	44.82597	20.408742	\N	3.597257067932773	2026-10-26 08:53:35.5+00
1901	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	50	44.818134	20.401639	\N	3.597257067932773	2026-10-26 08:55:36.224+00
1902	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	51	44.818373	20.398944	\N	3.597257067932773	2026-10-26 08:57:36.948+00
1903	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	52	44.815099	20.404868	\N	3.597257067932773	2026-10-26 08:59:37.673+00
1904	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	53	44.812934	20.40289	\N	3.597257067932773	2026-10-26 09:01:38.397+00
1905	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	54	44.815683	20.396483	\N	3.597257067932773	2026-10-26 09:03:39.122+00
1906	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	55	44.816168	20.394711	\N	3.597257067932773	2026-10-26 09:05:39.846+00
1907	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	56	44.814199	20.393073	\N	3.597257067932773	2026-10-26 09:07:40.571+00
1908	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	57	44.812953	20.391084	\N	3.597257067932773	2026-10-26 09:09:41.295+00
1909	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	58	44.812211	20.388931	\N	3.597257067932773	2026-10-26 09:11:42.02+00
1910	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	59	44.811862	20.386752	\N	3.597257067932773	2026-10-26 09:13:42.744+00
1911	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	60	44.811422	20.384687	\N	3.597257067932773	2026-10-26 09:15:43.469+00
1912	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	61	44.807871	20.376223	\N	3.597257067932773	2026-10-26 09:17:44.193+00
1913	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	62	44.805229	20.378481	\N	3.597257067932773	2026-10-26 09:19:44.918+00
1914	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	63	44.806532	20.381674	\N	3.597257067932773	2026-10-26 09:21:45.642+00
1915	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	64	44.808068	20.384395	\N	3.597257067932773	2026-10-26 09:23:46.367+00
1916	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	65	44.804873	20.386992	\N	3.597257067932773	2026-10-26 09:25:47.091+00
1917	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	66	44.803443	20.387806	\N	3.597257067932773	2026-10-26 09:27:47.816+00
1918	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	67	44.804262	20.39337	\N	3.597257067932773	2026-10-26 09:29:48.54+00
1919	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	68	44.80462	20.399279	\N	3.597257067932773	2026-10-26 09:31:49.265+00
1920	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	69	44.807395	20.399189	\N	3.597257067932773	2026-10-26 09:33:49.989+00
1921	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	70	44.809416	20.399768	\N	3.597257067932773	2026-10-26 09:35:50.714+00
1922	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	71	44.813753	20.403822	\N	3.597257067932773	2026-10-26 09:37:51.438+00
1923	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	72	44.809974	20.412201	\N	3.597257067932773	2026-10-26 09:39:52.163+00
1924	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	73	44.810797	20.413684	\N	3.597257067932773	2026-10-26 09:41:52.887+00
1925	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	74	44.805408	20.425474	\N	3.597257067932773	2026-10-26 09:43:53.612+00
1926	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	75	44.813047	20.433231	\N	3.597257067932773	2026-10-26 09:45:54.336+00
1927	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	76	44.814421	20.433397	\N	3.597257067932773	2026-10-26 09:47:55.061+00
1928	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	77	44.815244	20.432074	\N	3.597257067932773	2026-10-26 09:49:55.785+00
1929	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	78	44.81472	20.435219	\N	3.597257067932773	2026-10-26 09:51:56.51+00
1930	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	79	44.814401	20.437745	\N	3.597257067932773	2026-10-26 09:53:57.234+00
1931	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	80	44.814498	20.443185	\N	3.597257067932773	2026-10-26 09:55:57.959+00
1932	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	81	44.815018	20.452638	\N	3.597257067932773	2026-10-26 09:57:58.683+00
1933	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	82	44.813011	20.45494	\N	3.597257067932773	2026-10-26 09:59:59.408+00
1934	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	83	44.81391	20.451564	\N	3.597257067932773	2026-10-26 10:02:00.132+00
1935	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	84	44.815615	20.450344	\N	3.597257067932773	2026-10-26 10:04:00.857+00
1936	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	85	44.818228	20.449671	\N	3.597257067932773	2026-10-26 10:06:01.581+00
1937	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	86	44.819776	20.449781	\N	3.597257067932773	2026-10-26 10:08:02.306+00
1938	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	87	44.820945	20.44863	\N	3.597257067932773	2026-10-26 10:10:03.03+00
1939	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	88	44.822448	20.446586	\N	3.597257067932773	2026-10-26 10:12:03.755+00
1940	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	89	44.824566	20.446041	\N	3.597257067932773	2026-10-26 10:14:04.479+00
1941	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	90	44.826654	20.447299	\N	3.597257067932773	2026-10-26 10:16:05.204+00
1942	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	91	44.827738	20.451375	\N	3.597257067932773	2026-10-26 10:18:05.928+00
1943	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	92	44.820456	20.465363	\N	3.597257067932773	2026-10-26 10:20:06.653+00
1944	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	93	44.818351	20.467129	\N	3.597257067932773	2026-10-26 10:22:07.377+00
1945	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	94	44.816828	20.468877	\N	3.597257067932773	2026-10-26 10:24:08.102+00
1946	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	95	44.816532	20.463463	\N	3.597257067932773	2026-10-26 10:26:08.826+00
1947	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	96	44.815727	20.462305	\N	3.597257067932773	2026-10-26 10:28:09.551+00
1948	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	97	44.816461	20.460646	\N	3.597257067932773	2026-10-26 10:30:10.275+00
1949	0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	98	44.816222	20.460295	\N	3.597257067932773	2026-10-26 10:32:11+00
1950	aa1115ef-a230-42e5-bce7-ce8d015e3b54	0	44.816222	20.460295	\N	3.0301699032114557	2026-11-26 17:15:00+00
1951	aa1115ef-a230-42e5-bce7-ce8d015e3b54	1	44.815217	20.465569	\N	3.0301699032114557	2026-11-26 17:17:12.958+00
1952	aa1115ef-a230-42e5-bce7-ce8d015e3b54	2	44.812419	20.470665	\N	3.0301699032114557	2026-11-26 17:19:25.916+00
1953	aa1115ef-a230-42e5-bce7-ce8d015e3b54	3	44.813381	20.472126	\N	3.0301699032114557	2026-11-26 17:21:38.875+00
1954	aa1115ef-a230-42e5-bce7-ce8d015e3b54	4	44.804106	20.480281	\N	3.0301699032114557	2026-11-26 17:23:51.833+00
1955	aa1115ef-a230-42e5-bce7-ce8d015e3b54	5	44.807046	20.471604	\N	3.0301699032114557	2026-11-26 17:26:04.791+00
1956	aa1115ef-a230-42e5-bce7-ce8d015e3b54	6	44.803089	20.466769	\N	3.0301699032114557	2026-11-26 17:28:17.75+00
1957	aa1115ef-a230-42e5-bce7-ce8d015e3b54	7	44.807846	20.456934	\N	3.0301699032114557	2026-11-26 17:30:30.708+00
1958	aa1115ef-a230-42e5-bce7-ce8d015e3b54	8	44.809476	20.456258	\N	3.0301699032114557	2026-11-26 17:32:43.666+00
1959	aa1115ef-a230-42e5-bce7-ce8d015e3b54	9	44.813293	20.452487	\N	3.0301699032114557	2026-11-26 17:34:56.625+00
1960	aa1115ef-a230-42e5-bce7-ce8d015e3b54	10	44.815615	20.450344	\N	3.0301699032114557	2026-11-26 17:37:09.583+00
1961	aa1115ef-a230-42e5-bce7-ce8d015e3b54	11	44.818228	20.449671	\N	3.0301699032114557	2026-11-26 17:39:22.541+00
1962	aa1115ef-a230-42e5-bce7-ce8d015e3b54	12	44.819776	20.449781	\N	3.0301699032114557	2026-11-26 17:41:35.5+00
1963	aa1115ef-a230-42e5-bce7-ce8d015e3b54	13	44.820945	20.44863	\N	3.0301699032114557	2026-11-26 17:43:48.458+00
1964	aa1115ef-a230-42e5-bce7-ce8d015e3b54	14	44.822448	20.446586	\N	3.0301699032114557	2026-11-26 17:46:01.416+00
1965	aa1115ef-a230-42e5-bce7-ce8d015e3b54	15	44.824566	20.446041	\N	3.0301699032114557	2026-11-26 17:48:14.375+00
1966	aa1115ef-a230-42e5-bce7-ce8d015e3b54	16	44.825986	20.446457	\N	3.0301699032114557	2026-11-26 17:50:27.333+00
1967	aa1115ef-a230-42e5-bce7-ce8d015e3b54	17	44.827738	20.451375	\N	3.0301699032114557	2026-11-26 17:52:40.291+00
1968	aa1115ef-a230-42e5-bce7-ce8d015e3b54	18	44.820289	20.465635	\N	3.0301699032114557	2026-11-26 17:54:53.25+00
1969	aa1115ef-a230-42e5-bce7-ce8d015e3b54	19	44.818485	20.466991	\N	3.0301699032114557	2026-11-26 17:57:06.208+00
1970	aa1115ef-a230-42e5-bce7-ce8d015e3b54	20	44.816647	20.466043	\N	3.0301699032114557	2026-11-26 17:59:19.166+00
1971	aa1115ef-a230-42e5-bce7-ce8d015e3b54	21	44.816532	20.463365	\N	3.0301699032114557	2026-11-26 18:01:32.125+00
1972	aa1115ef-a230-42e5-bce7-ce8d015e3b54	22	44.815727	20.462305	\N	3.0301699032114557	2026-11-26 18:03:45.083+00
1973	aa1115ef-a230-42e5-bce7-ce8d015e3b54	23	44.816461	20.460646	\N	3.0301699032114557	2026-11-26 18:05:58.041+00
1974	aa1115ef-a230-42e5-bce7-ce8d015e3b54	24	44.816222	20.460295	\N	3.0301699032114557	2026-11-26 18:08:11+00
\.


--
-- Data for Name: runs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.runs (id, user_id, status, category, started_at, ended_at, moving_time_s, distance_m, steps, avg_pace_sec_per_km, avg_speed_mps, is_demo) FROM stdin;
a71ec810-0269-4427-abc5-ea5186a9c126	4251a15d-0b58-484b-b08d-0f3a5508de28	completed	custom	2026-12-03 17:15:00+00	2026-12-03 17:33:41+00	1121	3114.085801511533	3214	360	2.777953435781921	f
c05bd5cb-8215-4ccf-98f8-48c36ab6b780	4251a15d-0b58-484b-b08d-0f3a5508de28	completed	custom	2026-12-04 18:15:00+00	2026-12-04 18:40:23+00	1523	4230.659968670351	4366	360	2.777846335305549	f
d677fb63-0ec9-44bd-92a7-47dd77d94750	0069a44f-233a-4b9d-99f0-0ab9f3f9da77	completed	marathon	2026-11-15 07:15:00+00	2026-11-15 10:14:27+00	10767	42559.14837071264	30865	253	3.9527397019330026	f
4f9304d2-eade-474f-ae77-c948858a5eda	3efcb372-f70b-4749-b38f-a16a79a236d2	completed	half	2026-11-17 08:15:00+00	2026-11-17 09:45:03+00	5403	20623.63641547077	15489	262	3.817071333605547	f
f73bbb97-df1a-4f8e-960f-8ef71c72aa03	171e9bad-b19f-40f7-937d-5f8fbd360a1a	completed	5k	2026-11-29 16:15:00+00	2026-11-29 16:34:03+00	1143	4800.680159848865	3277	238	4.200070131101369	f
64fee519-2ef7-46e3-aef2-74008e5a18ac	400fe935-820c-40e2-85c5-dcac95f123b8	completed	10k	2026-11-27 17:15:00+00	2026-11-27 18:01:44+00	2804	9669.272161147755	8038	290	3.448385221522024	f
33e6a7e6-2d25-4370-8b5b-026e79e980b6	dec7c28e-3182-4f2a-9f20-57fb1c241750	completed	marathon	2026-11-05 07:15:00+00	2026-11-05 10:58:26+00	13406	42559.14837071264	38431	315	3.1746343704843083	f
e0e4ed4d-6dec-4992-9546-b42308b1de8e	4d452807-1574-4452-9ba6-936bd9e0d09e	completed	half	2026-11-23 08:15:00+00	2026-11-23 10:00:52+00	6352	20623.63641547077	18209	308	3.246794146012401	f
360019bf-7efe-4e98-8f00-bb79df351c2e	da8aba07-f0e2-4139-b0dc-f0dc86a8780e	completed	5k	2026-12-01 06:15:00+00	2026-12-01 06:36:17+00	1277	4800.680159848865	3661	266	3.7593423334760097	f
0e53b0a5-b2e2-460b-8733-3ef3ec6e9d8a	80ed02c8-5022-4178-948a-de5d43d539f1	completed	marathon	2026-10-26 07:15:00+00	2026-10-26 10:32:11+00	11831	42559.14837071264	33916	278	3.597257067932773	f
aa1115ef-a230-42e5-bce7-ce8d015e3b54	8246fd32-4310-4cd6-8af2-136425176ef9	completed	10k	2026-11-26 17:15:00+00	2026-11-26 18:08:11+00	3191	9669.272161147755	9148	330	3.0301699032114557	f
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.schema_migrations (id, applied_at) FROM stdin;
001_init.sql	2026-12-05 17:02:50.038827+00
\.


--
-- Data for Name: user_badges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_badges (user_id, badge_id, earned_at) FROM stdin;
4251a15d-0b58-484b-b08d-0f3a5508de28	1	2026-12-03 17:33:41+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	1	2026-11-15 10:14:27+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	2	2026-11-15 10:14:27+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	3	2026-11-15 10:14:27+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	4	2026-11-15 10:14:27+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	5	2026-11-15 10:14:27+00
3efcb372-f70b-4749-b38f-a16a79a236d2	1	2026-11-17 09:45:03+00
3efcb372-f70b-4749-b38f-a16a79a236d2	2	2026-11-17 09:45:03+00
3efcb372-f70b-4749-b38f-a16a79a236d2	3	2026-11-17 09:45:03+00
3efcb372-f70b-4749-b38f-a16a79a236d2	4	2026-11-17 09:45:03+00
171e9bad-b19f-40f7-937d-5f8fbd360a1a	1	2026-11-29 16:34:03+00
400fe935-820c-40e2-85c5-dcac95f123b8	1	2026-11-27 18:01:44+00
400fe935-820c-40e2-85c5-dcac95f123b8	2	2026-11-27 18:01:44+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	1	2026-11-05 10:58:26+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	2	2026-11-05 10:58:26+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	3	2026-11-05 10:58:26+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	4	2026-11-05 10:58:26+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	5	2026-11-05 10:58:26+00
4d452807-1574-4452-9ba6-936bd9e0d09e	1	2026-11-23 10:00:52+00
4d452807-1574-4452-9ba6-936bd9e0d09e	2	2026-11-23 10:00:52+00
4d452807-1574-4452-9ba6-936bd9e0d09e	3	2026-11-23 10:00:52+00
4d452807-1574-4452-9ba6-936bd9e0d09e	4	2026-11-23 10:00:52+00
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	1	2026-12-01 06:36:17+00
80ed02c8-5022-4178-948a-de5d43d539f1	1	2026-10-26 10:32:11+00
80ed02c8-5022-4178-948a-de5d43d539f1	2	2026-10-26 10:32:11+00
80ed02c8-5022-4178-948a-de5d43d539f1	3	2026-10-26 10:32:11+00
80ed02c8-5022-4178-948a-de5d43d539f1	4	2026-10-26 10:32:11+00
80ed02c8-5022-4178-948a-de5d43d539f1	5	2026-10-26 10:32:11+00
8246fd32-4310-4cd6-8af2-136425176ef9	1	2026-11-26 18:08:11+00
8246fd32-4310-4cd6-8af2-136425176ef9	2	2026-11-26 18:08:11+00
\.


--
-- Data for Name: user_challenges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_challenges (user_id, challenge_id, progress, completed_at) FROM stdin;
4251a15d-0b58-484b-b08d-0f3a5508de28	1	7344.745770181884	\N
4251a15d-0b58-484b-b08d-0f3a5508de28	2	2	\N
4251a15d-0b58-484b-b08d-0f3a5508de28	3	4230.659968670351	\N
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	1	0	\N
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	2	0	\N
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	3	0	\N
3efcb372-f70b-4749-b38f-a16a79a236d2	1	0	\N
3efcb372-f70b-4749-b38f-a16a79a236d2	2	0	\N
3efcb372-f70b-4749-b38f-a16a79a236d2	3	0	\N
171e9bad-b19f-40f7-937d-5f8fbd360a1a	1	4800.680159848865	\N
171e9bad-b19f-40f7-937d-5f8fbd360a1a	2	1	\N
171e9bad-b19f-40f7-937d-5f8fbd360a1a	3	4800.680159848865	\N
400fe935-820c-40e2-85c5-dcac95f123b8	1	0	\N
400fe935-820c-40e2-85c5-dcac95f123b8	2	0	\N
400fe935-820c-40e2-85c5-dcac95f123b8	3	0	\N
dec7c28e-3182-4f2a-9f20-57fb1c241750	1	0	\N
dec7c28e-3182-4f2a-9f20-57fb1c241750	2	0	\N
dec7c28e-3182-4f2a-9f20-57fb1c241750	3	0	\N
4d452807-1574-4452-9ba6-936bd9e0d09e	1	0	\N
4d452807-1574-4452-9ba6-936bd9e0d09e	2	0	\N
4d452807-1574-4452-9ba6-936bd9e0d09e	3	0	\N
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	1	4800.680159848865	\N
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	2	1	\N
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	3	4800.680159848865	\N
80ed02c8-5022-4178-948a-de5d43d539f1	1	0	\N
80ed02c8-5022-4178-948a-de5d43d539f1	2	0	\N
80ed02c8-5022-4178-948a-de5d43d539f1	3	0	\N
8246fd32-4310-4cd6-8af2-136425176ef9	1	0	\N
8246fd32-4310-4cd6-8af2-136425176ef9	2	0	\N
8246fd32-4310-4cd6-8af2-136425176ef9	3	0	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, bib_number, xp, level, total_distance_m, is_simulated, created_at) FROM stdin;
4251a15d-0b58-484b-b08d-0f3a5508de28	Ana Petrović	1042	113	1	7344.745770181884	f	2026-12-05 19:20:05.100192+00
0069a44f-233a-4b9d-99f0-0ab9f3f9da77	Marko Jović	7	1046	6	42559.14837071264	t	2026-12-05 19:20:05.107713+00
3efcb372-f70b-4749-b38f-a16a79a236d2	Jelena Ilić	221	576	3	20623.63641547077	t	2026-12-05 19:20:05.111172+00
171e9bad-b19f-40f7-937d-5f8fbd360a1a	Stefan Nikolić	88	88	1	4800.680159848865	f	2026-12-05 19:20:05.113616+00
400fe935-820c-40e2-85c5-dcac95f123b8	Mia Kovač	315	217	2	9669.272161147755	f	2026-12-05 19:20:05.115039+00
dec7c28e-3182-4f2a-9f20-57fb1c241750	Luka Stojanović	1001	1046	6	42559.14837071264	t	2026-12-05 19:20:05.116568+00
4d452807-1574-4452-9ba6-936bd9e0d09e	Sara Novak	77	576	3	20623.63641547077	t	2026-12-05 19:20:05.120274+00
da8aba07-f0e2-4139-b0dc-f0dc86a8780e	Nikola Đorđević	256	88	1	4800.680159848865	t	2026-12-05 19:20:05.122959+00
80ed02c8-5022-4178-948a-de5d43d539f1	Petar Ilić	512	1046	6	42559.14837071264	f	2026-12-05 19:20:05.124955+00
8246fd32-4310-4cd6-8af2-136425176ef9	Ivana Marković	640	217	2	9669.272161147755	t	2026-12-05 19:20:05.128228+00
\.


--
-- Name: badges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.badges_id_seq', 48, true);


--
-- Name: challenges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.challenges_id_seq', 90, true);


--
-- Name: pois_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pois_id_seq', 398, true);


--
-- Name: run_points_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.run_points_id_seq', 1974, true);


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
-- Name: run_points_run_seq_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX run_points_run_seq_idx ON public.run_points USING btree (run_id, seq);


--
-- Name: runs_user_started_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX runs_user_started_idx ON public.runs USING btree (user_id, started_at DESC);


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

\unrestrict SJtoGSD62yNDcOmnyfDe8aXOtNff781a7hG5hoax9HOBr3gIHi40zs9QUYg0MD1

