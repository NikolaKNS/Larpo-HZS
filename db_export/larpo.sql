--
-- PostgreSQL database dump
--

\restrict XFxUbkl7eLIxgZQaFDM5Y8k124VSqULnpRkqDahcJ0hfZWwfIlM9Qv46n2SKfm4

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
marathon	Maraton	42195	54608	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.460646, 44.816461], [20.461134, 44.816037], [20.461009, 44.815938], [20.461091, 44.815836], [20.463837, 44.815557], [20.465569, 44.815217], [20.468815, 44.813535], [20.470665, 44.812419], [20.470572, 44.81237], [20.472126, 44.813381], [20.480281, 44.804106], [20.480358, 44.803823], [20.480116, 44.803531], [20.473999, 44.806109], [20.473513, 44.806183], [20.472279, 44.806705], [20.47341, 44.806227], [20.473493, 44.806326], [20.471621, 44.807159], [20.469616, 44.808357], [20.46952, 44.808277], [20.471501, 44.807043], [20.471629, 44.807069], [20.467203, 44.803444], [20.465952, 44.802575], [20.466567, 44.803012], [20.465952, 44.802575], [20.465573, 44.802594], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.456258, 44.809476], [20.452423, 44.813436], [20.45222, 44.813473], [20.452133, 44.813292], [20.452451, 44.813167], [20.454399, 44.811128], [20.45326, 44.81057], [20.452615, 44.81009], [20.452068, 44.80934], [20.451624, 44.808364], [20.451222, 44.805825], [20.450445, 44.804526], [20.449249, 44.80356], [20.447264, 44.802473], [20.447085, 44.802193], [20.445738, 44.801236], [20.444372, 44.800003], [20.443143, 44.798767], [20.442787, 44.798233], [20.442802, 44.797554], [20.44306, 44.797105], [20.442735, 44.797877], [20.443083, 44.798708], [20.442856, 44.798676], [20.442587, 44.798002], [20.442983, 44.796973], [20.442867, 44.79673], [20.437791, 44.795339], [20.433083, 44.794524], [20.430684, 44.793768], [20.429313, 44.793485], [20.427561, 44.792874], [20.427029, 44.79297], [20.426814, 44.793193], [20.426106, 44.796593], [20.426261, 44.796608], [20.425187, 44.801378], [20.424622, 44.801303], [20.424704, 44.800991], [20.424768, 44.801315], [20.424574, 44.80186], [20.423644, 44.802862], [20.413681, 44.808001], [20.411388, 44.806905], [20.410083, 44.806652], [20.408775, 44.806679], [20.407182, 44.807058], [20.404504, 44.808191], [20.404382, 44.808046], [20.404528, 44.807982], [20.400796, 44.809607], [20.402591, 44.808825], [20.402735, 44.808994], [20.401768, 44.809428], [20.400307, 44.810056], [20.400157, 44.809885], [20.400302, 44.809822], [20.410588, 44.821211], [20.410443, 44.821278], [20.409145, 44.819899], [20.408907, 44.81993], [20.40979, 44.820983], [20.409845, 44.820374], [20.410422, 44.821035], [20.410528, 44.821371], [20.412706, 44.823883], [20.410277, 44.821102], [20.410422, 44.821035], [20.413236, 44.824034], [20.432341, 44.815524], [20.434708, 44.814711], [20.434807, 44.814816], [20.434677, 44.814849], [20.437198, 44.817682], [20.421303, 44.824953], [20.420627, 44.825433], [20.42017, 44.826063], [20.419657, 44.828221], [20.412002, 44.827383], [20.41304, 44.82414], [20.413539, 44.824049], [20.413736, 44.824377], [20.412857, 44.8256], [20.41013, 44.833459], [20.40998, 44.833443], [20.410005, 44.833362], [20.41028, 44.833389], [20.417635, 44.834286], [20.417808, 44.834354], [20.417618, 44.834647], [20.417413, 44.834627], [20.417754, 44.834769], [20.4176, 44.835682], [20.417929, 44.835713], [20.418196, 44.834346], [20.417413, 44.834627], [20.417754, 44.834769], [20.41756, 44.835677], [20.417929, 44.835713], [20.418211, 44.834272], [20.418389, 44.834289], [20.417858, 44.836566], [20.416408, 44.838307], [20.416663, 44.838603], [20.415371, 44.840269], [20.415435, 44.840506], [20.416306, 44.841088], [20.415954, 44.841387], [20.414571, 44.84052], [20.412106, 44.843539], [20.409955, 44.845626], [20.405284, 44.842172], [20.408255, 44.839227], [20.409824, 44.839503], [20.411763, 44.838708], [20.411202, 44.837731], [20.410077, 44.836368], [20.409371, 44.836036], [20.409387, 44.83525], [20.41268, 44.825384], [20.412796, 44.824699], [20.412598, 44.824622], [20.411565, 44.824947], [20.408965, 44.826045], [20.408835, 44.826212], [20.408618, 44.826218], [20.408535, 44.826075], [20.408689, 44.825904], [20.401429, 44.817901], [20.401177, 44.818092], [20.400691, 44.817564], [20.40148, 44.817958], [20.405466, 44.816154], [20.405926, 44.816667], [20.406175, 44.816553], [20.403144, 44.813219], [20.402829, 44.81308], [20.402471, 44.813127], [20.396749, 44.815754], [20.395643, 44.815942], [20.396483, 44.815683], [20.39918, 44.814458], [20.399293, 44.814589], [20.396578, 44.815824], [20.394914, 44.816168], [20.396483, 44.815683], [20.39918, 44.814458], [20.399293, 44.814589], [20.396578, 44.815824], [20.395582, 44.8161], [20.394711, 44.816168], [20.393989, 44.815114], [20.393073, 44.814199], [20.391223, 44.813016], [20.388931, 44.812211], [20.386752, 44.811862], [20.386705, 44.812026], [20.387152, 44.812079], [20.386705, 44.812026], [20.386752, 44.811862], [20.384687, 44.811422], [20.382515, 44.810503], [20.382178, 44.810165], [20.376407, 44.807806], [20.378183, 44.805588], [20.376407, 44.807806], [20.376223, 44.807871], [20.379104, 44.804344], [20.378481, 44.805229], [20.381443, 44.806438], [20.380384, 44.806008], [20.379957, 44.806194], [20.380261, 44.806319], [20.380451, 44.806228], [20.38135, 44.806594], [20.381411, 44.80679], [20.384395, 44.808068], [20.386677, 44.805272], [20.386029, 44.804942], [20.384879, 44.806324], [20.382811, 44.805485], [20.384466, 44.806157], [20.384472, 44.806536], [20.385498, 44.806957], [20.382739, 44.810334], [20.384093, 44.811075], [20.385773, 44.811622], [20.38941, 44.812227], [20.391621, 44.813103], [20.392131, 44.812664], [20.392713, 44.812691], [20.393704, 44.811772], [20.394871, 44.812117], [20.393704, 44.811772], [20.392713, 44.812691], [20.392131, 44.812664], [20.391621, 44.813103], [20.393196, 44.814147], [20.394348, 44.815352], [20.395139, 44.816656], [20.395642, 44.818537], [20.395998, 44.818772], [20.396383, 44.81873], [20.424948, 44.805649], [20.425355, 44.805708], [20.423113, 44.806733], [20.423155, 44.807048], [20.426006, 44.805826], [20.426275, 44.805964], [20.427613, 44.807443], [20.427858, 44.807336], [20.426082, 44.805373], [20.42655, 44.805715], [20.434807, 44.814816], [20.434677, 44.814849], [20.433386, 44.813423], [20.432764, 44.813719], [20.433397, 44.814421], [20.433325, 44.814672], [20.432074, 44.815244], [20.432341, 44.815524], [20.435219, 44.81472], [20.437745, 44.814401], [20.43851, 44.814407], [20.439391, 44.814611], [20.439823, 44.814508], [20.443185, 44.814498], [20.4513, 44.814922], [20.451736, 44.815089], [20.45226, 44.815107], [20.452981, 44.814954], [20.45338, 44.814284], [20.45494, 44.813011], [20.453537, 44.812255], [20.452487, 44.813293], [20.451564, 44.81391], [20.450344, 44.815615], [20.449861, 44.817023], [20.449671, 44.818228], [20.449781, 44.819776], [20.44863, 44.820945], [20.447205, 44.821849], [20.446586, 44.822448], [20.446041, 44.824566], [20.446107, 44.825454], [20.446279, 44.825785], [20.447299, 44.826654], [20.447646, 44.826839], [20.451375, 44.827738], [20.452169, 44.827663], [20.465363, 44.820456], [20.465932, 44.819956], [20.466593, 44.818914], [20.467129, 44.818351], [20.468672, 44.816998], [20.468757, 44.81682], [20.463463, 44.816532], [20.462667, 44.816596], [20.462538, 44.81676], [20.462341, 44.816526], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461]]}
half	Polumaraton	21100	25596	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.460646, 44.816461], [20.461134, 44.816037], [20.461009, 44.815938], [20.461091, 44.815836], [20.463837, 44.815557], [20.465569, 44.815217], [20.468815, 44.813535], [20.470665, 44.812419], [20.470572, 44.81237], [20.472126, 44.813381], [20.478746, 44.805901], [20.477674, 44.805208], [20.478725, 44.805888], [20.48034, 44.804011], [20.480116, 44.803531], [20.473999, 44.806109], [20.473513, 44.806183], [20.472279, 44.806705], [20.47341, 44.806227], [20.473493, 44.806326], [20.471621, 44.807159], [20.469616, 44.808357], [20.46952, 44.808277], [20.471501, 44.807043], [20.471629, 44.807069], [20.467203, 44.803444], [20.465952, 44.802575], [20.466567, 44.803012], [20.465952, 44.802575], [20.465573, 44.802594], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.456258, 44.809476], [20.452423, 44.813436], [20.45222, 44.813473], [20.452133, 44.813292], [20.452451, 44.813167], [20.454399, 44.811128], [20.45326, 44.81057], [20.452615, 44.81009], [20.452068, 44.80934], [20.451624, 44.808364], [20.451222, 44.805825], [20.450445, 44.804526], [20.449249, 44.80356], [20.447264, 44.802473], [20.447085, 44.802193], [20.445738, 44.801236], [20.444372, 44.800003], [20.443143, 44.798767], [20.442787, 44.798233], [20.442802, 44.797554], [20.44306, 44.797105], [20.442735, 44.797877], [20.443083, 44.798708], [20.442856, 44.798676], [20.442587, 44.798002], [20.442983, 44.796973], [20.442867, 44.79673], [20.437791, 44.795339], [20.433083, 44.794524], [20.430684, 44.793768], [20.429313, 44.793485], [20.427658, 44.7929], [20.427271, 44.792877], [20.426823, 44.793153], [20.426106, 44.796593], [20.426261, 44.796608], [20.425187, 44.801378], [20.424622, 44.801303], [20.424704, 44.800991], [20.424768, 44.801315], [20.424574, 44.80186], [20.423957, 44.802618], [20.423152, 44.803156], [20.415712, 44.806932], [20.407401, 44.810981], [20.407123, 44.811273], [20.40303, 44.812869], [20.410588, 44.821211], [20.410443, 44.821278], [20.409145, 44.819899], [20.408907, 44.81993], [20.40979, 44.820983], [20.409845, 44.820374], [20.413236, 44.824034], [20.427978, 44.817499], [20.428411, 44.817439], [20.433277, 44.815298], [20.435219, 44.81472], [20.436735, 44.814461], [20.438048, 44.814397], [20.439391, 44.814611], [20.439823, 44.814508], [20.442975, 44.814666], [20.443185, 44.814498], [20.4513, 44.814922], [20.451736, 44.815089], [20.45226, 44.815107], [20.452981, 44.814954], [20.45338, 44.814284], [20.454062, 44.813797], [20.453328, 44.813505], [20.452688, 44.813433], [20.450327, 44.813703], [20.450712, 44.814716], [20.451286, 44.814731], [20.452671, 44.814315], [20.45338, 44.814284], [20.454646, 44.813309], [20.456516, 44.811334], [20.454958, 44.810817], [20.452487, 44.813293], [20.451564, 44.81391], [20.450344, 44.815615], [20.449861, 44.817023], [20.449671, 44.818228], [20.449781, 44.819776], [20.44863, 44.820945], [20.447205, 44.821849], [20.446586, 44.822448], [20.446088, 44.824289], [20.446107, 44.825454], [20.446457, 44.825986], [20.447299, 44.826654], [20.448089, 44.826953], [20.451764, 44.827762], [20.452169, 44.827663], [20.459467, 44.823758], [20.465363, 44.820456], [20.465932, 44.819956], [20.466871, 44.818494], [20.467475, 44.818061], [20.466907, 44.818605], [20.466442, 44.818238], [20.466089, 44.81665], [20.463262, 44.816533], [20.462667, 44.816596], [20.462538, 44.81676], [20.462341, 44.816526], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461]]}
10k	10K	10000	11694	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.460646, 44.816461], [20.461134, 44.816037], [20.461009, 44.815938], [20.461091, 44.815836], [20.463837, 44.815557], [20.465569, 44.815217], [20.468815, 44.813535], [20.470665, 44.812419], [20.470572, 44.81237], [20.472126, 44.813381], [20.480281, 44.804106], [20.480358, 44.803823], [20.480116, 44.803531], [20.473999, 44.806109], [20.473513, 44.806183], [20.472279, 44.806705], [20.47341, 44.806227], [20.473493, 44.806326], [20.471621, 44.807159], [20.469616, 44.808357], [20.46952, 44.808277], [20.471501, 44.807043], [20.471629, 44.807069], [20.467203, 44.803444], [20.465952, 44.802575], [20.466567, 44.803012], [20.465952, 44.802575], [20.465661, 44.802573], [20.456934, 44.807846], [20.457228, 44.808451], [20.457038, 44.808931], [20.456258, 44.809476], [20.452487, 44.813293], [20.451564, 44.81391], [20.450344, 44.815615], [20.449861, 44.817023], [20.449671, 44.818228], [20.449781, 44.819776], [20.44863, 44.820945], [20.447205, 44.821849], [20.446586, 44.822448], [20.446041, 44.824566], [20.446107, 44.825454], [20.446457, 44.825986], [20.447646, 44.826839], [20.451764, 44.827762], [20.452169, 44.827663], [20.464528, 44.820969], [20.465635, 44.820289], [20.466041, 44.819822], [20.467068, 44.820397], [20.469374, 44.820048], [20.469026, 44.82031], [20.468782, 44.820137], [20.466914, 44.820435], [20.466122, 44.81994], [20.465527, 44.82035], [20.466041, 44.819822], [20.466871, 44.818494], [20.467475, 44.818061], [20.466907, 44.818605], [20.466442, 44.818238], [20.466089, 44.81665], [20.463262, 44.816533], [20.462667, 44.816596], [20.462538, 44.81676], [20.462341, 44.816526], [20.462305, 44.815727], [20.461292, 44.815881], [20.460646, 44.816461]]}
5k	5K	5000	5000	{"type": "LineString", "coordinates": [[20.460295, 44.816222], [20.460646, 44.816461], [20.461134, 44.816037], [20.461009, 44.815938], [20.461091, 44.815836], [20.463837, 44.815557], [20.465569, 44.815217], [20.468815, 44.813535], [20.470665, 44.812419], [20.470572, 44.81237], [20.472126, 44.813381], [20.480281, 44.804106], [20.480358, 44.803823], [20.480116, 44.803531], [20.473999, 44.806109], [20.473513, 44.806183], [20.472279, 44.806705], [20.47341, 44.806227], [20.473493, 44.806326], [20.471621, 44.807159], [20.469616, 44.808357], [20.46952, 44.808277], [20.471501, 44.807043], [20.471629, 44.807069], [20.467203, 44.803444], [20.465952, 44.802575], [20.466567, 44.803012], [20.465952, 44.802575], [20.465573, 44.802594], [20.463047, 44.80413]]}
\.


--
-- Data for Name: friendships; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.friendships (user_id, friend_id, created_at) FROM stdin;
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	4d672011-d5fd-4f71-9bce-22f573828a32	2026-12-05 17:03:18.354846+00
4d672011-d5fd-4f71-9bce-22f573828a32	aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	2026-12-05 17:03:18.354846+00
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	958c247e-8351-4b92-b832-671b874819ef	2026-12-05 17:03:18.355549+00
958c247e-8351-4b92-b832-671b874819ef	aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	2026-12-05 17:03:18.355549+00
\.


--
-- Data for Name: live_positions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.live_positions (user_id, lat, lng, speed_mps, heading, distance_m, updated_at) FROM stdin;
46337e9f-6bd2-411f-9195-45479e2eb855	44.83525	20.409387	4.9	0	28000	2026-12-05 17:03:18.328569+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	44.808046	20.404382	3.9	0	15000	2026-12-05 17:03:18.332661+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	44.804526	20.450445	3.3	0	8000	2026-12-05 17:03:18.343773+00
d80a03a6-6d53-4667-98c1-6275af054dc3	44.824377	20.413736	3.5	0	21000	2026-12-05 17:03:18.346653+00
272fbff8-e09e-4c5f-b162-03167bb6bc17	44.803444	20.467203	3.7	0	4500	2026-12-05 17:03:18.348459+00
af8d6532-525f-4f8f-9150-9978686b653d	44.795339	20.437791	3.4	0	11000	2026-12-05 17:03:18.35417+00
\.


--
-- Data for Name: pois; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pois (id, course_id, name, kind, lat, lng, km, description) FROM stdin;
141	marathon	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
142	marathon	Cilj — Trg Republike	finish	44.816461	20.460646	54.6	Cilj je opet na Trgu Republike.
143	marathon	Kilometar 1	km	44.81239913190311	20.470627291163055	1	Oznaka na 1. kilometru izmerene staze.
144	marathon	Kilometar 2	km	44.807061221929416	20.477682635058283	2	Oznaka na 2. kilometru izmerene staze.
145	marathon	Kilometar 3	km	44.806024629499134	20.4741985392303	3	Oznaka na 3. kilometru izmerene staze.
146	marathon	Kilometar 4	km	44.80638075671157	20.47078868927345	4	Oznaka na 4. kilometru izmerene staze.
147	marathon	Kilometar 5	km	44.80413011727343	20.463046245025673	5	Oznaka na 5. kilometru izmerene staze.
148	marathon	Kilometar 6	km	44.81060278526956	20.45516678244728	6	Oznaka na 6. kilometru izmerene staze.
149	marathon	Kilometar 7	km	44.8093351380279	20.452065442663585	7	Oznaka na 7. kilometru izmerene staze.
150	marathon	Kilometar 8	km	44.80174398278135	20.446453526330064	8	Oznaka na 8. kilometru izmerene staze.
151	marathon	Kilometar 9	km	44.7971318805549	20.44292185646284	9	Oznaka na 9. kilometru izmerene staze.
152	marathon	Kilometar 10	km	44.79400785611121	20.431445130702105	10	Oznaka na 10. kilometru izmerene staze.
153	marathon	Kilometar 11	km	44.798381803365224	20.425861628968928	11	Oznaka na 11. kilometru izmerene staze.
154	marathon	Kilometar 12	km	44.804711613110584	20.420058039359052	12	Oznaka na 12. kilometru izmerene staze.
155	marathon	Kilometar 13	km	44.80666620560344	20.40940934971997	13	Oznaka na 13. kilometru izmerene staze.
156	marathon	Kilometar 14	km	44.80902064142533	20.40267563995785	14	Oznaka na 14. kilometru izmerene staze.
157	marathon	Kilometar 15	km	44.81546120896925	20.405395063785914	15	Oznaka na 15. kilometru izmerene staze.
158	marathon	Kilometar 16	km	44.820112279313065	20.409059851503738	16	Oznaka na 16. kilometru izmerene staze.
159	marathon	Kilometar 17	km	44.82108686384716	20.410309757345715	17	Oznaka na 17. kilometru izmerene staze.
160	marathon	Kilometar 18	km	44.8212176201327	20.41955849217014	18	Oznaka na 18. kilometru izmerene staze.
161	marathon	Kilometar 19	km	44.81643483377586	20.430295370971066	19	Oznaka na 19. kilometru izmerene staze.
162	marathon	Kilometar 20	km	44.818679074602265	20.435018683644593	20	Oznaka na 20. kilometru izmerene staze.
163	marathon	Kilometar 21	km	44.82355279985551	20.42436310764287	21	Oznaka na 21. kilometru izmerene staze.
164	marathon	Kilometar 22	km	44.82778892420401	20.415708037151294	22	Oznaka na 22. kilometru izmerene staze.
165	marathon	Kilometar 23	km	44.826486952589995	20.41254923568992	23	Oznaka na 23. kilometru izmerene staze.
166	marathon	Kilometar 24	km	44.83363058941704	20.41226148045788	24	Oznaka na 24. kilometru izmerene staze.
167	marathon	Kilometar 25	km	44.83555899694965	20.41758521210547	25	Oznaka na 25. kilometru izmerene staze.
168	marathon	Kilometar 26	km	44.840649049214726	20.41564908224403	26	Oznaka na 26. kilometru izmerene staze.
169	marathon	Kilometar 27	km	44.845206115095095	20.409387535902034	27	Oznaka na 27. kilometru izmerene staze.
170	marathon	Kilometar 28	km	44.83949213822465	20.40985163412628	28	Oznaka na 28. kilometru izmerene staze.
171	marathon	Kilometar 29	km	44.83193484932368	20.410493551468463	29	Oznaka na 29. kilometru izmerene staze.
172	marathon	Kilometar 30	km	44.8252588718905	20.410826317078655	30	Oznaka na 30. kilometru izmerene staze.
173	marathon	Kilometar 31	km	44.8202238158607	20.40353577303703	31	Oznaka na 31. kilometru izmerene staze.
174	marathon	Kilometar 32	km	44.81614781548415	20.405806639391866	32	Oznaka na 32. kilometru izmerene staze.
175	marathon	Kilometar 33	km	44.81578915615224	20.396540918713516	33	Oznaka na 33. kilometru izmerene staze.
176	marathon	Kilometar 34	km	44.815396184559496	20.397114462239212	34	Oznaka na 34. kilometru izmerene staze.
177	marathon	Kilometar 35	km	44.81343733590744	20.39188189385356	35	Oznaka na 35. kilometru izmerene staze.
178	marathon	Kilometar 36	km	44.81004052164594	20.381873510509884	36	Oznaka na 36. kilometru izmerene staze.
179	marathon	Kilometar 37	km	44.80729705084736	20.376814576926122	37	Oznaka na 37. kilometru izmerene staze.
180	marathon	Kilometar 38	km	44.80605447483058	20.380498387946183	38	Oznaka na 38. kilometru izmerene staze.
181	marathon	Kilometar 39	km	44.80573938848692	20.385365219165656	39	Oznaka na 39. kilometru izmerene staze.
182	marathon	Kilometar 40	km	44.810424820742796	20.38290495315216	40	Oznaka na 40. kilometru izmerene staze.
183	marathon	Kilometar 41	km	44.811783898587386	20.393744248265172	41	Oznaka na 41. kilometru izmerene staze.
184	marathon	Kilometar 42	km	44.817329876990414	20.395319202087283	42	Oznaka na 42. kilometru izmerene staze.
185	marathon	Kilometar 43	km	44.814856077027464	20.404842898374074	43	Oznaka na 43. kilometru izmerene staze.
186	marathon	Kilometar 44	km	44.80997891962011	20.41549366668134	44	Oznaka na 44. kilometru izmerene staze.
187	marathon	Kilometar 45	km	44.80609528870734	20.424507791291006	45	Oznaka na 45. kilometru izmerene staze.
188	marathon	Kilometar 46	km	44.8058242112353	20.426649209597645	46	Oznaka na 46. kilometru izmerene staze.
189	marathon	Kilometar 47	km	44.81338640760313	20.43351000388058	47	Oznaka na 47. kilometru izmerene staze.
190	marathon	Kilometar 48	km	44.81466869122174	20.435624715248505	48	Oznaka na 48. kilometru izmerene staze.
191	marathon	Kilometar 49	km	44.81475943873837	20.44818570077813	49	Oznaka na 49. kilometru izmerene staze.
192	marathon	Kilometar 50	km	44.813689967152214	20.451893536279634	50	Oznaka na 50. kilometru izmerene staze.
193	marathon	Kilometar 51	km	44.82169356149988	20.44744989405967	51	Oznaka na 51. kilometru izmerene staze.
194	marathon	Kilometar 52	km	44.827686001659785	20.45192105442835	52	Oznaka na 52. kilometru izmerene staze.
195	marathon	Kilometar 53	km	44.822283910381415	20.462016943045263	53	Oznaka na 53. kilometru izmerene staze.
196	marathon	Kilometar 54	km	44.81669713043443	20.466501537085488	54	Oznaka na 54. kilometru izmerene staze.
197	marathon	Okrepna stanica 1	water	44.80613808754159	20.473807683045102	3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
198	marathon	Okrepna stanica 2	water	44.81110317271001	20.454682190064926	6.1	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
199	marathon	Okrepna stanica 3	water	44.79655369900635	20.442223647128866	9.1	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
200	marathon	Okrepna stanica 4	water	44.80542562245057	20.418673853486414	12.1	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
201	marathon	Okrepna stanica 5	water	44.81673918121416	20.406549267184907	15.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
202	marathon	Okrepna stanica 6	water	44.820249007157926	20.42173293178321	18.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
203	marathon	Okrepna stanica 7	water	44.82470433483063	20.421845471172116	21.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
204	marathon	Okrepna stanica 8	water	44.83404206554159	20.41563634641703	24.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
205	marathon	Okrepna stanica 9	water	44.843234296139556	20.40672062721246	27.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
206	marathon	Okrepna stanica 10	water	44.82523400214666	20.40808065396079	30.3	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
207	marathon	Okrepna stanica 11	water	44.81458587149803	20.398898473934548	33.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
208	marathon	Okrepna stanica 12	water	44.8082221177941	20.37742466073173	36.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
209	marathon	Okrepna stanica 13	water	44.80638185209778	20.384469559663817	39.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
210	marathon	Okrepna stanica 14	water	44.817428542626445	20.3992251311411	42.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
211	marathon	Okrepna stanica 15	water	44.80635183562024	20.426625861433322	45.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
212	marathon	Okrepna stanica 16	water	44.814500658944276	20.442368325238068	48.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
213	marathon	Okrepna stanica 17	water	44.82639194457629	20.446991211635382	51.6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
214	marathon	Trg Republike	viewing	44.816461	20.460646	0	Start, cilj i glavna gledališna zona.
215	marathon	Savski trg	viewing	44.808451	20.457228	5.7	Prolazak pored Savskog trga, oko 5. km na zvaničnom opisu.
216	marathon	Beogradski sajam	viewing	44.795339	20.437791	9.5	Deonica uz sajam, pre Mostа na Adi.
217	marathon	Most na Adi	viewing	44.796593	20.426106	10.8	Most je jedna od najotvorenijih tačaka za gledaoce.
218	marathon	Ušće	viewing	44.8217441	20.4328414	19.8	Kej i park Ušće, Novi Beograd. Tačka je orijentir blizu staze (568 m).
219	marathon	Slavija	viewing	44.802575	20.465952	4.6	Trg Slavija, blizu izlaska iz centra.
220	marathon	Palata Srbije	viewing	44.8196	20.4258	19.2	Kružni tok kod opštine Novi Beograd. Tačka je orijentir blizu staze (687 m).
221	marathon	Zemun, Glavna	viewing	44.8456259	20.4099553	26.9	Prolazak kroz Zemun.
222	marathon	Brankov most	viewing	44.8144984	20.4431848	48.6	Povratak u stari deo grada.
223	marathon	Kalemegdan	viewing	44.8209448	20.4486302	50.9	Završnica uz tvrđavu.
224	marathon	Tašmajdan	viewing	44.808357	20.469616	3.7	Park pored Takovske, rani deo staze.
225	half	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
226	half	Cilj — Trg Republike	finish	44.816461	20.460646	25.6	Cilj je opet na Trgu Republike.
227	half	Kilometar 1	km	44.81239913190311	20.470627291163055	1	Oznaka na 1. kilometru izmerene staze.
228	half	Kilometar 2	km	44.807072756698425	20.47770870128733	2	Oznaka na 2. kilometru izmerene staze.
229	half	Kilometar 3	km	44.804995329978475	20.47664109917591	3	Oznaka na 3. kilometru izmerene staze.
230	half	Kilometar 4	km	44.80770978091362	20.47043058428697	4	Oznaka na 4. kilometru izmerene staze.
231	half	Kilometar 5	km	44.80281861030074	20.465203539149257	5	Oznaka na 5. kilometru izmerene staze.
232	half	Kilometar 6	km	44.80902091372512	20.456909316136528	6	Oznaka na 6. kilometru izmerene staze.
233	half	Kilometar 7	km	44.81085559483894	20.45384345546054	7	Oznaka na 7. kilometru izmerene staze.
234	half	Kilometar 8	km	44.80312906991904	20.448462168774732	8	Oznaka na 8. kilometru izmerene staze.
235	half	Kilometar 9	km	44.79846937840688	20.44298307182382	9	Oznaka na 9. kilometru izmerene staze.
236	half	Kilometar 10	km	44.79470029789648	20.434101417787293	10	Oznaka na 10. kilometru izmerene staze.
237	half	Kilometar 11	km	44.796481393984855	20.426129262067693	11	Oznaka na 11. kilometru izmerene staze.
238	half	Kilometar 12	km	44.80354332704837	20.42238931853673	12	Oznaka na 12. kilometru izmerene staze.
239	half	Kilometar 13	km	44.80872564275436	20.412030533308144	13	Oznaka na 13. kilometru izmerene staze.
240	half	Kilometar 14	km	44.81399875142552	20.40405405292166	14	Oznaka na 14. kilometru izmerene staze.
241	half	Kilometar 15	km	44.82103073828265	20.410210261994838	15	Oznaka na 15. kilometru izmerene staze.
242	half	Kilometar 16	km	44.823373776392614	20.41472533974632	16	Oznaka na 16. kilometru izmerene staze.
243	half	Kilometar 17	km	44.818607555621014	20.425477033499025	17	Oznaka na 17. kilometru izmerene staze.
244	half	Kilometar 18	km	44.81447797326326	20.436633839412433	18	Oznaka na 18. kilometru izmerene staze.
245	half	Kilometar 19	km	44.81480809921309	20.449117923357058	19	Oznaka na 19. kilometru izmerene staze.
246	half	Kilometar 20	km	44.81451272595053	20.452012705669528	20	Oznaka na 20. kilometru izmerene staze.
247	half	Kilometar 21	km	44.813309135261854	20.452463118129916	21	Oznaka na 21. kilometru izmerene staze.
248	half	Kilometar 22	km	44.82132341083055	20.448033378966272	22	Oznaka na 22. kilometru izmerene staze.
249	half	Kilometar 23	km	44.82763612332473	20.45119201962163	23	Oznaka na 23. kilometru izmerene staze.
250	half	Kilometar 24	km	44.82265446513793	20.461437560372715	24	Oznaka na 24. kilometru izmerene staze.
251	half	Kilometar 25	km	44.81683838945399	20.466130834008837	25	Oznaka na 25. kilometru izmerene staze.
252	half	Okrepna stanica 1	water	44.80591152897085	20.47446693032023	3.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
253	half	Okrepna stanica 2	water	44.81189902315451	20.45391146116223	6.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
254	half	Okrepna stanica 3	water	44.79566887239424	20.43899476151916	9.6	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
255	half	Okrepna stanica 4	water	44.80769737031946	20.414141303382905	12.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
256	half	Okrepna stanica 5	water	44.82338564300956	20.414698570900022	16	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
257	half	Okrepna stanica 6	water	44.81502663496233	20.45157223830796	19.2	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
258	half	Okrepna stanica 7	water	44.82444932987639	20.446090818308566	22.4	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
259	10k	Start — Trg Republike	start	44.8162216	20.4602953	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
260	10k	Cilj — Trg Republike	finish	44.816461	20.460646	11.7	Cilj je opet na Trgu Republike.
261	10k	Kilometar 1	km	44.81239913190311	20.470627291163055	1	Oznaka na 1. kilometru izmerene staze.
262	10k	Kilometar 2	km	44.807061221929416	20.477682635058283	2	Oznaka na 2. kilometru izmerene staze.
263	10k	Kilometar 3	km	44.806024629499134	20.4741985392303	3	Oznaka na 3. kilometru izmerene staze.
264	10k	Kilometar 4	km	44.80638075671157	20.47078868927345	4	Oznaka na 4. kilometru izmerene staze.
265	10k	Kilometar 5	km	44.80414458141581	20.463059977618855	5	Oznaka na 5. kilometru izmerene staze.
266	10k	Kilometar 6	km	44.81059715753614	20.45515044239939	6	Oznaka na 6. kilometru izmerene staze.
267	10k	Kilometar 7	km	44.818455643741906	20.44968719013122	7	Oznaka na 7. kilometru izmerene staze.
268	10k	Kilometar 8	km	44.82635386175692	20.44697005638755	8	Oznaka na 8. kilometru izmerene staze.
269	10k	Kilometar 9	km	44.824661779644856	20.457709320895344	9	Oznaka na 9. kilometru izmerene staze.
270	10k	Kilometar 10	km	44.82031502479777	20.467609647038202	10	Oznaka na 10. kilometru izmerene staze.
271	10k	Kilometar 11	km	44.81770480317005	20.46632358856172	11	Oznaka na 11. kilometru izmerene staze.
272	10k	Okrepna stanica 1	water	44.80706677407262	20.47161804158828	3.9	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
273	10k	Okrepna stanica 2	water	44.82472211829334	20.446052560068548	7.8	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
274	5k	Start — Trg Republike	start	44.816222	20.460295	0	Start 39. Powerade Beogradskog maratona, Trg Republike.
275	5k	Cilj — Trg Republike	finish	44.80412969285463	20.46304694315096	5	Cilj je opet na Trgu Republike.
276	5k	Kilometar 1	km	44.81239908481838	20.47062720179815	1	Oznaka na 1. kilometru izmerene staze.
277	5k	Kilometar 2	km	44.80706115492716	20.4776826939697	2	Oznaka na 2. kilometru izmerene staze.
278	5k	Kilometar 3	km	44.80602487311686	20.47419861370991	3	Oznaka na 3. kilometru izmerene staze.
279	5k	Kilometar 4	km	44.8063812545687	20.470789286543745	4	Oznaka na 4. kilometru izmerene staze.
280	5k	Okrepna stanica 1	water	44.80372848267528	20.479647419113768	2.5	Približna okrepna stanica. Organizator za 2026. još nije objavio tačne pozicije (na sajtu piše „uskoro više informacija“). Raspored je ravnomeran duž izmerene staze. Maraton 2025. imao je 13 stanica.
\.


--
-- Data for Name: run_points; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.run_points (id, run_id, seq, lat, lng, altitude_m, speed_mps, recorded_at) FROM stdin;
745	a1550427-10a1-4f1e-907d-bfec0d301678	0	44.816222	20.460295	\N	2.7773806833843633	2026-12-03 17:15:00+00
746	a1550427-10a1-4f1e-907d-bfec0d301678	1	44.815557	20.463837	\N	2.7773806833843633	2026-12-03 17:17:01.444+00
747	a1550427-10a1-4f1e-907d-bfec0d301678	2	44.815217	20.465569	\N	2.7773806833843633	2026-12-03 17:19:02.888+00
748	a1550427-10a1-4f1e-907d-bfec0d301678	3	44.813535	20.468815	\N	2.7773806833843633	2026-12-03 17:21:04.333+00
749	a1550427-10a1-4f1e-907d-bfec0d301678	4	44.812419	20.470665	\N	2.7773806833843633	2026-12-03 17:23:05.777+00
750	a1550427-10a1-4f1e-907d-bfec0d301678	5	44.813381	20.472126	\N	2.7773806833843633	2026-12-03 17:25:07.222+00
751	a1550427-10a1-4f1e-907d-bfec0d301678	6	44.804106	20.480281	\N	2.7773806833843633	2026-12-03 17:27:08.666+00
752	a1550427-10a1-4f1e-907d-bfec0d301678	7	44.806109	20.473999	\N	2.7773806833843633	2026-12-03 17:29:10.111+00
753	a1550427-10a1-4f1e-907d-bfec0d301678	8	44.806705	20.472279	\N	2.7773806833843633	2026-12-03 17:31:11.555+00
754	a1550427-10a1-4f1e-907d-bfec0d301678	9	44.80657095178779	20.472596172652736	\N	2.7773806833843633	2026-12-03 17:33:13+00
755	b492001d-3839-4813-a00c-bc698e304dfb	0	44.816222	20.460295	\N	2.7781514286920808	2026-12-04 18:15:00+00
756	b492001d-3839-4813-a00c-bc698e304dfb	1	44.815557	20.463837	\N	2.7781514286920808	2026-12-04 18:16:59.583+00
757	b492001d-3839-4813-a00c-bc698e304dfb	2	44.815217	20.465569	\N	2.7781514286920808	2026-12-04 18:18:59.166+00
758	b492001d-3839-4813-a00c-bc698e304dfb	3	44.813535	20.468815	\N	2.7781514286920808	2026-12-04 18:20:58.75+00
759	b492001d-3839-4813-a00c-bc698e304dfb	4	44.812419	20.470665	\N	2.7781514286920808	2026-12-04 18:22:58.333+00
760	b492001d-3839-4813-a00c-bc698e304dfb	5	44.813381	20.472126	\N	2.7781514286920808	2026-12-04 18:24:57.916+00
761	b492001d-3839-4813-a00c-bc698e304dfb	6	44.804106	20.480281	\N	2.7781514286920808	2026-12-04 18:26:57.5+00
762	b492001d-3839-4813-a00c-bc698e304dfb	7	44.806109	20.473999	\N	2.7781514286920808	2026-12-04 18:28:57.083+00
763	b492001d-3839-4813-a00c-bc698e304dfb	8	44.806705	20.472279	\N	2.7781514286920808	2026-12-04 18:30:56.666+00
764	b492001d-3839-4813-a00c-bc698e304dfb	9	44.807159	20.471621	\N	2.7781514286920808	2026-12-04 18:32:56.25+00
765	b492001d-3839-4813-a00c-bc698e304dfb	10	44.808357	20.469616	\N	2.7781514286920808	2026-12-04 18:34:55.833+00
766	b492001d-3839-4813-a00c-bc698e304dfb	11	44.807043	20.471501	\N	2.7781514286920808	2026-12-04 18:36:55.416+00
767	b492001d-3839-4813-a00c-bc698e304dfb	12	44.80366230754975	20.4674695459904	\N	2.7781514286920808	2026-12-04 18:38:55+00
768	f8704682-d50d-48f5-8172-751ec6c51b3b	0	44.816222	20.460295	\N	3.9525546353314573	2026-11-15 07:15:00+00
769	f8704682-d50d-48f5-8172-751ec6c51b3b	1	44.815557	20.463837	\N	3.9525546353314573	2026-11-15 07:16:24.335+00
770	f8704682-d50d-48f5-8172-751ec6c51b3b	2	44.815217	20.465569	\N	3.9525546353314573	2026-11-15 07:17:48.671+00
771	f8704682-d50d-48f5-8172-751ec6c51b3b	3	44.813535	20.468815	\N	3.9525546353314573	2026-11-15 07:19:13.006+00
772	f8704682-d50d-48f5-8172-751ec6c51b3b	4	44.812419	20.470665	\N	3.9525546353314573	2026-11-15 07:20:37.342+00
773	f8704682-d50d-48f5-8172-751ec6c51b3b	5	44.813381	20.472126	\N	3.9525546353314573	2026-11-15 07:22:01.677+00
774	f8704682-d50d-48f5-8172-751ec6c51b3b	6	44.804106	20.480281	\N	3.9525546353314573	2026-11-15 07:23:26.013+00
775	f8704682-d50d-48f5-8172-751ec6c51b3b	7	44.806109	20.473999	\N	3.9525546353314573	2026-11-15 07:24:50.348+00
776	f8704682-d50d-48f5-8172-751ec6c51b3b	8	44.806705	20.472279	\N	3.9525546353314573	2026-11-15 07:26:14.684+00
777	f8704682-d50d-48f5-8172-751ec6c51b3b	9	44.807159	20.471621	\N	3.9525546353314573	2026-11-15 07:27:39.019+00
778	f8704682-d50d-48f5-8172-751ec6c51b3b	10	44.808357	20.469616	\N	3.9525546353314573	2026-11-15 07:29:03.355+00
779	f8704682-d50d-48f5-8172-751ec6c51b3b	11	44.807043	20.471501	\N	3.9525546353314573	2026-11-15 07:30:27.69+00
780	f8704682-d50d-48f5-8172-751ec6c51b3b	12	44.803444	20.467203	\N	3.9525546353314573	2026-11-15 07:31:52.026+00
781	f8704682-d50d-48f5-8172-751ec6c51b3b	13	44.803012	20.466567	\N	3.9525546353314573	2026-11-15 07:33:16.361+00
782	f8704682-d50d-48f5-8172-751ec6c51b3b	14	44.807846	20.456934	\N	3.9525546353314573	2026-11-15 07:34:40.697+00
783	f8704682-d50d-48f5-8172-751ec6c51b3b	15	44.809476	20.456258	\N	3.9525546353314573	2026-11-15 07:36:05.032+00
784	f8704682-d50d-48f5-8172-751ec6c51b3b	16	44.813436	20.452423	\N	3.9525546353314573	2026-11-15 07:37:29.368+00
785	f8704682-d50d-48f5-8172-751ec6c51b3b	17	44.811128	20.454399	\N	3.9525546353314573	2026-11-15 07:38:53.703+00
786	f8704682-d50d-48f5-8172-751ec6c51b3b	18	44.81009	20.452615	\N	3.9525546353314573	2026-11-15 07:40:18.039+00
787	f8704682-d50d-48f5-8172-751ec6c51b3b	19	44.808364	20.451624	\N	3.9525546353314573	2026-11-15 07:41:42.375+00
788	f8704682-d50d-48f5-8172-751ec6c51b3b	20	44.805825	20.451222	\N	3.9525546353314573	2026-11-15 07:43:06.71+00
789	f8704682-d50d-48f5-8172-751ec6c51b3b	21	44.804526	20.450445	\N	3.9525546353314573	2026-11-15 07:44:31.046+00
790	f8704682-d50d-48f5-8172-751ec6c51b3b	22	44.80356	20.449249	\N	3.9525546353314573	2026-11-15 07:45:55.381+00
791	f8704682-d50d-48f5-8172-751ec6c51b3b	23	44.802473	20.447264	\N	3.9525546353314573	2026-11-15 07:47:19.717+00
792	f8704682-d50d-48f5-8172-751ec6c51b3b	24	44.801236	20.445738	\N	3.9525546353314573	2026-11-15 07:48:44.052+00
793	f8704682-d50d-48f5-8172-751ec6c51b3b	25	44.800003	20.444372	\N	3.9525546353314573	2026-11-15 07:50:08.388+00
794	f8704682-d50d-48f5-8172-751ec6c51b3b	26	44.798767	20.443143	\N	3.9525546353314573	2026-11-15 07:51:32.723+00
795	f8704682-d50d-48f5-8172-751ec6c51b3b	27	44.797554	20.442802	\N	3.9525546353314573	2026-11-15 07:52:57.059+00
796	f8704682-d50d-48f5-8172-751ec6c51b3b	28	44.797877	20.442735	\N	3.9525546353314573	2026-11-15 07:54:21.394+00
797	f8704682-d50d-48f5-8172-751ec6c51b3b	29	44.798002	20.442587	\N	3.9525546353314573	2026-11-15 07:55:45.73+00
798	f8704682-d50d-48f5-8172-751ec6c51b3b	30	44.79673	20.442867	\N	3.9525546353314573	2026-11-15 07:57:10.065+00
799	f8704682-d50d-48f5-8172-751ec6c51b3b	31	44.795339	20.437791	\N	3.9525546353314573	2026-11-15 07:58:34.401+00
800	f8704682-d50d-48f5-8172-751ec6c51b3b	32	44.794524	20.433083	\N	3.9525546353314573	2026-11-15 07:59:58.736+00
801	f8704682-d50d-48f5-8172-751ec6c51b3b	33	44.793768	20.430684	\N	3.9525546353314573	2026-11-15 08:01:23.072+00
802	f8704682-d50d-48f5-8172-751ec6c51b3b	34	44.792874	20.427561	\N	3.9525546353314573	2026-11-15 08:02:47.407+00
803	f8704682-d50d-48f5-8172-751ec6c51b3b	35	44.796593	20.426106	\N	3.9525546353314573	2026-11-15 08:04:11.743+00
804	f8704682-d50d-48f5-8172-751ec6c51b3b	36	44.801378	20.425187	\N	3.9525546353314573	2026-11-15 08:05:36.078+00
805	f8704682-d50d-48f5-8172-751ec6c51b3b	37	44.80186	20.424574	\N	3.9525546353314573	2026-11-15 08:07:00.414+00
806	f8704682-d50d-48f5-8172-751ec6c51b3b	38	44.808001	20.413681	\N	3.9525546353314573	2026-11-15 08:08:24.75+00
807	f8704682-d50d-48f5-8172-751ec6c51b3b	39	44.806905	20.411388	\N	3.9525546353314573	2026-11-15 08:09:49.085+00
808	f8704682-d50d-48f5-8172-751ec6c51b3b	40	44.806679	20.408775	\N	3.9525546353314573	2026-11-15 08:11:13.421+00
809	f8704682-d50d-48f5-8172-751ec6c51b3b	41	44.808191	20.404504	\N	3.9525546353314573	2026-11-15 08:12:37.756+00
810	f8704682-d50d-48f5-8172-751ec6c51b3b	42	44.809607	20.400796	\N	3.9525546353314573	2026-11-15 08:14:02.092+00
811	f8704682-d50d-48f5-8172-751ec6c51b3b	43	44.808825	20.402591	\N	3.9525546353314573	2026-11-15 08:15:26.427+00
812	f8704682-d50d-48f5-8172-751ec6c51b3b	44	44.810056	20.400307	\N	3.9525546353314573	2026-11-15 08:16:50.763+00
813	f8704682-d50d-48f5-8172-751ec6c51b3b	45	44.821211	20.410588	\N	3.9525546353314573	2026-11-15 08:18:15.098+00
814	f8704682-d50d-48f5-8172-751ec6c51b3b	46	44.819899	20.409145	\N	3.9525546353314573	2026-11-15 08:19:39.434+00
815	f8704682-d50d-48f5-8172-751ec6c51b3b	47	44.820983	20.40979	\N	3.9525546353314573	2026-11-15 08:21:03.769+00
816	f8704682-d50d-48f5-8172-751ec6c51b3b	48	44.821035	20.410422	\N	3.9525546353314573	2026-11-15 08:22:28.105+00
817	f8704682-d50d-48f5-8172-751ec6c51b3b	49	44.823883	20.412706	\N	3.9525546353314573	2026-11-15 08:23:52.44+00
818	f8704682-d50d-48f5-8172-751ec6c51b3b	50	44.821102	20.410277	\N	3.9525546353314573	2026-11-15 08:25:16.776+00
819	f8704682-d50d-48f5-8172-751ec6c51b3b	51	44.824034	20.413236	\N	3.9525546353314573	2026-11-15 08:26:41.111+00
820	f8704682-d50d-48f5-8172-751ec6c51b3b	52	44.815524	20.432341	\N	3.9525546353314573	2026-11-15 08:28:05.447+00
821	f8704682-d50d-48f5-8172-751ec6c51b3b	53	44.814711	20.434708	\N	3.9525546353314573	2026-11-15 08:29:29.782+00
822	f8704682-d50d-48f5-8172-751ec6c51b3b	54	44.817682	20.437198	\N	3.9525546353314573	2026-11-15 08:30:54.118+00
823	f8704682-d50d-48f5-8172-751ec6c51b3b	55	44.824953	20.421303	\N	3.9525546353314573	2026-11-15 08:32:18.453+00
824	f8704682-d50d-48f5-8172-751ec6c51b3b	56	44.826063	20.42017	\N	3.9525546353314573	2026-11-15 08:33:42.789+00
825	f8704682-d50d-48f5-8172-751ec6c51b3b	57	44.828221	20.419657	\N	3.9525546353314573	2026-11-15 08:35:07.125+00
826	f8704682-d50d-48f5-8172-751ec6c51b3b	58	44.827383	20.412002	\N	3.9525546353314573	2026-11-15 08:36:31.46+00
827	f8704682-d50d-48f5-8172-751ec6c51b3b	59	44.82414	20.41304	\N	3.9525546353314573	2026-11-15 08:37:55.796+00
828	f8704682-d50d-48f5-8172-751ec6c51b3b	60	44.8256	20.412857	\N	3.9525546353314573	2026-11-15 08:39:20.131+00
829	f8704682-d50d-48f5-8172-751ec6c51b3b	61	44.833459	20.41013	\N	3.9525546353314573	2026-11-15 08:40:44.467+00
830	f8704682-d50d-48f5-8172-751ec6c51b3b	62	44.834286	20.417635	\N	3.9525546353314573	2026-11-15 08:42:08.802+00
831	f8704682-d50d-48f5-8172-751ec6c51b3b	63	44.835682	20.4176	\N	3.9525546353314573	2026-11-15 08:43:33.138+00
832	f8704682-d50d-48f5-8172-751ec6c51b3b	64	44.834346	20.418196	\N	3.9525546353314573	2026-11-15 08:44:57.473+00
833	f8704682-d50d-48f5-8172-751ec6c51b3b	65	44.835677	20.41756	\N	3.9525546353314573	2026-11-15 08:46:21.809+00
834	f8704682-d50d-48f5-8172-751ec6c51b3b	66	44.834272	20.418211	\N	3.9525546353314573	2026-11-15 08:47:46.144+00
835	f8704682-d50d-48f5-8172-751ec6c51b3b	67	44.836566	20.417858	\N	3.9525546353314573	2026-11-15 08:49:10.48+00
836	f8704682-d50d-48f5-8172-751ec6c51b3b	68	44.838307	20.416408	\N	3.9525546353314573	2026-11-15 08:50:34.815+00
837	f8704682-d50d-48f5-8172-751ec6c51b3b	69	44.840269	20.415371	\N	3.9525546353314573	2026-11-15 08:51:59.151+00
838	f8704682-d50d-48f5-8172-751ec6c51b3b	70	44.841387	20.415954	\N	3.9525546353314573	2026-11-15 08:53:23.486+00
839	f8704682-d50d-48f5-8172-751ec6c51b3b	71	44.84052	20.414571	\N	3.9525546353314573	2026-11-15 08:54:47.822+00
840	f8704682-d50d-48f5-8172-751ec6c51b3b	72	44.843539	20.412106	\N	3.9525546353314573	2026-11-15 08:56:12.157+00
841	f8704682-d50d-48f5-8172-751ec6c51b3b	73	44.845626	20.409955	\N	3.9525546353314573	2026-11-15 08:57:36.493+00
842	f8704682-d50d-48f5-8172-751ec6c51b3b	74	44.842172	20.405284	\N	3.9525546353314573	2026-11-15 08:59:00.828+00
843	f8704682-d50d-48f5-8172-751ec6c51b3b	75	44.839227	20.408255	\N	3.9525546353314573	2026-11-15 09:00:25.164+00
844	f8704682-d50d-48f5-8172-751ec6c51b3b	76	44.838708	20.411763	\N	3.9525546353314573	2026-11-15 09:01:49.5+00
845	f8704682-d50d-48f5-8172-751ec6c51b3b	77	44.836368	20.410077	\N	3.9525546353314573	2026-11-15 09:03:13.835+00
846	f8704682-d50d-48f5-8172-751ec6c51b3b	78	44.83525	20.409387	\N	3.9525546353314573	2026-11-15 09:04:38.171+00
847	f8704682-d50d-48f5-8172-751ec6c51b3b	79	44.825384	20.41268	\N	3.9525546353314573	2026-11-15 09:06:02.506+00
848	f8704682-d50d-48f5-8172-751ec6c51b3b	80	44.824947	20.411565	\N	3.9525546353314573	2026-11-15 09:07:26.842+00
849	f8704682-d50d-48f5-8172-751ec6c51b3b	81	44.826045	20.408965	\N	3.9525546353314573	2026-11-15 09:08:51.177+00
850	f8704682-d50d-48f5-8172-751ec6c51b3b	82	44.817901	20.401429	\N	3.9525546353314573	2026-11-15 09:10:15.513+00
851	f8704682-d50d-48f5-8172-751ec6c51b3b	83	44.817958	20.40148	\N	3.9525546353314573	2026-11-15 09:11:39.848+00
852	f8704682-d50d-48f5-8172-751ec6c51b3b	84	44.816154	20.405466	\N	3.9525546353314573	2026-11-15 09:13:04.184+00
853	f8704682-d50d-48f5-8172-751ec6c51b3b	85	44.813219	20.403144	\N	3.9525546353314573	2026-11-15 09:14:28.519+00
854	f8704682-d50d-48f5-8172-751ec6c51b3b	86	44.815754	20.396749	\N	3.9525546353314573	2026-11-15 09:15:52.855+00
855	f8704682-d50d-48f5-8172-751ec6c51b3b	87	44.815683	20.396483	\N	3.9525546353314573	2026-11-15 09:17:17.19+00
856	f8704682-d50d-48f5-8172-751ec6c51b3b	88	44.814458	20.39918	\N	3.9525546353314573	2026-11-15 09:18:41.526+00
857	f8704682-d50d-48f5-8172-751ec6c51b3b	89	44.815824	20.396578	\N	3.9525546353314573	2026-11-15 09:20:05.861+00
858	f8704682-d50d-48f5-8172-751ec6c51b3b	90	44.815683	20.396483	\N	3.9525546353314573	2026-11-15 09:21:30.197+00
859	f8704682-d50d-48f5-8172-751ec6c51b3b	91	44.814458	20.39918	\N	3.9525546353314573	2026-11-15 09:22:54.532+00
860	f8704682-d50d-48f5-8172-751ec6c51b3b	92	44.815824	20.396578	\N	3.9525546353314573	2026-11-15 09:24:18.868+00
861	f8704682-d50d-48f5-8172-751ec6c51b3b	93	44.816168	20.394711	\N	3.9525546353314573	2026-11-15 09:25:43.203+00
862	f8704682-d50d-48f5-8172-751ec6c51b3b	94	44.814199	20.393073	\N	3.9525546353314573	2026-11-15 09:27:07.539+00
863	f8704682-d50d-48f5-8172-751ec6c51b3b	95	44.813016	20.391223	\N	3.9525546353314573	2026-11-15 09:28:31.875+00
864	f8704682-d50d-48f5-8172-751ec6c51b3b	96	44.812211	20.388931	\N	3.9525546353314573	2026-11-15 09:29:56.21+00
865	f8704682-d50d-48f5-8172-751ec6c51b3b	97	44.811862	20.386752	\N	3.9525546353314573	2026-11-15 09:31:20.546+00
866	f8704682-d50d-48f5-8172-751ec6c51b3b	98	44.811422	20.384687	\N	3.9525546353314573	2026-11-15 09:32:44.881+00
867	f8704682-d50d-48f5-8172-751ec6c51b3b	99	44.810503	20.382515	\N	3.9525546353314573	2026-11-15 09:34:09.217+00
868	f8704682-d50d-48f5-8172-751ec6c51b3b	100	44.807806	20.376407	\N	3.9525546353314573	2026-11-15 09:35:33.552+00
869	f8704682-d50d-48f5-8172-751ec6c51b3b	101	44.805588	20.378183	\N	3.9525546353314573	2026-11-15 09:36:57.888+00
870	f8704682-d50d-48f5-8172-751ec6c51b3b	102	44.807806	20.376407	\N	3.9525546353314573	2026-11-15 09:38:22.223+00
871	f8704682-d50d-48f5-8172-751ec6c51b3b	103	44.804344	20.379104	\N	3.9525546353314573	2026-11-15 09:39:46.559+00
872	f8704682-d50d-48f5-8172-751ec6c51b3b	104	44.806438	20.381443	\N	3.9525546353314573	2026-11-15 09:41:10.894+00
873	f8704682-d50d-48f5-8172-751ec6c51b3b	105	44.806319	20.380261	\N	3.9525546353314573	2026-11-15 09:42:35.23+00
874	f8704682-d50d-48f5-8172-751ec6c51b3b	106	44.808068	20.384395	\N	3.9525546353314573	2026-11-15 09:43:59.565+00
875	f8704682-d50d-48f5-8172-751ec6c51b3b	107	44.805272	20.386677	\N	3.9525546353314573	2026-11-15 09:45:23.901+00
876	f8704682-d50d-48f5-8172-751ec6c51b3b	108	44.806324	20.384879	\N	3.9525546353314573	2026-11-15 09:46:48.236+00
877	f8704682-d50d-48f5-8172-751ec6c51b3b	109	44.805485	20.382811	\N	3.9525546353314573	2026-11-15 09:48:12.572+00
878	f8704682-d50d-48f5-8172-751ec6c51b3b	110	44.806157	20.384466	\N	3.9525546353314573	2026-11-15 09:49:36.907+00
879	f8704682-d50d-48f5-8172-751ec6c51b3b	111	44.810334	20.382739	\N	3.9525546353314573	2026-11-15 09:51:01.243+00
880	f8704682-d50d-48f5-8172-751ec6c51b3b	112	44.811622	20.385773	\N	3.9525546353314573	2026-11-15 09:52:25.578+00
881	f8704682-d50d-48f5-8172-751ec6c51b3b	113	44.812227	20.38941	\N	3.9525546353314573	2026-11-15 09:53:49.914+00
882	f8704682-d50d-48f5-8172-751ec6c51b3b	114	44.813103	20.391621	\N	3.9525546353314573	2026-11-15 09:55:14.25+00
883	f8704682-d50d-48f5-8172-751ec6c51b3b	115	44.811772	20.393704	\N	3.9525546353314573	2026-11-15 09:56:38.585+00
884	f8704682-d50d-48f5-8172-751ec6c51b3b	116	44.811772	20.393704	\N	3.9525546353314573	2026-11-15 09:58:02.921+00
885	f8704682-d50d-48f5-8172-751ec6c51b3b	117	44.812664	20.392131	\N	3.9525546353314573	2026-11-15 09:59:27.256+00
886	f8704682-d50d-48f5-8172-751ec6c51b3b	118	44.814147	20.393196	\N	3.9525546353314573	2026-11-15 10:00:51.592+00
887	f8704682-d50d-48f5-8172-751ec6c51b3b	119	44.815352	20.394348	\N	3.9525546353314573	2026-11-15 10:02:15.927+00
888	f8704682-d50d-48f5-8172-751ec6c51b3b	120	44.816656	20.395139	\N	3.9525546353314573	2026-11-15 10:03:40.263+00
889	f8704682-d50d-48f5-8172-751ec6c51b3b	121	44.818537	20.395642	\N	3.9525546353314573	2026-11-15 10:05:04.598+00
890	f8704682-d50d-48f5-8172-751ec6c51b3b	122	44.805649	20.424948	\N	3.9525546353314573	2026-11-15 10:06:28.934+00
891	f8704682-d50d-48f5-8172-751ec6c51b3b	123	44.806733	20.423113	\N	3.9525546353314573	2026-11-15 10:07:53.269+00
892	f8704682-d50d-48f5-8172-751ec6c51b3b	124	44.805826	20.426006	\N	3.9525546353314573	2026-11-15 10:09:17.605+00
893	f8704682-d50d-48f5-8172-751ec6c51b3b	125	44.807443	20.427613	\N	3.9525546353314573	2026-11-15 10:10:41.94+00
894	f8704682-d50d-48f5-8172-751ec6c51b3b	126	44.805373	20.426082	\N	3.9525546353314573	2026-11-15 10:12:06.276+00
895	f8704682-d50d-48f5-8172-751ec6c51b3b	127	44.814816	20.434807	\N	3.9525546353314573	2026-11-15 10:13:30.611+00
896	f8704682-d50d-48f5-8172-751ec6c51b3b	128	44.813423	20.433386	\N	3.9525546353314573	2026-11-15 10:14:54.947+00
897	f8704682-d50d-48f5-8172-751ec6c51b3b	129	44.814421	20.433397	\N	3.9525546353314573	2026-11-15 10:16:19.282+00
898	f8704682-d50d-48f5-8172-751ec6c51b3b	130	44.815244	20.432074	\N	3.9525546353314573	2026-11-15 10:17:43.618+00
899	f8704682-d50d-48f5-8172-751ec6c51b3b	131	44.81472	20.435219	\N	3.9525546353314573	2026-11-15 10:19:07.953+00
900	f8704682-d50d-48f5-8172-751ec6c51b3b	132	44.814401	20.437745	\N	3.9525546353314573	2026-11-15 10:20:32.289+00
901	f8704682-d50d-48f5-8172-751ec6c51b3b	133	44.814508	20.439823	\N	3.9525546353314573	2026-11-15 10:21:56.625+00
902	f8704682-d50d-48f5-8172-751ec6c51b3b	134	44.814498	20.443185	\N	3.9525546353314573	2026-11-15 10:23:20.96+00
903	f8704682-d50d-48f5-8172-751ec6c51b3b	135	44.814922	20.4513	\N	3.9525546353314573	2026-11-15 10:24:45.296+00
904	f8704682-d50d-48f5-8172-751ec6c51b3b	136	44.814284	20.45338	\N	3.9525546353314573	2026-11-15 10:26:09.631+00
905	f8704682-d50d-48f5-8172-751ec6c51b3b	137	44.813011	20.45494	\N	3.9525546353314573	2026-11-15 10:27:33.967+00
906	f8704682-d50d-48f5-8172-751ec6c51b3b	138	44.813293	20.452487	\N	3.9525546353314573	2026-11-15 10:28:58.302+00
907	f8704682-d50d-48f5-8172-751ec6c51b3b	139	44.815615	20.450344	\N	3.9525546353314573	2026-11-15 10:30:22.638+00
908	f8704682-d50d-48f5-8172-751ec6c51b3b	140	44.817023	20.449861	\N	3.9525546353314573	2026-11-15 10:31:46.973+00
909	f8704682-d50d-48f5-8172-751ec6c51b3b	141	44.819776	20.449781	\N	3.9525546353314573	2026-11-15 10:33:11.309+00
910	f8704682-d50d-48f5-8172-751ec6c51b3b	142	44.820945	20.44863	\N	3.9525546353314573	2026-11-15 10:34:35.644+00
911	f8704682-d50d-48f5-8172-751ec6c51b3b	143	44.821849	20.447205	\N	3.9525546353314573	2026-11-15 10:35:59.98+00
912	f8704682-d50d-48f5-8172-751ec6c51b3b	144	44.824566	20.446041	\N	3.9525546353314573	2026-11-15 10:37:24.315+00
913	f8704682-d50d-48f5-8172-751ec6c51b3b	145	44.826654	20.447299	\N	3.9525546353314573	2026-11-15 10:38:48.651+00
914	f8704682-d50d-48f5-8172-751ec6c51b3b	146	44.827738	20.451375	\N	3.9525546353314573	2026-11-15 10:40:12.986+00
915	f8704682-d50d-48f5-8172-751ec6c51b3b	147	44.820456	20.465363	\N	3.9525546353314573	2026-11-15 10:41:37.322+00
916	f8704682-d50d-48f5-8172-751ec6c51b3b	148	44.818914	20.466593	\N	3.9525546353314573	2026-11-15 10:43:01.657+00
917	f8704682-d50d-48f5-8172-751ec6c51b3b	149	44.816998	20.468672	\N	3.9525546353314573	2026-11-15 10:44:25.993+00
918	f8704682-d50d-48f5-8172-751ec6c51b3b	150	44.816532	20.463463	\N	3.9525546353314573	2026-11-15 10:45:50.328+00
919	f8704682-d50d-48f5-8172-751ec6c51b3b	151	44.815727	20.462305	\N	3.9525546353314573	2026-11-15 10:47:14.664+00
920	f8704682-d50d-48f5-8172-751ec6c51b3b	152	44.816461	20.460646	\N	3.9525546353314573	2026-11-15 10:48:39+00
921	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	0	44.816222	20.460295	\N	3.8166114910685507	2026-11-17 08:15:00+00
922	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	1	44.815557	20.463837	\N	3.8166114910685507	2026-11-17 08:16:18.379+00
923	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	2	44.815217	20.465569	\N	3.8166114910685507	2026-11-17 08:17:36.759+00
924	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	3	44.813535	20.468815	\N	3.8166114910685507	2026-11-17 08:18:55.139+00
925	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	4	44.812419	20.470665	\N	3.8166114910685507	2026-11-17 08:20:13.518+00
926	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	5	44.813381	20.472126	\N	3.8166114910685507	2026-11-17 08:21:31.898+00
927	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	6	44.805901	20.478746	\N	3.8166114910685507	2026-11-17 08:22:50.278+00
928	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	7	44.805888	20.478725	\N	3.8166114910685507	2026-11-17 08:24:08.658+00
929	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	8	44.804011	20.48034	\N	3.8166114910685507	2026-11-17 08:25:27.037+00
930	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	9	44.806109	20.473999	\N	3.8166114910685507	2026-11-17 08:26:45.417+00
931	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	10	44.806705	20.472279	\N	3.8166114910685507	2026-11-17 08:28:03.797+00
932	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	11	44.807159	20.471621	\N	3.8166114910685507	2026-11-17 08:29:22.177+00
933	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	12	44.808357	20.469616	\N	3.8166114910685507	2026-11-17 08:30:40.556+00
934	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	13	44.807043	20.471501	\N	3.8166114910685507	2026-11-17 08:31:58.936+00
935	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	14	44.803444	20.467203	\N	3.8166114910685507	2026-11-17 08:33:17.316+00
936	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	15	44.803012	20.466567	\N	3.8166114910685507	2026-11-17 08:34:35.696+00
937	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	16	44.807846	20.456934	\N	3.8166114910685507	2026-11-17 08:35:54.075+00
938	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	17	44.809476	20.456258	\N	3.8166114910685507	2026-11-17 08:37:12.455+00
939	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	18	44.813436	20.452423	\N	3.8166114910685507	2026-11-17 08:38:30.835+00
940	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	19	44.811128	20.454399	\N	3.8166114910685507	2026-11-17 08:39:49.215+00
941	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	20	44.81009	20.452615	\N	3.8166114910685507	2026-11-17 08:41:07.594+00
942	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	21	44.808364	20.451624	\N	3.8166114910685507	2026-11-17 08:42:25.974+00
943	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	22	44.805825	20.451222	\N	3.8166114910685507	2026-11-17 08:43:44.354+00
944	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	23	44.804526	20.450445	\N	3.8166114910685507	2026-11-17 08:45:02.734+00
945	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	24	44.80356	20.449249	\N	3.8166114910685507	2026-11-17 08:46:21.113+00
946	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	25	44.802473	20.447264	\N	3.8166114910685507	2026-11-17 08:47:39.493+00
947	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	26	44.801236	20.445738	\N	3.8166114910685507	2026-11-17 08:48:57.873+00
948	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	27	44.800003	20.444372	\N	3.8166114910685507	2026-11-17 08:50:16.253+00
949	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	28	44.798767	20.443143	\N	3.8166114910685507	2026-11-17 08:51:34.632+00
950	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	29	44.797554	20.442802	\N	3.8166114910685507	2026-11-17 08:52:53.012+00
951	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	30	44.797877	20.442735	\N	3.8166114910685507	2026-11-17 08:54:11.392+00
952	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	31	44.798002	20.442587	\N	3.8166114910685507	2026-11-17 08:55:29.772+00
953	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	32	44.79673	20.442867	\N	3.8166114910685507	2026-11-17 08:56:48.151+00
954	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	33	44.795339	20.437791	\N	3.8166114910685507	2026-11-17 08:58:06.531+00
955	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	34	44.794524	20.433083	\N	3.8166114910685507	2026-11-17 08:59:24.911+00
956	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	35	44.793768	20.430684	\N	3.8166114910685507	2026-11-17 09:00:43.291+00
957	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	36	44.7929	20.427658	\N	3.8166114910685507	2026-11-17 09:02:01.67+00
958	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	37	44.796593	20.426106	\N	3.8166114910685507	2026-11-17 09:03:20.05+00
959	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	38	44.801378	20.425187	\N	3.8166114910685507	2026-11-17 09:04:38.43+00
960	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	39	44.80186	20.424574	\N	3.8166114910685507	2026-11-17 09:05:56.81+00
961	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	40	44.803156	20.423152	\N	3.8166114910685507	2026-11-17 09:07:15.189+00
962	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	41	44.806932	20.415712	\N	3.8166114910685507	2026-11-17 09:08:33.569+00
963	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	42	44.810981	20.407401	\N	3.8166114910685507	2026-11-17 09:09:51.949+00
964	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	43	44.812869	20.40303	\N	3.8166114910685507	2026-11-17 09:11:10.329+00
965	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	44	44.821211	20.410588	\N	3.8166114910685507	2026-11-17 09:12:28.708+00
966	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	45	44.819899	20.409145	\N	3.8166114910685507	2026-11-17 09:13:47.088+00
967	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	46	44.820983	20.40979	\N	3.8166114910685507	2026-11-17 09:15:05.468+00
968	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	47	44.824034	20.413236	\N	3.8166114910685507	2026-11-17 09:16:23.848+00
969	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	48	44.817499	20.427978	\N	3.8166114910685507	2026-11-17 09:17:42.227+00
970	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	49	44.815298	20.433277	\N	3.8166114910685507	2026-11-17 09:19:00.607+00
971	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	50	44.81472	20.435219	\N	3.8166114910685507	2026-11-17 09:20:18.987+00
972	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	51	44.814397	20.438048	\N	3.8166114910685507	2026-11-17 09:21:37.367+00
973	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	52	44.814508	20.439823	\N	3.8166114910685507	2026-11-17 09:22:55.746+00
974	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	53	44.814666	20.442975	\N	3.8166114910685507	2026-11-17 09:24:14.126+00
975	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	54	44.814922	20.4513	\N	3.8166114910685507	2026-11-17 09:25:32.506+00
976	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	55	44.814284	20.45338	\N	3.8166114910685507	2026-11-17 09:26:50.886+00
977	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	56	44.813505	20.453328	\N	3.8166114910685507	2026-11-17 09:28:09.265+00
978	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	57	44.813703	20.450327	\N	3.8166114910685507	2026-11-17 09:29:27.645+00
979	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	58	44.814731	20.451286	\N	3.8166114910685507	2026-11-17 09:30:46.025+00
980	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	59	44.814284	20.45338	\N	3.8166114910685507	2026-11-17 09:32:04.405+00
981	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	60	44.813309	20.454646	\N	3.8166114910685507	2026-11-17 09:33:22.784+00
982	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	61	44.811334	20.456516	\N	3.8166114910685507	2026-11-17 09:34:41.164+00
983	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	62	44.813293	20.452487	\N	3.8166114910685507	2026-11-17 09:35:59.544+00
984	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	63	44.815615	20.450344	\N	3.8166114910685507	2026-11-17 09:37:17.924+00
985	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	64	44.817023	20.449861	\N	3.8166114910685507	2026-11-17 09:38:36.303+00
986	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	65	44.819776	20.449781	\N	3.8166114910685507	2026-11-17 09:39:54.683+00
987	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	66	44.820945	20.44863	\N	3.8166114910685507	2026-11-17 09:41:13.063+00
988	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	67	44.821849	20.447205	\N	3.8166114910685507	2026-11-17 09:42:31.443+00
989	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	68	44.824289	20.446088	\N	3.8166114910685507	2026-11-17 09:43:49.822+00
990	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	69	44.825986	20.446457	\N	3.8166114910685507	2026-11-17 09:45:08.202+00
991	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	70	44.826953	20.448089	\N	3.8166114910685507	2026-11-17 09:46:26.582+00
992	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	71	44.827762	20.451764	\N	3.8166114910685507	2026-11-17 09:47:44.962+00
993	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	72	44.823758	20.459467	\N	3.8166114910685507	2026-11-17 09:49:03.341+00
994	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	73	44.820456	20.465363	\N	3.8166114910685507	2026-11-17 09:50:21.721+00
995	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	74	44.818494	20.466871	\N	3.8166114910685507	2026-11-17 09:51:40.101+00
996	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	75	44.818605	20.466907	\N	3.8166114910685507	2026-11-17 09:52:58.481+00
997	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	76	44.81665	20.466089	\N	3.8166114910685507	2026-11-17 09:54:16.86+00
998	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	77	44.816533	20.463262	\N	3.8166114910685507	2026-11-17 09:55:35.24+00
999	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	78	44.815727	20.462305	\N	3.8166114910685507	2026-11-17 09:56:53.62+00
1000	37eeebb1-256b-47d6-ac4d-7edeb9aea0be	79	44.816461	20.460646	\N	3.8166114910685507	2026-11-17 09:58:12+00
1001	c6e47802-2157-469e-aecd-e7284405eb1c	0	44.816222	20.460295	\N	4.20334414700987	2026-11-29 16:15:00+00
1002	c6e47802-2157-469e-aecd-e7284405eb1c	1	44.815557	20.463837	\N	4.20334414700987	2026-11-29 16:16:14.642+00
1003	c6e47802-2157-469e-aecd-e7284405eb1c	2	44.815217	20.465569	\N	4.20334414700987	2026-11-29 16:17:29.285+00
1004	c6e47802-2157-469e-aecd-e7284405eb1c	3	44.813535	20.468815	\N	4.20334414700987	2026-11-29 16:18:43.928+00
1005	c6e47802-2157-469e-aecd-e7284405eb1c	4	44.812419	20.470665	\N	4.20334414700987	2026-11-29 16:19:58.571+00
1006	c6e47802-2157-469e-aecd-e7284405eb1c	5	44.813381	20.472126	\N	4.20334414700987	2026-11-29 16:21:13.214+00
1007	c6e47802-2157-469e-aecd-e7284405eb1c	6	44.804106	20.480281	\N	4.20334414700987	2026-11-29 16:22:27.857+00
1008	c6e47802-2157-469e-aecd-e7284405eb1c	7	44.806109	20.473999	\N	4.20334414700987	2026-11-29 16:23:42.5+00
1009	c6e47802-2157-469e-aecd-e7284405eb1c	8	44.806705	20.472279	\N	4.20334414700987	2026-11-29 16:24:57.142+00
1010	c6e47802-2157-469e-aecd-e7284405eb1c	9	44.807159	20.471621	\N	4.20334414700987	2026-11-29 16:26:11.785+00
1011	c6e47802-2157-469e-aecd-e7284405eb1c	10	44.808357	20.469616	\N	4.20334414700987	2026-11-29 16:27:26.428+00
1012	c6e47802-2157-469e-aecd-e7284405eb1c	11	44.807043	20.471501	\N	4.20334414700987	2026-11-29 16:28:41.071+00
1013	c6e47802-2157-469e-aecd-e7284405eb1c	12	44.803444	20.467203	\N	4.20334414700987	2026-11-29 16:29:55.714+00
1014	c6e47802-2157-469e-aecd-e7284405eb1c	13	44.803012	20.466567	\N	4.20334414700987	2026-11-29 16:31:10.357+00
1015	c6e47802-2157-469e-aecd-e7284405eb1c	14	44.80413	20.463047	\N	4.20334414700987	2026-11-29 16:32:25+00
1016	19eadd6b-0096-4a67-8d67-66b147fe60c7	0	44.816222	20.460295	\N	3.4480439426690204	2026-11-27 17:15:00+00
1017	19eadd6b-0096-4a67-8d67-66b147fe60c7	1	44.815557	20.463837	\N	3.4480439426690204	2026-11-27 17:16:28.857+00
1018	19eadd6b-0096-4a67-8d67-66b147fe60c7	2	44.815217	20.465569	\N	3.4480439426690204	2026-11-27 17:17:57.714+00
1019	19eadd6b-0096-4a67-8d67-66b147fe60c7	3	44.813535	20.468815	\N	3.4480439426690204	2026-11-27 17:19:26.571+00
1020	19eadd6b-0096-4a67-8d67-66b147fe60c7	4	44.812419	20.470665	\N	3.4480439426690204	2026-11-27 17:20:55.428+00
1021	19eadd6b-0096-4a67-8d67-66b147fe60c7	5	44.813381	20.472126	\N	3.4480439426690204	2026-11-27 17:22:24.285+00
1022	19eadd6b-0096-4a67-8d67-66b147fe60c7	6	44.804106	20.480281	\N	3.4480439426690204	2026-11-27 17:23:53.142+00
1023	19eadd6b-0096-4a67-8d67-66b147fe60c7	7	44.806109	20.473999	\N	3.4480439426690204	2026-11-27 17:25:22+00
1024	19eadd6b-0096-4a67-8d67-66b147fe60c7	8	44.806705	20.472279	\N	3.4480439426690204	2026-11-27 17:26:50.857+00
1025	19eadd6b-0096-4a67-8d67-66b147fe60c7	9	44.807159	20.471621	\N	3.4480439426690204	2026-11-27 17:28:19.714+00
1026	19eadd6b-0096-4a67-8d67-66b147fe60c7	10	44.808357	20.469616	\N	3.4480439426690204	2026-11-27 17:29:48.571+00
1027	19eadd6b-0096-4a67-8d67-66b147fe60c7	11	44.807043	20.471501	\N	3.4480439426690204	2026-11-27 17:31:17.428+00
1028	19eadd6b-0096-4a67-8d67-66b147fe60c7	12	44.803444	20.467203	\N	3.4480439426690204	2026-11-27 17:32:46.285+00
1029	19eadd6b-0096-4a67-8d67-66b147fe60c7	13	44.803012	20.466567	\N	3.4480439426690204	2026-11-27 17:34:15.142+00
1030	19eadd6b-0096-4a67-8d67-66b147fe60c7	14	44.807846	20.456934	\N	3.4480439426690204	2026-11-27 17:35:44+00
1031	19eadd6b-0096-4a67-8d67-66b147fe60c7	15	44.809476	20.456258	\N	3.4480439426690204	2026-11-27 17:37:12.857+00
1032	19eadd6b-0096-4a67-8d67-66b147fe60c7	16	44.813293	20.452487	\N	3.4480439426690204	2026-11-27 17:38:41.714+00
1033	19eadd6b-0096-4a67-8d67-66b147fe60c7	17	44.815615	20.450344	\N	3.4480439426690204	2026-11-27 17:40:10.571+00
1034	19eadd6b-0096-4a67-8d67-66b147fe60c7	18	44.817023	20.449861	\N	3.4480439426690204	2026-11-27 17:41:39.428+00
1035	19eadd6b-0096-4a67-8d67-66b147fe60c7	19	44.819776	20.449781	\N	3.4480439426690204	2026-11-27 17:43:08.285+00
1036	19eadd6b-0096-4a67-8d67-66b147fe60c7	20	44.820945	20.44863	\N	3.4480439426690204	2026-11-27 17:44:37.142+00
1037	19eadd6b-0096-4a67-8d67-66b147fe60c7	21	44.821849	20.447205	\N	3.4480439426690204	2026-11-27 17:46:06+00
1038	19eadd6b-0096-4a67-8d67-66b147fe60c7	22	44.824566	20.446041	\N	3.4480439426690204	2026-11-27 17:47:34.857+00
1039	19eadd6b-0096-4a67-8d67-66b147fe60c7	23	44.825986	20.446457	\N	3.4480439426690204	2026-11-27 17:49:03.714+00
1040	19eadd6b-0096-4a67-8d67-66b147fe60c7	24	44.827762	20.451764	\N	3.4480439426690204	2026-11-27 17:50:32.571+00
1041	19eadd6b-0096-4a67-8d67-66b147fe60c7	25	44.820969	20.464528	\N	3.4480439426690204	2026-11-27 17:52:01.428+00
1042	19eadd6b-0096-4a67-8d67-66b147fe60c7	26	44.819822	20.466041	\N	3.4480439426690204	2026-11-27 17:53:30.285+00
1043	19eadd6b-0096-4a67-8d67-66b147fe60c7	27	44.820048	20.469374	\N	3.4480439426690204	2026-11-27 17:54:59.142+00
1044	19eadd6b-0096-4a67-8d67-66b147fe60c7	28	44.820435	20.466914	\N	3.4480439426690204	2026-11-27 17:56:28+00
1045	19eadd6b-0096-4a67-8d67-66b147fe60c7	29	44.82035	20.465527	\N	3.4480439426690204	2026-11-27 17:57:56.857+00
1046	19eadd6b-0096-4a67-8d67-66b147fe60c7	30	44.818494	20.466871	\N	3.4480439426690204	2026-11-27 17:59:25.714+00
1047	19eadd6b-0096-4a67-8d67-66b147fe60c7	31	44.818605	20.466907	\N	3.4480439426690204	2026-11-27 18:00:54.571+00
1048	19eadd6b-0096-4a67-8d67-66b147fe60c7	32	44.81665	20.466089	\N	3.4480439426690204	2026-11-27 18:02:23.428+00
1049	19eadd6b-0096-4a67-8d67-66b147fe60c7	33	44.816533	20.463262	\N	3.4480439426690204	2026-11-27 18:03:52.285+00
1050	19eadd6b-0096-4a67-8d67-66b147fe60c7	34	44.815727	20.462305	\N	3.4480439426690204	2026-11-27 18:05:21.142+00
1051	19eadd6b-0096-4a67-8d67-66b147fe60c7	35	44.816461	20.460646	\N	3.4480439426690204	2026-11-27 18:06:50+00
1052	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	0	44.816222	20.460295	\N	3.1746740520246837	2026-11-05 07:15:00+00
1053	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	1	44.815557	20.463837	\N	3.1746740520246837	2026-11-05 07:16:45+00
1054	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	2	44.815217	20.465569	\N	3.1746740520246837	2026-11-05 07:18:30+00
1055	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	3	44.813535	20.468815	\N	3.1746740520246837	2026-11-05 07:20:15+00
1056	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	4	44.812419	20.470665	\N	3.1746740520246837	2026-11-05 07:22:00+00
1057	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	5	44.813381	20.472126	\N	3.1746740520246837	2026-11-05 07:23:45+00
1058	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	6	44.804106	20.480281	\N	3.1746740520246837	2026-11-05 07:25:30+00
1059	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	7	44.806109	20.473999	\N	3.1746740520246837	2026-11-05 07:27:15+00
1060	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	8	44.806705	20.472279	\N	3.1746740520246837	2026-11-05 07:29:00+00
1061	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	9	44.807159	20.471621	\N	3.1746740520246837	2026-11-05 07:30:45+00
1062	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	10	44.808357	20.469616	\N	3.1746740520246837	2026-11-05 07:32:30+00
1063	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	11	44.807043	20.471501	\N	3.1746740520246837	2026-11-05 07:34:15+00
1064	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	12	44.803444	20.467203	\N	3.1746740520246837	2026-11-05 07:36:00+00
1065	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	13	44.803012	20.466567	\N	3.1746740520246837	2026-11-05 07:37:45+00
1066	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	14	44.807846	20.456934	\N	3.1746740520246837	2026-11-05 07:39:30+00
1067	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	15	44.809476	20.456258	\N	3.1746740520246837	2026-11-05 07:41:15+00
1068	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	16	44.813436	20.452423	\N	3.1746740520246837	2026-11-05 07:43:00+00
1069	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	17	44.811128	20.454399	\N	3.1746740520246837	2026-11-05 07:44:45+00
1070	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	18	44.81009	20.452615	\N	3.1746740520246837	2026-11-05 07:46:30+00
1071	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	19	44.808364	20.451624	\N	3.1746740520246837	2026-11-05 07:48:15+00
1072	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	20	44.805825	20.451222	\N	3.1746740520246837	2026-11-05 07:50:00+00
1073	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	21	44.804526	20.450445	\N	3.1746740520246837	2026-11-05 07:51:45+00
1074	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	22	44.80356	20.449249	\N	3.1746740520246837	2026-11-05 07:53:30+00
1075	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	23	44.802473	20.447264	\N	3.1746740520246837	2026-11-05 07:55:15+00
1076	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	24	44.801236	20.445738	\N	3.1746740520246837	2026-11-05 07:57:00+00
1077	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	25	44.800003	20.444372	\N	3.1746740520246837	2026-11-05 07:58:45+00
1078	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	26	44.798767	20.443143	\N	3.1746740520246837	2026-11-05 08:00:30+00
1079	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	27	44.797554	20.442802	\N	3.1746740520246837	2026-11-05 08:02:15+00
1080	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	28	44.797877	20.442735	\N	3.1746740520246837	2026-11-05 08:04:00+00
1081	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	29	44.798002	20.442587	\N	3.1746740520246837	2026-11-05 08:05:45+00
1082	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	30	44.79673	20.442867	\N	3.1746740520246837	2026-11-05 08:07:30+00
1083	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	31	44.795339	20.437791	\N	3.1746740520246837	2026-11-05 08:09:15+00
1084	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	32	44.794524	20.433083	\N	3.1746740520246837	2026-11-05 08:11:00+00
1085	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	33	44.793768	20.430684	\N	3.1746740520246837	2026-11-05 08:12:45+00
1086	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	34	44.792874	20.427561	\N	3.1746740520246837	2026-11-05 08:14:30+00
1087	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	35	44.796593	20.426106	\N	3.1746740520246837	2026-11-05 08:16:15+00
1088	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	36	44.801378	20.425187	\N	3.1746740520246837	2026-11-05 08:18:00+00
1089	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	37	44.80186	20.424574	\N	3.1746740520246837	2026-11-05 08:19:45+00
1090	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	38	44.808001	20.413681	\N	3.1746740520246837	2026-11-05 08:21:30+00
1091	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	39	44.806905	20.411388	\N	3.1746740520246837	2026-11-05 08:23:15+00
1092	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	40	44.806679	20.408775	\N	3.1746740520246837	2026-11-05 08:25:00+00
1093	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	41	44.808191	20.404504	\N	3.1746740520246837	2026-11-05 08:26:45+00
1094	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	42	44.809607	20.400796	\N	3.1746740520246837	2026-11-05 08:28:30+00
1095	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	43	44.808825	20.402591	\N	3.1746740520246837	2026-11-05 08:30:15+00
1096	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	44	44.810056	20.400307	\N	3.1746740520246837	2026-11-05 08:32:00+00
1097	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	45	44.821211	20.410588	\N	3.1746740520246837	2026-11-05 08:33:45+00
1098	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	46	44.819899	20.409145	\N	3.1746740520246837	2026-11-05 08:35:30+00
1099	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	47	44.820983	20.40979	\N	3.1746740520246837	2026-11-05 08:37:15+00
1100	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	48	44.821035	20.410422	\N	3.1746740520246837	2026-11-05 08:39:00+00
1101	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	49	44.823883	20.412706	\N	3.1746740520246837	2026-11-05 08:40:45+00
1102	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	50	44.821102	20.410277	\N	3.1746740520246837	2026-11-05 08:42:30+00
1103	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	51	44.824034	20.413236	\N	3.1746740520246837	2026-11-05 08:44:15+00
1104	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	52	44.815524	20.432341	\N	3.1746740520246837	2026-11-05 08:46:00+00
1105	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	53	44.814711	20.434708	\N	3.1746740520246837	2026-11-05 08:47:45+00
1106	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	54	44.817682	20.437198	\N	3.1746740520246837	2026-11-05 08:49:30+00
1107	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	55	44.824953	20.421303	\N	3.1746740520246837	2026-11-05 08:51:15+00
1108	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	56	44.826063	20.42017	\N	3.1746740520246837	2026-11-05 08:53:00+00
1109	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	57	44.828221	20.419657	\N	3.1746740520246837	2026-11-05 08:54:45+00
1110	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	58	44.827383	20.412002	\N	3.1746740520246837	2026-11-05 08:56:30+00
1111	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	59	44.82414	20.41304	\N	3.1746740520246837	2026-11-05 08:58:15+00
1112	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	60	44.8256	20.412857	\N	3.1746740520246837	2026-11-05 09:00:00+00
1113	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	61	44.833459	20.41013	\N	3.1746740520246837	2026-11-05 09:01:45+00
1114	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	62	44.834286	20.417635	\N	3.1746740520246837	2026-11-05 09:03:30+00
1115	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	63	44.835682	20.4176	\N	3.1746740520246837	2026-11-05 09:05:15+00
1116	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	64	44.834346	20.418196	\N	3.1746740520246837	2026-11-05 09:07:00+00
1117	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	65	44.835677	20.41756	\N	3.1746740520246837	2026-11-05 09:08:45+00
1118	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	66	44.834272	20.418211	\N	3.1746740520246837	2026-11-05 09:10:30+00
1119	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	67	44.836566	20.417858	\N	3.1746740520246837	2026-11-05 09:12:15+00
1120	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	68	44.838307	20.416408	\N	3.1746740520246837	2026-11-05 09:14:00+00
1121	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	69	44.840269	20.415371	\N	3.1746740520246837	2026-11-05 09:15:45+00
1122	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	70	44.841387	20.415954	\N	3.1746740520246837	2026-11-05 09:17:30+00
1123	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	71	44.84052	20.414571	\N	3.1746740520246837	2026-11-05 09:19:15+00
1124	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	72	44.843539	20.412106	\N	3.1746740520246837	2026-11-05 09:21:00+00
1125	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	73	44.845626	20.409955	\N	3.1746740520246837	2026-11-05 09:22:45+00
1126	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	74	44.842172	20.405284	\N	3.1746740520246837	2026-11-05 09:24:30+00
1127	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	75	44.839227	20.408255	\N	3.1746740520246837	2026-11-05 09:26:15+00
1128	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	76	44.838708	20.411763	\N	3.1746740520246837	2026-11-05 09:28:00+00
1129	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	77	44.836368	20.410077	\N	3.1746740520246837	2026-11-05 09:29:45+00
1130	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	78	44.83525	20.409387	\N	3.1746740520246837	2026-11-05 09:31:30+00
1131	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	79	44.825384	20.41268	\N	3.1746740520246837	2026-11-05 09:33:15+00
1132	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	80	44.824947	20.411565	\N	3.1746740520246837	2026-11-05 09:35:00+00
1133	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	81	44.826045	20.408965	\N	3.1746740520246837	2026-11-05 09:36:45+00
1134	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	82	44.817901	20.401429	\N	3.1746740520246837	2026-11-05 09:38:30+00
1135	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	83	44.817958	20.40148	\N	3.1746740520246837	2026-11-05 09:40:15+00
1136	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	84	44.816154	20.405466	\N	3.1746740520246837	2026-11-05 09:42:00+00
1137	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	85	44.813219	20.403144	\N	3.1746740520246837	2026-11-05 09:43:45+00
1138	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	86	44.815754	20.396749	\N	3.1746740520246837	2026-11-05 09:45:30+00
1139	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	87	44.815683	20.396483	\N	3.1746740520246837	2026-11-05 09:47:15+00
1140	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	88	44.814458	20.39918	\N	3.1746740520246837	2026-11-05 09:49:00+00
1141	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	89	44.815824	20.396578	\N	3.1746740520246837	2026-11-05 09:50:45+00
1142	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	90	44.815683	20.396483	\N	3.1746740520246837	2026-11-05 09:52:30+00
1143	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	91	44.814458	20.39918	\N	3.1746740520246837	2026-11-05 09:54:15+00
1144	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	92	44.815824	20.396578	\N	3.1746740520246837	2026-11-05 09:56:00+00
1145	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	93	44.816168	20.394711	\N	3.1746740520246837	2026-11-05 09:57:45+00
1146	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	94	44.814199	20.393073	\N	3.1746740520246837	2026-11-05 09:59:30+00
1147	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	95	44.813016	20.391223	\N	3.1746740520246837	2026-11-05 10:01:15+00
1148	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	96	44.812211	20.388931	\N	3.1746740520246837	2026-11-05 10:03:00+00
1149	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	97	44.811862	20.386752	\N	3.1746740520246837	2026-11-05 10:04:45+00
1150	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	98	44.811422	20.384687	\N	3.1746740520246837	2026-11-05 10:06:30+00
1151	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	99	44.810503	20.382515	\N	3.1746740520246837	2026-11-05 10:08:15+00
1152	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	100	44.807806	20.376407	\N	3.1746740520246837	2026-11-05 10:10:00+00
1153	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	101	44.805588	20.378183	\N	3.1746740520246837	2026-11-05 10:11:45+00
1154	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	102	44.807806	20.376407	\N	3.1746740520246837	2026-11-05 10:13:30+00
1155	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	103	44.804344	20.379104	\N	3.1746740520246837	2026-11-05 10:15:15+00
1156	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	104	44.806438	20.381443	\N	3.1746740520246837	2026-11-05 10:17:00+00
1157	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	105	44.806319	20.380261	\N	3.1746740520246837	2026-11-05 10:18:45+00
1158	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	106	44.808068	20.384395	\N	3.1746740520246837	2026-11-05 10:20:30+00
1159	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	107	44.805272	20.386677	\N	3.1746740520246837	2026-11-05 10:22:15+00
1160	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	108	44.806324	20.384879	\N	3.1746740520246837	2026-11-05 10:24:00+00
1161	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	109	44.805485	20.382811	\N	3.1746740520246837	2026-11-05 10:25:45+00
1162	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	110	44.806157	20.384466	\N	3.1746740520246837	2026-11-05 10:27:30+00
1163	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	111	44.810334	20.382739	\N	3.1746740520246837	2026-11-05 10:29:15+00
1164	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	112	44.811622	20.385773	\N	3.1746740520246837	2026-11-05 10:31:00+00
1165	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	113	44.812227	20.38941	\N	3.1746740520246837	2026-11-05 10:32:45+00
1166	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	114	44.813103	20.391621	\N	3.1746740520246837	2026-11-05 10:34:30+00
1167	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	115	44.811772	20.393704	\N	3.1746740520246837	2026-11-05 10:36:15+00
1168	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	116	44.811772	20.393704	\N	3.1746740520246837	2026-11-05 10:38:00+00
1169	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	117	44.812664	20.392131	\N	3.1746740520246837	2026-11-05 10:39:45+00
1170	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	118	44.814147	20.393196	\N	3.1746740520246837	2026-11-05 10:41:30+00
1171	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	119	44.815352	20.394348	\N	3.1746740520246837	2026-11-05 10:43:15+00
1172	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	120	44.816656	20.395139	\N	3.1746740520246837	2026-11-05 10:45:00+00
1173	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	121	44.818537	20.395642	\N	3.1746740520246837	2026-11-05 10:46:45+00
1174	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	122	44.805649	20.424948	\N	3.1746740520246837	2026-11-05 10:48:30+00
1175	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	123	44.806733	20.423113	\N	3.1746740520246837	2026-11-05 10:50:15+00
1176	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	124	44.805826	20.426006	\N	3.1746740520246837	2026-11-05 10:52:00+00
1177	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	125	44.807443	20.427613	\N	3.1746740520246837	2026-11-05 10:53:45+00
1178	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	126	44.805373	20.426082	\N	3.1746740520246837	2026-11-05 10:55:30+00
1179	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	127	44.814816	20.434807	\N	3.1746740520246837	2026-11-05 10:57:15+00
1180	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	128	44.813423	20.433386	\N	3.1746740520246837	2026-11-05 10:59:00+00
1181	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	129	44.814421	20.433397	\N	3.1746740520246837	2026-11-05 11:00:45+00
1182	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	130	44.815244	20.432074	\N	3.1746740520246837	2026-11-05 11:02:30+00
1183	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	131	44.81472	20.435219	\N	3.1746740520246837	2026-11-05 11:04:15+00
1184	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	132	44.814401	20.437745	\N	3.1746740520246837	2026-11-05 11:06:00+00
1185	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	133	44.814508	20.439823	\N	3.1746740520246837	2026-11-05 11:07:45+00
1186	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	134	44.814498	20.443185	\N	3.1746740520246837	2026-11-05 11:09:30+00
1187	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	135	44.814922	20.4513	\N	3.1746740520246837	2026-11-05 11:11:15+00
1188	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	136	44.814284	20.45338	\N	3.1746740520246837	2026-11-05 11:13:00+00
1189	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	137	44.813011	20.45494	\N	3.1746740520246837	2026-11-05 11:14:45+00
1190	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	138	44.813293	20.452487	\N	3.1746740520246837	2026-11-05 11:16:30+00
1191	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	139	44.815615	20.450344	\N	3.1746740520246837	2026-11-05 11:18:15+00
1192	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	140	44.817023	20.449861	\N	3.1746740520246837	2026-11-05 11:20:00+00
1193	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	141	44.819776	20.449781	\N	3.1746740520246837	2026-11-05 11:21:45+00
1194	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	142	44.820945	20.44863	\N	3.1746740520246837	2026-11-05 11:23:30+00
1195	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	143	44.821849	20.447205	\N	3.1746740520246837	2026-11-05 11:25:15+00
1196	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	144	44.824566	20.446041	\N	3.1746740520246837	2026-11-05 11:27:00+00
1197	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	145	44.826654	20.447299	\N	3.1746740520246837	2026-11-05 11:28:45+00
1198	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	146	44.827738	20.451375	\N	3.1746740520246837	2026-11-05 11:30:30+00
1199	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	147	44.820456	20.465363	\N	3.1746740520246837	2026-11-05 11:32:15+00
1200	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	148	44.818914	20.466593	\N	3.1746740520246837	2026-11-05 11:34:00+00
1201	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	149	44.816998	20.468672	\N	3.1746740520246837	2026-11-05 11:35:45+00
1202	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	150	44.816532	20.463463	\N	3.1746740520246837	2026-11-05 11:37:30+00
1203	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	151	44.815727	20.462305	\N	3.1746740520246837	2026-11-05 11:39:15+00
1204	8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	152	44.816461	20.460646	\N	3.1746740520246837	2026-11-05 11:41:00+00
1205	5072e71e-bf03-4218-80fb-670c7ae84ba4	0	44.816222	20.460295	\N	3.2466627768507306	2026-11-23 08:15:00+00
1206	5072e71e-bf03-4218-80fb-670c7ae84ba4	1	44.815557	20.463837	\N	3.2466627768507306	2026-11-23 08:16:32.139+00
1207	5072e71e-bf03-4218-80fb-670c7ae84ba4	2	44.815217	20.465569	\N	3.2466627768507306	2026-11-23 08:18:04.278+00
1208	5072e71e-bf03-4218-80fb-670c7ae84ba4	3	44.813535	20.468815	\N	3.2466627768507306	2026-11-23 08:19:36.417+00
1209	5072e71e-bf03-4218-80fb-670c7ae84ba4	4	44.812419	20.470665	\N	3.2466627768507306	2026-11-23 08:21:08.556+00
1210	5072e71e-bf03-4218-80fb-670c7ae84ba4	5	44.813381	20.472126	\N	3.2466627768507306	2026-11-23 08:22:40.696+00
1211	5072e71e-bf03-4218-80fb-670c7ae84ba4	6	44.805901	20.478746	\N	3.2466627768507306	2026-11-23 08:24:12.835+00
1212	5072e71e-bf03-4218-80fb-670c7ae84ba4	7	44.805888	20.478725	\N	3.2466627768507306	2026-11-23 08:25:44.974+00
1213	5072e71e-bf03-4218-80fb-670c7ae84ba4	8	44.804011	20.48034	\N	3.2466627768507306	2026-11-23 08:27:17.113+00
1214	5072e71e-bf03-4218-80fb-670c7ae84ba4	9	44.806109	20.473999	\N	3.2466627768507306	2026-11-23 08:28:49.253+00
1215	5072e71e-bf03-4218-80fb-670c7ae84ba4	10	44.806705	20.472279	\N	3.2466627768507306	2026-11-23 08:30:21.392+00
1216	5072e71e-bf03-4218-80fb-670c7ae84ba4	11	44.807159	20.471621	\N	3.2466627768507306	2026-11-23 08:31:53.531+00
1217	5072e71e-bf03-4218-80fb-670c7ae84ba4	12	44.808357	20.469616	\N	3.2466627768507306	2026-11-23 08:33:25.67+00
1218	5072e71e-bf03-4218-80fb-670c7ae84ba4	13	44.807043	20.471501	\N	3.2466627768507306	2026-11-23 08:34:57.81+00
1219	5072e71e-bf03-4218-80fb-670c7ae84ba4	14	44.803444	20.467203	\N	3.2466627768507306	2026-11-23 08:36:29.949+00
1220	5072e71e-bf03-4218-80fb-670c7ae84ba4	15	44.803012	20.466567	\N	3.2466627768507306	2026-11-23 08:38:02.088+00
1221	5072e71e-bf03-4218-80fb-670c7ae84ba4	16	44.807846	20.456934	\N	3.2466627768507306	2026-11-23 08:39:34.227+00
1222	5072e71e-bf03-4218-80fb-670c7ae84ba4	17	44.809476	20.456258	\N	3.2466627768507306	2026-11-23 08:41:06.367+00
1223	5072e71e-bf03-4218-80fb-670c7ae84ba4	18	44.813436	20.452423	\N	3.2466627768507306	2026-11-23 08:42:38.506+00
1224	5072e71e-bf03-4218-80fb-670c7ae84ba4	19	44.811128	20.454399	\N	3.2466627768507306	2026-11-23 08:44:10.645+00
1225	5072e71e-bf03-4218-80fb-670c7ae84ba4	20	44.81009	20.452615	\N	3.2466627768507306	2026-11-23 08:45:42.784+00
1226	5072e71e-bf03-4218-80fb-670c7ae84ba4	21	44.808364	20.451624	\N	3.2466627768507306	2026-11-23 08:47:14.924+00
1227	5072e71e-bf03-4218-80fb-670c7ae84ba4	22	44.805825	20.451222	\N	3.2466627768507306	2026-11-23 08:48:47.063+00
1228	5072e71e-bf03-4218-80fb-670c7ae84ba4	23	44.804526	20.450445	\N	3.2466627768507306	2026-11-23 08:50:19.202+00
1229	5072e71e-bf03-4218-80fb-670c7ae84ba4	24	44.80356	20.449249	\N	3.2466627768507306	2026-11-23 08:51:51.341+00
1230	5072e71e-bf03-4218-80fb-670c7ae84ba4	25	44.802473	20.447264	\N	3.2466627768507306	2026-11-23 08:53:23.481+00
1231	5072e71e-bf03-4218-80fb-670c7ae84ba4	26	44.801236	20.445738	\N	3.2466627768507306	2026-11-23 08:54:55.62+00
1232	5072e71e-bf03-4218-80fb-670c7ae84ba4	27	44.800003	20.444372	\N	3.2466627768507306	2026-11-23 08:56:27.759+00
1233	5072e71e-bf03-4218-80fb-670c7ae84ba4	28	44.798767	20.443143	\N	3.2466627768507306	2026-11-23 08:57:59.898+00
1234	5072e71e-bf03-4218-80fb-670c7ae84ba4	29	44.797554	20.442802	\N	3.2466627768507306	2026-11-23 08:59:32.037+00
1235	5072e71e-bf03-4218-80fb-670c7ae84ba4	30	44.797877	20.442735	\N	3.2466627768507306	2026-11-23 09:01:04.177+00
1236	5072e71e-bf03-4218-80fb-670c7ae84ba4	31	44.798002	20.442587	\N	3.2466627768507306	2026-11-23 09:02:36.316+00
1237	5072e71e-bf03-4218-80fb-670c7ae84ba4	32	44.79673	20.442867	\N	3.2466627768507306	2026-11-23 09:04:08.455+00
1238	5072e71e-bf03-4218-80fb-670c7ae84ba4	33	44.795339	20.437791	\N	3.2466627768507306	2026-11-23 09:05:40.594+00
1239	5072e71e-bf03-4218-80fb-670c7ae84ba4	34	44.794524	20.433083	\N	3.2466627768507306	2026-11-23 09:07:12.734+00
1240	5072e71e-bf03-4218-80fb-670c7ae84ba4	35	44.793768	20.430684	\N	3.2466627768507306	2026-11-23 09:08:44.873+00
1241	5072e71e-bf03-4218-80fb-670c7ae84ba4	36	44.7929	20.427658	\N	3.2466627768507306	2026-11-23 09:10:17.012+00
1242	5072e71e-bf03-4218-80fb-670c7ae84ba4	37	44.796593	20.426106	\N	3.2466627768507306	2026-11-23 09:11:49.151+00
1243	5072e71e-bf03-4218-80fb-670c7ae84ba4	38	44.801378	20.425187	\N	3.2466627768507306	2026-11-23 09:13:21.291+00
1244	5072e71e-bf03-4218-80fb-670c7ae84ba4	39	44.80186	20.424574	\N	3.2466627768507306	2026-11-23 09:14:53.43+00
1245	5072e71e-bf03-4218-80fb-670c7ae84ba4	40	44.803156	20.423152	\N	3.2466627768507306	2026-11-23 09:16:25.569+00
1246	5072e71e-bf03-4218-80fb-670c7ae84ba4	41	44.806932	20.415712	\N	3.2466627768507306	2026-11-23 09:17:57.708+00
1247	5072e71e-bf03-4218-80fb-670c7ae84ba4	42	44.810981	20.407401	\N	3.2466627768507306	2026-11-23 09:19:29.848+00
1248	5072e71e-bf03-4218-80fb-670c7ae84ba4	43	44.812869	20.40303	\N	3.2466627768507306	2026-11-23 09:21:01.987+00
1249	5072e71e-bf03-4218-80fb-670c7ae84ba4	44	44.821211	20.410588	\N	3.2466627768507306	2026-11-23 09:22:34.126+00
1250	5072e71e-bf03-4218-80fb-670c7ae84ba4	45	44.819899	20.409145	\N	3.2466627768507306	2026-11-23 09:24:06.265+00
1251	5072e71e-bf03-4218-80fb-670c7ae84ba4	46	44.820983	20.40979	\N	3.2466627768507306	2026-11-23 09:25:38.405+00
1252	5072e71e-bf03-4218-80fb-670c7ae84ba4	47	44.824034	20.413236	\N	3.2466627768507306	2026-11-23 09:27:10.544+00
1253	5072e71e-bf03-4218-80fb-670c7ae84ba4	48	44.817499	20.427978	\N	3.2466627768507306	2026-11-23 09:28:42.683+00
1254	5072e71e-bf03-4218-80fb-670c7ae84ba4	49	44.815298	20.433277	\N	3.2466627768507306	2026-11-23 09:30:14.822+00
1255	5072e71e-bf03-4218-80fb-670c7ae84ba4	50	44.81472	20.435219	\N	3.2466627768507306	2026-11-23 09:31:46.962+00
1256	5072e71e-bf03-4218-80fb-670c7ae84ba4	51	44.814397	20.438048	\N	3.2466627768507306	2026-11-23 09:33:19.101+00
1257	5072e71e-bf03-4218-80fb-670c7ae84ba4	52	44.814508	20.439823	\N	3.2466627768507306	2026-11-23 09:34:51.24+00
1258	5072e71e-bf03-4218-80fb-670c7ae84ba4	53	44.814666	20.442975	\N	3.2466627768507306	2026-11-23 09:36:23.379+00
1259	5072e71e-bf03-4218-80fb-670c7ae84ba4	54	44.814922	20.4513	\N	3.2466627768507306	2026-11-23 09:37:55.518+00
1260	5072e71e-bf03-4218-80fb-670c7ae84ba4	55	44.814284	20.45338	\N	3.2466627768507306	2026-11-23 09:39:27.658+00
1261	5072e71e-bf03-4218-80fb-670c7ae84ba4	56	44.813505	20.453328	\N	3.2466627768507306	2026-11-23 09:40:59.797+00
1262	5072e71e-bf03-4218-80fb-670c7ae84ba4	57	44.813703	20.450327	\N	3.2466627768507306	2026-11-23 09:42:31.936+00
1263	5072e71e-bf03-4218-80fb-670c7ae84ba4	58	44.814731	20.451286	\N	3.2466627768507306	2026-11-23 09:44:04.075+00
1264	5072e71e-bf03-4218-80fb-670c7ae84ba4	59	44.814284	20.45338	\N	3.2466627768507306	2026-11-23 09:45:36.215+00
1265	5072e71e-bf03-4218-80fb-670c7ae84ba4	60	44.813309	20.454646	\N	3.2466627768507306	2026-11-23 09:47:08.354+00
1266	5072e71e-bf03-4218-80fb-670c7ae84ba4	61	44.811334	20.456516	\N	3.2466627768507306	2026-11-23 09:48:40.493+00
1267	5072e71e-bf03-4218-80fb-670c7ae84ba4	62	44.813293	20.452487	\N	3.2466627768507306	2026-11-23 09:50:12.632+00
1268	5072e71e-bf03-4218-80fb-670c7ae84ba4	63	44.815615	20.450344	\N	3.2466627768507306	2026-11-23 09:51:44.772+00
1269	5072e71e-bf03-4218-80fb-670c7ae84ba4	64	44.817023	20.449861	\N	3.2466627768507306	2026-11-23 09:53:16.911+00
1270	5072e71e-bf03-4218-80fb-670c7ae84ba4	65	44.819776	20.449781	\N	3.2466627768507306	2026-11-23 09:54:49.05+00
1271	5072e71e-bf03-4218-80fb-670c7ae84ba4	66	44.820945	20.44863	\N	3.2466627768507306	2026-11-23 09:56:21.189+00
1272	5072e71e-bf03-4218-80fb-670c7ae84ba4	67	44.821849	20.447205	\N	3.2466627768507306	2026-11-23 09:57:53.329+00
1273	5072e71e-bf03-4218-80fb-670c7ae84ba4	68	44.824289	20.446088	\N	3.2466627768507306	2026-11-23 09:59:25.468+00
1274	5072e71e-bf03-4218-80fb-670c7ae84ba4	69	44.825986	20.446457	\N	3.2466627768507306	2026-11-23 10:00:57.607+00
1275	5072e71e-bf03-4218-80fb-670c7ae84ba4	70	44.826953	20.448089	\N	3.2466627768507306	2026-11-23 10:02:29.746+00
1276	5072e71e-bf03-4218-80fb-670c7ae84ba4	71	44.827762	20.451764	\N	3.2466627768507306	2026-11-23 10:04:01.886+00
1277	5072e71e-bf03-4218-80fb-670c7ae84ba4	72	44.823758	20.459467	\N	3.2466627768507306	2026-11-23 10:05:34.025+00
1278	5072e71e-bf03-4218-80fb-670c7ae84ba4	73	44.820456	20.465363	\N	3.2466627768507306	2026-11-23 10:07:06.164+00
1279	5072e71e-bf03-4218-80fb-670c7ae84ba4	74	44.818494	20.466871	\N	3.2466627768507306	2026-11-23 10:08:38.303+00
1280	5072e71e-bf03-4218-80fb-670c7ae84ba4	75	44.818605	20.466907	\N	3.2466627768507306	2026-11-23 10:10:10.443+00
1281	5072e71e-bf03-4218-80fb-670c7ae84ba4	76	44.81665	20.466089	\N	3.2466627768507306	2026-11-23 10:11:42.582+00
1282	5072e71e-bf03-4218-80fb-670c7ae84ba4	77	44.816533	20.463262	\N	3.2466627768507306	2026-11-23 10:13:14.721+00
1283	5072e71e-bf03-4218-80fb-670c7ae84ba4	78	44.815727	20.462305	\N	3.2466627768507306	2026-11-23 10:14:46.86+00
1284	5072e71e-bf03-4218-80fb-670c7ae84ba4	79	44.816461	20.460646	\N	3.2466627768507306	2026-11-23 10:16:19+00
1285	cd43cb9c-d486-443a-9576-22a780e03ef6	0	44.816222	20.460295	\N	3.760697460295645	2026-12-01 06:15:00+00
1286	cd43cb9c-d486-443a-9576-22a780e03ef6	1	44.815557	20.463837	\N	3.760697460295645	2026-12-01 06:16:23.428+00
1287	cd43cb9c-d486-443a-9576-22a780e03ef6	2	44.815217	20.465569	\N	3.760697460295645	2026-12-01 06:17:46.857+00
1288	cd43cb9c-d486-443a-9576-22a780e03ef6	3	44.813535	20.468815	\N	3.760697460295645	2026-12-01 06:19:10.285+00
1289	cd43cb9c-d486-443a-9576-22a780e03ef6	4	44.812419	20.470665	\N	3.760697460295645	2026-12-01 06:20:33.714+00
1290	cd43cb9c-d486-443a-9576-22a780e03ef6	5	44.813381	20.472126	\N	3.760697460295645	2026-12-01 06:21:57.142+00
1291	cd43cb9c-d486-443a-9576-22a780e03ef6	6	44.804106	20.480281	\N	3.760697460295645	2026-12-01 06:23:20.571+00
1292	cd43cb9c-d486-443a-9576-22a780e03ef6	7	44.806109	20.473999	\N	3.760697460295645	2026-12-01 06:24:44+00
1293	cd43cb9c-d486-443a-9576-22a780e03ef6	8	44.806705	20.472279	\N	3.760697460295645	2026-12-01 06:26:07.428+00
1294	cd43cb9c-d486-443a-9576-22a780e03ef6	9	44.807159	20.471621	\N	3.760697460295645	2026-12-01 06:27:30.857+00
1295	cd43cb9c-d486-443a-9576-22a780e03ef6	10	44.808357	20.469616	\N	3.760697460295645	2026-12-01 06:28:54.285+00
1296	cd43cb9c-d486-443a-9576-22a780e03ef6	11	44.807043	20.471501	\N	3.760697460295645	2026-12-01 06:30:17.714+00
1297	cd43cb9c-d486-443a-9576-22a780e03ef6	12	44.803444	20.467203	\N	3.760697460295645	2026-12-01 06:31:41.142+00
1298	cd43cb9c-d486-443a-9576-22a780e03ef6	13	44.803012	20.466567	\N	3.760697460295645	2026-12-01 06:33:04.571+00
1299	cd43cb9c-d486-443a-9576-22a780e03ef6	14	44.80413	20.463047	\N	3.760697460295645	2026-12-01 06:34:28+00
1300	0501219d-7750-4905-ab3c-1751dc8e9fc1	0	44.816222	20.460295	\N	3.5970323633617745	2026-10-26 07:15:00+00
1301	0501219d-7750-4905-ab3c-1751dc8e9fc1	1	44.815557	20.463837	\N	3.5970323633617745	2026-10-26 07:16:32.671+00
1302	0501219d-7750-4905-ab3c-1751dc8e9fc1	2	44.815217	20.465569	\N	3.5970323633617745	2026-10-26 07:18:05.342+00
1303	0501219d-7750-4905-ab3c-1751dc8e9fc1	3	44.813535	20.468815	\N	3.5970323633617745	2026-10-26 07:19:38.013+00
1304	0501219d-7750-4905-ab3c-1751dc8e9fc1	4	44.812419	20.470665	\N	3.5970323633617745	2026-10-26 07:21:10.684+00
1305	0501219d-7750-4905-ab3c-1751dc8e9fc1	5	44.813381	20.472126	\N	3.5970323633617745	2026-10-26 07:22:43.355+00
1306	0501219d-7750-4905-ab3c-1751dc8e9fc1	6	44.804106	20.480281	\N	3.5970323633617745	2026-10-26 07:24:16.026+00
1307	0501219d-7750-4905-ab3c-1751dc8e9fc1	7	44.806109	20.473999	\N	3.5970323633617745	2026-10-26 07:25:48.697+00
1308	0501219d-7750-4905-ab3c-1751dc8e9fc1	8	44.806705	20.472279	\N	3.5970323633617745	2026-10-26 07:27:21.368+00
1309	0501219d-7750-4905-ab3c-1751dc8e9fc1	9	44.807159	20.471621	\N	3.5970323633617745	2026-10-26 07:28:54.039+00
1310	0501219d-7750-4905-ab3c-1751dc8e9fc1	10	44.808357	20.469616	\N	3.5970323633617745	2026-10-26 07:30:26.71+00
1311	0501219d-7750-4905-ab3c-1751dc8e9fc1	11	44.807043	20.471501	\N	3.5970323633617745	2026-10-26 07:31:59.381+00
1312	0501219d-7750-4905-ab3c-1751dc8e9fc1	12	44.803444	20.467203	\N	3.5970323633617745	2026-10-26 07:33:32.052+00
1313	0501219d-7750-4905-ab3c-1751dc8e9fc1	13	44.803012	20.466567	\N	3.5970323633617745	2026-10-26 07:35:04.723+00
1314	0501219d-7750-4905-ab3c-1751dc8e9fc1	14	44.807846	20.456934	\N	3.5970323633617745	2026-10-26 07:36:37.394+00
1315	0501219d-7750-4905-ab3c-1751dc8e9fc1	15	44.809476	20.456258	\N	3.5970323633617745	2026-10-26 07:38:10.065+00
1316	0501219d-7750-4905-ab3c-1751dc8e9fc1	16	44.813436	20.452423	\N	3.5970323633617745	2026-10-26 07:39:42.736+00
1317	0501219d-7750-4905-ab3c-1751dc8e9fc1	17	44.811128	20.454399	\N	3.5970323633617745	2026-10-26 07:41:15.407+00
1318	0501219d-7750-4905-ab3c-1751dc8e9fc1	18	44.81009	20.452615	\N	3.5970323633617745	2026-10-26 07:42:48.078+00
1319	0501219d-7750-4905-ab3c-1751dc8e9fc1	19	44.808364	20.451624	\N	3.5970323633617745	2026-10-26 07:44:20.75+00
1320	0501219d-7750-4905-ab3c-1751dc8e9fc1	20	44.805825	20.451222	\N	3.5970323633617745	2026-10-26 07:45:53.421+00
1321	0501219d-7750-4905-ab3c-1751dc8e9fc1	21	44.804526	20.450445	\N	3.5970323633617745	2026-10-26 07:47:26.092+00
1322	0501219d-7750-4905-ab3c-1751dc8e9fc1	22	44.80356	20.449249	\N	3.5970323633617745	2026-10-26 07:48:58.763+00
1323	0501219d-7750-4905-ab3c-1751dc8e9fc1	23	44.802473	20.447264	\N	3.5970323633617745	2026-10-26 07:50:31.434+00
1324	0501219d-7750-4905-ab3c-1751dc8e9fc1	24	44.801236	20.445738	\N	3.5970323633617745	2026-10-26 07:52:04.105+00
1325	0501219d-7750-4905-ab3c-1751dc8e9fc1	25	44.800003	20.444372	\N	3.5970323633617745	2026-10-26 07:53:36.776+00
1326	0501219d-7750-4905-ab3c-1751dc8e9fc1	26	44.798767	20.443143	\N	3.5970323633617745	2026-10-26 07:55:09.447+00
1327	0501219d-7750-4905-ab3c-1751dc8e9fc1	27	44.797554	20.442802	\N	3.5970323633617745	2026-10-26 07:56:42.118+00
1328	0501219d-7750-4905-ab3c-1751dc8e9fc1	28	44.797877	20.442735	\N	3.5970323633617745	2026-10-26 07:58:14.789+00
1329	0501219d-7750-4905-ab3c-1751dc8e9fc1	29	44.798002	20.442587	\N	3.5970323633617745	2026-10-26 07:59:47.46+00
1330	0501219d-7750-4905-ab3c-1751dc8e9fc1	30	44.79673	20.442867	\N	3.5970323633617745	2026-10-26 08:01:20.131+00
1331	0501219d-7750-4905-ab3c-1751dc8e9fc1	31	44.795339	20.437791	\N	3.5970323633617745	2026-10-26 08:02:52.802+00
1332	0501219d-7750-4905-ab3c-1751dc8e9fc1	32	44.794524	20.433083	\N	3.5970323633617745	2026-10-26 08:04:25.473+00
1333	0501219d-7750-4905-ab3c-1751dc8e9fc1	33	44.793768	20.430684	\N	3.5970323633617745	2026-10-26 08:05:58.144+00
1334	0501219d-7750-4905-ab3c-1751dc8e9fc1	34	44.792874	20.427561	\N	3.5970323633617745	2026-10-26 08:07:30.815+00
1335	0501219d-7750-4905-ab3c-1751dc8e9fc1	35	44.796593	20.426106	\N	3.5970323633617745	2026-10-26 08:09:03.486+00
1336	0501219d-7750-4905-ab3c-1751dc8e9fc1	36	44.801378	20.425187	\N	3.5970323633617745	2026-10-26 08:10:36.157+00
1337	0501219d-7750-4905-ab3c-1751dc8e9fc1	37	44.80186	20.424574	\N	3.5970323633617745	2026-10-26 08:12:08.828+00
1338	0501219d-7750-4905-ab3c-1751dc8e9fc1	38	44.808001	20.413681	\N	3.5970323633617745	2026-10-26 08:13:41.5+00
1339	0501219d-7750-4905-ab3c-1751dc8e9fc1	39	44.806905	20.411388	\N	3.5970323633617745	2026-10-26 08:15:14.171+00
1340	0501219d-7750-4905-ab3c-1751dc8e9fc1	40	44.806679	20.408775	\N	3.5970323633617745	2026-10-26 08:16:46.842+00
1341	0501219d-7750-4905-ab3c-1751dc8e9fc1	41	44.808191	20.404504	\N	3.5970323633617745	2026-10-26 08:18:19.513+00
1342	0501219d-7750-4905-ab3c-1751dc8e9fc1	42	44.809607	20.400796	\N	3.5970323633617745	2026-10-26 08:19:52.184+00
1343	0501219d-7750-4905-ab3c-1751dc8e9fc1	43	44.808825	20.402591	\N	3.5970323633617745	2026-10-26 08:21:24.855+00
1344	0501219d-7750-4905-ab3c-1751dc8e9fc1	44	44.810056	20.400307	\N	3.5970323633617745	2026-10-26 08:22:57.526+00
1345	0501219d-7750-4905-ab3c-1751dc8e9fc1	45	44.821211	20.410588	\N	3.5970323633617745	2026-10-26 08:24:30.197+00
1346	0501219d-7750-4905-ab3c-1751dc8e9fc1	46	44.819899	20.409145	\N	3.5970323633617745	2026-10-26 08:26:02.868+00
1347	0501219d-7750-4905-ab3c-1751dc8e9fc1	47	44.820983	20.40979	\N	3.5970323633617745	2026-10-26 08:27:35.539+00
1348	0501219d-7750-4905-ab3c-1751dc8e9fc1	48	44.821035	20.410422	\N	3.5970323633617745	2026-10-26 08:29:08.21+00
1349	0501219d-7750-4905-ab3c-1751dc8e9fc1	49	44.823883	20.412706	\N	3.5970323633617745	2026-10-26 08:30:40.881+00
1350	0501219d-7750-4905-ab3c-1751dc8e9fc1	50	44.821102	20.410277	\N	3.5970323633617745	2026-10-26 08:32:13.552+00
1351	0501219d-7750-4905-ab3c-1751dc8e9fc1	51	44.824034	20.413236	\N	3.5970323633617745	2026-10-26 08:33:46.223+00
1352	0501219d-7750-4905-ab3c-1751dc8e9fc1	52	44.815524	20.432341	\N	3.5970323633617745	2026-10-26 08:35:18.894+00
1353	0501219d-7750-4905-ab3c-1751dc8e9fc1	53	44.814711	20.434708	\N	3.5970323633617745	2026-10-26 08:36:51.565+00
1354	0501219d-7750-4905-ab3c-1751dc8e9fc1	54	44.817682	20.437198	\N	3.5970323633617745	2026-10-26 08:38:24.236+00
1355	0501219d-7750-4905-ab3c-1751dc8e9fc1	55	44.824953	20.421303	\N	3.5970323633617745	2026-10-26 08:39:56.907+00
1356	0501219d-7750-4905-ab3c-1751dc8e9fc1	56	44.826063	20.42017	\N	3.5970323633617745	2026-10-26 08:41:29.578+00
1357	0501219d-7750-4905-ab3c-1751dc8e9fc1	57	44.828221	20.419657	\N	3.5970323633617745	2026-10-26 08:43:02.25+00
1358	0501219d-7750-4905-ab3c-1751dc8e9fc1	58	44.827383	20.412002	\N	3.5970323633617745	2026-10-26 08:44:34.921+00
1359	0501219d-7750-4905-ab3c-1751dc8e9fc1	59	44.82414	20.41304	\N	3.5970323633617745	2026-10-26 08:46:07.592+00
1360	0501219d-7750-4905-ab3c-1751dc8e9fc1	60	44.8256	20.412857	\N	3.5970323633617745	2026-10-26 08:47:40.263+00
1361	0501219d-7750-4905-ab3c-1751dc8e9fc1	61	44.833459	20.41013	\N	3.5970323633617745	2026-10-26 08:49:12.934+00
1362	0501219d-7750-4905-ab3c-1751dc8e9fc1	62	44.834286	20.417635	\N	3.5970323633617745	2026-10-26 08:50:45.605+00
1363	0501219d-7750-4905-ab3c-1751dc8e9fc1	63	44.835682	20.4176	\N	3.5970323633617745	2026-10-26 08:52:18.276+00
1364	0501219d-7750-4905-ab3c-1751dc8e9fc1	64	44.834346	20.418196	\N	3.5970323633617745	2026-10-26 08:53:50.947+00
1365	0501219d-7750-4905-ab3c-1751dc8e9fc1	65	44.835677	20.41756	\N	3.5970323633617745	2026-10-26 08:55:23.618+00
1366	0501219d-7750-4905-ab3c-1751dc8e9fc1	66	44.834272	20.418211	\N	3.5970323633617745	2026-10-26 08:56:56.289+00
1367	0501219d-7750-4905-ab3c-1751dc8e9fc1	67	44.836566	20.417858	\N	3.5970323633617745	2026-10-26 08:58:28.96+00
1368	0501219d-7750-4905-ab3c-1751dc8e9fc1	68	44.838307	20.416408	\N	3.5970323633617745	2026-10-26 09:00:01.631+00
1369	0501219d-7750-4905-ab3c-1751dc8e9fc1	69	44.840269	20.415371	\N	3.5970323633617745	2026-10-26 09:01:34.302+00
1370	0501219d-7750-4905-ab3c-1751dc8e9fc1	70	44.841387	20.415954	\N	3.5970323633617745	2026-10-26 09:03:06.973+00
1371	0501219d-7750-4905-ab3c-1751dc8e9fc1	71	44.84052	20.414571	\N	3.5970323633617745	2026-10-26 09:04:39.644+00
1372	0501219d-7750-4905-ab3c-1751dc8e9fc1	72	44.843539	20.412106	\N	3.5970323633617745	2026-10-26 09:06:12.315+00
1373	0501219d-7750-4905-ab3c-1751dc8e9fc1	73	44.845626	20.409955	\N	3.5970323633617745	2026-10-26 09:07:44.986+00
1374	0501219d-7750-4905-ab3c-1751dc8e9fc1	74	44.842172	20.405284	\N	3.5970323633617745	2026-10-26 09:09:17.657+00
1375	0501219d-7750-4905-ab3c-1751dc8e9fc1	75	44.839227	20.408255	\N	3.5970323633617745	2026-10-26 09:10:50.328+00
1376	0501219d-7750-4905-ab3c-1751dc8e9fc1	76	44.838708	20.411763	\N	3.5970323633617745	2026-10-26 09:12:23+00
1377	0501219d-7750-4905-ab3c-1751dc8e9fc1	77	44.836368	20.410077	\N	3.5970323633617745	2026-10-26 09:13:55.671+00
1378	0501219d-7750-4905-ab3c-1751dc8e9fc1	78	44.83525	20.409387	\N	3.5970323633617745	2026-10-26 09:15:28.342+00
1379	0501219d-7750-4905-ab3c-1751dc8e9fc1	79	44.825384	20.41268	\N	3.5970323633617745	2026-10-26 09:17:01.013+00
1380	0501219d-7750-4905-ab3c-1751dc8e9fc1	80	44.824947	20.411565	\N	3.5970323633617745	2026-10-26 09:18:33.684+00
1381	0501219d-7750-4905-ab3c-1751dc8e9fc1	81	44.826045	20.408965	\N	3.5970323633617745	2026-10-26 09:20:06.355+00
1382	0501219d-7750-4905-ab3c-1751dc8e9fc1	82	44.817901	20.401429	\N	3.5970323633617745	2026-10-26 09:21:39.026+00
1383	0501219d-7750-4905-ab3c-1751dc8e9fc1	83	44.817958	20.40148	\N	3.5970323633617745	2026-10-26 09:23:11.697+00
1384	0501219d-7750-4905-ab3c-1751dc8e9fc1	84	44.816154	20.405466	\N	3.5970323633617745	2026-10-26 09:24:44.368+00
1385	0501219d-7750-4905-ab3c-1751dc8e9fc1	85	44.813219	20.403144	\N	3.5970323633617745	2026-10-26 09:26:17.039+00
1386	0501219d-7750-4905-ab3c-1751dc8e9fc1	86	44.815754	20.396749	\N	3.5970323633617745	2026-10-26 09:27:49.71+00
1387	0501219d-7750-4905-ab3c-1751dc8e9fc1	87	44.815683	20.396483	\N	3.5970323633617745	2026-10-26 09:29:22.381+00
1388	0501219d-7750-4905-ab3c-1751dc8e9fc1	88	44.814458	20.39918	\N	3.5970323633617745	2026-10-26 09:30:55.052+00
1389	0501219d-7750-4905-ab3c-1751dc8e9fc1	89	44.815824	20.396578	\N	3.5970323633617745	2026-10-26 09:32:27.723+00
1390	0501219d-7750-4905-ab3c-1751dc8e9fc1	90	44.815683	20.396483	\N	3.5970323633617745	2026-10-26 09:34:00.394+00
1391	0501219d-7750-4905-ab3c-1751dc8e9fc1	91	44.814458	20.39918	\N	3.5970323633617745	2026-10-26 09:35:33.065+00
1392	0501219d-7750-4905-ab3c-1751dc8e9fc1	92	44.815824	20.396578	\N	3.5970323633617745	2026-10-26 09:37:05.736+00
1393	0501219d-7750-4905-ab3c-1751dc8e9fc1	93	44.816168	20.394711	\N	3.5970323633617745	2026-10-26 09:38:38.407+00
1394	0501219d-7750-4905-ab3c-1751dc8e9fc1	94	44.814199	20.393073	\N	3.5970323633617745	2026-10-26 09:40:11.078+00
1395	0501219d-7750-4905-ab3c-1751dc8e9fc1	95	44.813016	20.391223	\N	3.5970323633617745	2026-10-26 09:41:43.75+00
1396	0501219d-7750-4905-ab3c-1751dc8e9fc1	96	44.812211	20.388931	\N	3.5970323633617745	2026-10-26 09:43:16.421+00
1397	0501219d-7750-4905-ab3c-1751dc8e9fc1	97	44.811862	20.386752	\N	3.5970323633617745	2026-10-26 09:44:49.092+00
1398	0501219d-7750-4905-ab3c-1751dc8e9fc1	98	44.811422	20.384687	\N	3.5970323633617745	2026-10-26 09:46:21.763+00
1399	0501219d-7750-4905-ab3c-1751dc8e9fc1	99	44.810503	20.382515	\N	3.5970323633617745	2026-10-26 09:47:54.434+00
1400	0501219d-7750-4905-ab3c-1751dc8e9fc1	100	44.807806	20.376407	\N	3.5970323633617745	2026-10-26 09:49:27.105+00
1401	0501219d-7750-4905-ab3c-1751dc8e9fc1	101	44.805588	20.378183	\N	3.5970323633617745	2026-10-26 09:50:59.776+00
1402	0501219d-7750-4905-ab3c-1751dc8e9fc1	102	44.807806	20.376407	\N	3.5970323633617745	2026-10-26 09:52:32.447+00
1403	0501219d-7750-4905-ab3c-1751dc8e9fc1	103	44.804344	20.379104	\N	3.5970323633617745	2026-10-26 09:54:05.118+00
1404	0501219d-7750-4905-ab3c-1751dc8e9fc1	104	44.806438	20.381443	\N	3.5970323633617745	2026-10-26 09:55:37.789+00
1405	0501219d-7750-4905-ab3c-1751dc8e9fc1	105	44.806319	20.380261	\N	3.5970323633617745	2026-10-26 09:57:10.46+00
1406	0501219d-7750-4905-ab3c-1751dc8e9fc1	106	44.808068	20.384395	\N	3.5970323633617745	2026-10-26 09:58:43.131+00
1407	0501219d-7750-4905-ab3c-1751dc8e9fc1	107	44.805272	20.386677	\N	3.5970323633617745	2026-10-26 10:00:15.802+00
1408	0501219d-7750-4905-ab3c-1751dc8e9fc1	108	44.806324	20.384879	\N	3.5970323633617745	2026-10-26 10:01:48.473+00
1409	0501219d-7750-4905-ab3c-1751dc8e9fc1	109	44.805485	20.382811	\N	3.5970323633617745	2026-10-26 10:03:21.144+00
1410	0501219d-7750-4905-ab3c-1751dc8e9fc1	110	44.806157	20.384466	\N	3.5970323633617745	2026-10-26 10:04:53.815+00
1411	0501219d-7750-4905-ab3c-1751dc8e9fc1	111	44.810334	20.382739	\N	3.5970323633617745	2026-10-26 10:06:26.486+00
1412	0501219d-7750-4905-ab3c-1751dc8e9fc1	112	44.811622	20.385773	\N	3.5970323633617745	2026-10-26 10:07:59.157+00
1413	0501219d-7750-4905-ab3c-1751dc8e9fc1	113	44.812227	20.38941	\N	3.5970323633617745	2026-10-26 10:09:31.828+00
1414	0501219d-7750-4905-ab3c-1751dc8e9fc1	114	44.813103	20.391621	\N	3.5970323633617745	2026-10-26 10:11:04.5+00
1415	0501219d-7750-4905-ab3c-1751dc8e9fc1	115	44.811772	20.393704	\N	3.5970323633617745	2026-10-26 10:12:37.171+00
1416	0501219d-7750-4905-ab3c-1751dc8e9fc1	116	44.811772	20.393704	\N	3.5970323633617745	2026-10-26 10:14:09.842+00
1417	0501219d-7750-4905-ab3c-1751dc8e9fc1	117	44.812664	20.392131	\N	3.5970323633617745	2026-10-26 10:15:42.513+00
1418	0501219d-7750-4905-ab3c-1751dc8e9fc1	118	44.814147	20.393196	\N	3.5970323633617745	2026-10-26 10:17:15.184+00
1419	0501219d-7750-4905-ab3c-1751dc8e9fc1	119	44.815352	20.394348	\N	3.5970323633617745	2026-10-26 10:18:47.855+00
1420	0501219d-7750-4905-ab3c-1751dc8e9fc1	120	44.816656	20.395139	\N	3.5970323633617745	2026-10-26 10:20:20.526+00
1421	0501219d-7750-4905-ab3c-1751dc8e9fc1	121	44.818537	20.395642	\N	3.5970323633617745	2026-10-26 10:21:53.197+00
1422	0501219d-7750-4905-ab3c-1751dc8e9fc1	122	44.805649	20.424948	\N	3.5970323633617745	2026-10-26 10:23:25.868+00
1423	0501219d-7750-4905-ab3c-1751dc8e9fc1	123	44.806733	20.423113	\N	3.5970323633617745	2026-10-26 10:24:58.539+00
1424	0501219d-7750-4905-ab3c-1751dc8e9fc1	124	44.805826	20.426006	\N	3.5970323633617745	2026-10-26 10:26:31.21+00
1425	0501219d-7750-4905-ab3c-1751dc8e9fc1	125	44.807443	20.427613	\N	3.5970323633617745	2026-10-26 10:28:03.881+00
1426	0501219d-7750-4905-ab3c-1751dc8e9fc1	126	44.805373	20.426082	\N	3.5970323633617745	2026-10-26 10:29:36.552+00
1427	0501219d-7750-4905-ab3c-1751dc8e9fc1	127	44.814816	20.434807	\N	3.5970323633617745	2026-10-26 10:31:09.223+00
1428	0501219d-7750-4905-ab3c-1751dc8e9fc1	128	44.813423	20.433386	\N	3.5970323633617745	2026-10-26 10:32:41.894+00
1429	0501219d-7750-4905-ab3c-1751dc8e9fc1	129	44.814421	20.433397	\N	3.5970323633617745	2026-10-26 10:34:14.565+00
1430	0501219d-7750-4905-ab3c-1751dc8e9fc1	130	44.815244	20.432074	\N	3.5970323633617745	2026-10-26 10:35:47.236+00
1431	0501219d-7750-4905-ab3c-1751dc8e9fc1	131	44.81472	20.435219	\N	3.5970323633617745	2026-10-26 10:37:19.907+00
1432	0501219d-7750-4905-ab3c-1751dc8e9fc1	132	44.814401	20.437745	\N	3.5970323633617745	2026-10-26 10:38:52.578+00
1433	0501219d-7750-4905-ab3c-1751dc8e9fc1	133	44.814508	20.439823	\N	3.5970323633617745	2026-10-26 10:40:25.25+00
1434	0501219d-7750-4905-ab3c-1751dc8e9fc1	134	44.814498	20.443185	\N	3.5970323633617745	2026-10-26 10:41:57.921+00
1435	0501219d-7750-4905-ab3c-1751dc8e9fc1	135	44.814922	20.4513	\N	3.5970323633617745	2026-10-26 10:43:30.592+00
1436	0501219d-7750-4905-ab3c-1751dc8e9fc1	136	44.814284	20.45338	\N	3.5970323633617745	2026-10-26 10:45:03.263+00
1437	0501219d-7750-4905-ab3c-1751dc8e9fc1	137	44.813011	20.45494	\N	3.5970323633617745	2026-10-26 10:46:35.934+00
1438	0501219d-7750-4905-ab3c-1751dc8e9fc1	138	44.813293	20.452487	\N	3.5970323633617745	2026-10-26 10:48:08.605+00
1439	0501219d-7750-4905-ab3c-1751dc8e9fc1	139	44.815615	20.450344	\N	3.5970323633617745	2026-10-26 10:49:41.276+00
1440	0501219d-7750-4905-ab3c-1751dc8e9fc1	140	44.817023	20.449861	\N	3.5970323633617745	2026-10-26 10:51:13.947+00
1441	0501219d-7750-4905-ab3c-1751dc8e9fc1	141	44.819776	20.449781	\N	3.5970323633617745	2026-10-26 10:52:46.618+00
1442	0501219d-7750-4905-ab3c-1751dc8e9fc1	142	44.820945	20.44863	\N	3.5970323633617745	2026-10-26 10:54:19.289+00
1443	0501219d-7750-4905-ab3c-1751dc8e9fc1	143	44.821849	20.447205	\N	3.5970323633617745	2026-10-26 10:55:51.96+00
1444	0501219d-7750-4905-ab3c-1751dc8e9fc1	144	44.824566	20.446041	\N	3.5970323633617745	2026-10-26 10:57:24.631+00
1445	0501219d-7750-4905-ab3c-1751dc8e9fc1	145	44.826654	20.447299	\N	3.5970323633617745	2026-10-26 10:58:57.302+00
1446	0501219d-7750-4905-ab3c-1751dc8e9fc1	146	44.827738	20.451375	\N	3.5970323633617745	2026-10-26 11:00:29.973+00
1447	0501219d-7750-4905-ab3c-1751dc8e9fc1	147	44.820456	20.465363	\N	3.5970323633617745	2026-10-26 11:02:02.644+00
1448	0501219d-7750-4905-ab3c-1751dc8e9fc1	148	44.818914	20.466593	\N	3.5970323633617745	2026-10-26 11:03:35.315+00
1449	0501219d-7750-4905-ab3c-1751dc8e9fc1	149	44.816998	20.468672	\N	3.5970323633617745	2026-10-26 11:05:07.986+00
1450	0501219d-7750-4905-ab3c-1751dc8e9fc1	150	44.816532	20.463463	\N	3.5970323633617745	2026-10-26 11:06:40.657+00
1451	0501219d-7750-4905-ab3c-1751dc8e9fc1	151	44.815727	20.462305	\N	3.5970323633617745	2026-10-26 11:08:13.328+00
1452	0501219d-7750-4905-ab3c-1751dc8e9fc1	152	44.816461	20.460646	\N	3.5970323633617745	2026-10-26 11:09:46+00
1453	a103d544-564a-4833-88d2-7a7daf4883dc	0	44.816222	20.460295	\N	3.030069698135251	2026-11-26 17:15:00+00
1454	a103d544-564a-4833-88d2-7a7daf4883dc	1	44.815557	20.463837	\N	3.030069698135251	2026-11-26 17:16:41.114+00
1455	a103d544-564a-4833-88d2-7a7daf4883dc	2	44.815217	20.465569	\N	3.030069698135251	2026-11-26 17:18:22.228+00
1456	a103d544-564a-4833-88d2-7a7daf4883dc	3	44.813535	20.468815	\N	3.030069698135251	2026-11-26 17:20:03.342+00
1457	a103d544-564a-4833-88d2-7a7daf4883dc	4	44.812419	20.470665	\N	3.030069698135251	2026-11-26 17:21:44.457+00
1458	a103d544-564a-4833-88d2-7a7daf4883dc	5	44.813381	20.472126	\N	3.030069698135251	2026-11-26 17:23:25.571+00
1459	a103d544-564a-4833-88d2-7a7daf4883dc	6	44.804106	20.480281	\N	3.030069698135251	2026-11-26 17:25:06.685+00
1460	a103d544-564a-4833-88d2-7a7daf4883dc	7	44.806109	20.473999	\N	3.030069698135251	2026-11-26 17:26:47.8+00
1461	a103d544-564a-4833-88d2-7a7daf4883dc	8	44.806705	20.472279	\N	3.030069698135251	2026-11-26 17:28:28.914+00
1462	a103d544-564a-4833-88d2-7a7daf4883dc	9	44.807159	20.471621	\N	3.030069698135251	2026-11-26 17:30:10.028+00
1463	a103d544-564a-4833-88d2-7a7daf4883dc	10	44.808357	20.469616	\N	3.030069698135251	2026-11-26 17:31:51.142+00
1464	a103d544-564a-4833-88d2-7a7daf4883dc	11	44.807043	20.471501	\N	3.030069698135251	2026-11-26 17:33:32.257+00
1465	a103d544-564a-4833-88d2-7a7daf4883dc	12	44.803444	20.467203	\N	3.030069698135251	2026-11-26 17:35:13.371+00
1466	a103d544-564a-4833-88d2-7a7daf4883dc	13	44.803012	20.466567	\N	3.030069698135251	2026-11-26 17:36:54.485+00
1467	a103d544-564a-4833-88d2-7a7daf4883dc	14	44.807846	20.456934	\N	3.030069698135251	2026-11-26 17:38:35.6+00
1468	a103d544-564a-4833-88d2-7a7daf4883dc	15	44.809476	20.456258	\N	3.030069698135251	2026-11-26 17:40:16.714+00
1469	a103d544-564a-4833-88d2-7a7daf4883dc	16	44.813293	20.452487	\N	3.030069698135251	2026-11-26 17:41:57.828+00
1470	a103d544-564a-4833-88d2-7a7daf4883dc	17	44.815615	20.450344	\N	3.030069698135251	2026-11-26 17:43:38.942+00
1471	a103d544-564a-4833-88d2-7a7daf4883dc	18	44.817023	20.449861	\N	3.030069698135251	2026-11-26 17:45:20.057+00
1472	a103d544-564a-4833-88d2-7a7daf4883dc	19	44.819776	20.449781	\N	3.030069698135251	2026-11-26 17:47:01.171+00
1473	a103d544-564a-4833-88d2-7a7daf4883dc	20	44.820945	20.44863	\N	3.030069698135251	2026-11-26 17:48:42.285+00
1474	a103d544-564a-4833-88d2-7a7daf4883dc	21	44.821849	20.447205	\N	3.030069698135251	2026-11-26 17:50:23.4+00
1475	a103d544-564a-4833-88d2-7a7daf4883dc	22	44.824566	20.446041	\N	3.030069698135251	2026-11-26 17:52:04.514+00
1476	a103d544-564a-4833-88d2-7a7daf4883dc	23	44.825986	20.446457	\N	3.030069698135251	2026-11-26 17:53:45.628+00
1477	a103d544-564a-4833-88d2-7a7daf4883dc	24	44.827762	20.451764	\N	3.030069698135251	2026-11-26 17:55:26.742+00
1478	a103d544-564a-4833-88d2-7a7daf4883dc	25	44.820969	20.464528	\N	3.030069698135251	2026-11-26 17:57:07.857+00
1479	a103d544-564a-4833-88d2-7a7daf4883dc	26	44.819822	20.466041	\N	3.030069698135251	2026-11-26 17:58:48.971+00
1480	a103d544-564a-4833-88d2-7a7daf4883dc	27	44.820048	20.469374	\N	3.030069698135251	2026-11-26 18:00:30.085+00
1481	a103d544-564a-4833-88d2-7a7daf4883dc	28	44.820435	20.466914	\N	3.030069698135251	2026-11-26 18:02:11.2+00
1482	a103d544-564a-4833-88d2-7a7daf4883dc	29	44.82035	20.465527	\N	3.030069698135251	2026-11-26 18:03:52.314+00
1483	a103d544-564a-4833-88d2-7a7daf4883dc	30	44.818494	20.466871	\N	3.030069698135251	2026-11-26 18:05:33.428+00
1484	a103d544-564a-4833-88d2-7a7daf4883dc	31	44.818605	20.466907	\N	3.030069698135251	2026-11-26 18:07:14.542+00
1485	a103d544-564a-4833-88d2-7a7daf4883dc	32	44.81665	20.466089	\N	3.030069698135251	2026-11-26 18:08:55.657+00
1486	a103d544-564a-4833-88d2-7a7daf4883dc	33	44.816533	20.463262	\N	3.030069698135251	2026-11-26 18:10:36.771+00
1487	a103d544-564a-4833-88d2-7a7daf4883dc	34	44.815727	20.462305	\N	3.030069698135251	2026-11-26 18:12:17.885+00
1488	a103d544-564a-4833-88d2-7a7daf4883dc	35	44.816461	20.460646	\N	3.030069698135251	2026-11-26 18:13:59+00
\.


--
-- Data for Name: runs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.runs (id, user_id, status, category, started_at, ended_at, moving_time_s, distance_m, steps, avg_pace_sec_per_km, avg_speed_mps, is_demo) FROM stdin;
a1550427-10a1-4f1e-907d-bfec0d301678	aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	completed	custom	2026-12-03 17:15:00+00	2026-12-03 17:33:13+00	1093	3035.677086939109	3133	360	2.7773806833843633	f
b492001d-3839-4813-a00c-bc698e304dfb	aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	completed	custom	2026-12-04 18:15:00+00	2026-12-04 18:38:55+00	1435	3986.647300173136	4114	360	2.7781514286920808	f
f8704682-d50d-48f5-8172-751ec6c51b3b	46337e9f-6bd2-411f-9195-45479e2eb855	completed	marathon	2026-11-15 07:15:00+00	2026-11-15 10:48:39+00	12819	50667.79787031395	36748	253	3.9525546353314573	f
37eeebb1-256b-47d6-ac4d-7edeb9aea0be	eb06048e-0a3f-4a93-a63e-06aea73c9c2c	completed	half	2026-11-17 08:15:00+00	2026-11-17 09:58:12+00	6192	23632.458352696467	17750	262	3.8166114910685507	f
c6e47802-2157-469e-aecd-e7284405eb1c	4d672011-d5fd-4f71-9bce-22f573828a32	completed	5k	2026-11-29 16:15:00+00	2026-11-29 16:32:25+00	1045	4392.494633625313	2996	238	4.20334414700987	f
19eadd6b-0096-4a67-8d67-66b147fe60c7	958c247e-8351-4b92-b832-671b874819ef	completed	10k	2026-11-27 17:15:00+00	2026-11-27 18:06:50+00	3110	10723.416661700654	8915	290	3.4480439426690204	f
8ba0da37-02bc-4fe3-a3e0-bb3ccde1cd1a	b600a055-5444-4cdb-8ca9-ce2c76e8111d	completed	marathon	2026-11-05 07:15:00+00	2026-11-05 11:41:00+00	15960	50667.79787031395	45752	315	3.1746740520246837	f
5072e71e-bf03-4218-80fb-670c7ae84ba4	d80a03a6-6d53-4667-98c1-6275af054dc3	completed	half	2026-11-23 08:15:00+00	2026-11-23 10:16:19+00	7279	23632.458352696467	20866	308	3.2466627768507306	f
cd43cb9c-d486-443a-9576-22a780e03ef6	272fbff8-e09e-4c5f-b162-03167bb6bc17	completed	5k	2026-12-01 06:15:00+00	2026-12-01 06:34:28+00	1168	4392.494633625313	3348	266	3.760697460295645	f
0501219d-7750-4905-ab3c-1751dc8e9fc1	230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	completed	marathon	2026-10-26 07:15:00+00	2026-10-26 11:09:46+00	14086	50667.79787031395	40380	278	3.5970323633617745	f
a103d544-564a-4833-88d2-7a7daf4883dc	af8d6532-525f-4f8f-9150-9978686b653d	completed	10k	2026-11-26 17:15:00+00	2026-11-26 18:13:59+00	3539	10723.416661700654	10145	330	3.030069698135251	f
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
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	1	2026-12-03 17:33:13+00
46337e9f-6bd2-411f-9195-45479e2eb855	1	2026-11-15 10:48:39+00
46337e9f-6bd2-411f-9195-45479e2eb855	2	2026-11-15 10:48:39+00
46337e9f-6bd2-411f-9195-45479e2eb855	3	2026-11-15 10:48:39+00
46337e9f-6bd2-411f-9195-45479e2eb855	4	2026-11-15 10:48:39+00
46337e9f-6bd2-411f-9195-45479e2eb855	5	2026-11-15 10:48:39+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	1	2026-11-17 09:58:12+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	2	2026-11-17 09:58:12+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	3	2026-11-17 09:58:12+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	4	2026-11-17 09:58:12+00
4d672011-d5fd-4f71-9bce-22f573828a32	1	2026-11-29 16:32:25+00
958c247e-8351-4b92-b832-671b874819ef	1	2026-11-27 18:06:50+00
958c247e-8351-4b92-b832-671b874819ef	2	2026-11-27 18:06:50+00
958c247e-8351-4b92-b832-671b874819ef	3	2026-11-27 18:06:50+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	1	2026-11-05 11:41:00+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	2	2026-11-05 11:41:00+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	3	2026-11-05 11:41:00+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	4	2026-11-05 11:41:00+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	5	2026-11-05 11:41:00+00
d80a03a6-6d53-4667-98c1-6275af054dc3	1	2026-11-23 10:16:19+00
d80a03a6-6d53-4667-98c1-6275af054dc3	2	2026-11-23 10:16:19+00
d80a03a6-6d53-4667-98c1-6275af054dc3	3	2026-11-23 10:16:19+00
d80a03a6-6d53-4667-98c1-6275af054dc3	4	2026-11-23 10:16:19+00
272fbff8-e09e-4c5f-b162-03167bb6bc17	1	2026-12-01 06:34:28+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	1	2026-10-26 11:09:46+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	2	2026-10-26 11:09:46+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	3	2026-10-26 11:09:46+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	4	2026-10-26 11:09:46+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	5	2026-10-26 11:09:46+00
af8d6532-525f-4f8f-9150-9978686b653d	1	2026-11-26 18:13:59+00
af8d6532-525f-4f8f-9150-9978686b653d	2	2026-11-26 18:13:59+00
af8d6532-525f-4f8f-9150-9978686b653d	3	2026-11-26 18:13:59+00
\.


--
-- Data for Name: user_challenges; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_challenges (user_id, challenge_id, progress, completed_at) FROM stdin;
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	1	7022.324387112245	\N
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	2	2	\N
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	3	3986.647300173136	\N
46337e9f-6bd2-411f-9195-45479e2eb855	1	0	\N
46337e9f-6bd2-411f-9195-45479e2eb855	2	0	\N
46337e9f-6bd2-411f-9195-45479e2eb855	3	0	\N
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	1	0	\N
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	2	0	\N
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	3	0	\N
4d672011-d5fd-4f71-9bce-22f573828a32	1	4392.494633625313	\N
4d672011-d5fd-4f71-9bce-22f573828a32	2	1	\N
4d672011-d5fd-4f71-9bce-22f573828a32	3	4392.494633625313	\N
958c247e-8351-4b92-b832-671b874819ef	1	0	\N
958c247e-8351-4b92-b832-671b874819ef	2	0	\N
958c247e-8351-4b92-b832-671b874819ef	3	0	\N
b600a055-5444-4cdb-8ca9-ce2c76e8111d	1	0	\N
b600a055-5444-4cdb-8ca9-ce2c76e8111d	2	0	\N
b600a055-5444-4cdb-8ca9-ce2c76e8111d	3	0	\N
d80a03a6-6d53-4667-98c1-6275af054dc3	1	0	\N
d80a03a6-6d53-4667-98c1-6275af054dc3	2	0	\N
d80a03a6-6d53-4667-98c1-6275af054dc3	3	0	\N
272fbff8-e09e-4c5f-b162-03167bb6bc17	1	4392.494633625313	\N
272fbff8-e09e-4c5f-b162-03167bb6bc17	2	1	\N
272fbff8-e09e-4c5f-b162-03167bb6bc17	3	4392.494633625313	\N
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	1	0	\N
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	2	0	\N
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	3	0	\N
af8d6532-525f-4f8f-9150-9978686b653d	1	0	\N
af8d6532-525f-4f8f-9150-9978686b653d	2	0	\N
af8d6532-525f-4f8f-9150-9978686b653d	3	0	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, bib_number, xp, level, total_distance_m, is_simulated, created_at) FROM stdin;
aeb2ee29-4abf-4f6c-9a1c-1195c5a346d8	Ana Petrović	1042	110	1	7022.324387112245	f	2026-12-05 17:03:18.316962+00
46337e9f-6bd2-411f-9195-45479e2eb855	Marko Jović	7	1127	6	50667.79787031395	t	2026-12-05 17:03:18.323978+00
eb06048e-0a3f-4a93-a63e-06aea73c9c2c	Jelena Ilić	221	606	4	23632.458352696467	t	2026-12-05 17:03:18.329271+00
4d672011-d5fd-4f71-9bce-22f573828a32	Stefan Nikolić	88	84	1	4392.494633625313	f	2026-12-05 17:03:18.333683+00
958c247e-8351-4b92-b832-671b874819ef	Mia Kovač	315	327	2	10723.416661700654	f	2026-12-05 17:03:18.335494+00
b600a055-5444-4cdb-8ca9-ce2c76e8111d	Luka Stojanović	1001	1127	6	50667.79787031395	t	2026-12-05 17:03:18.339413+00
d80a03a6-6d53-4667-98c1-6275af054dc3	Sara Novak	77	606	4	23632.458352696467	t	2026-12-05 17:03:18.344167+00
272fbff8-e09e-4c5f-b162-03167bb6bc17	Nikola Đorđević	256	84	1	4392.494633625313	t	2026-12-05 17:03:18.347125+00
230dd2e1-74bf-46c7-ab7a-d0b2dc31b735	Petar Ilić	512	1127	6	50667.79787031395	f	2026-12-05 17:03:18.348966+00
af8d6532-525f-4f8f-9150-9978686b653d	Ivana Marković	640	327	2	10723.416661700654	t	2026-12-05 17:03:18.352442+00
\.


--
-- Name: badges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.badges_id_seq', 32, true);


--
-- Name: challenges_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.challenges_id_seq', 60, true);


--
-- Name: pois_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pois_id_seq', 280, true);


--
-- Name: run_points_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.run_points_id_seq', 1488, true);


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

\unrestrict XFxUbkl7eLIxgZQaFDM5Y8k124VSqULnpRkqDahcJ0hfZWwfIlM9Qv46n2SKfm4

