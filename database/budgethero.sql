--
-- PostgreSQL database dump
--

\restrict pJaSdHC01p78wD9gSpSnJj1viPxdFtuoZifg2RWWDIldBp4QmkRpOiZF1oveY2e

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
uG5vz9CuKycOfD3DaYL64E7IQTQci9TR	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	credential	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	\N	\N	\N	\N	\N	\N	$argon2id$v=19$m=19456,t=2,p=1$w101AKsuOgvCXMzJOXVxsw$aHBMu2l4b52Vh3zV7bHQudXoSLYPHWFJErNqc0omagg	2026-12-08 04:39:47.744	2026-12-08 04:39:47.744
dqzWnbzuzg8mFVjmVB0c6lpzDuFzTF7k	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	credential	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	\N	\N	\N	\N	\N	\N	$argon2id$v=19$m=19456,t=2,p=1$7qu7otyvjXegNsxdc4vm5w$V4/l8EKN4UZ7xghaerPD/Ja6fbtD6uDdNUFNs8iF6Ms	2026-12-08 04:54:35.791	2026-12-08 04:54:35.791
l55JZfq9XlObBcGq4AIjRjCU5fzpZLBW	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	credential	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	\N	\N	\N	\N	\N	\N	$argon2id$v=19$m=19456,t=2,p=1$gMwIHtvHhlf3v9dYyyO2lw$ZfVtGnegA8mi0qDwubiDlgb+01T0ckl0FIPvmIdalOA	2026-12-08 04:54:35.923	2026-12-08 04:54:35.923
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categories (id, "userId", name, color, kind, "createdAt") FROM stdin;
cmxe7n2v400000vn3qibywqz0	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Alimentation	#16a34a	EXPENSE	2026-12-08 04:39:47.777
cmxe7n2v500010vn3yvbjvepe	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Transport	#2563eb	EXPENSE	2026-12-08 04:39:47.777
cmxe7n2v500020vn3r1yofzah	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Logement	#9333ea	EXPENSE	2026-12-08 04:39:47.777
cmxe7n2v500030vn375r12kzr	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Loisirs	#ea580c	EXPENSE	2026-12-08 04:39:47.777
cmxe7n2v500040vn34s0roh50	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Études	#0891b2	EXPENSE	2026-12-08 04:39:47.777
cmxe7n2v500050vn3s2qbwet3	qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Salaire / Bourse	#15803d	INCOME	2026-12-08 04:39:47.777
cmxe8643400000vmeqqlpd7iy	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Alimentation	#16a34a	EXPENSE	2026-12-08 04:54:35.825
cmxe8643500010vmeq67kuryy	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Transport	#2563eb	EXPENSE	2026-12-08 04:54:35.825
cmxe8643500020vmex0yxbnq3	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Logement	#9333ea	EXPENSE	2026-12-08 04:54:35.825
cmxe8643500030vme62sko0ek	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Loisirs	#ea580c	EXPENSE	2026-12-08 04:54:35.825
cmxe8643500040vmenl8ajyb2	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Études	#0891b2	EXPENSE	2026-12-08 04:54:35.825
cmxe8643500050vme81lnyq65	KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Salaire / Bourse	#15803d	INCOME	2026-12-08 04:54:35.825
cmxe8646c00060vmeamwyzjr2	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Alimentation	#16a34a	EXPENSE	2026-12-08 04:54:35.94
cmxe8646c00070vmepjhfnag8	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Transport	#2563eb	EXPENSE	2026-12-08 04:54:35.94
cmxe8646c00080vme2v2hfmwe	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Logement	#9333ea	EXPENSE	2026-12-08 04:54:35.94
cmxe8646c00090vmeg565z6jq	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Loisirs	#ea580c	EXPENSE	2026-12-08 04:54:35.94
cmxe8646c000a0vmebmv5gxly	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Études	#0891b2	EXPENSE	2026-12-08 04:54:35.94
cmxe8646c000b0vmeiij7oqn1	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Salaire / Bourse	#15803d	INCOME	2026-12-08 04:54:35.94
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
cmxe8648x004u0vmenrjidfqy	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Nouvel ordinateur	1800000	650000	2027-06-30	2026-12-08 04:54:36.033	2026-12-08 04:54:36.033
cmxe8648x004v0vmetpx9ds33	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Vacances à Djerba	600000	120000	\N	2026-12-08 04:54:36.033	2026-12-08 04:54:36.033
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.transactions (id, "userId", "categoryId", "receiptId", kind, "amountMillimes", "occurredOn", merchant, note, "createdAt", "updatedAt") FROM stdin;
cmxe86480000c0vmexke5ta3o	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-07-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86480000d0vmefrukgivr	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-07-15	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86480000e0vmegd76tj0x	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-07-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86480000f0vme7onivyce	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	37027	2026-07-15	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000g0vmely8fwklw	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	43429	2026-07-22	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000h0vmev5kf3pm7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	33661	2026-07-05	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000i0vmeiaxy63dn	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	17447	2026-07-09	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000j0vme7wvpnha0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	44072	2026-07-19	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000k0vmeqb28p4mp	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	19098	2026-07-03	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000l0vmekprgxhhu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	51740	2026-07-24	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000m0vmezpgrvgzh	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	20465	2026-07-24	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000n0vmeuknzvydu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	47136	2026-07-27	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000o0vmecby1zcpx	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	11327	2026-07-10	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000p0vme4bnimpjh	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1784	2026-07-08	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000q0vme1ml01fk6	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	11757	2026-07-08	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000r0vmee7n38qvx	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1039	2026-07-17	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000s0vmemidl5n5j	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	10121	2026-07-20	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000t0vmep8ovh9z6	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12379	2026-07-07	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000u0vmexwe4q9ci	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6991	2026-07-26	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000v0vmejijhclwx	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12850	2026-07-09	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000w0vme1yy5fl2f	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	7842	2026-07-01	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000x0vmeyhir36qr	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	37798	2026-07-07	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000y0vme6gw5pqbk	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	26499	2026-07-21	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86481000z0vme8igsv32m	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	33242	2026-07-18	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648100100vmevjcpkqpy	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	8108	2026-07-08	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648100110vmek1qkv2v8	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	45204	2026-07-28	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200120vme0sj5d2ud	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	41080	2026-07-07	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200130vme1tsa4vf1	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-08-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200140vmebzd93qiy	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-08-15	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200150vmeo23a4dci	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-08-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200160vme8dy4v3gl	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	8949	2026-08-01	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200170vme9b3czqwv	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	24562	2026-08-16	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200180vme54pfsteo	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	28311	2026-08-11	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200190vmefpza6z6h	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	39632	2026-08-12	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001a0vmeks2k4ny7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	46640	2026-08-13	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001b0vmehjqh8rck	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	14402	2026-08-20	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001c0vmedojec0mz	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	47017	2026-08-18	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001d0vme94wlijg3	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	27965	2026-08-07	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001e0vme8f8h3aj1	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	23111	2026-08-16	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001f0vmez1x1ohoo	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	59338	2026-08-24	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001g0vme1zo52dng	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	2379	2026-08-27	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001h0vme9dwga9q7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	9335	2026-08-04	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001i0vmejrrq0rb7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12639	2026-08-19	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001j0vme960iiz8w	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	11925	2026-08-19	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001k0vme8q8rw1yk	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5717	2026-08-04	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001l0vme1d3s8u1u	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1947	2026-08-26	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001m0vme1ttki1lo	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	10913	2026-08-15	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001n0vme2lox160b	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	2272	2026-08-16	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001o0vmen33ksj1h	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	38270	2026-08-01	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001p0vme4j5wnqsw	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	37744	2026-08-18	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001q0vmeoh8va3ve	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	23327	2026-08-13	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001r0vmec7bm8otr	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	13111	2026-08-07	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001s0vmetjo8yi74	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	17924	2026-08-28	Photocopie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001t0vmezz0goqmg	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	13097	2026-08-20	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001u0vmeid9u8d4e	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-09-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001v0vme1qulyu8f	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-09-15	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001w0vmez7b7ib56	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-09-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001x0vmep1cp23wi	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	43903	2026-09-25	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001y0vme3jaavt1d	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	8528	2026-09-16	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482001z0vmeww6h3s0o	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	40287	2026-09-07	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200200vmevpzg1ksz	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	56664	2026-09-05	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200210vme4l37w3bz	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	18376	2026-09-06	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200220vmepg138nr8	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	18269	2026-09-22	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200230vmeszz0vc8s	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	8092	2026-09-06	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200240vmeet3t7uj7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	7439	2026-09-23	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200250vmet0ga6m7r	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	53067	2026-09-03	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200260vme5wpgi3k0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	15649	2026-09-22	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200270vmeolhkra68	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6308	2026-09-16	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200280vmevslki5p2	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	10697	2026-09-21	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648200290vmehkbu5ufy	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6747	2026-09-09	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482002a0vme5v0ytitg	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12084	2026-09-26	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482002b0vmewn0ajz6a	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1760	2026-09-03	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482002c0vmeka5e5slj	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	8799	2026-09-17	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86482002d0vmeublsi8ku	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12530	2026-09-24	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002e0vmezxmb6iy3	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1699	2026-09-12	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002f0vmec04q6jap	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	6283	2026-09-14	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002g0vme2ie9oph3	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	26485	2026-09-24	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002h0vmecbrp0ajn	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	28254	2026-09-01	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002i0vmepvp44ch4	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	24780	2026-09-09	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002j0vmee7uzded4	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	10058	2026-09-01	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002k0vmepob13y6a	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	35865	2026-09-03	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002l0vmetr88t436	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-10-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002m0vmeky4lcffe	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-10-15	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002n0vme2xfc5e63	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-10-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002o0vmeyr0lculf	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	42770	2026-10-04	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002p0vmescmj991p	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	5208	2026-10-05	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002q0vmeghqjdass	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	46107	2026-10-10	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002r0vmeldtq4m7f	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	42791	2026-10-11	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002s0vmeulxtqvrk	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	50384	2026-10-19	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002t0vme8fko776u	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	5276	2026-10-02	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002u0vme32fdg7fu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	24458	2026-10-15	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002v0vme159ycq7w	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	46039	2026-10-20	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002w0vmeovwa3bic	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	10159	2026-10-08	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002x0vme42ulpknw	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	44692	2026-10-05	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002y0vme5bhcgibj	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12934	2026-10-13	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483002z0vmeuv3nkrj8	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	2747	2026-10-20	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300300vmew3iwm39y	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	14617	2026-10-15	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300310vmee95wooqb	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5263	2026-10-17	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300320vme20wxst92	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	14437	2026-10-02	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300330vme2osk64n7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	8452	2026-10-09	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300340vme9e73rfuk	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	3741	2026-10-18	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300350vmehqgr403n	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	4673	2026-10-17	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300360vme2tv6de3w	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	13353	2026-10-13	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300370vmeui7f4cp9	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	8728	2026-10-19	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300380vmesqx0967x	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	33771	2026-10-02	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648300390vmej4yzt9zy	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	35287	2026-10-21	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003a0vmei95ooh00	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	20894	2026-10-03	Photocopie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003b0vmepm9c973l	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	31990	2026-10-28	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003c0vme4jaxeomp	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-11-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003d0vmerq5378r6	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-11-15	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003e0vme7cn4j9vl	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-11-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003f0vmewibvo2eg	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	41363	2026-11-13	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003g0vmevha6pvql	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	50318	2026-11-18	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003h0vmecddsdapf	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	40187	2026-11-28	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003i0vme1spn48ij	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	13507	2026-11-18	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003j0vmehftquplf	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	56025	2026-11-08	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003k0vme0ylr4plu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	34291	2026-11-19	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003l0vmeuw0wadv5	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	16089	2026-11-06	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003m0vmetfwdxau5	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	37168	2026-11-18	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003n0vmemyysro7n	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	44901	2026-11-26	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003o0vmerwdhz18q	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	12623	2026-11-27	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003p0vme8zyrxcrb	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	14764	2026-11-04	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86483003q0vmerta5r66s	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6540	2026-11-08	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003r0vme8uju9ruz	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5213	2026-11-16	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003s0vme7athl8tq	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5564	2026-11-10	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003t0vmetljngaqd	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6798	2026-11-09	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003u0vmemb56r2rn	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6721	2026-11-08	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003v0vme3wvbmgf0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	11714	2026-11-26	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003w0vmevm7r8tlw	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5181	2026-11-08	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003x0vme2k7twcrl	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	34571	2026-11-06	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003y0vmew6e8scq3	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	38853	2026-11-08	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484003z0vme7x108yk0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	35277	2026-11-18	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400400vmew2uw8c40	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	25737	2026-11-27	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400410vmeiy74set5	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	34295	2026-11-04	Photocopie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400420vme9p4sdplo	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	29629	2026-11-01	Photocopie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400430vmexz94g2mo	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	450000	2026-12-01	Bourse	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400440vmem32cr0a0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000b0vmeiij7oqn1	\N	INCOME	380000	2026-12-08	Job étudiant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400450vmecl4yqwxr	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00080vme2v2hfmwe	\N	EXPENSE	220000	2026-12-02	Loyer foyer	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400460vme6wqggzke	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	11206	2026-12-06	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400470vmen4vgqztt	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	53256	2026-12-03	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400480vmevlf5l8m6	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	23658	2026-12-08	Aziza	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe8648400490vme5arce32k	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	23808	2026-12-08	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004a0vmeu4uhisj4	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	12042	2026-12-08	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004b0vme76qd4gsu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	7267	2026-12-08	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004c0vmeo5mmp9rf	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	15700	2026-12-08	Carrefour	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004d0vmeh742ak3h	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	39630	2026-12-08	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004e0vmebla2jn74	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	39874	2026-12-08	Boulangerie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004f0vme2whgw7wa	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00060vmeamwyzjr2	\N	EXPENSE	32195	2026-12-08	Monoprix	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004g0vmee03ycko6	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	1676	2026-12-08	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004h0vme9k2o3ne0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	6423	2026-12-03	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004i0vme1sxz25gg	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	7593	2026-12-08	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004j0vmeh6mepgbj	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	12058	2026-12-08	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004k0vmet19p0x5h	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5668	2026-12-08	Métro	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004l0vmetv9wslwu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	5014	2026-12-08	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004m0vmecaowfnyb	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	7405	2026-12-08	Louage	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004n0vmeaass72ta	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00070vmepjhfnag8	\N	EXPENSE	10032	2026-12-08	Taxi	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004o0vmexayvh698	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	28759	2026-12-08	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004p0vmexprfpqfu	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	9126	2026-12-08	Café	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004q0vmezc9s6wv7	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	35551	2026-12-08	Cinéma	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004r0vme37lxn8q0	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c00090vmeg565z6jq	\N	EXPENSE	37217	2026-12-08	Restaurant	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004s0vmeuc2hqj4e	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	34420	2026-12-03	Librairie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
cmxe86484004t0vmenirnfwcr	YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	cmxe8646c000a0vmebmv5gxly	\N	EXPENSE	17143	2026-12-08	Photocopie	\N	2026-12-08 04:54:36	2026-12-08 04:54:36
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, "emailVerified", image, role, banned, currency, "createdAt", "updatedAt") FROM stdin;
qn2dZuxZORhan9YGqW5EPnklgH5zP2v1	Administrateur	yacinemahdi39@gmail.com	f	\N	ADMIN	f	TND	2026-12-08 04:39:47.722	2026-12-08 04:39:47.722
KaLLQx442muDwFIs5GTKkq2u0LL0drPF	Administrateur	admin@budgethero.tn	f	\N	ADMIN	f	TND	2026-12-08 04:54:35.754	2026-12-08 04:54:35.754
YRuSGGVM34RajwfHPWNZfRPAkz1Z7NgA	Yacine Étudiant	etudiant@budgethero.tn	f	\N	USER	f	TND	2026-12-08 04:54:35.912	2026-12-08 04:54:35.912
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

\unrestrict pJaSdHC01p78wD9gSpSnJj1viPxdFtuoZifg2RWWDIldBp4QmkRpOiZF1oveY2e

