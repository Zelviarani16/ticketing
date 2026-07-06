--
-- PostgreSQL database dump
--

\restrict MXj1kRrIUtutbHAZmKutplYpCJtkm2dCwqHJu3jb65yPmUkrukrVMqdfuNtyYGd

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

-- Started on 2026-07-06 20:27:09

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE ONLY public.tickets DROP CONSTRAINT tickets_user_id_foreign;
ALTER TABLE ONLY public.tickets DROP CONSTRAINT tickets_assigned_to_foreign;
ALTER TABLE ONLY public.ticket_histories DROP CONSTRAINT ticket_histories_user_id_foreign;
ALTER TABLE ONLY public.ticket_histories DROP CONSTRAINT ticket_histories_ticket_id_foreign;
ALTER TABLE ONLY public.notifications DROP CONSTRAINT notifications_user_id_foreign;
ALTER TABLE ONLY public.notifications DROP CONSTRAINT notifications_ticket_id_foreign;
ALTER TABLE ONLY public.comments DROP CONSTRAINT comments_user_id_foreign;
ALTER TABLE ONLY public.comments DROP CONSTRAINT comments_ticket_id_foreign;
DROP INDEX public.personal_access_tokens_tokenable_type_tokenable_id_index;
DROP INDEX public.password_resets_email_index;
DROP INDEX public.jobs_queue_index;
DROP INDEX public.cache_locks_expiration_index;
DROP INDEX public.cache_expiration_index;
ALTER TABLE ONLY public.users DROP CONSTRAINT users_pkey;
ALTER TABLE ONLY public.users DROP CONSTRAINT users_email_unique;
ALTER TABLE ONLY public.tickets DROP CONSTRAINT tickets_pkey;
ALTER TABLE ONLY public.ticket_histories DROP CONSTRAINT ticket_histories_pkey;
ALTER TABLE ONLY public.personal_access_tokens DROP CONSTRAINT personal_access_tokens_token_unique;
ALTER TABLE ONLY public.personal_access_tokens DROP CONSTRAINT personal_access_tokens_pkey;
ALTER TABLE ONLY public.password_resets DROP CONSTRAINT password_resets_pkey;
ALTER TABLE ONLY public.notifications DROP CONSTRAINT notifications_pkey;
ALTER TABLE ONLY public.migrations DROP CONSTRAINT migrations_pkey;
ALTER TABLE ONLY public.jobs DROP CONSTRAINT jobs_pkey;
ALTER TABLE ONLY public.job_batches DROP CONSTRAINT job_batches_pkey;
ALTER TABLE ONLY public.failed_jobs DROP CONSTRAINT failed_jobs_uuid_unique;
ALTER TABLE ONLY public.failed_jobs DROP CONSTRAINT failed_jobs_pkey;
ALTER TABLE ONLY public.comments DROP CONSTRAINT comments_pkey;
ALTER TABLE ONLY public.cache DROP CONSTRAINT cache_pkey;
ALTER TABLE ONLY public.cache_locks DROP CONSTRAINT cache_locks_pkey;
ALTER TABLE public.personal_access_tokens ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.password_resets ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.migrations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.jobs ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.failed_jobs ALTER COLUMN id DROP DEFAULT;
DROP TABLE public.users;
DROP TABLE public.tickets;
DROP TABLE public.ticket_histories;
DROP SEQUENCE public.personal_access_tokens_id_seq;
DROP TABLE public.personal_access_tokens;
DROP SEQUENCE public.password_resets_id_seq;
DROP TABLE public.password_resets;
DROP TABLE public.notifications;
DROP SEQUENCE public.migrations_id_seq;
DROP TABLE public.migrations;
DROP SEQUENCE public.jobs_id_seq;
DROP TABLE public.jobs;
DROP TABLE public.job_batches;
DROP SEQUENCE public.failed_jobs_id_seq;
DROP TABLE public.failed_jobs;
DROP TABLE public.comments;
DROP TABLE public.cache_locks;
DROP TABLE public.cache;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 34085)
-- Name: cache; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);


ALTER TABLE public.cache OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 34096)
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);


ALTER TABLE public.cache_locks OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 34207)
-- Name: comments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.comments (
    id uuid NOT NULL,
    ticket_id uuid,
    user_id uuid,
    content text NOT NULL,
    created_at timestamp(0) with time zone
);


ALTER TABLE public.comments OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 34138)
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.failed_jobs OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 34137)
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.failed_jobs_id_seq OWNER TO postgres;

--
-- TOC entry 5129 (class 0 OID 0)
-- Dependencies: 226
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- TOC entry 225 (class 1259 OID 34123)
-- Name: job_batches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


ALTER TABLE public.job_batches OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 34108)
-- Name: jobs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


ALTER TABLE public.jobs OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 34107)
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.jobs_id_seq OWNER TO postgres;

--
-- TOC entry 5130 (class 0 OID 0)
-- Dependencies: 223
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- TOC entry 220 (class 1259 OID 34076)
-- Name: migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE public.migrations OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 34075)
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO postgres;

--
-- TOC entry 5131 (class 0 OID 0)
-- Dependencies: 219
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- TOC entry 232 (class 1259 OID 34197)
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    user_id uuid,
    role text,
    title text NOT NULL,
    message text NOT NULL,
    ticket_id uuid,
    is_read boolean,
    created_at timestamp(0) with time zone
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 34267)
-- Name: password_resets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_resets (
    id bigint NOT NULL,
    email character varying(255) NOT NULL,
    token character varying(6) NOT NULL,
    expires_at timestamp(0) with time zone NOT NULL,
    created_at timestamp(0) with time zone,
    updated_at timestamp(0) with time zone
);


ALTER TABLE public.password_resets OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 34266)
-- Name: password_resets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_resets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.password_resets_id_seq OWNER TO postgres;

--
-- TOC entry 5132 (class 0 OID 0)
-- Dependencies: 235
-- Name: password_resets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_resets_id_seq OWNED BY public.password_resets.id;


--
-- TOC entry 229 (class 1259 OID 34157)
-- Name: personal_access_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id uuid NOT NULL,
    name character varying(255) NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.personal_access_tokens OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 34156)
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.personal_access_tokens_id_seq OWNER TO postgres;

--
-- TOC entry 5133 (class 0 OID 0)
-- Dependencies: 228
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.personal_access_tokens_id_seq OWNED BY public.personal_access_tokens.id;


--
-- TOC entry 234 (class 1259 OID 34216)
-- Name: ticket_histories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ticket_histories (
    id uuid NOT NULL,
    ticket_id uuid,
    user_id uuid,
    created_at timestamp(0) with time zone,
    from_status text,
    to_status text,
    comment text
);


ALTER TABLE public.ticket_histories OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 34186)
-- Name: tickets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tickets (
    id uuid NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    status text,
    priority text,
    category text NOT NULL,
    user_id uuid,
    assigned_to uuid,
    created_at timestamp(0) with time zone,
    updated_at timestamp(0) with time zone
);


ALTER TABLE public.tickets OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 34173)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    password text NOT NULL,
    role text,
    created_at timestamp(0) with time zone,
    updated_at timestamp(0) with time zone,
    avatar character varying(255)
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 4910 (class 2604 OID 34141)
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- TOC entry 4909 (class 2604 OID 34111)
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- TOC entry 4908 (class 2604 OID 34079)
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- TOC entry 4913 (class 2604 OID 34270)
-- Name: password_resets id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_resets ALTER COLUMN id SET DEFAULT nextval('public.password_resets_id_seq'::regclass);


--
-- TOC entry 4912 (class 2604 OID 34160)
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- TOC entry 5108 (class 0 OID 34085)
-- Dependencies: 221
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cache (key, value, expiration) FROM stdin;
ticketingapi-cache-supabase_jwks_76e5d678-e99f-4d1e-a4c5-22bbe01b6d80	s:177:"-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEAaEd8FBhKU6I6OQOIQPYdGihzDf+\n+oZSCn3fl8teFYV6k1Bh3vQAK1L91FxS7B2JXbm2xvu3Ns51MfO+vNifsQ==\n-----END PUBLIC KEY-----";	1783293304
\.


--
-- TOC entry 5109 (class 0 OID 34096)
-- Dependencies: 222
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- TOC entry 5120 (class 0 OID 34207)
-- Dependencies: 233
-- Data for Name: comments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.comments (id, ticket_id, user_id, content, created_at) FROM stdin;
5c92fc5e-c986-4106-afce-e47578afc28b	9e36b40b-488d-4ffd-b137-af88003281a8	9632db3d-a5db-4160-b506-0af142578c5c	Sudah di assign ke heldesk ya Zelvia!	2026-07-03 03:46:21+07
328cbfcb-038f-4b46-bcfa-6c0a3d01d3ab	2ace73e2-bba3-4269-a328-8b5803d91d41	\N	Halo pak, oke baik saya tunggu yaa!	2026-06-24 02:48:32+07
fd9f7bd8-8a16-4895-ad2d-3d1279cff16e	20cfd206-adb9-4390-839f-7e9dd4809c3c	\N	BAIK, TERIMA KASIH ^^	2026-06-30 14:34:59+07
22b8077e-4116-41de-8cd5-90e8db12719c	7c3192c4-d8d5-44d8-a393-2192e3b79436	\N	Halo	2026-06-04 21:58:30+07
7aac1269-1c07-4d23-8cc1-ad5b3f100fa2	7c3192c4-d8d5-44d8-a393-2192e3b79436	\N	Hai	2026-06-04 21:58:39+07
2677e1d7-7649-4e91-8ae6-eeabf70595f7	0af11516-9922-4fdd-b543-49135934fc77	\N	Test comment admin	2026-06-05 15:29:31+07
2eee937f-58c4-4151-bd01-9651ca7de1c5	0af11516-9922-4fdd-b543-49135934fc77	\N	Sudah di assign ke Helpdesk, ya!	2026-06-06 00:44:50+07
c6c30235-12b6-41bb-ae2c-3c38d2f13155	2ace73e2-bba3-4269-a328-8b5803d91d41	\N	Sudah di assign ke helpdek, mohon ditunggu yaa!	2026-06-24 01:32:18+07
c21456a8-e0e3-4b70-afb0-624232ab57fa	20cfd206-adb9-4390-839f-7e9dd4809c3c	\N	Sudah di assign ke Helpdesk.	2026-06-30 14:25:18+07
d9ea9242-f291-4240-abbb-bbaabd86f0e9	07b39a8c-a2bb-4ebd-b168-125d2e18c8d1	\N	Sudah di assign ke helpdesk ya.	2026-06-30 18:52:55+07
9d544bfe-6023-4a9f-8a46-7ce031545105	79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	\N	Halo	2026-07-01 00:16:12+07
c6262e13-9f89-40d8-85fa-f89b5890c65c	07b39a8c-a2bb-4ebd-b168-125d2e18c8d1	\N	Done, terimakasih	2026-06-30 18:53:59+07
42f8160f-5264-4063-8565-017920150047	2ace73e2-bba3-4269-a328-8b5803d91d41	\N	Halo sedang dikerjakan yaa!	2026-06-24 02:32:51+07
c4266506-cef8-412f-a08a-e3cfe298d43a	2ace73e2-bba3-4269-a328-8b5803d91d41	\N	Done ya! senang membantu anda.	2026-06-24 02:49:56+07
f4bc67db-978b-4c46-804a-15f748ad17d5	20cfd206-adb9-4390-839f-7e9dd4809c3c	\N	Sudah selesai ya!	2026-06-30 14:32:34+07
bd352098-dc48-4033-8b00-6cd7b45979b6	07fd4334-14ce-4fca-9d73-ab10c82f32f1	9632db3d-a5db-4160-b506-0af142578c5c	COMMENT HELPDESK	\N
ebd8f8dd-6a1d-4770-880f-086587d4dc3c	07fd4334-14ce-4fca-9d73-ab10c82f32f1	9632db3d-a5db-4160-b506-0af142578c5c	COMMENT ADMIN MFF	\N
77ae685d-bd25-41f1-8859-27bd733de1cb	07fd4334-14ce-4fca-9d73-ab10c82f32f1	773bd6e0-35a2-4f67-9308-ce6b30df8efd	SELESAI -BUDI HELPDESK	\N
8843cddd-1956-4ce4-bd9e-cfbaea4cf120	07fd4334-14ce-4fca-9d73-ab10c82f32f1	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	TERIMAKASIH ADMIN DAN HELPDESK^^	\N
7679c33f-612d-4932-83fe-858dec901246	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	9632db3d-a5db-4160-b506-0af142578c5c	Sudah assign ke helpdesk, mohon ditunggu	\N
598d1653-d606-40ba-9826-014a5b3fbaab	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	9632db3d-a5db-4160-b506-0af142578c5c	Sudah ada di helpdesk ya	\N
c9e60d97-4dfc-427f-a756-73598365f59a	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	071ea1e2-017c-449f-912e-ed4a10c6d6a3	Sudah selesai nih. -Tedi Helpdesk	\N
3bc5de57-c959-492a-a4c3-4cf0f9fcd473	f48feb7e-67f4-469e-b165-5569b6e98589	9632db3d-a5db-4160-b506-0af142578c5c	Done assign ke helpdesk	\N
7d75a06b-760d-4f17-a2ab-4488783f6d6e	8cd85a5c-315d-4a54-ab2c-23969a845c13	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	Ini coba komentar testing	\N
47e892b6-e205-4da1-94fb-740b0fc59d7e	cb8e4610-6827-4607-9576-81dae896480b	9632db3d-a5db-4160-b506-0af142578c5c	Sudah di assign ke Hadi Helpdesk	\N
1b169e54-e805-4060-90c2-43393619487e	cb8e4610-6827-4607-9576-81dae896480b	773bd6e0-35a2-4f67-9308-ce6b30df8efd	Sudah selesai yaa!	\N
28942668-a99b-4b8c-8ec6-908c6560a1e6	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	9632db3d-a5db-4160-b506-0af142578c5c	sdh assign ke hd	\N
52a25083-9631-45e6-8531-a31598bbe6e8	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	071ea1e2-017c-449f-912e-ed4a10c6d6a3	done ya -tedi	\N
68768077-40ea-4ca4-85f3-d9eadebefbca	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	b3995ad9-46df-4e23-b490-6fb30e197e79	terimakasih admin dan hd	\N
769d7aff-ff3a-4950-adde-03ac1708e54e	c0864a2f-58b4-4068-9702-7b8fd249dbcf	9632db3d-a5db-4160-b506-0af142578c5c	Admin assign ke helpdesk	\N
25575576-0aa9-4b6a-bab4-9b40b5dae5e7	c0864a2f-58b4-4068-9702-7b8fd249dbcf	773bd6e0-35a2-4f67-9308-ce6b30df8efd	Done	\N
9b860898-18c6-4f92-ad8c-df6eb29fef93	8cd85a5c-315d-4a54-ab2c-23969a845c13	159bef04-8488-4db6-9f9f-2d5f82a92251	Comment Testing Kedua	\N
\.


--
-- TOC entry 5114 (class 0 OID 34138)
-- Dependencies: 227
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- TOC entry 5112 (class 0 OID 34123)
-- Dependencies: 225
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- TOC entry 5111 (class 0 OID 34108)
-- Dependencies: 224
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- TOC entry 5107 (class 0 OID 34076)
-- Dependencies: 220
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000001_create_cache_table	1
2	0001_01_01_000002_create_jobs_table	1
3	2026_05_30_181225_create_personal_access_tokens_table	1
4	2026_07_03_100759_create_core_tables	1
5	2026_07_03_101746_add_foreign_keys_to_tables	2
6	2026_07_03_165131_add_missing_columns_to_ticket_histories	3
7	2026_07_05_114230_create_password_resets_table	4
\.


--
-- TOC entry 5119 (class 0 OID 34197)
-- Dependencies: 232
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, user_id, role, title, message, ticket_id, is_read, created_at) FROM stdin;
cc8b79dc-3788-4a2b-8323-3e741d2da7f0	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Test Create Tiket	cb8e4610-6827-4607-9576-81dae896480b	t	\N
297fc118-8106-45f6-b600-1ad36059594d	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Test Create Tiket	cb8e4610-6827-4607-9576-81dae896480b	t	\N
5579cdb5-c60e-43e8-bec5-75836bc10ad8	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Laptop blank	f48feb7e-67f4-469e-b165-5569b6e98589	t	\N
eee96c80-5df5-4209-9928-e0cdce69c63f	\N	\N	Status Tiket Diperbarui	Tiket "Laptop tidak bisa nyala" statusnya berubah menjadi in_progress	9e36b40b-488d-4ffd-b137-af88003281a8	f	2026-07-03 03:46:04+07
aae1e1a7-a535-4f72-b671-f2a94cfc72a7	\N	\N	Komentar Baru	Ada balasan baru di tiket "Laptop tidak bisa nyala"	9e36b40b-488d-4ffd-b137-af88003281a8	f	2026-07-03 03:46:22+07
8e82e325-191c-4c0d-9d6c-fea3b53ec831	\N	\N	Komentar Baru	Ada balasan baru di tiket "Halo"	79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	f	2026-07-01 00:16:12+07
9130d733-3ec2-4476-924a-b9b7874d5a07	\N	\N	Tiket Baru	Tiket baru dibuat: Halo	79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	f	2026-06-30 23:52:56+07
7cdd51c5-1070-41e6-8ada-a179e44272e5	\N	\N	Tiket Baru	Tiket baru dibuat: Test Tiket	8cd85a5c-315d-4a54-ab2c-23969a845c13	f	2026-07-01 14:53:16+07
e4dfe640-d242-4e2a-92ce-f472c4d84d98	\N	\N	Tiket Baru	Tiket baru dibuat: Laptop tidak bisa nyala	9e36b40b-488d-4ffd-b137-af88003281a8	f	2026-07-01 19:21:47+07
06a79b83-e6bd-4fdf-b5d0-30a847e55fdd	\N	\N	Tiket Baru	Tiket baru dibuat: Tiket after migration	b89e3634-279a-4480-b699-3c2aa462d8b7	f	\N
1baa8e18-c510-4226-a53e-0b646101bfaf	\N	\N	Tiket Baru	Tiket baru dibuat: Halo	79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	f	2026-06-30 23:52:56+07
a743d71a-d791-4268-b372-9d518c72a222	\N	\N	Tiket Baru	Tiket baru dibuat: Test Tiket	8cd85a5c-315d-4a54-ab2c-23969a845c13	f	2026-07-01 14:53:17+07
049a2406-36ca-461e-8f5e-52b0558aea2f	\N	\N	Tiket Baru	Tiket baru dibuat: Laptop tidak bisa nyala	9e36b40b-488d-4ffd-b137-af88003281a8	f	2026-07-01 19:21:48+07
3801cf5f-2bc8-4cb6-acf4-819c867e615d	\N	\N	Tiket Baru	Tiket baru dibuat: Tiket after migration	b89e3634-279a-4480-b699-3c2aa462d8b7	f	\N
efea8c84-b3e0-43bd-b19a-da9013f94be4	\N	\N	Tiket Diassign ke Kamu	Tiket "Tiket after migration" telah diassign kepada kamu	b89e3634-279a-4480-b699-3c2aa462d8b7	f	\N
e8ff263d-d5f7-40ed-8825-8588af8752b7	\N	\N	Tiket Baru	Tiket baru dibuat: Halo	79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	f	2026-06-30 23:52:56+07
913086ae-f7fd-4323-b580-e970aa5da1bf	\N	\N	Tiket Baru	Tiket baru dibuat: Test Tiket	8cd85a5c-315d-4a54-ab2c-23969a845c13	f	2026-07-01 14:53:16+07
6052b24e-2f9e-441c-ad10-54d4c035b352	\N	\N	Tiket Baru	Tiket baru dibuat: Laptop tidak bisa nyala	9e36b40b-488d-4ffd-b137-af88003281a8	f	2026-07-01 19:21:47+07
41ff0eac-7eb8-4c2a-bddd-dca7792ab1dd	\N	\N	Tiket Baru	Tiket baru dibuat: Tiket after migration	b89e3634-279a-4480-b699-3c2aa462d8b7	f	\N
5a0e3856-eb53-4079-8240-ccd747dd2225	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Tiket after migration	b89e3634-279a-4480-b699-3c2aa462d8b7	t	\N
cf0740bb-c1ba-4000-a568-fa3a6bd5896a	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Aisyah create tiket test	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
bb0890ad-02db-4e20-ba94-55d8932f09a4	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Tiket after migration	b89e3634-279a-4480-b699-3c2aa462d8b7	t	\N
3b465555-0b87-417e-80ad-2497e3d0aa56	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Tiket after migration" telah diassign kepada kamu	b89e3634-279a-4480-b699-3c2aa462d8b7	t	\N
750ab3a9-0ba5-41b1-84ba-a17eb3ec5886	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Aisyah create tiket test	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
321c5e05-4535-4634-a72c-f7dd139e4ac9	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Aisyah create tiket test" telah diassign kepada kamu	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
859e8ccc-f6c4-4bb5-bdb2-c532934a27c1	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Aisyah create tiket test" telah diassign kepada kamu	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
afeffc40-63a0-4f87-a946-f909d1ad68d5	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Aisyah create tiket test" telah diassign kepada kamu	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
c3656a24-25e4-4fdb-8846-ce6b642a5f3c	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Tiket Selesai	Tiket "Aisyah create tiket test" telah diselesaikan	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
1380aa10-a9c0-4b29-b614-761e3cf80837	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Aisyah test kedua	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
94de17e8-9098-4d12-a400-d88696f7cb8b	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Aisyah test kedua" telah diassign kepada kamu	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
7db9bebb-af41-4564-bfa1-eac17e15347d	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Aisyah test ketiga	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	t	\N
a13d46aa-541f-433d-94a5-ef4f75592f40	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Tiket Selesai	Tiket "Aisyah test kedua" telah diselesaikan	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
31c4d6d9-337f-4032-98b0-eeabc5438e16	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Komentar Baru	Ada balasan baru di tiket "Aisyah test kedua"	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
a0b9da01-e870-430c-a6ed-73a95854f903	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Aisyah test ketiga	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	t	\N
a0c84d46-16ff-472a-b932-a7f26d62b42f	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Aisyah test kedua	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
03586ace-6f29-46f1-a3c0-c4f8796f6736	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Aisyah test ketiga	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	t	\N
e268439b-5f4d-4622-a25a-63d37e610087	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Diassign ke Kamu	Tiket "Aisyah test ketiga" telah diassign kepada kamu	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	t	\N
ec089d41-ae13-4667-91be-46adc8a9e020	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Aisyah test kedua	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
82b086c7-d3d9-4bfb-9a7f-42738bbca4d6	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Aisyah create tiket test	4f29f478-59d1-48b5-a53d-76dc3a8358d8	t	\N
6fb114a7-3a14-4fdd-9454-7512fddb83ca	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Tiket Selesai	Tiket "Aisyah test ketiga" telah diselesaikan	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	t	\N
70ae3043-4fd5-4b18-9d62-a1f3e8371a71	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Coba notif	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
0380c942-33fe-4cd7-b29e-2fada6f3583b	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Coba notif	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
3beebe61-3632-48f7-a817-cac1288ce730	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Diassign ke Kamu	Tiket "Coba notif" telah diassign kepada kamu	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
c0ec786f-ab98-49e6-af46-f21009f17b1f	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Tiket Selesai	Tiket "Coba notif" telah diselesaikan	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
28d7c891-84a4-4187-a062-ffb2e5ea84c3	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Komentar Baru	Ada balasan baru di tiket "Coba notif"	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
9b538071-96ff-45a0-8319-a0dc52bebb39	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Laptop blank	f48feb7e-67f4-469e-b165-5569b6e98589	t	\N
53d2b224-b19f-4659-aee9-1e3d7569055e	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Laptop blank	f48feb7e-67f4-469e-b165-5569b6e98589	t	\N
dbd5f545-c7d4-49dd-acf0-c4a894aba2b5	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Laptop blank" telah diassign kepada kamu	f48feb7e-67f4-469e-b165-5569b6e98589	t	\N
34bf91d0-db36-4c41-8729-d7fb4662d836	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Komentar Baru	Ada balasan baru di tiket "Aisyah test kedua"	07fd4334-14ce-4fca-9d73-ab10c82f32f1	t	\N
b6c587b5-0518-468b-b3ca-d3dab5a50a1e	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Coba notif	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	t	\N
f8dffa1a-2831-459d-b604-2402bc2986b9	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	\N	Tiket Selesai	Tiket "Laptop blank" telah diselesaikan	f48feb7e-67f4-469e-b165-5569b6e98589	t	\N
20268abf-61fc-414a-81a5-acff0b4847de	8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	\N	Tiket Baru	Tiket baru dibuat: Test Create Tiket	cb8e4610-6827-4607-9576-81dae896480b	f	\N
838a654a-ec67-4ec1-b054-d948a2d8aa26	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Komentar Baru	Ada balasan baru di tiket "Test buat tiket"	\N	t	2026-07-03 04:25:28+07
b5bd323e-ce28-4d2d-a5fc-b9fed738a994	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Komentar Baru	Ada balasan baru di tiket "Test buat tiket"	\N	t	2026-07-03 04:26:30+07
54ef4c98-deca-44bb-9e6f-1ae5742bb33f	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Status Tiket Diperbarui	Tiket "Test buat tiket" statusnya berubah menjadi closed	\N	t	2026-07-03 04:26:44+07
3ab593b3-2091-4275-9e54-dd33a4db2ce8	\N	\N	Tiket Baru	Tiket baru dibuat: Test buat tiket	\N	f	2026-07-01 19:07:15+07
c58fc0c7-6ec8-4d36-b73b-83a4c4acf753	\N	\N	Tiket Baru	Tiket baru dibuat: Test buat tiket	\N	f	2026-07-01 19:07:16+07
8d349696-1e6c-492f-9ce0-f23bb1998ccf	\N	\N	Tiket Baru	Tiket baru dibuat: Test buat tiket	\N	f	2026-07-01 19:07:15+07
7274fea7-8afe-4874-9037-a935f1e64157	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Test buat tiket" telah diassign kepada kamu	\N	t	2026-07-03 04:25:06+07
d9a4191b-c306-4b44-858b-bf1dbe03b6df	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Komentar Baru	Ada balasan baru di tiket "Test buat tiket"	\N	t	2026-07-03 04:25:28+07
bb425ebb-b1ac-47c9-bd1e-2f53ceed2a3d	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Tiket Selesai	Tiket "Test Tiket" telah diselesaikan	8cd85a5c-315d-4a54-ab2c-23969a845c13	t	\N
eb6a28e0-42c0-4361-9665-c5c5ecd19b0a	8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	\N	Tiket Baru	Tiket baru dibuat: Ulang create tiket	837701a9-7d5e-4021-adaf-1cf6a4c13e6a	f	\N
5ea36d84-a469-4381-b328-6b5d373919ef	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Tiket Baru	Tiket baru dibuat: Ulang create tiket	837701a9-7d5e-4021-adaf-1cf6a4c13e6a	f	\N
785ccd38-7b91-439b-bc59-99765f0a4a46	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Ulang create tiket	837701a9-7d5e-4021-adaf-1cf6a4c13e6a	t	\N
9077da84-583f-4ff1-a54a-984d1aa2a4b8	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Baru	Tiket baru dibuat: Ulang create tiket	837701a9-7d5e-4021-adaf-1cf6a4c13e6a	t	\N
4ddd59e8-0a1d-4b9a-be43-3d31dcd1e675	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "Test Create Tiket" telah diassign kepada kamu	cb8e4610-6827-4607-9576-81dae896480b	t	\N
92593d94-30a7-4a53-bb1b-67df7cd88585	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Tiket Selesai	Tiket "Test Create Tiket" telah diselesaikan	cb8e4610-6827-4607-9576-81dae896480b	f	\N
82e65aa4-7201-4040-850b-d5958b278354	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Komentar Baru	Ada balasan baru di tiket "Test Create Tiket"	cb8e4610-6827-4607-9576-81dae896480b	f	\N
1e95944d-f6aa-48ed-8728-d59e5e6a52d0	8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	\N	Tiket Baru	Tiket baru dibuat: test user lagi	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	f	\N
08d6f923-cd75-4e41-8510-994ea54f31bf	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Tiket Baru	Tiket baru dibuat: test user lagi	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	f	\N
a2914ee1-ec31-4b12-a0bd-f6e0d97663ec	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: test user lagi	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	t	\N
2186fec8-ed2a-4ffc-aa38-3b9d5192ed6c	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Test Create Tiket	cb8e4610-6827-4607-9576-81dae896480b	t	\N
3b55041b-25c0-4222-9671-6669e95be2de	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Diassign ke Kamu	Tiket "Test Tiket" telah diassign kepada kamu	8cd85a5c-315d-4a54-ab2c-23969a845c13	t	\N
84272b99-c464-4e3b-be94-369de4b9dffc	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Diassign ke Kamu	Tiket "test user lagi" telah diassign kepada kamu	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	t	\N
7adbe3bd-c394-446e-aaa1-7421edd334c7	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Baru	Tiket baru dibuat: Ulang create tiket	837701a9-7d5e-4021-adaf-1cf6a4c13e6a	t	\N
c7f18d64-6cdc-4d8f-8c89-51bc8fda4182	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Tiket Selesai	Tiket "test user lagi" telah diselesaikan	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	t	\N
8ebce4d5-3e86-4f52-a890-6037df392806	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Komentar Baru	Ada balasan baru di tiket "test user lagi"	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	t	\N
33454bf4-c151-45be-a7e9-21f017cca0de	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Komentar Baru	Ada balasan baru di tiket "test user lagi"	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	f	\N
87647b7c-aa56-486d-96da-f0bc6c1ea040	8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	\N	Tiket Baru	Tiket baru dibuat: buat tiket test	c0864a2f-58b4-4068-9702-7b8fd249dbcf	f	\N
65b65d9d-29dd-4a51-a6dd-9871a7e52ea8	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Tiket Baru	Tiket baru dibuat: buat tiket test	c0864a2f-58b4-4068-9702-7b8fd249dbcf	f	\N
613ae8c0-c7f8-4d6d-bfbe-5308e68db86c	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: buat tiket test	c0864a2f-58b4-4068-9702-7b8fd249dbcf	t	\N
7d84e21e-b104-4983-91ac-1bd492190135	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Komentar Baru	Ada balasan baru di tiket "buat tiket test"	c0864a2f-58b4-4068-9702-7b8fd249dbcf	t	\N
99699fc0-c003-46f9-b4a4-0e01be6a1c79	773bd6e0-35a2-4f67-9308-ce6b30df8efd	\N	Tiket Diassign ke Kamu	Tiket "buat tiket test" telah diassign kepada kamu	c0864a2f-58b4-4068-9702-7b8fd249dbcf	t	\N
67e2d46d-e845-4a9f-bf48-f898eda77fe9	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Tiket Selesai	Tiket "buat tiket test" telah diselesaikan	c0864a2f-58b4-4068-9702-7b8fd249dbcf	t	\N
96e9928b-0fb7-4dcf-8ee0-923ec91434bc	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	Komentar Baru	Ada balasan baru di tiket "buat tiket test"	c0864a2f-58b4-4068-9702-7b8fd249dbcf	t	\N
28ba400c-0fa1-49ae-b8a1-28eb6fc19309	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Komentar Baru	Ada balasan baru di tiket "Test Tiket"	8cd85a5c-315d-4a54-ab2c-23969a845c13	f	\N
4b20332e-1662-4014-a775-cf56b52983b0	9632db3d-a5db-4160-b506-0af142578c5c	\N	Tiket Baru	Tiket baru dibuat: Test Kedua Buat Tiket	\N	f	\N
333d6709-0d6d-45fb-b371-10985901e67d	8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	\N	Tiket Baru	Tiket baru dibuat: Test Kedua Buat Tiket	\N	f	\N
e868079b-a078-4b8b-b4f8-a24cf118cb22	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	\N	Tiket Baru	Tiket baru dibuat: Test Kedua Buat Tiket	\N	f	\N
47ce9ef6-f9aa-4c6d-801b-eeba026784fb	ce3b76ff-96a5-40c6-bfb6-8baacba80237	\N	Tiket Baru	Tiket baru dibuat: Test Kedua Buat Tiket	\N	f	\N
92b79996-1fb6-4b6a-8872-4eeec020a4d0	071ea1e2-017c-449f-912e-ed4a10c6d6a3	\N	Tiket Diassign ke Kamu	Tiket "Test Kedua Buat Tiket" telah diassign kepada kamu	\N	f	\N
8274a2b3-772b-4142-9cc5-24f40c9ced6e	159bef04-8488-4db6-9f9f-2d5f82a92251	\N	Tiket Selesai	Tiket "Test Kedua Buat Tiket" telah diselesaikan	\N	t	\N
\.


--
-- TOC entry 5123 (class 0 OID 34267)
-- Dependencies: 236
-- Data for Name: password_resets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.password_resets (id, email, token, expires_at, created_at, updated_at) FROM stdin;
5	usertest@gmail.com	349124	2026-07-05 22:17:00+07	2026-07-05 22:02:00+07	2026-07-05 22:02:00+07
\.


--
-- TOC entry 5116 (class 0 OID 34157)
-- Dependencies: 229
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5121 (class 0 OID 34216)
-- Dependencies: 234
-- Data for Name: ticket_histories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ticket_histories (id, ticket_id, user_id, created_at, from_status, to_status, comment) FROM stdin;
df51e4b5-dfc4-458d-b9d3-af76397fef54	9e36b40b-488d-4ffd-b137-af88003281a8	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-03 03:46:06+07	\N	\N	\N
38562f7c-0ab8-401d-8db6-c51e8cb3c5c9	20cfd206-adb9-4390-839f-7e9dd4809c3c	\N	2026-06-30 14:24:54+07	\N	\N	\N
54c8abf4-6111-4a0d-8625-daaf02139b58	07b39a8c-a2bb-4ebd-b168-125d2e18c8d1	\N	2026-06-30 18:52:22+07	\N	\N	\N
c6cf3ebf-c354-4516-ab52-19c5a68a8309	07b39a8c-a2bb-4ebd-b168-125d2e18c8d1	\N	2026-06-30 18:54:02+07	\N	\N	\N
b8243f07-97d0-4957-b890-7d508713aa04	2ace73e2-bba3-4269-a328-8b5803d91d41	\N	2026-06-24 02:49:43+07	\N	\N	\N
2709269f-c622-4302-ae5e-8ac0a44c3ee1	20cfd206-adb9-4390-839f-7e9dd4809c3c	\N	2026-06-30 14:32:38+07	\N	\N	\N
668f4d4c-d24f-44c9-adbb-33dd0659d214	07fd4334-14ce-4fca-9d73-ab10c82f32f1	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-03 17:18:01+07	\N	\N	\N
f5c44619-8805-40bc-8eba-f0e40fd995bd	07fd4334-14ce-4fca-9d73-ab10c82f32f1	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-03 17:47:26+07	\N	\N	\N
b2a54f17-10e1-461f-ac05-1d0696294b3f	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-03 18:03:06+07	\N	\N	\N
a3a29195-0c23-4798-b0b7-9f20478552aa	8f715dd2-12ff-4dd2-8517-2fefd5d099ef	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-03 18:04:31+07	\N	\N	\N
aa437898-56ae-4b3d-b861-fd2530b32541	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-03 18:30:24+07	\N	\N	\N
78112892-4315-47b3-8c74-7643433b9f5d	eb0e5ae0-9108-43a4-b6ef-2869515e0a94	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-03 18:32:53+07	\N	\N	\N
014531d0-50ca-4eb4-b355-6393fea695e4	f48feb7e-67f4-469e-b165-5569b6e98589	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-03 19:29:33+07	open	in_progress	Ditugaskan ke Hadi Helpdesk
942c445d-7994-4795-bdbd-e4b9744a7d94	f48feb7e-67f4-469e-b165-5569b6e98589	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-03 19:31:03+07	in_progress	closed	Tiket diselesaikan
b3eb5023-208d-4f55-b9b8-6fbe9cb14108	8cd85a5c-315d-4a54-ab2c-23969a845c13	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	2026-07-04 21:39:15+07	open	in_progress	Ditugaskan ke Tedi Helpdesk
5a64a16c-f794-4b57-a6e1-9acd69deec95	8cd85a5c-315d-4a54-ab2c-23969a845c13	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-04 22:09:08+07	in_progress	closed	Tiket diselesaikan
2b8c6c34-1c89-44f7-911d-a79136dec914	cb8e4610-6827-4607-9576-81dae896480b	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-05 13:09:44+07	open	in_progress	Ditugaskan ke Hadi Helpdesk
7827d76f-daac-48b6-aebf-d0846967290b	cb8e4610-6827-4607-9576-81dae896480b	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-05 13:11:55+07	in_progress	closed	Tiket diselesaikan
47742138-ff17-48af-911a-5f6516874420	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-05 13:32:54+07	open	in_progress	Ditugaskan ke Tedi Helpdesk
6a8b0715-bf50-40ee-b7eb-f31d335e59cb	592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-05 13:35:55+07	in_progress	closed	Tiket diselesaikan
5ac3e2ba-0bc9-4bee-ba67-6b8eccbd544b	c0864a2f-58b4-4068-9702-7b8fd249dbcf	9632db3d-a5db-4160-b506-0af142578c5c	2026-07-05 14:37:15+07	open	in_progress	Ditugaskan ke Hadi Helpdesk
26102b35-c993-4742-9f5f-fdd02e6c5bbe	c0864a2f-58b4-4068-9702-7b8fd249dbcf	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-05 14:43:00+07	in_progress	closed	Tiket diselesaikan
\.


--
-- TOC entry 5118 (class 0 OID 34186)
-- Dependencies: 231
-- Data for Name: tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tickets (id, title, description, status, priority, category, user_id, assigned_to, created_at, updated_at) FROM stdin;
9e36b40b-488d-4ffd-b137-af88003281a8	Laptop tidak bisa nyala	Saat digunakan, tiba-tiba mati sendiri. Kursor hilang tetapi tombol power masih nyala.	in_progress	high	Hardware	\N	\N	2026-07-01 19:21:48+07	2026-07-03 03:46:06+07
7c3192c4-d8d5-44d8-a393-2192e3b79436	Test tiket user	Deskripsi tiket user	open	high	Software	\N	\N	2026-06-04 21:53:23+07	2026-06-04 21:53:23+07
0af11516-9922-4fdd-b543-49135934fc77	Test kedua user	Deskripsi Test kedua user	open	high	Software	\N	\N	2026-06-05 15:27:27+07	2026-06-05 15:27:27+07
eb0e5ae0-9108-43a4-b6ef-2869515e0a94	Coba notif	coba notif	closed	medium	Software	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-03 18:28:46+07	2026-07-03 18:32:53+07
2d86b837-cea2-483d-9593-e9a4d275e02b	Halo	halo	open	low	Software	\N	\N	2026-06-30 23:41:44+07	2026-06-30 23:41:44+07
cc7b7741-54f1-4eed-b6b7-0c6a86028b98	Halo	halo	open	low	Software	\N	\N	2026-06-30 23:41:54+07	2026-06-30 23:41:54+07
8d0a6cf3-c579-4767-b8b4-b9abd3f6d030	Halo	halo	open	low	Software	\N	\N	2026-06-30 23:45:50+07	2026-06-30 23:45:50+07
79ca6e11-63ba-4caa-8f7c-081e3c13ed2a	Halo	halo	open	low	Software	\N	\N	2026-06-30 23:52:55+07	2026-06-30 23:52:55+07
3e7b2d02-04fa-42be-b39f-4e089f3f9ca2	Laptop tidak bisa menyala	Laptop tiba-tiba mati sejak kemarin pagi dan tidak bisa dihidupkan sama sekali	in_progress	critical	Hardware	\N	\N	2026-06-03 17:16:22+07	2026-06-03 18:43:14+07
98c722f7-8635-4a97-9eed-057aa83e843f	Laptop tidak bisa menyala	Laptop tiba-tiba mati sejak kemarin pagi dan tidak bisa dihidupkan sama sekali	open	high	Hardware	\N	\N	2026-06-03 18:47:09+07	2026-06-03 18:47:09+07
b89e3634-279a-4480-b699-3c2aa462d8b7	Tiket after migration	Deskripsi tiket after migration	in_progress	high	Software	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	2026-07-03 11:11:13+07	2026-07-03 11:21:58+07
07b39a8c-a2bb-4ebd-b168-125d2e18c8d1	Test ui	test	resolved	medium	Software	\N	\N	2026-06-30 18:02:34+07	2026-06-30 18:54:02+07
2ace73e2-bba3-4269-a328-8b5803d91d41	Test aja	test aja	resolved	low	Software	\N	\N	2026-06-24 01:30:29+07	2026-06-24 02:49:43+07
20cfd206-adb9-4390-839f-7e9dd4809c3c	Demo	deskripsi demo	resolved	low	Software	\N	\N	2026-06-30 14:23:04+07	2026-06-30 14:32:38+07
f48feb7e-67f4-469e-b165-5569b6e98589	Laptop blank	Laptop blank tidak bisa dipencet apapun	closed	high	Software	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-03 19:28:19+07	2026-07-03 19:31:03+07
4f29f478-59d1-48b5-a53d-76dc3a8358d8	Aisyah create tiket test	Description aisyah test	closed	low	Software	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-03 16:47:24+07	2026-07-03 16:57:08+07
8cd85a5c-315d-4a54-ab2c-23969a845c13	Test Tiket	Ini test tiket setelah migrasi auth	closed	low	Software	b3995ad9-46df-4e23-b490-6fb30e197e79	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-01 14:53:16+07	2026-07-04 22:09:07+07
837701a9-7d5e-4021-adaf-1cf6a4c13e6a	Ulang create tiket	Ulang create tiket	open	high	Software	b3995ad9-46df-4e23-b490-6fb30e197e79	\N	2026-07-05 13:07:53+07	2026-07-05 13:07:53+07
07fd4334-14ce-4fca-9d73-ab10c82f32f1	Aisyah test kedua	aisyah test kedua	closed	medium	Hardware	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-03 17:06:55+07	2026-07-03 17:47:26+07
8f715dd2-12ff-4dd2-8517-2fefd5d099ef	Aisyah test ketiga	Aisyah test ketiga	closed	high	Software	efe087a6-dcb4-49c0-b1c3-d21b1be04a70	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-03 17:07:18+07	2026-07-03 18:04:31+07
cb8e4610-6827-4607-9576-81dae896480b	Test Create Tiket	Halo ini create tiket saat testing	closed	high	Software	ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-04 21:10:58+07	2026-07-05 13:11:55+07
592400fd-ea0b-49fb-aabb-a0b3cd6db2a0	test user lagi	testesttest	closed	high	Hardware	b3995ad9-46df-4e23-b490-6fb30e197e79	071ea1e2-017c-449f-912e-ed4a10c6d6a3	2026-07-05 13:31:54+07	2026-07-05 13:35:55+07
c0864a2f-58b4-4068-9702-7b8fd249dbcf	buat tiket test	buat tiket test	closed	high	Software	b3995ad9-46df-4e23-b490-6fb30e197e79	773bd6e0-35a2-4f67-9308-ce6b30df8efd	2026-07-05 14:36:05+07	2026-07-05 14:43:00+07
\.


--
-- TOC entry 5117 (class 0 OID 34173)
-- Dependencies: 230
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, name, email, password, role, created_at, updated_at, avatar) FROM stdin;
773bd6e0-35a2-4f67-9308-ce6b30df8efd	Hadi Helpdesk	hadi@test.com	$2y$12$hs6zqbojfzFLHZllvESRNOV6frx2ESeztOGuRHGhLoAZXUS1VdiIq	helpdesk	2026-07-01 19:22:42+07	2026-07-01 19:22:42+07	\N
9632db3d-a5db-4160-b506-0af142578c5c	Ana Admin	ana@test.com	$2y$12$NYe6EdHxTC6pbabQzX/uG.T6dyP3GyTNO0gT7SD855rYNQ95jWj9q	admin	2026-07-01 19:23:18+07	2026-07-01 19:23:18+07	\N
071ea1e2-017c-449f-912e-ed4a10c6d6a3	Tedi Helpdesk	tedi@test.com	$2y$12$MjKovL.f7.5N46Jkw170Iu2ScZwvVlhPQNPEcQxeqB6OVs2SLQUbi	helpdesk	2026-07-03 16:33:45+07	2026-07-03 16:33:45+07	\N
efe087a6-dcb4-49c0-b1c3-d21b1be04a70	Aisyah User	aisyah@test.com	$2y$12$lbuVNDlF/4LdQWDFn4qvAe568e6O.T3UZxHBo4M6MNOVKlsXOzKrC	user	2026-07-03 16:45:20+07	2026-07-03 16:45:20+07	\N
57d9e1f6-17d2-4532-92ae-b245900ea17b	User Baru	userbaru@test.com	$2y$12$OR0Z7D3eLjK8mWoQq4/u6uBQCdlUAFRg./BjuoUfcU2J47hTzbxwu	user	2026-07-04 20:43:41+07	2026-07-04 20:43:41+07	\N
8332d9a2-b8ca-4184-ad80-2b348dfb7d7c	Coba Reset Password and Update User Name	testresetemail@gmail.com	$2y$12$rN8k5v/6gGMNt2.N7yOtae6D3K1fkj3A/TkucFrO/1/Fow.sO5Piu	admin	2026-07-03 19:50:26+07	2026-07-04 20:57:13+07	\N
ed315a1d-3b0d-4035-921a-4ad2d4dc70fc	User Test	newuser@test.com	$2y$12$WdB9JsmYmpqIQe5CET0XPeRTCtTSRa50sIYTs49Ig76PeKlOHwhZS	admin	2026-07-04 18:44:32+07	2026-07-04 18:44:32+07	\N
db612740-1d27-495e-a92c-d6624a218e1a	Test Register Full	registerfull@test.com	$2y$12$Y2.k.R7kBR21FPpju4z84eaFn0U1FLiTTml2iXQjp9FaB2A5K.36K	user	2026-07-05 09:58:49+07	2026-07-05 09:58:49+07	\N
b3995ad9-46df-4e23-b490-6fb30e197e79	Zelvia User	zelviarani16@gmail.com	$2y$12$c2y1rNM0bNU4kMZtvYC6reRIpFmClRBxWJykcOb3NPon67gEJfHhS	user	2026-07-01 13:13:41+07	2026-07-05 12:36:06+07	\N
2db7bca3-2176-48a1-bfbc-726ee6d9157f	User Test	usertest@gmail.com	$2y$12$33955rFfNccAERhwX3E/U.U/LLiNYrviKRoIjIhSrZp00pM5XbNgi	user	2026-07-05 22:00:00+07	2026-07-05 22:00:00+07	\N
ce3b76ff-96a5-40c6-bfb6-8baacba80237	Test Create Update	testcreate@test.com	$2y$12$fZRCByQTe8Z6x5m/vmRBDu15rM9o72CH3Vs9hfYzVIIACZtdTHn6K	admin	2026-07-05 22:42:27+07	2026-07-05 22:46:05+07	\N
159bef04-8488-4db6-9f9f-2d5f82a92251	User Test	evizelvia226@gmail.com	$2y$12$BOHVgJszZpbup7/3C6mvVOGUcrJTuHAA5F2ch0/ys/0WLAbEY1syy	user	2026-07-05 22:27:40+07	2026-07-05 22:31:08+07	\N
\.


--
-- TOC entry 5134 (class 0 OID 0)
-- Dependencies: 226
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, false);


--
-- TOC entry 5135 (class 0 OID 0)
-- Dependencies: 223
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- TOC entry 5136 (class 0 OID 0)
-- Dependencies: 219
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.migrations_id_seq', 7, true);


--
-- TOC entry 5137 (class 0 OID 0)
-- Dependencies: 235
-- Name: password_resets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.password_resets_id_seq', 6, true);


--
-- TOC entry 5138 (class 0 OID 0)
-- Dependencies: 228
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 1, false);


--
-- TOC entry 4921 (class 2606 OID 34105)
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- TOC entry 4918 (class 2606 OID 34094)
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- TOC entry 4945 (class 2606 OID 34215)
-- Name: comments comments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_pkey PRIMARY KEY (id);


--
-- TOC entry 4928 (class 2606 OID 34153)
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- TOC entry 4930 (class 2606 OID 34155)
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- TOC entry 4926 (class 2606 OID 34136)
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- TOC entry 4923 (class 2606 OID 34121)
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- TOC entry 4915 (class 2606 OID 34084)
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 4943 (class 2606 OID 34206)
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- TOC entry 4950 (class 2606 OID 34276)
-- Name: password_resets password_resets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_pkey PRIMARY KEY (id);


--
-- TOC entry 4932 (class 2606 OID 34169)
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- TOC entry 4934 (class 2606 OID 34172)
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- TOC entry 4947 (class 2606 OID 34224)
-- Name: ticket_histories ticket_histories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket_histories
    ADD CONSTRAINT ticket_histories_pkey PRIMARY KEY (id);


--
-- TOC entry 4941 (class 2606 OID 34196)
-- Name: tickets tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_pkey PRIMARY KEY (id);


--
-- TOC entry 4937 (class 2606 OID 34185)
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- TOC entry 4939 (class 2606 OID 34183)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4916 (class 1259 OID 34095)
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- TOC entry 4919 (class 1259 OID 34106)
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- TOC entry 4924 (class 1259 OID 34122)
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- TOC entry 4948 (class 1259 OID 34277)
-- Name: password_resets_email_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX password_resets_email_index ON public.password_resets USING btree (email);


--
-- TOC entry 4935 (class 1259 OID 34170)
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON public.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- TOC entry 4955 (class 2606 OID 34246)
-- Name: comments comments_ticket_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_ticket_id_foreign FOREIGN KEY (ticket_id) REFERENCES public.tickets(id) ON DELETE CASCADE;


--
-- TOC entry 4956 (class 2606 OID 34251)
-- Name: comments comments_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4953 (class 2606 OID 34241)
-- Name: notifications notifications_ticket_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_ticket_id_foreign FOREIGN KEY (ticket_id) REFERENCES public.tickets(id) ON DELETE SET NULL;


--
-- TOC entry 4954 (class 2606 OID 34236)
-- Name: notifications notifications_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4957 (class 2606 OID 34256)
-- Name: ticket_histories ticket_histories_ticket_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket_histories
    ADD CONSTRAINT ticket_histories_ticket_id_foreign FOREIGN KEY (ticket_id) REFERENCES public.tickets(id) ON DELETE CASCADE;


--
-- TOC entry 4958 (class 2606 OID 34261)
-- Name: ticket_histories ticket_histories_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ticket_histories
    ADD CONSTRAINT ticket_histories_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4951 (class 2606 OID 34231)
-- Name: tickets tickets_assigned_to_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_assigned_to_foreign FOREIGN KEY (assigned_to) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- TOC entry 4952 (class 2606 OID 34226)
-- Name: tickets tickets_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tickets
    ADD CONSTRAINT tickets_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


-- Completed on 2026-07-06 20:27:09

--
-- PostgreSQL database dump complete
--

\unrestrict MXj1kRrIUtutbHAZmKutplYpCJtkm2dCwqHJu3jb65yPmUkrukrVMqdfuNtyYGd

