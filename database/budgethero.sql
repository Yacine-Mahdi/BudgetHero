--
-- PostgreSQL database dump
--

\restrict 3SWZwYXcnO7qKfG7xvyKjm0dKCZdfzeq0Almp8JBbUfPrVFPobdDWZsVRtP8S6i

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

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

--
-- Name: ChatRole; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."ChatRole" AS ENUM (
    'USER',
    'ASSISTANT'
);


--
-- Name: OcrStatus; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."OcrStatus" AS ENUM (
    'NONE',
    'PENDING',
    'DONE',
    'FAILED'
);


--
-- Name: Role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."Role" AS ENUM (
    'USER',
    'ADMIN'
);


--
-- Name: TransactionKind; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public."TransactionKind" AS ENUM (
    'EXPENSE',
    'INCOME'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.accounts (
    id text NOT NULL,
    "accountId" text NOT NULL,
    "providerId" text NOT NULL,
    "userId" text NOT NULL,
    "accessToken" text,
    "refreshToken" text,
    "idToken" text,
    "accessTokenExpiresAt" timestamp(3) without time zone,
    "refreshTokenExpiresAt" timestamp(3) without time zone,
    scope text,
    password text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id text NOT NULL,
    "userId" text NOT NULL,
    name text NOT NULL,
    color text DEFAULT '#64748b'::text NOT NULL,
    kind public."TransactionKind" DEFAULT 'EXPENSE'::public."TransactionKind" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: chat_conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_conversations (
    id text NOT NULL,
    "userId" text NOT NULL,
    title text DEFAULT 'New conversation'::text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id text NOT NULL,
    "conversationId" text NOT NULL,
    role public."ChatRole" NOT NULL,
    content text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receipts (
    id text NOT NULL,
    "userId" text NOT NULL,
    bucket text NOT NULL,
    "objectKey" text NOT NULL,
    sha256 text NOT NULL,
    "sizeBytes" integer NOT NULL,
    mime text NOT NULL,
    "ocrStatus" public."OcrStatus" DEFAULT 'NONE'::public."OcrStatus" NOT NULL,
    "ocrResult" jsonb,
    "deletedAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: savings_goals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.savings_goals (
    id text NOT NULL,
    "userId" text NOT NULL,
    name text NOT NULL,
    "targetMillimes" integer NOT NULL,
    "savedMillimes" integer DEFAULT 0 NOT NULL,
    deadline date,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    token text NOT NULL,
    "ipAddress" text,
    "userAgent" text,
    "userId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transactions (
    id text NOT NULL,
    "userId" text NOT NULL,
    "categoryId" text NOT NULL,
    "receiptId" text,
    kind public."TransactionKind" NOT NULL,
    "amountMillimes" integer NOT NULL,
    "occurredOn" date NOT NULL,
    merchant text,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id text NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    "emailVerified" boolean DEFAULT false NOT NULL,
    image text,
    role public."Role" DEFAULT 'USER'::public."Role" NOT NULL,
    banned boolean DEFAULT false NOT NULL,
    currency text DEFAULT 'TND'::text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: verifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.verifications (
    id text NOT NULL,
    identifier text NOT NULL,
    value text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
ed808507-68ef-4cd2-a87a-34e2cfe56e2a	77008875281d32ec158caad15117dd8db2f44952f8d2ade4797038f06a8c10eb	2026-12-07 21:24:51.823266+00	20261207212451_init	\N	\N	2026-12-07 21:24:51.613079+00	1
\.


--
-- Data for Name: accounts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.accounts (id, "accountId", "providerId", "userId", "accessToken", "refreshToken", "idToken", "accessTokenExpiresAt", "refreshTokenExpiresAt", scope, password, "createdAt", "updatedAt") FROM stdin;
JQuTO1U0HJVw2bn3ebXObJ3vHXyQIhCa	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	credential	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	\N	\N	\N	\N	\N	\N	$argon2id$v=19$m=19456,t=2,p=1$fxKeEBj6uVdJGAmFSuKQrQ$Yd+CZ+uEX59cj0GDOZ7wLX0LfA2t7yhRnJ9FA6ULh3U	2026-12-08 04:22:40.324	2026-12-08 04:22:40.325
17LaAdx3p5iSnDGXuyUdMwM6C1B1ieLm	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	credential	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	\N	\N	\N	\N	\N	\N	$argon2id$v=19$m=19456,t=2,p=1$tdjigmiKsDKb6+sG76UKiw$5AottSjpVVFOwuG5jnhFQB0n9uzxEmaVI+i+ID6Qjho	2026-12-08 04:22:40.675	2026-12-08 04:22:40.675
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categories (id, "userId", name, color, kind, "createdAt") FROM stdin;
cmxe7127x00000vpzhu4nibd3	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Alimentation	#16a34a	EXPENSE	2026-12-08 04:22:40.509
cmxe7127x00010vpzmbiamxgb	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Transport	#2563eb	EXPENSE	2026-12-08 04:22:40.509
cmxe7127y00020vpzj0xtaa8k	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Logement	#9333ea	EXPENSE	2026-12-08 04:22:40.509
cmxe7127y00030vpze2dtk9se	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Loisirs	#ea580c	EXPENSE	2026-12-08 04:22:40.509
cmxe7127y00040vpzb9m23glj	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Études	#0891b2	EXPENSE	2026-12-08 04:22:40.509
cmxe7127y00050vpz3ru5f4yn	FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Salaire / Bourse	#15803d	INCOME	2026-12-08 04:22:40.509
cmxe712gz00060vpztt1y5r0p	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Alimentation	#16a34a	EXPENSE	2026-12-08 04:22:40.835
cmxe712gz00070vpzibjipp1x	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Transport	#2563eb	EXPENSE	2026-12-08 04:22:40.835
cmxe712gz00080vpzvru3dl8x	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Logement	#9333ea	EXPENSE	2026-12-08 04:22:40.835
cmxe712gz00090vpzd82dq7d8	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Loisirs	#ea580c	EXPENSE	2026-12-08 04:22:40.835
cmxe712gz000a0vpz4zjo0ian	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Études	#0891b2	EXPENSE	2026-12-08 04:22:40.835
cmxe712gz000b0vpz9hfmapu2	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Salaire / Bourse	#15803d	INCOME	2026-12-08 04:22:40.835
\.


--
-- Data for Name: chat_conversations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.chat_conversations (id, "userId", title, "createdAt", "updatedAt") FROM stdin;
\.


--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.chat_messages (id, "conversationId", role, content, "createdAt") FROM stdin;
\.


--
-- Data for Name: receipts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.receipts (id, "userId", bucket, "objectKey", sha256, "sizeBytes", mime, "ocrStatus", "ocrResult", "deletedAt", "createdAt") FROM stdin;
\.


--
-- Data for Name: savings_goals; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.savings_goals (id, "userId", name, "targetMillimes", "savedMillimes", deadline, "createdAt", "updatedAt") FROM stdin;
cmxe712jf004u0vpz06x2mly6	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Nouvel ordinateur	1800000	650000	2027-06-30	2026-12-08 04:22:40.923	2026-12-08 04:22:40.923
cmxe712jf004v0vpzonkh3wlx	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Vacances à Djerba	600000	120000	\N	2026-12-08 04:22:40.923	2026-12-08 04:22:40.923
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.transactions (id, "userId", "categoryId", "receiptId", kind, "amountMillimes", "occurredOn", merchant, note, "createdAt", "updatedAt") FROM stdin;
cmxe712il001x0vpz3u42lirm	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	43903	2026-09-25	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il001y0vpziweh93cn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	8528	2026-09-16	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il001z0vpzbkf8h694	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	40287	2026-09-07	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00200vpz28qstpqx	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	56664	2026-09-05	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00210vpzjrdh741i	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	18376	2026-09-06	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00220vpzf63ka2g2	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	18269	2026-09-22	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00230vpzs1i9e5sc	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	8092	2026-09-06	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00240vpz3ikcig2x	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	7439	2026-09-23	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00250vpze76wg866	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	53067	2026-09-03	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00260vpz2dhr3uci	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	15649	2026-09-22	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00270vpz53bk6ksn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6308	2026-09-16	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00280vpzy2mfumh3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	10697	2026-09-21	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00290vpz2k8obr4e	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6747	2026-09-09	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002a0vpzmas1wuxu	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12084	2026-09-26	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002b0vpzztxhr5t2	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1760	2026-09-03	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002c0vpz6631huq8	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	8799	2026-09-17	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002d0vpzk66g6e9e	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12530	2026-09-24	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002e0vpzaoohjdkc	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1699	2026-09-12	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002f0vpzldjvfkht	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	6283	2026-09-14	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002g0vpzjwdky3bh	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	26485	2026-09-24	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002h0vpz8f8rpt10	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	28254	2026-09-01	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002i0vpzd569k8f7	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	24780	2026-09-09	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002j0vpz0o3og5ca	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	10058	2026-09-01	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002k0vpz8bc91xa3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	35865	2026-09-03	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002l0vpz5jh7enwh	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-10-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002m0vpz6jrnlykl	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-10-15	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002n0vpzhw848i8k	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-10-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002o0vpz6628ywy5	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	42770	2026-10-04	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002p0vpzn7yls1d4	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	5208	2026-10-05	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002q0vpz8zzw8xiq	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	46107	2026-10-10	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002r0vpzigu151pn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	42791	2026-10-11	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002s0vpzd5qb8pmx	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	50384	2026-10-19	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002t0vpzpc5hbzu6	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	5276	2026-10-02	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002u0vpz6e636hcw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	24458	2026-10-15	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002v0vpzqzbxrrbf	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	46039	2026-10-20	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002w0vpzptc0ma1h	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	10159	2026-10-08	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002x0vpzyk93tkyp	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	44692	2026-10-05	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002y0vpzqutjik0x	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12934	2026-10-13	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il002z0vpzaylh9rmo	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	2747	2026-10-20	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00300vpzegype1ig	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	14617	2026-10-15	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00310vpzb3tcwfcn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5263	2026-10-17	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00320vpzetbt33v7	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	14437	2026-10-02	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00330vpzhfuonkgo	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	8452	2026-10-09	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00340vpzvounog98	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	3741	2026-10-18	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00350vpz2vbz5k5d	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	4673	2026-10-17	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00360vpzf5fzjki1	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	13353	2026-10-13	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00370vpzp9vs0acp	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	8728	2026-10-19	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00380vpzuqyds8nt	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	33771	2026-10-02	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il00390vpzocih7i1h	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	35287	2026-10-21	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il003a0vpz0jo47isu	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	20894	2026-10-03	Photocopie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il003b0vpzk3aw3g9z	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	31990	2026-10-28	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il003c0vpz69dyijml	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-11-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003d0vpzsgf3nvsu	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-11-15	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003e0vpzch3iqwbl	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-11-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003f0vpzh5u1txj8	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	41363	2026-11-13	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003g0vpz5psve6hi	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	50318	2026-11-18	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003h0vpzzytxw9aw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	40187	2026-11-28	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003i0vpz4kpybmxf	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	13507	2026-11-18	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003j0vpz99varylg	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	56025	2026-11-08	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003k0vpz63i8n2eh	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	34291	2026-11-19	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003l0vpzpacfe2bt	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	16089	2026-11-06	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003m0vpzz6lqc65u	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	37168	2026-11-18	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003n0vpzlvttfn7n	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	44901	2026-11-26	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003o0vpzlh3grq7a	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	12623	2026-11-27	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003p0vpzr4w8z7xm	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	14764	2026-11-04	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003q0vpzsj0siocn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6540	2026-11-08	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003r0vpzpbhbps7s	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5213	2026-11-16	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003s0vpzld4znth9	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5564	2026-11-10	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003t0vpzxkm2r6du	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6798	2026-11-09	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003u0vpzzmhu9nb7	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6721	2026-11-08	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003v0vpzrzq1jixt	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	11714	2026-11-26	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003w0vpz6sdpp8p7	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5181	2026-11-08	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003x0vpzg2upkrq4	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	34571	2026-11-06	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003y0vpzb4szo452	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	38853	2026-11-08	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im003z0vpzh60jckgr	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	35277	2026-11-18	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00400vpz4qb0ahle	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	25737	2026-11-27	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00410vpz0bg9tf3r	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	34295	2026-11-04	Photocopie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00420vpzjq6qu4c0	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	29629	2026-11-01	Photocopie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00430vpz74260tem	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-12-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00440vpzpxcm83cz	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-12-08	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00450vpz93g0fibw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-12-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00460vpzsbcpjj46	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	11206	2026-12-06	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00470vpz19sw9z9i	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	53256	2026-12-03	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00480vpzwh20ibn4	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	23658	2026-12-08	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im00490vpz36hch55r	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	23808	2026-12-08	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004a0vpzoimcxpo3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	12042	2026-12-08	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004b0vpzie4znt56	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	7267	2026-12-08	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004c0vpzg3pkr9e3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	15700	2026-12-08	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004d0vpz5hgmuoec	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	39630	2026-12-08	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004e0vpznlvx0ty9	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	39874	2026-12-08	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004f0vpz5frhm55q	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	32195	2026-12-08	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004g0vpzeje0m6ai	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1676	2026-12-08	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004h0vpzfg3eazb0	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6423	2026-12-03	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004i0vpzocabpp94	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	7593	2026-12-08	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004j0vpzjap6ee42	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12058	2026-12-08	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004k0vpz4lsgadrt	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5668	2026-12-08	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004l0vpzfeii803r	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5014	2026-12-08	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004m0vpz4ddy1rmn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	7405	2026-12-08	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004n0vpzss5wn6tb	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	10032	2026-12-08	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004o0vpz8p56mpv0	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	28759	2026-12-08	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004p0vpzyp4v5dea	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	9126	2026-12-08	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004q0vpz06q9qanl	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	35551	2026-12-08	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004r0vpzpa5jc9g3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	37217	2026-12-08	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004s0vpz3ve7k0mi	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	34420	2026-12-03	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712im004t0vpzbm7smfek	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	17143	2026-12-08	Photocopie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ij000c0vpzv5uz51z6	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-07-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ij000d0vpzpmmo1fmu	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-07-15	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ij000e0vpzgil9q0pw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-07-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ij000f0vpzxocr1fnh	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	37027	2026-07-15	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ij000g0vpz9t34nmzw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	43429	2026-07-22	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000h0vpz34a1gysn	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	33661	2026-07-05	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000i0vpzif4jb6te	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	17447	2026-07-09	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000j0vpz395qr774	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	44072	2026-07-19	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000k0vpzup5k283p	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	19098	2026-07-03	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000l0vpz0p3269kz	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	51740	2026-07-24	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000m0vpzrl9pym09	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	20465	2026-07-24	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000n0vpzq2z4i2hg	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	47136	2026-07-27	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000o0vpzecq0mylq	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	11327	2026-07-10	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000p0vpzfj9hiot9	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1784	2026-07-08	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000q0vpz3jx3m6k5	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	11757	2026-07-08	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000r0vpz1mh8mvjr	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1039	2026-07-17	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000s0vpziteeea25	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	10121	2026-07-20	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000t0vpzxczgww0r	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12379	2026-07-07	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000u0vpzac93zo1j	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	6991	2026-07-26	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000v0vpzzee4fcbv	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12850	2026-07-09	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000w0vpzn9h2n0tg	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	7842	2026-07-01	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000x0vpz1sc056qf	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	37798	2026-07-07	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000y0vpzk86ru10n	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	26499	2026-07-21	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik000z0vpzlr9cczhz	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	33242	2026-07-18	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00100vpz8qtth426	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	8108	2026-07-08	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00110vpzm3xjwa72	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	45204	2026-07-28	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00120vpzvrv3921m	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	41080	2026-07-07	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00130vpz8tcaxo3w	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-08-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00140vpz4txtasc1	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-08-15	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00150vpzf3aqa901	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-08-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00160vpzquvk8pj2	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	8949	2026-08-01	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00170vpzc9hmk4im	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	24562	2026-08-16	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00180vpzesml1ws5	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	28311	2026-08-11	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik00190vpz738i6cea	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	39632	2026-08-12	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001a0vpzrtqcpooy	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	46640	2026-08-13	Boulangerie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001b0vpz4wk2l1uw	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	14402	2026-08-20	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001c0vpzih10pqkb	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	47017	2026-08-18	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001d0vpzzzkv7yrm	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	27965	2026-08-07	Monoprix	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001e0vpzrj8lk1jj	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	23111	2026-08-16	Carrefour	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001f0vpzyef6p0mr	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00060vpztt1y5r0p	\N	EXPENSE	59338	2026-08-24	Aziza	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001g0vpz0b8qr2rp	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	2379	2026-08-27	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001h0vpzgsj0akj1	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	9335	2026-08-04	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001i0vpze8fewkuy	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	12639	2026-08-19	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001j0vpz91k5nzgt	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	11925	2026-08-19	Métro	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001k0vpzyt7o3qhx	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	5717	2026-08-04	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001l0vpzksm22edr	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	1947	2026-08-26	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001m0vpzg99lzaz3	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	10913	2026-08-15	Louage	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001n0vpzs4r1bbew	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00070vpzibjipp1x	\N	EXPENSE	2272	2026-08-16	Taxi	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001o0vpzro0axjwl	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	38270	2026-08-01	Restaurant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001p0vpz7qqovh3a	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	37744	2026-08-18	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001q0vpz5aa8nvwp	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	23327	2026-08-13	Café	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001r0vpzkm9cq2ha	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00090vpzd82dq7d8	\N	EXPENSE	13111	2026-08-07	Cinéma	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001s0vpzbp2aowg2	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	17924	2026-08-28	Photocopie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001t0vpznm2klhwm	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000a0vpz4zjo0ian	\N	EXPENSE	13097	2026-08-20	Librairie	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001u0vpzat6r1hsi	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	450000	2026-09-01	Bourse	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712ik001v0vpzmzeadau7	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz000b0vpz9hfmapu2	\N	INCOME	380000	2026-09-15	Job étudiant	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
cmxe712il001w0vpz8le5jeya	L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	cmxe712gz00080vpzvru3dl8x	\N	EXPENSE	220000	2026-09-02	Loyer foyer	\N	2026-12-08 04:22:40.891	2026-12-08 04:22:40.891
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, "emailVerified", image, role, banned, currency, "createdAt", "updatedAt") FROM stdin;
FeuoYnetZwgjK9o16mcql7Or3DRu6bZN	Administrateur	yacinemahdi39@gmail.com	f	\N	ADMIN	f	TND	2026-12-08 04:22:40.237	2026-12-08 04:22:40.237
L9pRCUqgmOEaga4MBzXEZw54aYfB03Ae	Yacine Étudiant	etudiant@budgethero.tn	f	\N	USER	f	TND	2026-12-08 04:22:40.646	2026-12-08 04:22:40.646
\.


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: chat_conversations chat_conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_conversations
    ADD CONSTRAINT chat_conversations_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: receipts receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT receipts_pkey PRIMARY KEY (id);


--
-- Name: savings_goals savings_goals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.savings_goals
    ADD CONSTRAINT savings_goals_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: verifications verifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verifications
    ADD CONSTRAINT verifications_pkey PRIMARY KEY (id);


--
-- Name: accounts_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "accounts_userId_idx" ON public.accounts USING btree ("userId");


--
-- Name: categories_userId_name_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "categories_userId_name_key" ON public.categories USING btree ("userId", name);


--
-- Name: chat_conversations_userId_updatedAt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "chat_conversations_userId_updatedAt_idx" ON public.chat_conversations USING btree ("userId", "updatedAt");


--
-- Name: chat_messages_conversationId_createdAt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "chat_messages_conversationId_createdAt_idx" ON public.chat_messages USING btree ("conversationId", "createdAt");


--
-- Name: receipts_objectKey_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "receipts_objectKey_key" ON public.receipts USING btree ("objectKey");


--
-- Name: receipts_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "receipts_userId_idx" ON public.receipts USING btree ("userId");


--
-- Name: savings_goals_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "savings_goals_userId_idx" ON public.savings_goals USING btree ("userId");


--
-- Name: sessions_token_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX sessions_token_key ON public.sessions USING btree (token);


--
-- Name: sessions_userId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "sessions_userId_idx" ON public.sessions USING btree ("userId");


--
-- Name: transactions_receiptId_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "transactions_receiptId_key" ON public.transactions USING btree ("receiptId");


--
-- Name: transactions_userId_categoryId_occurredOn_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "transactions_userId_categoryId_occurredOn_idx" ON public.transactions USING btree ("userId", "categoryId", "occurredOn");


--
-- Name: transactions_userId_occurredOn_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "transactions_userId_occurredOn_idx" ON public.transactions USING btree ("userId", "occurredOn");


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (email);


--
-- Name: verifications_identifier_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX verifications_identifier_idx ON public.verifications USING btree (identifier);


--
-- Name: accounts accounts_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT "accounts_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: categories categories_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT "categories_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: chat_conversations chat_conversations_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_conversations
    ADD CONSTRAINT "chat_conversations_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_conversationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT "chat_messages_conversationId_fkey" FOREIGN KEY ("conversationId") REFERENCES public.chat_conversations(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: receipts receipts_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receipts
    ADD CONSTRAINT "receipts_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: savings_goals savings_goals_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.savings_goals
    ADD CONSTRAINT "savings_goals_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: sessions sessions_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT "sessions_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: transactions transactions_categoryId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "transactions_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES public.categories(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: transactions transactions_receiptId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "transactions_receiptId_fkey" FOREIGN KEY ("receiptId") REFERENCES public.receipts(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: transactions transactions_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT "transactions_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 3SWZwYXcnO7qKfG7xvyKjm0dKCZdfzeq0Almp8JBbUfPrVFPobdDWZsVRtP8S6i

