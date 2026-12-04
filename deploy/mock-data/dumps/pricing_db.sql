--
-- PostgreSQL database dump
--

\restrict HI2eAbVcaQNY3fhcp5YRzWC43JKeQGHe0hepGuv1Bws2idejhi49wmpxTRcWeTZ

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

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

ALTER TABLE IF EXISTS ONLY public.zone_districts DROP CONSTRAINT IF EXISTS zone_districts_zone_id_fkey;
DROP INDEX IF EXISTS public.idx_zones_active;
DROP INDEX IF EXISTS public.flyway_schema_history_s_idx;
ALTER TABLE IF EXISTS ONLY public.zones DROP CONSTRAINT IF EXISTS zones_pkey;
ALTER TABLE IF EXISTS ONLY public.zone_districts DROP CONSTRAINT IF EXISTS zone_districts_pkey;
ALTER TABLE IF EXISTS ONLY public.zones DROP CONSTRAINT IF EXISTS uq_zones_code;
ALTER TABLE IF EXISTS ONLY public.zone_districts DROP CONSTRAINT IF EXISTS uq_zone_districts_zone_district;
ALTER TABLE IF EXISTS ONLY public.promo_codes DROP CONSTRAINT IF EXISTS uq_promo_codes_code;
ALTER TABLE IF EXISTS ONLY public.pricing_rules DROP CONSTRAINT IF EXISTS uq_pricing_rules_type_key;
ALTER TABLE IF EXISTS ONLY public.promo_codes DROP CONSTRAINT IF EXISTS promo_codes_pkey;
ALTER TABLE IF EXISTS ONLY public.pricing_rules DROP CONSTRAINT IF EXISTS pricing_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.flyway_schema_history DROP CONSTRAINT IF EXISTS flyway_schema_history_pk;
DROP TABLE IF EXISTS public.zones;
DROP TABLE IF EXISTS public.zone_districts;
DROP TABLE IF EXISTS public.promo_codes;
DROP TABLE IF EXISTS public.pricing_rules;
DROP TABLE IF EXISTS public.flyway_schema_history;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: pricing
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history OWNER TO pricing;

--
-- Name: pricing_rules; Type: TABLE; Schema: public; Owner: pricing
--

CREATE TABLE public.pricing_rules (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    rule_type character varying(20) NOT NULL,
    rule_key character varying(30) NOT NULL,
    amount numeric(10,2) NOT NULL,
    currency character(3) DEFAULT 'LKR'::bpchar NOT NULL,
    max_weight_kg numeric(6,2),
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT ck_pricing_rules_amount CHECK ((amount >= (0)::numeric)),
    CONSTRAINT ck_pricing_rules_currency CHECK ((currency = 'LKR'::bpchar)),
    CONSTRAINT ck_pricing_rules_key CHECK (((((rule_type)::text = 'ROUTE_BASE'::text) AND ((rule_key)::text = ANY ((ARRAY['INTER_CITY'::character varying, 'SAME_ZONE'::character varying, 'NEIGHBOURING'::character varying, 'COLOMBO_SUBURBS'::character varying])::text[]))) OR (((rule_type)::text = 'EXTRA_KG'::text) AND ((rule_key)::text = 'PER_KG'::text)) OR (((rule_type)::text = 'SIZE'::text) AND ((rule_key)::text = ANY ((ARRAY['SMALL'::character varying, 'MEDIUM'::character varying, 'LARGE'::character varying, 'EXTRA_LARGE'::character varying])::text[]))) OR (((rule_type)::text = 'SPEED'::text) AND ((rule_key)::text = ANY ((ARRAY['EXPRESS'::character varying, 'STANDARD'::character varying, 'NEXT_DAY'::character varying])::text[]))))),
    CONSTRAINT ck_pricing_rules_max_weight CHECK (((((rule_type)::text = 'SIZE'::text) AND (max_weight_kg IS NOT NULL) AND (max_weight_kg > (0)::numeric)) OR (((rule_type)::text <> 'SIZE'::text) AND (max_weight_kg IS NULL)))),
    CONSTRAINT ck_pricing_rules_type CHECK (((rule_type)::text = ANY ((ARRAY['ROUTE_BASE'::character varying, 'EXTRA_KG'::character varying, 'SIZE'::character varying, 'SPEED'::character varying])::text[])))
);


ALTER TABLE public.pricing_rules OWNER TO pricing;

--
-- Name: promo_codes; Type: TABLE; Schema: public; Owner: pricing
--

CREATE TABLE public.promo_codes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code character varying(30) NOT NULL,
    discount_amount numeric(10,2) NOT NULL,
    currency character(3) DEFAULT 'LKR'::bpchar NOT NULL,
    valid_from timestamp with time zone NOT NULL,
    valid_to timestamp with time zone,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT ck_promo_codes_amount CHECK ((discount_amount > (0)::numeric)),
    CONSTRAINT ck_promo_codes_code CHECK (((code)::text ~ '^[A-Z0-9_-]{1,30}$'::text)),
    CONSTRAINT ck_promo_codes_currency CHECK ((currency = 'LKR'::bpchar)),
    CONSTRAINT ck_promo_codes_validity CHECK (((valid_to IS NULL) OR (valid_to > valid_from)))
);


ALTER TABLE public.promo_codes OWNER TO pricing;

--
-- Name: zone_districts; Type: TABLE; Schema: public; Owner: pricing
--

CREATE TABLE public.zone_districts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    zone_id uuid NOT NULL,
    district_name character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.zone_districts OWNER TO pricing;

--
-- Name: zones; Type: TABLE; Schema: public; Owner: pricing
--

CREATE TABLE public.zones (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(100) NOT NULL,
    zone_group character varying(20) NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT ck_zones_code CHECK (((code)::text ~ '^[A-Z][A-Z_]{0,29}$'::text)),
    CONSTRAINT ck_zones_group CHECK (((zone_group)::text = ANY ((ARRAY['COLOMBO'::character varying, 'SUBURBS'::character varying, 'INTER_CITY'::character varying])::text[])))
);


ALTER TABLE public.zones OWNER TO pricing;

--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: pricing
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	create zones and zone districts	SQL	V1__create_zones_and_zone_districts.sql	1335606024	pricing	2026-12-04 20:56:48.857684	23	t
2	2	create pricing rules	SQL	V2__create_pricing_rules.sql	1917403634	pricing	2026-12-04 20:56:48.935812	16	t
3	3	create promo codes	SQL	V3__create_promo_codes.sql	-1131332078	pricing	2026-12-04 20:56:48.970854	25	t
4	4	seed zones	SQL	V4__seed_zones.sql	-1812363596	pricing	2026-12-04 20:56:49.012339	19	t
5	5	seed pricing rules and promo codes	SQL	V5__seed_pricing_rules_and_promo_codes.sql	-1824865431	pricing	2026-12-04 20:56:49.065132	7	t
\.


--
-- Data for Name: pricing_rules; Type: TABLE DATA; Schema: public; Owner: pricing
--

COPY public.pricing_rules (id, rule_type, rule_key, amount, currency, max_weight_kg, active, created_at, updated_at) FROM stdin;
9943ca56-a349-403f-9c84-c6b3dbec8f3c	ROUTE_BASE	INTER_CITY	650.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
6c4703c0-0334-43d7-bd7a-160015a6c109	ROUTE_BASE	SAME_ZONE	300.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
813c546a-1aa8-4232-8fc2-75e8490abdb0	ROUTE_BASE	NEIGHBOURING	350.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
4eab0c3d-1909-4f61-9a1c-34fa951ba9d9	ROUTE_BASE	COLOMBO_SUBURBS	400.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
071ecbfe-4a5a-4847-b22b-dc31352aa24c	EXTRA_KG	PER_KG	40.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
12aec98c-2eda-4247-aa47-0b8112821440	SIZE	SMALL	0.00	LKR	5.00	t	2026-12-04 20:56:49.075125+00	\N
ea1d43e6-9245-4d8f-a26f-39b7db96e7de	SIZE	MEDIUM	100.00	LKR	10.00	t	2026-12-04 20:56:49.075125+00	\N
4c57f23c-9751-419b-abfe-b5e6b043b443	SIZE	LARGE	250.00	LKR	20.00	t	2026-12-04 20:56:49.075125+00	\N
2cd2adda-2b50-4a92-9d11-41a7b365e611	SIZE	EXTRA_LARGE	500.00	LKR	40.00	t	2026-12-04 20:56:49.075125+00	\N
5a64fdc3-40d7-4c4b-9eb4-765512e2be78	SPEED	EXPRESS	100.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
43d12f3a-de2a-43a7-bc1e-6c2cf5620582	SPEED	STANDARD	0.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
fd1780f4-2fdc-44f7-878a-3ea3141710c5	SPEED	NEXT_DAY	0.00	LKR	\N	t	2026-12-04 20:56:49.075125+00	\N
\.


--
-- Data for Name: promo_codes; Type: TABLE DATA; Schema: public; Owner: pricing
--

COPY public.promo_codes (id, code, discount_amount, currency, valid_from, valid_to, active, created_at, updated_at) FROM stdin;
2a285522-b40d-4a7b-978f-eed99d3c41c3	DROP100	100.00	LKR	2026-01-01 00:00:00+00	\N	t	2026-12-04 20:56:49.075125+00	\N
8395c32c-7b85-471f-a2a6-d947cb1186fc	WELCOME50	50.00	LKR	2026-09-05 20:57:01+00	\N	t	2026-08-29 20:57:01+00	\N
d8fd888c-b932-4e5e-aec6-1d5ef6d805a4	AVURUDU2026	150.00	LKR	2026-05-03 20:57:01+00	2026-05-28 20:57:01+00	t	2026-04-26 20:57:01+00	\N
73ac50c9-51a5-4dd6-b9f3-f467c294e822	XMAS250	250.00	LKR	2027-01-03 20:57:01+00	2027-01-18 20:57:01+00	t	2026-12-27 20:57:01+00	\N
b4f41bc8-b3af-474d-b875-8552d8c60040	STAFFTEST	500.00	LKR	2026-10-05 20:57:01+00	\N	f	2026-09-28 20:57:01+00	\N
\.


--
-- Data for Name: zone_districts; Type: TABLE DATA; Schema: public; Owner: pricing
--

COPY public.zone_districts (id, zone_id, district_name, created_at, updated_at) FROM stdin;
a235647a-3dc7-414c-9034-1f85c34ad462	74d0f142-ab49-485a-80e5-329ff7a7d8ed	Colombo 03	2026-12-04 20:56:49.018281+00	\N
2cf51a7b-cc97-4870-8366-b6d36b703c81	74d0f142-ab49-485a-80e5-329ff7a7d8ed	Colombo 02	2026-12-04 20:56:49.018281+00	\N
8492dbcb-d1ea-4604-9e3b-61f92de8319d	74d0f142-ab49-485a-80e5-329ff7a7d8ed	Colombo 01	2026-12-04 20:56:49.018281+00	\N
7ceb3c20-6cab-40e7-9cd5-77cd4bd61812	71bb2bb0-076e-4c24-8542-9233d446c285	Colombo 06	2026-12-04 20:56:49.018281+00	\N
85f67fb6-958e-4871-856c-9c19a14ac429	71bb2bb0-076e-4c24-8542-9233d446c285	Colombo 05	2026-12-04 20:56:49.018281+00	\N
6eb4c4fd-7b5e-48d5-b795-03e47771396b	71bb2bb0-076e-4c24-8542-9233d446c285	Colombo 04	2026-12-04 20:56:49.018281+00	\N
116326c3-cd69-4858-9c7c-d5ad2dd8ee52	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 15	2026-12-04 20:56:49.018281+00	\N
2292f4fd-a665-4adc-b8e2-db2b84cfc0bd	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 14	2026-12-04 20:56:49.018281+00	\N
f502402c-d3aa-45ec-b4ae-c3e5dd285e58	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 13	2026-12-04 20:56:49.018281+00	\N
0b8799f0-3083-4a9a-833e-f5289b814e8c	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 12	2026-12-04 20:56:49.018281+00	\N
6b1dde6c-0627-4d1f-8993-37de59396e1b	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 11	2026-12-04 20:56:49.018281+00	\N
05897c02-3586-445e-bbeb-395a339855a3	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 10	2026-12-04 20:56:49.018281+00	\N
e0269e8e-a460-4491-b31a-00e05d00b136	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 09	2026-12-04 20:56:49.018281+00	\N
534f5ae1-f69a-4263-9833-f217b918765c	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 08	2026-12-04 20:56:49.018281+00	\N
acff361b-0d5d-4f20-8807-aadd24f5123c	5654f7e4-d655-482f-95ef-23de2f4367b9	Colombo 07	2026-12-04 20:56:49.018281+00	\N
e5d957ca-f738-4976-b883-5be0d673ff86	c8cb3bc9-2439-4dc1-8e4e-8028ced136f8	Rajagiriya	2026-12-04 20:56:49.018281+00	\N
efd5cf84-1410-4f62-a451-689a57eab293	c8cb3bc9-2439-4dc1-8e4e-8028ced136f8	Kotte	2026-12-04 20:56:49.018281+00	\N
0ea916ed-7423-4eb6-a9be-ca3c5abb726b	d3cd84e7-d64e-408c-bf1e-5a666d342d0d	Maharagama	2026-12-04 20:56:49.018281+00	\N
06f09a33-db38-4058-981a-36d6faeaf8b1	d3cd84e7-d64e-408c-bf1e-5a666d342d0d	Nugegoda	2026-12-04 20:56:49.018281+00	\N
d5802d83-3bef-4da3-8ec6-fc122035b648	5114119e-45b4-42c5-a8e0-f8f16a3351be	Mount Lavinia	2026-12-04 20:56:49.018281+00	\N
2cfd663f-da9c-41a6-818b-5698344ad579	5114119e-45b4-42c5-a8e0-f8f16a3351be	Dehiwala	2026-12-04 20:56:49.018281+00	\N
c0d86704-7932-48c3-94c9-f12d60fa103e	07f8b49b-9cd8-4a15-82ae-1719be9377aa	Kandy	2026-12-04 20:56:49.018281+00	\N
6f1f26ae-2e34-47eb-86b9-0b95de4999d3	ec740b9b-df63-437c-8bcd-571a2edf2f5d	Galle	2026-12-04 20:56:49.018281+00	\N
dd6fb2b5-0eb5-4b81-8e6f-01267c18fd5b	c1988063-79f5-4a86-bb92-6696eb883a58	Negombo	2026-12-04 20:56:49.018281+00	\N
\.


--
-- Data for Name: zones; Type: TABLE DATA; Schema: public; Owner: pricing
--

COPY public.zones (id, code, name, zone_group, active, created_at, updated_at) FROM stdin;
74d0f142-ab49-485a-80e5-329ff7a7d8ed	COLOMBO_CENTRAL	Colombo Central	COLOMBO	t	2026-12-04 20:56:49.018281+00	\N
71bb2bb0-076e-4c24-8542-9233d446c285	COLOMBO_SOUTH	Colombo South	COLOMBO	t	2026-12-04 20:56:49.018281+00	\N
5654f7e4-d655-482f-95ef-23de2f4367b9	COLOMBO_NORTH	Colombo North	COLOMBO	t	2026-12-04 20:56:49.018281+00	\N
c8cb3bc9-2439-4dc1-8e4e-8028ced136f8	KOTTE_RAJAGIRIYA	Kotte & Rajagiriya	SUBURBS	t	2026-12-04 20:56:49.018281+00	\N
d3cd84e7-d64e-408c-bf1e-5a666d342d0d	NUGEGODA_MAHARAGAMA	Nugegoda & Maharagama	SUBURBS	t	2026-12-04 20:56:49.018281+00	\N
5114119e-45b4-42c5-a8e0-f8f16a3351be	DEHIWALA_MT_LAVINIA	Dehiwala & Mt Lavinia	SUBURBS	t	2026-12-04 20:56:49.018281+00	\N
07f8b49b-9cd8-4a15-82ae-1719be9377aa	KANDY	Kandy	INTER_CITY	t	2026-12-04 20:56:49.018281+00	\N
ec740b9b-df63-437c-8bcd-571a2edf2f5d	GALLE	Galle	INTER_CITY	t	2026-12-04 20:56:49.018281+00	\N
c1988063-79f5-4a86-bb92-6696eb883a58	NEGOMBO	Negombo	INTER_CITY	t	2026-12-04 20:56:49.018281+00	\N
\.


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: pricing_rules pricing_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.pricing_rules
    ADD CONSTRAINT pricing_rules_pkey PRIMARY KEY (id);


--
-- Name: promo_codes promo_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT promo_codes_pkey PRIMARY KEY (id);


--
-- Name: pricing_rules uq_pricing_rules_type_key; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.pricing_rules
    ADD CONSTRAINT uq_pricing_rules_type_key UNIQUE (rule_type, rule_key);


--
-- Name: promo_codes uq_promo_codes_code; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.promo_codes
    ADD CONSTRAINT uq_promo_codes_code UNIQUE (code);


--
-- Name: zone_districts uq_zone_districts_zone_district; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.zone_districts
    ADD CONSTRAINT uq_zone_districts_zone_district UNIQUE (zone_id, district_name);


--
-- Name: zones uq_zones_code; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.zones
    ADD CONSTRAINT uq_zones_code UNIQUE (code);


--
-- Name: zone_districts zone_districts_pkey; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.zone_districts
    ADD CONSTRAINT zone_districts_pkey PRIMARY KEY (id);


--
-- Name: zones zones_pkey; Type: CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.zones
    ADD CONSTRAINT zones_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: pricing
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_zones_active; Type: INDEX; Schema: public; Owner: pricing
--

CREATE INDEX idx_zones_active ON public.zones USING btree (active);


--
-- Name: zone_districts zone_districts_zone_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: pricing
--

ALTER TABLE ONLY public.zone_districts
    ADD CONSTRAINT zone_districts_zone_id_fkey FOREIGN KEY (zone_id) REFERENCES public.zones(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict HI2eAbVcaQNY3fhcp5YRzWC43JKeQGHe0hepGuv1Bws2idejhi49wmpxTRcWeTZ

