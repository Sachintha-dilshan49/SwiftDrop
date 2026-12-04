--
-- PostgreSQL database dump
--

\restrict D3DcUo0uHhBkzsjYRWr7dUAg4KUffhS5ZXwWn7xI8WkBEM9TiQRsczpofgMEozN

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

ALTER TABLE IF EXISTS ONLY public.delivery_proofs DROP CONSTRAINT IF EXISTS fk_delivery_proofs_assignment;
ALTER TABLE IF EXISTS ONLY public.daily_stats DROP CONSTRAINT IF EXISTS fk_daily_stats_courier;
ALTER TABLE IF EXISTS ONLY public.assignments DROP CONSTRAINT IF EXISTS fk_assignments_courier;
DROP INDEX IF EXISTS public.ux_assignments_active_parcel;
DROP INDEX IF EXISTS public.idx_processed_events_event_id;
DROP INDEX IF EXISTS public.idx_delivery_proofs_assignment_id;
DROP INDEX IF EXISTS public.idx_daily_stats_date;
DROP INDEX IF EXISTS public.idx_daily_stats_courier_id;
DROP INDEX IF EXISTS public.idx_couriers_user_id;
DROP INDEX IF EXISTS public.idx_couriers_status;
DROP INDEX IF EXISTS public.idx_assignments_status;
DROP INDEX IF EXISTS public.idx_assignments_parcel_id;
DROP INDEX IF EXISTS public.idx_assignments_finished;
DROP INDEX IF EXISTS public.idx_assignments_courier_id;
DROP INDEX IF EXISTS public.flyway_schema_history_s_idx;
ALTER TABLE IF EXISTS ONLY public.processed_events DROP CONSTRAINT IF EXISTS processed_events_pkey;
ALTER TABLE IF EXISTS ONLY public.processed_events DROP CONSTRAINT IF EXISTS processed_events_event_id_unique;
ALTER TABLE IF EXISTS ONLY public.flyway_schema_history DROP CONSTRAINT IF EXISTS flyway_schema_history_pk;
ALTER TABLE IF EXISTS ONLY public.delivery_proofs DROP CONSTRAINT IF EXISTS delivery_proofs_pkey;
ALTER TABLE IF EXISTS ONLY public.daily_stats DROP CONSTRAINT IF EXISTS daily_stats_unique;
ALTER TABLE IF EXISTS ONLY public.daily_stats DROP CONSTRAINT IF EXISTS daily_stats_pkey;
ALTER TABLE IF EXISTS ONLY public.couriers DROP CONSTRAINT IF EXISTS couriers_user_id_unique;
ALTER TABLE IF EXISTS ONLY public.couriers DROP CONSTRAINT IF EXISTS couriers_pkey;
ALTER TABLE IF EXISTS ONLY public.assignments DROP CONSTRAINT IF EXISTS assignments_pkey;
DROP TABLE IF EXISTS public.processed_events;
DROP TABLE IF EXISTS public.flyway_schema_history;
DROP TABLE IF EXISTS public.delivery_proofs;
DROP TABLE IF EXISTS public.daily_stats;
DROP TABLE IF EXISTS public.couriers;
DROP TABLE IF EXISTS public.assignments;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: assignments; Type: TABLE; Schema: public; Owner: dispatch
--

CREATE TABLE public.assignments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    parcel_id uuid NOT NULL,
    courier_id uuid NOT NULL,
    assigned_by_user_id uuid NOT NULL,
    status character varying(32) DEFAULT 'ASSIGNED'::character varying NOT NULL,
    assigned_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    tracking_no character varying(20),
    pickup_address character varying(500),
    dropoff_address character varying(500),
    recipient_name character varying(150),
    parcel_size character varying(16),
    weight_kg numeric(6,2),
    parcel_status character varying(32),
    failure_reason character varying(500),
    CONSTRAINT assignments_parcel_status_check CHECK (((parcel_status)::text = ANY ((ARRAY['CREATED'::character varying, 'PICKED_UP'::character varying, 'IN_TRANSIT'::character varying, 'OUT_FOR_DELIVERY'::character varying, 'DELIVERED'::character varying, 'FAILED'::character varying])::text[]))),
    CONSTRAINT assignments_status_check CHECK (((status)::text = ANY ((ARRAY['ASSIGNED'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'FAILED'::character varying])::text[])))
);


ALTER TABLE public.assignments OWNER TO dispatch;

--
-- Name: couriers; Type: TABLE; Schema: public; Owner: dispatch
--

CREATE TABLE public.couriers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    status character varying(32) DEFAULT 'AVAILABLE'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT couriers_status_check CHECK (((status)::text = ANY ((ARRAY['AVAILABLE'::character varying, 'BUSY'::character varying, 'OFFLINE'::character varying])::text[])))
);


ALTER TABLE public.couriers OWNER TO dispatch;

--
-- Name: daily_stats; Type: TABLE; Schema: public; Owner: dispatch
--

CREATE TABLE public.daily_stats (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    date date NOT NULL,
    courier_id uuid NOT NULL,
    assigned_count integer DEFAULT 0 NOT NULL,
    completed_count integer DEFAULT 0 NOT NULL,
    failed_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.daily_stats OWNER TO dispatch;

--
-- Name: delivery_proofs; Type: TABLE; Schema: public; Owner: dispatch
--

CREATE TABLE public.delivery_proofs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    assignment_id uuid NOT NULL,
    object_key character varying(255) NOT NULL,
    file_name character varying(255),
    uploaded_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.delivery_proofs OWNER TO dispatch;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: dispatch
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


ALTER TABLE public.flyway_schema_history OWNER TO dispatch;

--
-- Name: processed_events; Type: TABLE; Schema: public; Owner: dispatch
--

CREATE TABLE public.processed_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    event_id character varying(255) NOT NULL,
    source character varying(128) NOT NULL,
    processed_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.processed_events OWNER TO dispatch;

--
-- Data for Name: assignments; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.assignments (id, parcel_id, courier_id, assigned_by_user_id, status, assigned_at, created_at, updated_at, tracking_no, pickup_address, dropoff_address, recipient_name, parcel_size, weight_kg, parcel_status, failure_reason) FROM stdin;
85b15f4a-9646-40b7-8d35-15f025e42819	08bab5a1-4c13-4a53-b007-8be8d0589f4a	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-06 05:19:00.000041+00	2026-11-06 05:19:00.000042+00	2026-11-07 06:53:00.004906+00	SD-5RZ9-7P29	100 Nawala Road, Rajagiriya	19 William Gopallawa Mawatha, Kandy	Sahan Amarasekara	MEDIUM	4.16	DELIVERED	\N
bc1e0ce5-5264-4aac-bf22-efb9c722f87f	13d9fbc8-ab7f-42a4-86c7-aca681bc522d	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-06 07:08:00.000317+00	2026-11-06 07:08:00.000317+00	2026-11-06 12:30:00.003851+00	SD-KTNV-FFVU	171 Union Place, Colombo 02	282 Ramakrishna Road, Colombo 06	Rizwan Karunaratne	SMALL	0.75	FAILED	Address could not be found
45ed8b29-f64f-4d59-a2a6-95c4d90e81cf	b1799b13-07bb-4cd0-8b12-4a213d77b63d	57d3c307-9716-48fc-83ee-43235ed9b42c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-06 07:15:59.999971+00	2026-11-06 07:15:59.999971+00	2026-11-07 04:55:00.004104+00	SD-EZ2X-QVE5	78 Wakwella Road, Galle	81 De Saram Road, Mount Lavinia	Tharushi Karunaratne	SMALL	1.42	DELIVERED	\N
c4f72547-54f0-416c-bbe1-f2d6626cc7ba	9ac9a76d-9e69-4176-97bc-dc346fa44695	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-06 07:41:59.99986+00	2026-11-06 07:41:59.99986+00	2026-11-07 08:01:00.00406+00	SD-N6XL-W8V5	139 Old Kesbewa Road, Nugegoda	164 Hotel Road, Mount Lavinia	Nipuni Bandara	SMALL	3.09	DELIVERED	\N
4903bf9f-cf8c-431d-8799-7b04173994fd	238c3e13-2911-4e85-940a-61d0decff432	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 04:22:59.999983+00	2026-11-07 04:22:59.999984+00	2026-11-08 06:24:00.00471+00	SD-TB3W-XLL3	283 Hill Street, Dehiwala	174 Union Place, Colombo 02	Sanduni Rahman	SMALL	2.29	DELIVERED	\N
1fd3f88e-8710-48ec-941e-8f004a99fecc	ac258510-12b0-4f48-9950-9e7d6d203430	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-07 06:33:59.999844+00	2026-11-07 06:33:59.999845+00	2026-11-08 06:38:00.003771+00	SD-6PX5-UWJV	62 Old Kesbewa Road, Nugegoda	82 Colombo Road, Negombo	Sachini Weerasinghe	MEDIUM	8.17	DELIVERED	\N
99f50185-08a9-417f-806e-fabb490a09c5	e181f011-dbf9-4c91-b049-0194e2b31945	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 08:05:00.000161+00	2026-11-07 08:05:00.000161+00	2026-11-08 04:06:00.003422+00	SD-KGZ9-FBVF	246 Nawala Road, Rajagiriya	308 Main Street, Colombo 11	Dulani Mendis	SMALL	2.67	DELIVERED	\N
9ed6f1d5-5a78-480d-b021-8965708e92da	d3fbb005-39e5-4760-8a2f-d59344ce307d	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-07 07:52:59.999875+00	2026-11-07 07:52:59.999876+00	2026-11-08 05:50:00.004287+00	SD-MNX4-HS57	43 Thimbirigasyaya Road, Colombo 05	141 Matara Road, Galle	Hiruni Jayawardena	SMALL	1.78	DELIVERED	\N
b76e8349-3496-468a-81a2-1d0254d3f515	fda357fd-d5cb-466e-aeb7-d239715de430	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 11:50:00.000001+00	2026-11-07 11:50:00.000001+00	2026-11-08 04:32:00.003633+00	SD-BF7H-HHVJ	106 Kotte Road, Kotte	132 Colombo Road, Negombo	Nimal Herath	MEDIUM	2.01	DELIVERED	\N
d034b22c-e7b5-4234-9ed7-d5dbd0ec222c	3cb4eda3-38b2-4ae1-8549-753efb7ae857	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-08 04:48:00.000346+00	2026-11-08 04:48:00.000346+00	2026-11-09 05:57:00.003438+00	SD-5T53-QFPE	263 Kotte Road, Kotte	52 Stanley Thilakaratne Mawatha, Nugegoda	Sajith Cooray	LARGE	6.15	DELIVERED	\N
acd73433-3906-4166-a87a-87640224b590	29e38e9b-3625-4623-aff7-7ef88edd9042	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-08 12:26:00.000203+00	2026-11-08 12:26:00.000203+00	2026-11-09 07:11:00.003591+00	SD-E6ZZ-R79S	50 York Street, Colombo 01	138 Main Street, Negombo	Ayesha Peiris	LARGE	17.85	DELIVERED	\N
54c63195-e31b-42f1-87dd-3e757fe3d0ef	79ad0f3a-c53f-493c-b293-c19bd0c75720	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-08 13:06:59.999597+00	2026-11-08 13:06:59.999597+00	2026-11-09 05:29:00.002616+00	SD-QQ2Z-UJTM	334 Galle Road, Dehiwala	284 Kollupitiya Road, Colombo 03	Shehan Perera	SMALL	1.33	DELIVERED	\N
a627e082-5206-439b-879d-8d96dc00b188	e0e49e49-22c8-4ad0-8686-f05ae52d2802	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-08 13:30:00.000019+00	2026-11-08 13:30:00.000019+00	2026-11-09 08:52:00.00388+00	SD-3XVP-FYHT	205 Maradana Road, Colombo 10	213 Parliament Road, Rajagiriya	Methmi Wickramasinghe	LARGE	7.88	DELIVERED	\N
9e03ab48-552c-45a1-b630-7d046b58ed1c	abbea58e-348d-41b2-9632-f20cbaf9b2d9	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-09 04:27:59.999827+00	2026-11-09 04:27:59.999828+00	2026-11-10 03:41:00.003562+00	SD-FKLB-TL9Q	340 Wakwella Road, Galle	344 Parliament Road, Rajagiriya	Dinuka Bandara	LARGE	5.37	DELIVERED	\N
e6efe16e-6014-42f7-8157-b70a9b0404ee	f604fc5f-0c93-4ec2-8f52-c4d94b2328f4	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-09 05:16:00.000212+00	2026-11-09 05:16:00.000213+00	2026-11-09 13:04:00.003946+00	SD-AAZN-UJ4T	108 Matara Road, Galle	140 Ramakrishna Road, Colombo 06	Chamari Ratnayake	MEDIUM	4.97	DELIVERED	\N
d430c309-419d-4f70-9607-09e00e96ed3c	75e000b0-a818-43d2-a7c1-83f883e3241e	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-09 05:02:00.000259+00	2026-11-09 05:02:00.00026+00	2026-11-09 12:37:00.00409+00	SD-VHSL-CD33	317 Thimbirigasyaya Road, Colombo 05	204 Prince of Wales Avenue, Colombo 14	Hashini Ratnayake	LARGE	9.51	DELIVERED	\N
cca2a2cc-f7c4-49ae-b2f9-f4d19b218a0f	08ac12a9-8eb0-42c4-a73e-55332d54ff5c	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-09 10:44:00.000202+00	2026-11-09 10:44:00.000202+00	2026-11-10 07:55:00.00424+00	SD-AUCM-64HJ	341 Kollupitiya Road, Colombo 03	202 Nawala Road, Rajagiriya	Methmi Jayasinghe	LARGE	17.81	DELIVERED	\N
0fc6f59c-bfc1-406b-b1f9-09369bca3bce	c281497b-eac6-438a-bcb6-c3f7199951d1	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-09 10:16:59.999991+00	2026-11-09 10:16:59.999992+00	2026-11-10 07:44:00.004648+00	SD-LLBA-Z7F9	76 Peradeniya Road, Kandy	16 Main Street, Colombo 11	Lahiru Fonseka	EXTRA_LARGE	19.40	DELIVERED	\N
0c313b84-3d26-4514-addb-f63876f8f4da	e4071de4-e499-489a-87c8-c604704a42b0	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-10 04:55:59.999611+00	2026-11-10 04:55:59.999611+00	2026-11-10 11:19:00.004313+00	SD-JZDT-J5WL	39 Prince of Wales Avenue, Colombo 14	95 De Saram Road, Mount Lavinia	Kamal Nawaz	MEDIUM	6.26	DELIVERED	\N
e5b46f3d-e06b-46f1-8320-abc6f5e09eda	85de4fa7-aa02-4a0f-90ed-48f0782323fd	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-10 08:40:00.000132+00	2026-11-10 08:40:00.000132+00	2026-11-11 04:11:00.003357+00	SD-PLPU-TN7Q	59 Station Road, Nugegoda	259 High Level Road, Maharagama	Supuni Silva	SMALL	4.47	DELIVERED	\N
567ea1b9-94dd-441f-991b-10d9b15420c3	bc1415a8-0c96-44cb-8c13-94e46c87f450	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-10 13:00:59.999873+00	2026-11-10 13:00:59.999874+00	2026-11-11 04:30:00.003014+00	SD-YDF8-J95E	322 Pita Kotte Road, Kotte	286 Peradeniya Road, Kandy	Sahan Peiris	MEDIUM	6.90	DELIVERED	\N
9ce212ea-ca79-439f-8252-ec82b4ae9517	ce532a38-621c-413f-a2ce-9956ab26453d	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-10 13:28:59.999912+00	2026-11-10 13:28:59.999912+00	2026-11-11 05:10:00.003154+00	SD-HMSW-49NK	203 Galle Road, Colombo 03	269 Colombo Road, Negombo	Yasiru Wickramasinghe	SMALL	4.29	FAILED	Recipient refused the parcel
bd04321f-03a5-4e68-ab5d-6d4ab4dd5cf9	630f9d17-4983-4864-b309-311ebd8efd5c	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-11 03:58:00.000487+00	2026-11-11 03:58:00.000487+00	2026-11-12 06:37:00.003738+00	SD-94X2-TALX	173 Main Street, Negombo	100 Main Street, Negombo	Fathima Jayawardena	MEDIUM	8.59	DELIVERED	\N
0ebae7d9-a6b6-4b23-b989-52d5de99abfe	8e438d47-1d18-4c09-8629-7e67a00f1e49	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-11 05:46:59.999846+00	2026-11-11 05:46:59.999846+00	2026-11-12 06:39:00.003164+00	SD-S5Z8-R5Q6	189 Galle Road, Colombo 03	13 Baseline Road, Colombo 09	Anjali Rajapaksa	LARGE	13.24	FAILED	Recipient refused the parcel
bc654c55-da8d-4563-a2e3-eaaac095fcd3	b5a39f45-0314-4bd0-b84b-45a071897c09	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-12 04:47:00.000006+00	2026-11-12 04:47:00.000007+00	2026-11-13 06:51:00.003785+00	SD-J7RP-X5YP	139 York Street, Colombo 01	222 Colombo Road, Negombo	Malith Rajendran	MEDIUM	3.06	DELIVERED	\N
fbaa472d-5e7c-4678-a3ba-7e7b0fa4b879	8ba16a02-bcc2-40c3-9fe0-1d09ad8b985a	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-12 05:31:59.999879+00	2026-11-12 05:31:59.999879+00	2026-11-13 04:21:00.003261+00	SD-PH6G-FC6H	75 Kotte Road, Kotte	209 Pita Kotte Road, Kotte	Malith Fonseka	SMALL	3.58	DELIVERED	\N
3f2c7fc2-5dcf-4fce-acf4-cc40085c3837	c9ec6f65-f3d1-4af7-b223-8a0e44b48aac	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-12 05:49:59.999632+00	2026-11-12 05:49:59.999632+00	2026-11-13 05:03:00.003349+00	SD-P42Q-STJ3	278 De Saram Road, Mount Lavinia	95 Colombo Road, Negombo	Mohamed Fonseka	MEDIUM	2.14	DELIVERED	\N
8da98652-314c-4ff3-b56a-b59a98e67cd3	dba48850-bd95-4662-9b9c-bc938aeeb05e	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-12 07:17:59.999586+00	2026-11-12 07:17:59.999586+00	2026-11-13 06:44:00.002752+00	SD-XF6C-DH2Y	338 Flower Road, Colombo 07	124 Hotel Road, Mount Lavinia	Nipuni Rathnayake	MEDIUM	3.76	DELIVERED	\N
72187f98-0077-434e-8a06-37da96127474	0d0fcb93-d5f5-4a04-b245-84dfa08b3767	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-12 08:52:59.999859+00	2026-11-12 08:52:59.99986+00	2026-11-13 07:05:00.002998+00	SD-6NH8-NKAD	325 Station Road, Nugegoda	8 Parliament Road, Rajagiriya	Gayani Rahman	SMALL	3.79	DELIVERED	\N
d21c310e-9c7f-41cb-ba86-b4f8085d8487	bc9afa0b-c861-4f0a-bd2c-539a4b7b968a	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 05:01:59.999801+00	2026-11-13 05:01:59.999801+00	2026-11-14 06:19:00.002435+00	SD-4Y6V-QXVP	274 Marine Drive, Colombo 06	26 Chatham Street, Colombo 01	Dinuka Peiris	SMALL	4.08	DELIVERED	\N
369aae06-1aba-45e3-a742-64f11a361a48	05a42032-01d3-4e79-b5ff-575f82c9a34f	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 07:25:59.999581+00	2026-11-13 07:25:59.999581+00	2026-11-14 06:06:00.002814+00	SD-PZKE-2JZ4	125 Galle Road, Colombo 03	344 Marine Drive, Colombo 06	Sajith Mendis	LARGE	9.04	DELIVERED	\N
b154fcda-aed6-4e95-b589-45e3af09a45e	9f2dc7d4-86fd-4ae9-af41-93a4d04f303b	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 10:53:59.999763+00	2026-11-13 10:53:59.999764+00	2026-11-14 04:07:00.003243+00	SD-728F-PSGF	1 Old Kesbewa Road, Nugegoda	140 Old Kesbewa Road, Nugegoda	Dimuth Rahman	MEDIUM	6.91	DELIVERED	\N
85dba715-99de-4fbe-9c9c-b925102a47a0	0926cd8f-a562-46e1-a3b5-528717d5f2eb	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 13:22:59.999539+00	2026-11-13 13:22:59.999539+00	2026-11-14 07:20:00.002853+00	SD-3F3P-ZNG5	319 Lauries Road, Colombo 04	224 William Gopallawa Mawatha, Kandy	Kumar Ratnayake	SMALL	4.66	DELIVERED	\N
4ded0ad3-6a59-43d0-941a-6b66589a4dda	759e8753-81f8-4a13-aaa3-f92eb10dfef7	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-14 05:33:59.999712+00	2026-11-14 05:33:59.999713+00	2026-11-15 06:08:00.003156+00	SD-2MYY-6RGT	174 Flower Road, Colombo 07	183 Hotel Road, Mount Lavinia	Dinuka Rajendran	MEDIUM	9.96	DELIVERED	\N
343865dc-f7b9-46ad-87c5-25b4ea2ba538	04558528-93d0-464a-bb0c-7bb558612315	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-14 05:32:00.000228+00	2026-11-14 05:32:00.000229+00	2026-11-15 06:21:00.003955+00	SD-LG46-QLHF	48 Galle Road, Colombo 04	188 Ward Place, Colombo 07	Lakshmi Ratnayake	LARGE	19.57	DELIVERED	\N
1c069b49-2f94-4a97-b776-b4f420710c6d	f854e81d-d1ce-42b8-93b7-fe0ee5723cbb	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-14 06:10:59.999704+00	2026-11-14 06:10:59.999704+00	2026-11-15 07:46:00.005774+00	SD-T5WQ-JUZL	81 Galle Road, Colombo 04	64 De Saram Road, Mount Lavinia	Malith Samarasinghe	SMALL	4.87	DELIVERED	\N
4fef2c96-7144-494d-adab-64802ee17bd7	38aae5fd-1ec0-46f6-85cd-cbbb09ede641	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-14 06:35:59.999612+00	2026-11-14 06:35:59.999612+00	2026-11-15 08:29:00.004187+00	SD-YBGZ-PESM	68 Pita Kotte Road, Kotte	221 Flower Road, Colombo 07	Gayani Silva	MEDIUM	5.14	DELIVERED	\N
2d2021bb-3a7a-4711-a542-eb529566bae5	cc67f9af-9559-40a8-91e5-c04725193f65	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-15 04:47:59.999668+00	2026-11-15 04:47:59.999669+00	2026-11-16 04:21:00.00357+00	SD-ZDMH-S59Y	220 Stanley Thilakaratne Mawatha, Nugegoda	2 Prince of Wales Avenue, Colombo 14	Sachini Samarasinghe	SMALL	2.91	DELIVERED	\N
29dbc07b-b953-43c8-a716-bc47774ed9d6	4467d92a-24d4-450c-b6d8-dc46cd3fa802	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-15 07:24:00.000221+00	2026-11-15 07:24:00.000222+00	2026-11-16 05:43:00.003742+00	SD-3B4S-4FYM	65 Flower Road, Colombo 07	321 Kollupitiya Road, Colombo 03	Chathura Gunasekara	SMALL	1.84	DELIVERED	\N
43bdb89b-8218-4703-9580-3d8aa7e95527	152142f8-af80-4b7b-b04f-b3a60ce71dce	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-15 07:39:59.999999+00	2026-11-15 07:40:00+00	2026-11-16 05:46:00.002624+00	SD-7TMP-PUH8	119 Pita Kotte Road, Kotte	290 Thimbirigasyaya Road, Colombo 05	Sachini Gunasekara	SMALL	1.94	DELIVERED	\N
7fe5f925-d302-444e-8f85-a8df22f528c6	2d69bf7d-496d-417f-a8f9-b54b36bafc04	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-15 09:24:00.000463+00	2026-11-15 09:24:00.000463+00	2026-11-16 05:54:00.003+00	SD-WQVL-YT2X	185 Hill Street, Dehiwala	290 Parliament Road, Rajagiriya	Kavindi Jayasinghe	SMALL	4.59	DELIVERED	\N
79c5ea9d-2484-435c-b724-5fe2d96690d9	612118bf-6eba-417a-894a-0d396a97e738	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-15 11:44:00.000367+00	2026-11-15 11:44:00.000367+00	2026-11-16 06:32:00.002285+00	SD-KYWR-FSVS	190 Ward Place, Colombo 07	52 Galle Road, Colombo 03	Dimuth Abeysekera	SMALL	2.44	DELIVERED	\N
707d970c-0205-40c0-9ccf-2871a5b4d3e9	1aa3d130-f25c-4cc7-af20-7e525169009c	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-16 07:49:00.000488+00	2026-11-16 07:49:00.000488+00	2026-11-17 05:20:00.003291+00	SD-XB5A-N757	337 Kotte Road, Kotte	130 Lewis Place, Negombo	Fathima Rajendran	MEDIUM	6.46	DELIVERED	\N
58b7dde1-83e3-4f31-be74-39d4cb2623f4	d5d08a64-c770-418f-8bce-7dcd1143a156	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-16 08:57:00.000116+00	2026-11-16 08:57:00.000116+00	2026-11-17 05:06:00.002474+00	SD-NJ9P-QUEE	299 Pita Kotte Road, Kotte	46 Old Kesbewa Road, Nugegoda	Rizwan Weerasinghe	MEDIUM	4.65	DELIVERED	\N
8f36369c-275a-4919-bac2-4b923dfd231c	60df6e59-f4f3-4736-822c-df594b4d6078	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-16 12:20:00.000067+00	2026-11-16 12:20:00.000068+00	2026-11-17 04:30:00.002883+00	SD-Y3YU-M4G8	286 Union Place, Colombo 02	51 Baseline Road, Colombo 09	Shehan Dissanayake	SMALL	1.00	DELIVERED	\N
56315605-96c6-4bc3-8776-eb1b9d49ce91	00913850-698f-4fc1-8b14-b1f73ee33047	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-16 13:26:59.999787+00	2026-11-16 13:26:59.999787+00	2026-11-17 06:33:00.002708+00	SD-UV7V-FRHS	344 De Saram Road, Mount Lavinia	143 De Saram Road, Mount Lavinia	Chathura Silva	MEDIUM	4.66	DELIVERED	\N
acc6e8df-3552-403a-90d2-12056368f6bb	f8bb14a2-4368-461f-a9e3-2233f6d8a344	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-17 03:08:59.999689+00	2026-11-17 03:08:59.999689+00	2026-11-18 07:38:00.002832+00	SD-CFD5-GH79	286 Old Kesbewa Road, Nugegoda	31 Galle Road, Colombo 03	Lakshmi Karunaratne	LARGE	5.70	DELIVERED	\N
e643ac07-6476-4b3f-b86f-01e29363148a	8939385b-98e4-4b23-89e7-c2ffecdb6827	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-17 03:45:59.999711+00	2026-11-17 03:45:59.999711+00	2026-11-18 07:20:00.003513+00	SD-HBVG-YUZE	270 De Saram Road, Mount Lavinia	275 Lewis Place, Negombo	Hiruni Peiris	SMALL	1.38	DELIVERED	\N
da9ba972-7b4c-4d26-81a0-eba04c27d7ce	c8b4516a-4c69-41e9-80a7-e8913ab7a082	57d3c307-9716-48fc-83ee-43235ed9b42c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-17 04:06:59.999909+00	2026-11-17 04:06:59.999909+00	2026-11-18 06:20:00.00327+00	SD-RX7T-V8PR	91 Prince of Wales Avenue, Colombo 14	187 York Street, Colombo 01	Ravindu Amarasekara	SMALL	1.71	DELIVERED	\N
5b89a1b3-e64a-4667-8b50-413ff2f4493b	d61fc8a3-4b6f-4ad6-bdd2-1bb74c5bffca	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-17 05:23:59.999527+00	2026-11-17 05:23:59.999528+00	2026-11-17 11:52:00.003504+00	SD-V2AQ-DFUX	324 Galle Road, Colombo 04	48 Union Place, Colombo 02	Nipuni Rahman	MEDIUM	9.48	DELIVERED	\N
34372674-753c-469f-bbbb-7849f78ca5e7	5fc47124-a198-42d7-b918-89f4dd704aac	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-17 08:32:59.999985+00	2026-11-17 08:32:59.999986+00	2026-11-18 06:00:00.002979+00	SD-ST5N-7U27	78 Peradeniya Road, Kandy	144 Prince of Wales Avenue, Colombo 14	Pradeep Jayawardena	MEDIUM	4.92	DELIVERED	\N
96885ba0-9ff7-4f93-8472-becd17476c14	b08d4c8f-742c-4f11-a7a3-2a1b87f81b52	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-17 10:41:59.999551+00	2026-11-17 10:41:59.999551+00	2026-11-18 07:21:00.002885+00	SD-RZK8-LMZZ	158 Hotel Road, Mount Lavinia	7 High Level Road, Maharagama	Lakshmi Nawaz	LARGE	14.38	DELIVERED	\N
9c9d79be-1215-47a8-a791-1ca5b45ca3aa	ab35fd6d-cc6a-4207-86f1-7c3fe62546af	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-17 10:57:00.000211+00	2026-11-17 10:57:00.000212+00	2026-11-18 07:56:00.002709+00	SD-838D-9LB4	237 Stanley Thilakaratne Mawatha, Nugegoda	107 Havelock Road, Colombo 05	Nadeesha Fonseka	SMALL	2.28	DELIVERED	\N
051d117c-8fe2-4698-95b4-0efb6de272ae	731980c0-fe21-4ad4-b8e1-54bd55e76ee1	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-18 04:11:00.000212+00	2026-11-18 04:11:00.000212+00	2026-11-19 08:23:00.003232+00	SD-BV72-9GD3	341 Old Kesbewa Road, Nugegoda	299 Old Kesbewa Road, Nugegoda	Kamal Gunasekara	SMALL	0.90	DELIVERED	\N
dccc7283-375b-47ec-9dbd-436e95540106	7cc33ea5-8f4f-402e-9675-f8d2081c7755	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-18 08:21:59.999553+00	2026-11-18 08:21:59.999553+00	2026-11-19 06:35:00.00347+00	SD-2LF3-7TKT	206 Hill Street, Dehiwala	57 Maradana Road, Colombo 10	Senuri Senanayake	SMALL	4.78	DELIVERED	\N
89c05bcd-e486-4c0b-b9fa-01528d9b0a9f	0efb0a8e-b0a1-4e79-b6b1-6af0a1d92758	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-18 10:59:00.000306+00	2026-11-18 10:59:00.000306+00	2026-11-19 08:07:00.003487+00	SD-VX3B-QLRW	334 Thimbirigasyaya Road, Colombo 05	96 Kollupitiya Road, Colombo 03	Sajith Gunasekara	SMALL	1.90	DELIVERED	\N
e36c246b-5920-44dd-91b8-cd8d46da5e17	60e41658-ec4f-4677-85da-080633f4c037	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-18 11:20:59.999927+00	2026-11-18 11:20:59.999927+00	2026-11-19 08:55:00.003377+00	SD-NMDC-MBDP	278 Galle Road, Dehiwala	330 Parliament Road, Rajagiriya	Rizwan Nawaz	LARGE	8.50	DELIVERED	\N
8c839fe5-ae8e-44fd-aba0-879d95e8e103	36d69152-c639-4b97-a8b6-de010e8658ed	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-18 13:13:59.999865+00	2026-11-18 13:13:59.999865+00	2026-11-19 06:01:00.003911+00	SD-U75M-KP8S	232 Flower Road, Colombo 07	47 Thimbirigasyaya Road, Colombo 05	Senuri Dissanayake	SMALL	2.97	DELIVERED	\N
ad8daa48-94d5-4202-bb0e-a87d97135c20	8e465785-9a3a-42b5-9196-81b48ef5118e	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-18 11:59:00.000106+00	2026-11-18 11:59:00.000106+00	2026-11-19 06:17:00.002982+00	SD-Y6U7-VLQ6	307 De Saram Road, Mount Lavinia	288 Stanley Thilakaratne Mawatha, Nugegoda	Lakshmi Fonseka	SMALL	4.49	DELIVERED	\N
2f96161b-29c3-4dc5-81fc-a41e55770e1a	7d3194af-72d6-46c9-bea8-a6049d787878	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	FAILED	2026-11-19 06:51:00.000174+00	2026-11-19 06:51:00.000174+00	2026-11-20 09:19:00.003146+00	SD-D4TJ-L8ZR	86 De Saram Road, Mount Lavinia	27 Kotte Road, Kotte	Anjali Amarasekara	EXTRA_LARGE	17.07	FAILED	Recipient refused the parcel
e24b2ca8-dd62-46fb-9a89-6023420aa6c4	bbd05f13-ed50-4313-b1ff-a4710adb88a0	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-19 07:52:59.999577+00	2026-11-19 07:52:59.999577+00	2026-11-20 07:23:00.002465+00	SD-SAHB-9MK7	38 Flower Road, Colombo 07	244 Station Road, Nugegoda	Nadeesha Karunaratne	MEDIUM	5.94	DELIVERED	\N
8363425b-8bfe-4e91-b121-c68ff227b85f	425f52ef-7fd7-4eec-8cfc-ac44016c77cb	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-19 09:30:00.000302+00	2026-11-19 09:30:00.000302+00	2026-11-20 07:31:00.002107+00	SD-25R4-JAVL	251 De Saram Road, Mount Lavinia	303 Station Road, Nugegoda	Sanduni Dissanayake	MEDIUM	8.49	DELIVERED	\N
762405ed-640c-435d-ad5a-6be1771f86ae	6dcd8b95-b2bb-4f75-9659-4b346ab47f48	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-19 11:15:59.999904+00	2026-11-19 11:15:59.999904+00	2026-11-20 06:25:00.002349+00	SD-9ARR-KTW9	192 Station Road, Nugegoda	140 Thimbirigasyaya Road, Colombo 05	Chamari Liyanage	SMALL	3.28	DELIVERED	\N
f2f904e8-0ec3-4d45-af42-2227e24064f6	199e5f7f-8be5-4f1d-bc7f-5823a903cffe	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-20 04:35:00.000184+00	2026-11-20 04:35:00.000184+00	2026-11-21 05:54:00.003286+00	SD-W72A-7YZN	120 Galle Road, Colombo 03	160 William Gopallawa Mawatha, Kandy	Amaya Weerasinghe	MEDIUM	9.67	DELIVERED	\N
4464269d-882d-4234-9ae8-63d26dc85a51	a512bfcc-b28c-4ee2-98cf-19e46cbc663e	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-20 04:45:59.999882+00	2026-11-20 04:45:59.999882+00	2026-11-20 09:33:00.003056+00	SD-YDAU-LUA6	40 High Level Road, Maharagama	60 Galle Road, Dehiwala	Tharindu Gunasekara	MEDIUM	4.15	DELIVERED	\N
dcd3b6ae-9a06-479c-ade7-33f4ae4545a7	55b3b553-b7d8-4ba1-9f5f-747780ec0f2d	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-20 08:06:00.000414+00	2026-11-20 08:06:00.000414+00	2026-11-21 04:46:00.002816+00	SD-VTJZ-JMW4	210 Old Kesbewa Road, Nugegoda	312 Chatham Street, Colombo 01	Arun Jayawardena	SMALL	4.06	DELIVERED	\N
fcc21ade-d645-439f-bba1-f2c85cef7d4a	410b3304-6414-4d6a-ad13-e0a9f7e41a8a	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-20 10:27:00.000377+00	2026-11-20 10:27:00.000377+00	2026-11-21 07:18:00.00269+00	SD-ENZX-93XB	279 De Saram Road, Mount Lavinia	106 Maradana Road, Colombo 10	Shehan Liyanage	MEDIUM	9.06	DELIVERED	\N
3bbb6250-6381-4a0d-a838-1561207c8071	a9d7623f-6323-4f96-ac45-5b79e66a7bb1	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-21 07:30:59.999671+00	2026-11-21 07:30:59.999671+00	2026-11-22 05:58:00.002821+00	SD-FGV7-3YKL	130 Lauries Road, Colombo 04	225 Stanley Thilakaratne Mawatha, Nugegoda	Mohamed Silva	SMALL	0.83	DELIVERED	\N
d5ea2d80-f5f6-4b89-b9ea-c0805627f2a9	98c7e956-7f37-423b-a248-1015155ed2aa	ebef6554-ef96-4214-85e8-940cdd774d74	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-21 07:26:00.000304+00	2026-11-21 07:26:00.000304+00	2026-11-22 06:59:00.002647+00	SD-9ZBH-P523	219 York Street, Colombo 01	130 Chatham Street, Colombo 01	Oshada Wijesinghe	MEDIUM	4.28	DELIVERED	\N
aca1324c-59f3-4012-a8d0-2857a4b52fa5	5276cf47-f5f0-4e34-841e-1e6807bc2bba	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-21 07:53:00.000195+00	2026-11-21 07:53:00.000195+00	2026-11-22 04:29:00.002119+00	SD-8E8K-SMA3	59 Flower Road, Colombo 07	293 Kotte Road, Kotte	Gayani Nawaz	LARGE	11.24	DELIVERED	\N
0edd2311-5cc3-4e1a-a76f-10325e899d9a	24b3b32d-b26f-43fd-8734-f370fab6683c	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-21 08:47:00.000119+00	2026-11-21 08:47:00.000119+00	2026-11-22 05:08:00.002912+00	SD-PPRN-KBRY	229 Maradana Road, Colombo 10	217 Marine Drive, Colombo 06	Dulani Liyanage	LARGE	16.35	DELIVERED	\N
e7152060-037f-498c-b662-86f02d347e23	869c7f25-9a29-4192-9bbd-60cfb306c57b	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-21 09:35:59.999825+00	2026-11-21 09:35:59.999825+00	2026-11-22 07:12:00.002406+00	SD-VHBJ-88CN	120 Hill Street, Dehiwala	325 Havelock Road, Colombo 05	Arun Perera	SMALL	3.02	DELIVERED	\N
39e56fa9-6c6f-436d-8e80-dc9059c71a91	8669c48c-7cb1-476a-9570-491cc454bcc2	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-21 09:39:59.99982+00	2026-11-21 09:39:59.99982+00	2026-11-22 05:18:00.002728+00	SD-T7PW-BGVC	306 Galle Road, Dehiwala	175 De Saram Road, Mount Lavinia	Kumar Samarasinghe	SMALL	4.12	DELIVERED	\N
4637e037-b677-465f-893f-2ed289492a8e	091b43dd-c2d5-4e1a-8eca-ee30a8a2ee12	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-21 13:43:59.999636+00	2026-11-21 13:43:59.999636+00	2026-11-22 04:30:00.003169+00	SD-9XTM-NB5N	188 Station Road, Nugegoda	14 Peradeniya Road, Kandy	Ishara Cooray	EXTRA_LARGE	34.60	DELIVERED	\N
0ae54a27-7c70-4eb9-ac06-26598cba2a83	fc8ab89d-b279-44ff-978a-86a8a9c72f99	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-21 13:23:59.999595+00	2026-11-21 13:23:59.999595+00	2026-11-22 07:25:00.003153+00	SD-4PRN-A4UC	168 Parliament Road, Rajagiriya	118 Maradana Road, Colombo 10	Ayesha Rajendran	SMALL	4.16	DELIVERED	\N
4ada5a02-2172-488f-aa8f-3a68fc92204b	66d1040e-41b4-45f4-b6eb-eaeb19f0c624	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-22 05:31:59.99953+00	2026-11-22 05:31:59.99953+00	2026-11-23 07:00:00.003105+00	SD-D99U-RQ2L	28 Nawala Road, Rajagiriya	194 Ward Place, Colombo 07	Kumar Senanayake	SMALL	4.29	DELIVERED	\N
5e224997-30c5-45af-be04-6f02b5bdece7	331b63b1-b173-4c17-9420-be8f674a1bf1	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 07:53:00.000322+00	2026-11-22 07:53:00.000322+00	2026-11-23 09:08:00.002863+00	SD-663N-NAFJ	10 High Level Road, Maharagama	270 Matara Road, Galle	Nadeesha de Silva	LARGE	11.90	DELIVERED	\N
f2d5f336-7c27-44b3-8165-cca26567839a	10051ef5-5075-4a3b-80bc-476b03abdd83	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-22 07:09:59.99957+00	2026-11-22 07:09:59.99957+00	2026-11-23 03:45:00.002696+00	SD-V78S-JX3W	335 Nawala Road, Rajagiriya	54 De Saram Road, Mount Lavinia	Ravindu Karunaratne	MEDIUM	3.65	DELIVERED	\N
dc598167-c5ed-46ce-98bf-0a739d2417a3	718a4918-985f-453b-bb16-715cfbedabba	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 08:47:59.999808+00	2026-11-22 08:47:59.999809+00	2026-11-23 04:52:00.002887+00	SD-ZTBL-VUUT	159 Old Kesbewa Road, Nugegoda	267 Dalada Veediya, Kandy	Oshada Wickramasinghe	LARGE	7.63	DELIVERED	\N
b831d88a-96af-4f14-b7be-ff2c43fc5d55	b38780bc-7749-484c-b9eb-a91ca7390356	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-22 10:58:59.999955+00	2026-11-22 10:58:59.999955+00	2026-11-23 05:55:00.002801+00	SD-M5US-G6S8	102 Station Road, Nugegoda	26 Chatham Street, Colombo 01	Nadeesha Rahman	MEDIUM	6.50	DELIVERED	\N
7bd5ea34-cf46-4227-9345-9f2ef44bcfee	544961f5-579e-4414-92ea-9c184c71813d	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 12:17:59.99954+00	2026-11-22 12:17:59.99954+00	2026-11-23 04:22:00.003156+00	SD-98G4-ZZUR	301 York Street, Colombo 01	293 High Level Road, Maharagama	Rizwan Amarasekara	MEDIUM	7.92	DELIVERED	\N
dea39214-1171-4e9a-b5ff-427a16b25370	4b5d7b73-77eb-43f9-a546-33ee70aa4d23	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 04:56:59.999506+00	2026-11-23 04:56:59.999506+00	2026-11-24 07:06:00.002319+00	SD-FV5T-HNJC	93 Galle Road, Colombo 03	277 Hotel Road, Mount Lavinia	Kavindi Cooray	SMALL	1.76	DELIVERED	\N
79cdc607-8b20-479a-9cae-5e14f4089033	3ed1ce38-6c81-4345-a424-987970229b7c	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-23 06:41:59.99999+00	2026-11-23 06:41:59.99999+00	2026-11-23 14:13:00.002621+00	SD-2GCB-YPJ4	257 Stanley Thilakaratne Mawatha, Nugegoda	116 Hotel Road, Mount Lavinia	Sajith Rahman	MEDIUM	9.58	FAILED	Recipient phone unreachable
b87daa06-a6ac-4b1e-b9f9-941df329a0c0	0074ed56-30c3-44bd-98bd-b93495ea9142	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 08:19:59.999548+00	2026-11-23 08:19:59.999549+00	2026-11-24 08:09:00.002551+00	SD-BE5K-P4L5	95 Dalada Veediya, Kandy	208 Maradana Road, Colombo 10	Ruwan Liyanage	SMALL	3.36	DELIVERED	\N
dac0c7c7-b5f2-4ca5-8e13-b181ea02efc7	c954909f-06ef-4507-a5df-3dbc6f2c9181	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 08:27:00.000345+00	2026-11-23 08:27:00.000345+00	2026-11-23 12:55:00.002555+00	SD-K6RA-84HM	227 Flower Road, Colombo 07	199 Thimbirigasyaya Road, Colombo 05	Arun Herath	EXTRA_LARGE	10.34	DELIVERED	\N
cb2ba2ea-4cee-42be-a75b-02a7e677d48f	30643a6c-ecd6-42ee-91dc-222da5d41749	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-23 09:50:00.000212+00	2026-11-23 09:50:00.000212+00	2026-11-24 05:03:00.002086+00	SD-2JNC-PUEL	32 Duplication Road, Colombo 03	218 Galle Road, Colombo 03	Ishara Abeysekera	SMALL	0.61	DELIVERED	\N
29fb89f6-4169-49ca-b0f2-c582c6d3a0a6	11ba422c-196f-475c-8857-e771adcc0e0b	57d3c307-9716-48fc-83ee-43235ed9b42c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-23 14:31:00.000304+00	2026-11-23 14:31:00.000305+00	2026-11-24 00:07:00.00288+00	SD-5HGN-HJFT	230 York Street, Colombo 01	108 Pita Kotte Road, Kotte	Chathura Fonseka	MEDIUM	5.33	DELIVERED	\N
a060c3fb-fc1f-4d4e-ad33-bfe1785ef8b1	c14233b2-856f-45b7-8695-9e469037421a	57d3c307-9716-48fc-83ee-43235ed9b42c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 13:43:00.000131+00	2026-11-23 13:43:00.000131+00	2026-11-24 04:07:00.002511+00	SD-QJV9-5WZ6	82 Pita Kotte Road, Kotte	131 Church Street, Galle Fort	Kasun Perera	MEDIUM	5.56	DELIVERED	\N
c4147f75-f5a0-42ca-894a-e65cef0d85c6	c8167687-086d-4594-bb90-544f194d8105	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 15:13:00.000133+00	2026-11-23 15:13:00.000133+00	2026-11-23 23:34:00.002918+00	SD-6G52-KW6P	150 Baseline Road, Colombo 09	36 Lauries Road, Colombo 04	Isuru Rahman	MEDIUM	5.67	DELIVERED	\N
7ea1225c-9787-49c1-b894-8bcb223e5432	a439e102-cd4f-4c8c-80c7-915bb2a6c057	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 05:01:59.999575+00	2026-11-24 05:01:59.999575+00	2026-11-24 12:11:00.002441+00	SD-ZD7E-F937	281 Station Road, Nugegoda	139 Havelock Road, Colombo 05	Sunil Liyanage	SMALL	0.83	DELIVERED	\N
6f6c5122-fb5e-4644-8207-135abe751e0f	7011ee9e-d8a9-4c83-b3e7-4bd78941ad24	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-24 06:47:59.999585+00	2026-11-24 06:47:59.999585+00	2026-11-25 08:12:00.002774+00	SD-ZSBP-NVHM	263 Kotte Road, Kotte	160 Galle Road, Colombo 03	Senuri Weerasinghe	SMALL	4.50	DELIVERED	\N
48a6dc9f-c5b2-4bf5-b1c7-7f84f8fefad5	4112fbfe-2aee-4db9-9d13-4c00187efbd7	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 09:52:00.000227+00	2026-11-24 09:52:00.000227+00	2026-11-25 06:52:00.002226+00	SD-4HTN-9PD5	198 High Level Road, Maharagama	183 Ramakrishna Road, Colombo 06	Shehan Peiris	MEDIUM	9.91	DELIVERED	\N
a606df57-e549-4d2d-9f15-ff5b19dcbddc	7f925475-2ec3-4dc9-8b69-d9a427651ea1	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-24 11:14:59.999727+00	2026-11-24 11:14:59.999727+00	2026-11-25 06:19:00.002624+00	SD-RGBC-V3RX	255 Pita Kotte Road, Kotte	113 Marine Drive, Colombo 06	Arun Wickramasinghe	SMALL	1.63	DELIVERED	\N
16470513-88f9-4b6f-9815-6630f1790cca	11a26a9c-f47a-449a-8b76-c1e74242b673	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 11:41:00.000006+00	2026-11-24 11:41:00.000006+00	2026-11-25 08:02:00.002348+00	SD-HHCL-RNFL	78 Hill Street, Dehiwala	43 Hotel Road, Mount Lavinia	Tharindu Karunaratne	LARGE	16.49	DELIVERED	\N
05e8979f-d80c-48e8-86af-44f4204ee611	ac99777d-6fde-4929-b699-ea23c1b4998c	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 12:55:00.000491+00	2026-11-24 12:55:00.000491+00	2026-11-25 06:09:00.002817+00	SD-JJL8-JDPM	316 Parliament Road, Rajagiriya	240 Kotte Road, Kotte	Fathima Rathnayake	SMALL	3.53	DELIVERED	\N
18a57bdf-19ef-428e-b002-9a0b03b7ffb5	4dfa2059-dfe5-4ec8-8fee-5dd86233e98b	ebef6554-ef96-4214-85e8-940cdd774d74	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 13:59:00.000381+00	2026-11-24 13:59:00.000382+00	2026-11-25 08:40:00.003561+00	SD-AESD-SP23	16 Galle Road, Colombo 03	342 York Street, Colombo 01	Gayani Samarasinghe	LARGE	19.13	DELIVERED	\N
c65522ae-70f6-4357-83b0-9726905807b8	4c53894c-6faf-46e8-b638-0c4c661da8fa	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-25 05:40:00.000149+00	2026-11-25 05:40:00.000149+00	2026-11-26 06:38:00.002564+00	SD-SCKF-64FJ	185 Galle Road, Colombo 03	173 High Level Road, Maharagama	Malith Abeysekera	SMALL	1.56	DELIVERED	\N
2f2e36d5-8691-47b1-abba-d0470a11479f	8bd300b9-9ded-44e3-9ef1-ef9ba14b5bc3	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-25 06:48:59.999608+00	2026-11-25 06:48:59.999608+00	2026-11-26 05:25:00.002921+00	SD-2KVH-LL9V	16 Stanley Thilakaratne Mawatha, Nugegoda	171 Lauries Road, Colombo 04	Amaya Abeysekera	SMALL	1.38	DELIVERED	\N
53481de6-cf2e-49a1-8b88-2827b4a12651	a7e85108-1978-4360-ad59-31612ea3ad66	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-25 06:42:59.999728+00	2026-11-25 06:42:59.999728+00	2026-11-26 06:38:00.002814+00	SD-PYRF-7Z37	19 Galle Road, Colombo 04	278 Main Street, Negombo	Nadeesha Samarasinghe	SMALL	3.34	DELIVERED	\N
577f9964-c12b-42cf-b365-ce0726147e31	f6d453ff-b6ba-48bc-b5c7-cf67a07e4fec	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-25 06:10:59.999684+00	2026-11-25 06:10:59.999684+00	2026-11-26 06:30:00.002766+00	SD-YXGU-NXDQ	45 Hotel Road, Mount Lavinia	335 Old Kesbewa Road, Nugegoda	Mohamed Cooray	MEDIUM	2.03	DELIVERED	\N
9117e395-59f3-4ae5-bc30-98a27e23863f	161dcefd-a81d-4ac0-bf69-116dd8954735	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-25 06:03:59.999732+00	2026-11-25 06:03:59.999732+00	2026-11-26 06:33:00.002916+00	SD-9QVZ-G94F	29 Pita Kotte Road, Kotte	336 Stanley Thilakaratne Mawatha, Nugegoda	Hiruni Dissanayake	SMALL	2.31	DELIVERED	\N
f80f0b6f-18f4-4439-acfb-ca7be35d4a97	7b6d8cce-b2ce-493c-b212-f00708ecfc4e	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-25 08:08:59.999886+00	2026-11-25 08:08:59.999886+00	2026-11-26 08:22:00.00226+00	SD-5JBP-SK5K	174 Main Street, Colombo 11	131 Lewis Place, Negombo	Dinuka Fernando	MEDIUM	4.44	FAILED	Business closed at delivery time
6ee3e229-55c0-4fd4-958c-b5e7ffaba58b	9ee9217f-5e3d-43c8-bd4d-5e78aa38e49d	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-25 13:22:00.000263+00	2026-11-25 13:22:00.000264+00	2026-11-26 05:00:00.002414+00	SD-ED6L-RCJB	298 High Level Road, Maharagama	143 Thimbirigasyaya Road, Colombo 05	Amaya Wijesinghe	LARGE	8.10	DELIVERED	\N
bbcfefe1-2da2-48b4-b55a-2aefbad44369	d56bb77c-e3fa-4d7b-b6a0-dd291c00ce0b	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-25 13:26:59.99972+00	2026-11-25 13:26:59.99972+00	2026-11-27 07:18:00.002534+00	SD-LUGC-AZHL	152 Kotte Road, Kotte	162 Ramakrishna Road, Colombo 06	Gayani Karunaratne	SMALL	3.47	DELIVERED	\N
ae6f55fd-f54a-4722-8a8f-0a332b891886	021e1041-f38f-4bb5-9e44-cd78f9b904ef	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-26 04:47:59.999587+00	2026-11-26 04:47:59.999587+00	2026-11-26 09:49:00.002391+00	SD-L3AK-RK4M	76 Ward Place, Colombo 07	292 Nawala Road, Rajagiriya	Ishara Samarasinghe	MEDIUM	9.25	DELIVERED	\N
8be177fc-4f91-48d3-8a08-be01c3db8aee	8fd4208a-2e11-455b-bc8a-9e2c76187019	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-26 05:02:59.99996+00	2026-11-26 05:02:59.99996+00	2026-11-27 05:02:00.002249+00	SD-JWKU-MSTX	51 Thimbirigasyaya Road, Colombo 05	139 York Street, Colombo 01	Sajith Ratnayake	SMALL	2.83	DELIVERED	\N
c42cabdd-2118-4656-b3dd-fdaadad1a798	b9db1daf-6410-4e03-9160-9dd92dd7158f	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-26 13:04:00.000427+00	2026-11-26 13:04:00.000427+00	2026-11-27 07:06:00.002335+00	SD-YQKM-Y98N	229 Hotel Road, Mount Lavinia	158 Parliament Road, Rajagiriya	Supuni Jayawardena	SMALL	2.26	DELIVERED	\N
2c2b2385-efac-483d-b7be-b46e5baffc12	8d41ddf2-9d4e-46b0-b717-cdabbc620578	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-27 06:22:00.000004+00	2026-11-27 06:22:00.000004+00	2026-11-28 07:28:00.002064+00	SD-Q94S-EM47	90 Ward Place, Colombo 07	271 Hotel Road, Mount Lavinia	Lakshmi Mendis	MEDIUM	7.63	DELIVERED	\N
a62cc5a5-8e17-49cc-b966-842bd1730d24	36ee2674-5da9-4028-8fd2-7a056a7ad9ad	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-27 06:25:00.000368+00	2026-11-27 06:25:00.000368+00	2026-11-28 05:24:00.002158+00	SD-RTV5-P7DH	78 Prince of Wales Avenue, Colombo 14	143 Flower Road, Colombo 07	Malith Senanayake	LARGE	17.91	DELIVERED	\N
bfff8ce9-0255-49e8-97da-6cf6cacf9e14	dcc122cb-f8b4-4d17-96b6-df092534ee67	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-27 09:17:00.000237+00	2026-11-27 09:17:00.000237+00	2026-11-28 05:48:00.002122+00	SD-FWMK-ZX3Z	30 Ward Place, Colombo 07	260 Hill Street, Dehiwala	Ishara Perera	LARGE	8.37	DELIVERED	\N
41dc45f7-681d-4de1-84fd-08f3f348975c	ec640a38-5686-44aa-936c-5c75530fa48a	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-27 11:07:59.999719+00	2026-11-27 11:07:59.999719+00	2026-11-28 06:22:00.002525+00	SD-8ZP7-TD97	300 Galle Road, Colombo 03	127 Nawala Road, Rajagiriya	Hashini Rahman	MEDIUM	2.63	DELIVERED	\N
7421f2e1-c0f4-4eae-a2d6-278eabe09cf3	1cb2ea8b-05aa-4bc9-9fb2-f428b7f04b18	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-27 10:45:59.999524+00	2026-11-27 10:45:59.999525+00	2026-11-28 07:31:00.002581+00	SD-86FL-XBZX	282 York Street, Colombo 01	326 Union Place, Colombo 02	Nipuni Jayawardena	LARGE	13.74	DELIVERED	\N
830c69f2-eae5-4db5-8f5c-41281b8341d9	708dfb6f-38fe-4432-becd-ed56c9776dcf	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-27 12:37:00.000045+00	2026-11-27 12:37:00.000045+00	2026-11-28 08:17:00.002018+00	SD-ZYGR-QPHE	6 Stanley Thilakaratne Mawatha, Nugegoda	192 Station Road, Nugegoda	Amaya Samarasinghe	EXTRA_LARGE	32.19	DELIVERED	\N
4aa63211-cb49-4b89-a263-92120523bdb6	1ed46a60-2927-40b9-982f-34f48e849d5a	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	FAILED	2026-11-27 13:42:00.000202+00	2026-11-27 13:42:00.000202+00	2026-11-28 08:08:00.001674+00	SD-U5CA-R3AN	271 Maradana Road, Colombo 10	188 De Saram Road, Mount Lavinia	Dimuth Perera	SMALL	4.12	FAILED	Recipient phone unreachable
57d99a00-f53d-47e1-99e5-af7b22121e1f	40469386-68a5-4523-aa7e-d5c88d8da963	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-28 03:27:59.999679+00	2026-11-28 03:27:59.999679+00	2026-11-28 08:27:00.002775+00	SD-EQKZ-4E63	269 High Level Road, Maharagama	250 Ramakrishna Road, Colombo 06	Dilani Rahman	SMALL	3.06	DELIVERED	\N
d8ebbcb6-1b96-4c72-a6da-fb3144adb130	3cb9233f-aeee-4ded-8cef-e7a7a6555033	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-28 03:36:00.000195+00	2026-11-28 03:36:00.000195+00	2026-11-29 06:59:00.002521+00	SD-ZUZF-PSH6	275 Flower Road, Colombo 07	74 Hotel Road, Mount Lavinia	Shehan Jayasinghe	LARGE	12.32	DELIVERED	\N
89e71e07-2294-441c-bf25-c45577d66ff9	c5a7793f-88c3-4a34-8c0e-ad86ad6e2970	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-28 06:11:00.00047+00	2026-11-28 06:11:00.00047+00	2026-11-29 04:28:00.002844+00	SD-592J-YC7T	225 Chatham Street, Colombo 01	343 Thimbirigasyaya Road, Colombo 05	Ayesha Weerasinghe	SMALL	3.48	DELIVERED	\N
435a365a-8932-4269-ae30-d1e70bacaeeb	10a05588-70e0-4043-9c96-79756ca93dc0	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-28 08:42:59.999544+00	2026-11-28 08:42:59.999544+00	2026-11-29 05:08:00.002409+00	SD-85CU-TFNJ	212 Stanley Thilakaratne Mawatha, Nugegoda	40 Kotte Road, Kotte	Methmi Liyanage	SMALL	4.42	DELIVERED	\N
3924d592-3abe-475d-a586-fbaa653126c3	db808763-27c2-4590-966c-24f2523965ca	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-28 10:17:59.999787+00	2026-11-28 10:17:59.999788+00	2026-11-29 04:33:00.003022+00	SD-4QWR-9R47	319 Ward Place, Colombo 07	220 Galle Road, Dehiwala	Shehan Samarasinghe	SMALL	4.08	DELIVERED	\N
278672a9-8d65-4a66-9408-0a98f0aa2ac5	5d977f96-44c0-4cb3-8133-47c4cafdcb4f	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-28 14:27:59.999857+00	2026-11-28 14:27:59.999857+00	2026-11-29 08:07:00.002479+00	SD-ECPU-QFD6	92 Galle Road, Colombo 03	13 York Street, Colombo 01	Dulani Ratnayake	MEDIUM	4.59	DELIVERED	\N
1db84b7f-0e8f-4367-8d08-0e5fd830a361	be249e16-939e-48c4-8f40-48c232321e06	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-29 04:51:00.000151+00	2026-11-29 04:51:00.000151+00	2026-11-30 05:11:00.002502+00	SD-4V7N-3KVJ	34 Stanley Thilakaratne Mawatha, Nugegoda	136 De Saram Road, Mount Lavinia	Isuru Peiris	SMALL	1.65	DELIVERED	\N
53ea3836-9f93-401b-a079-1cb6a6f805a7	73c394c4-74b6-4ddf-814a-081110d56589	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-29 08:43:00.000189+00	2026-11-29 08:43:00.000189+00	2026-11-30 05:36:00.002697+00	SD-65WC-Y7VH	303 Marine Drive, Colombo 06	145 Colombo Road, Negombo	Anjali Perera	SMALL	0.90	DELIVERED	\N
c25998ae-2360-477f-ab1e-a8a64d2c3861	fcbd5e06-1822-43ad-b1d5-648e9751593e	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-29 11:37:59.999787+00	2026-11-29 11:37:59.999787+00	2026-11-30 05:12:00.002396+00	SD-BP2K-8NUV	332 Stanley Thilakaratne Mawatha, Nugegoda	253 Galle Road, Dehiwala	Sahan Weerasinghe	SMALL	3.94	DELIVERED	\N
6db0d39f-0dc4-49c9-99b0-f5dae9f259b8	c272c3c0-7847-42bb-8a8b-21bcab9981fd	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-30 06:02:00.000428+00	2026-11-30 06:02:00.000428+00	2026-11-30 13:17:00.002251+00	SD-PR7H-6NT6	244 Chatham Street, Colombo 01	127 De Saram Road, Mount Lavinia	Fathima Fonseka	SMALL	1.80	DELIVERED	\N
41539d4c-a69d-4ae3-b487-e1fd2f2139b3	10997977-cd13-4340-ace9-535fb855d0cb	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-30 09:16:59.999575+00	2026-11-30 09:16:59.999575+00	2026-12-01 05:45:00.001608+00	SD-HE9P-9TQZ	305 Parliament Road, Rajagiriya	102 De Saram Road, Mount Lavinia	Isuru Amarasekara	LARGE	11.33	FAILED	Address could not be found
08aadc68-5958-4659-9a9b-4f48240e5395	ee1aaea6-3c42-40d5-9961-2ffe2e452d78	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-30 09:36:59.999508+00	2026-11-30 09:36:59.999508+00	2026-12-01 07:23:00.001736+00	SD-CUQE-S65B	84 De Saram Road, Mount Lavinia	201 Pita Kotte Road, Kotte	Ravindu Rajendran	LARGE	16.01	DELIVERED	\N
7050f9ec-8ec4-4a30-b2fc-7575bd15afe3	a60fcff7-e8dc-4270-bcc5-85e6703701dc	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-30 10:07:59.999909+00	2026-11-30 10:07:59.999909+00	2026-12-01 06:16:00.001938+00	SD-GLRZ-GKRA	253 Hotel Road, Mount Lavinia	112 Stanley Thilakaratne Mawatha, Nugegoda	Sajith Amarasekara	LARGE	10.00	DELIVERED	\N
1b4bbc72-b3f9-452a-bf83-47c8910f26e5	decedeed-ee77-4401-b77c-468aca05080d	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-30 11:48:00.000018+00	2026-11-30 11:48:00.000018+00	2026-12-01 06:29:00.00276+00	SD-A9RS-QY73	109 Chatham Street, Colombo 01	49 Hotel Road, Mount Lavinia	Methmi Karunaratne	SMALL	2.72	DELIVERED	\N
863d9398-90f9-4be5-8511-46953d86736b	42a87dfd-54ba-4280-94f7-24cc8bb6fca5	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-01 05:17:00.000257+00	2026-12-01 05:17:00.000257+00	2026-12-02 09:09:00.002683+00	SD-PHQF-GEAJ	15 William Gopallawa Mawatha, Kandy	17 Union Place, Colombo 02	Mohamed Mendis	SMALL	4.83	DELIVERED	\N
b53b198c-d2e8-401d-939f-a449eff64ef7	4045f592-2e17-4d73-aca9-1030e9b2e564	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	FAILED	2026-12-01 05:22:00.000308+00	2026-12-01 05:22:00.000309+00	2026-12-02 06:49:00.001486+00	SD-GHFR-NPSQ	60 Hill Street, Dehiwala	223 Hill Street, Dehiwala	Priya Fernando	MEDIUM	4.87	FAILED	Recipient not available after two attempts
3cd874ef-37ad-421e-9c8e-76bea16b2677	6b8d39cd-fe76-4745-bebc-987a8ed77ef7	57d3c307-9716-48fc-83ee-43235ed9b42c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-01 07:03:59.999743+00	2026-12-01 07:03:59.999743+00	2026-12-02 08:39:00.001777+00	SD-AYZF-PNJV	88 Galle Road, Dehiwala	235 Main Street, Colombo 11	Sachini Rahman	SMALL	1.53	DELIVERED	\N
501e724b-5d54-4f51-8a57-ff07e0a00f26	dfdf3551-1030-4c11-95ea-26a61bc5faa5	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-01 07:11:00.000356+00	2026-12-01 07:11:00.000356+00	2026-12-02 04:44:00.002262+00	SD-H3AD-B8F6	206 Kotte Road, Kotte	244 Maradana Road, Colombo 10	Pradeep Karunaratne	LARGE	11.67	DELIVERED	\N
d982b363-6882-485f-bad9-c31147f0244a	cf9be239-f3bb-4804-a00e-7af71b09a762	ebef6554-ef96-4214-85e8-940cdd774d74	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-01 08:52:00.000226+00	2026-12-01 08:52:00.000227+00	2026-12-02 07:02:00.001696+00	SD-6XAJ-43V3	4 Hotel Road, Mount Lavinia	52 Chatham Street, Colombo 01	Arun Peiris	LARGE	13.61	DELIVERED	\N
f19480ff-9a3d-42f7-9f8a-b953915cff4f	d803f6e7-cfe1-4b77-a51f-bd35eaa6fa64	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-01 10:28:59.999623+00	2026-12-01 10:28:59.999623+00	2026-12-02 03:48:00.002271+00	SD-AGPZ-FSDK	217 Station Road, Nugegoda	139 Chatham Street, Colombo 01	Gayani Ratnayake	LARGE	5.71	DELIVERED	\N
70ad1556-e46c-4a6e-96f8-b1a3cce38d5c	d433ecf4-9423-48c0-91c1-b8fab0f8df74	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-01 11:37:59.999715+00	2026-12-01 11:37:59.999715+00	2026-12-02 08:06:00.002796+00	SD-DGTZ-S7PK	92 Parliament Road, Rajagiriya	249 Kotte Road, Kotte	Ayesha Abeysekera	SMALL	4.42	DELIVERED	\N
7f04e500-7a00-4cbd-85f3-0ef1b37cd45c	099c4328-39a0-457f-a2fa-fc61048acbf3	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-01 12:32:00.000326+00	2026-12-01 12:32:00.000327+00	2026-12-02 07:06:00.002254+00	SD-WKWX-XU4V	236 Galle Road, Colombo 04	230 Main Street, Negombo	Kamal Jayawardena	SMALL	4.05	DELIVERED	\N
ef949efe-40c5-4f34-932f-dc7f21e031e6	41c06d7f-90a2-4cce-8f42-ef27e89afdd4	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-01 13:50:59.999661+00	2026-12-01 13:50:59.999662+00	2026-12-02 07:35:00.001976+00	SD-P369-EJQT	286 Maradana Road, Colombo 10	35 Hill Street, Dehiwala	Rizwan Senanayake	MEDIUM	9.42	DELIVERED	\N
17e13665-f0e0-4dde-8fee-c9dfc14805df	2f35b0cf-2be0-4a18-b856-6d989695bc96	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-01 15:17:59.999686+00	2026-12-01 15:17:59.999686+00	2026-12-03 06:07:00.006048+00	SD-V6RH-SHB2	192 Pita Kotte Road, Kotte	189 Chatham Street, Colombo 01	Sunil Peiris	SMALL	4.69	DELIVERED	\N
4ef755f2-eaeb-467a-a3ea-5b7ebaccd547	e0b05088-f923-4de6-a890-2b2796b67aab	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-02 03:47:59.999672+00	2026-12-02 03:47:59.999672+00	2026-12-03 07:30:00.004256+00	SD-L6AP-5TYG	29 High Level Road, Maharagama	83 Flower Road, Colombo 07	Tharindu Peiris	MEDIUM	7.11	DELIVERED	\N
577570ae-1d95-4399-b15d-9e25d4902898	c9b15957-33f5-4e9b-a504-2d4b0ed89dcb	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-02 05:33:59.999884+00	2026-12-02 05:33:59.999884+00	2026-12-03 04:29:00.002771+00	SD-GAFU-H6H7	90 Chatham Street, Colombo 01	10 Stanley Thilakaratne Mawatha, Nugegoda	Dulani Rajapaksa	SMALL	0.62	DELIVERED	\N
26264f79-5e21-41d5-8986-fefcc2346ce9	dec85adc-0268-4617-b377-1466b895b776	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	FAILED	2026-12-02 08:51:59.999766+00	2026-12-02 08:51:59.999766+00	2026-12-03 07:53:00.002501+00	SD-JN3X-LGM3	138 Union Place, Colombo 02	307 Duplication Road, Colombo 03	Methmi Abeysekera	SMALL	2.11	FAILED	Recipient not available after two attempts
457219d4-9350-44c8-864a-d4b80cf141b1	263aea6d-7a03-4f25-9473-17669e32bdcf	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-02 08:40:00.000041+00	2026-12-02 08:40:00.000041+00	2026-12-03 07:23:00.002848+00	SD-9GJH-DCBQ	223 Havelock Road, Colombo 05	91 Station Road, Nugegoda	Kamal Samarasinghe	LARGE	12.44	DELIVERED	\N
cb98f463-e2b6-460e-bba9-18c0e0385430	58409934-aaf6-4c91-b1b8-96b6a988a21a	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-02 12:53:00.000208+00	2026-12-02 12:53:00.000208+00	2026-12-03 05:07:00.003032+00	SD-RGEU-T3GL	302 Maradana Road, Colombo 10	282 Hill Street, Dehiwala	Arun Abeysekera	SMALL	1.06	DELIVERED	\N
52fc6f2b-22cb-4424-a51a-0adb1675bcaf	e83d8784-4d3f-414d-bdca-b967069571d8	57d3c307-9716-48fc-83ee-43235ed9b42c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-03 03:30:00.000485+00	2026-12-03 03:30:00.000485+00	2026-12-04 06:52:00.002781+00	SD-SLLF-S9P7	333 Old Kesbewa Road, Nugegoda	277 Lauries Road, Colombo 04	Ruwan Gunasekara	LARGE	10.24	DELIVERED	\N
003083d1-fea2-4cd2-863c-c0a8f65c4929	60653410-ba03-45e6-b29a-675083ec57eb	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-03 03:40:59.999875+00	2026-12-03 03:40:59.999876+00	2026-12-04 06:21:00.002179+00	SD-MX2Q-N7LF	234 Main Street, Colombo 11	10 Pita Kotte Road, Kotte	Ruwan Silva	LARGE	16.03	DELIVERED	\N
a65de7c0-fbb0-4610-984f-c0c5f2085bfe	911bd72c-b58b-40af-b05b-e76a2dbbdb96	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-03 06:03:59.999621+00	2026-12-03 06:03:59.999621+00	2026-12-04 04:41:00.001578+00	SD-XUZ6-PK2P	45 De Saram Road, Mount Lavinia	237 William Gopallawa Mawatha, Kandy	Kasun Wijesinghe	EXTRA_LARGE	17.33	DELIVERED	\N
a9bb09bc-7ad2-4339-975f-0b7784a394f3	3d56add2-8492-44c3-936b-e88fd8f721fd	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-03 06:46:59.999667+00	2026-12-03 06:46:59.999667+00	2026-12-04 07:57:00.002223+00	SD-J6XC-TJJQ	153 Ramakrishna Road, Colombo 06	106 Church Street, Galle Fort	Gayani Weerasinghe	MEDIUM	3.36	DELIVERED	\N
b2556a82-2cce-4654-a9d8-020f20683645	7cabd1bc-4579-4562-a4c0-d195294bdd42	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-12-03 09:20:59.99971+00	2026-12-03 09:20:59.99971+00	2026-12-04 06:54:00.001995+00	SD-KCHG-3WDY	55 Pita Kotte Road, Kotte	304 York Street, Colombo 01	Nadeesha Ratnayake	SMALL	0.85	FAILED	Recipient phone unreachable
9fa5c953-9d11-4f9b-8b9d-9c6468027447	e08bb2cc-0878-452c-b8b0-954811e832a1	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-03 09:10:00.000051+00	2026-12-03 09:10:00.000051+00	2026-12-04 04:01:00.003013+00	SD-RPEX-M9WT	274 Kotte Road, Kotte	117 Union Place, Colombo 02	Tharushi Nawaz	LARGE	10.38	DELIVERED	\N
eab70f34-9117-4156-a07b-808a26592c9a	e92345c2-f843-4cf5-b80e-3d799938b041	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-03 10:03:59.999774+00	2026-12-03 10:03:59.999774+00	2026-12-04 03:26:00.001912+00	SD-FWTW-FVYU	254 Colombo Road, Negombo	276 William Gopallawa Mawatha, Kandy	Kasun Dissanayake	MEDIUM	3.63	DELIVERED	\N
760e4a29-d537-4b56-8a50-42b95518ebd9	44501ff8-1277-4d6d-84f3-8e5344dcdbb2	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 06:14:00.000445+00	2026-12-04 06:14:00.000446+00	2026-12-04 07:44:00.001994+00	SD-5ZTU-SLYY	161 Maradana Road, Colombo 10	187 Main Street, Negombo	Pradeep Peiris	EXTRA_LARGE	31.43	IN_TRANSIT	\N
1fe3d1e3-a694-457a-97f2-b66fd50472e2	5270b397-1606-466d-a7f4-c267747b438d	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 06:46:59.99984+00	2026-12-04 06:46:59.99984+00	2026-12-04 10:58:00.002265+00	SD-H8U9-7TMA	313 Station Road, Nugegoda	296 Matara Road, Galle	Sunil Rajendran	MEDIUM	4.21	IN_TRANSIT	\N
fbcc10c5-a6bd-47bc-83b4-b11de8b9aa83	a9c3c8e2-ebeb-4d11-b00c-5c0d657367d3	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	ASSIGNED	2026-12-04 18:34:01.000022+00	2026-12-04 18:34:01.000023+00	2026-12-04 17:04:14.037023+00	SD-SL28-6NMH	117 Matara Road, Galle	53 Duplication Road, Colombo 03	Tharushi Mendis	LARGE	19.48	CREATED	\N
1cd5bdf7-4a00-40a0-ae94-700fd9038438	8c306a37-27c3-46bd-97a1-16abf5b20fb0	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	IN_PROGRESS	2026-12-04 18:35:00.999679+00	2026-12-04 18:35:00.99968+00	2026-12-04 19:51:01.005735+00	SD-D3JW-6HHH	120 York Street, Colombo 01	178 York Street, Colombo 01	Nimal Sivakumar	SMALL	4.01	IN_TRANSIT	\N
bc26a3ef-f712-4d3f-8e58-51526171abdd	a47a3ce8-f325-489f-9b9c-099036f65ef2	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	IN_PROGRESS	2026-12-04 18:06:01.00021+00	2026-12-04 18:06:01.000211+00	2026-12-04 19:33:01.001859+00	SD-BA33-L7Q6	339 Havelock Road, Colombo 05	4 Matara Road, Galle	Senuri Perera	LARGE	13.61	PICKED_UP	\N
de6da8a9-ddc5-439f-a205-ca702751e299	23c9a4e7-d5ff-4cdf-b812-2da8cd442064	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	IN_PROGRESS	2026-12-04 19:27:01.000033+00	2026-12-04 19:27:01.000033+00	2026-12-04 20:17:01.001483+00	SD-2YQD-NFCY	139 Ward Place, Colombo 07	259 Hill Street, Dehiwala	Arun de Silva	SMALL	1.27	PICKED_UP	\N
f6d0fa36-2823-4645-b123-268ddd890bb9	3ad4b90f-06de-4e28-91ec-1947695eb290	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 18:12:00.999711+00	2026-12-04 18:12:00.999711+00	2026-12-04 20:10:01.00229+00	SD-J825-QSSQ	211 Hill Street, Dehiwala	149 Maradana Road, Colombo 10	Oshada Silva	MEDIUM	4.36	PICKED_UP	\N
5050b6c2-c2a6-4dbc-9617-1f2f3f23288d	c113bc22-4c25-463f-9147-cae8e119bcfc	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	ASSIGNED	2026-12-04 19:36:00.999988+00	2026-12-04 19:36:00.999989+00	2026-12-04 17:49:14.066989+00	SD-SUEC-JEMQ	138 Ramakrishna Road, Colombo 06	134 Dalada Veediya, Kandy	Priya Nawaz	SMALL	1.96	CREATED	\N
8eef923a-3ef9-492c-b164-027d8deb4f1e	1941bcd5-b079-4f30-bdaa-20442dfe3cff	57d3c307-9716-48fc-83ee-43235ed9b42c	22903fbf-0a03-40e2-935d-d9edf9c90d31	IN_PROGRESS	2026-12-04 19:34:01.000113+00	2026-12-04 19:34:01.000113+00	2026-12-04 20:26:01.00174+00	SD-TQXC-SAS8	251 Marine Drive, Colombo 06	25 Galle Road, Colombo 03	Lakshmi Weerasinghe	LARGE	8.31	PICKED_UP	\N
95c842d1-f12e-4faa-8216-09377d65c42f	1a4058c6-6157-45f8-8cfe-378f0e5502f0	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	IN_PROGRESS	2026-12-04 18:58:00.999566+00	2026-12-04 18:58:00.999566+00	2026-12-04 20:36:01.002177+00	SD-KATZ-FQWB	107 Station Road, Nugegoda	339 Main Street, Negombo	Sahan Fernando	SMALL	4.23	PICKED_UP	\N
8090e82b-5111-4bd2-868f-fbf0285e6906	b00b8752-520f-42ea-80b8-b2895f1b611c	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	ASSIGNED	2026-12-04 19:40:01.000443+00	2026-12-04 19:40:01.000443+00	2026-12-04 18:10:14.063443+00	SD-4NRH-YJR8	321 Station Road, Nugegoda	19 Nawala Road, Rajagiriya	Malith Fernando	SMALL	1.67	CREATED	\N
dc7fd88c-1dca-423f-b541-962078467686	da2c2b97-312e-4854-a462-6b4d9ad01586	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	ASSIGNED	2026-12-04 20:32:00.999952+00	2026-12-04 20:32:00.999953+00	2026-12-04 18:43:14.051953+00	SD-VPTZ-5686	327 Galle Road, Dehiwala	321 Prince of Wales Avenue, Colombo 14	Hiruni Karunaratne	SMALL	1.88	CREATED	\N
e5002fb1-2e85-47ab-8c7d-25dcab368852	63676b96-98e4-42a6-b8c9-6b6c3561d17d	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	ASSIGNED	2026-12-04 20:15:00.999872+00	2026-12-04 20:15:00.999872+00	2026-12-04 18:58:14.044872+00	SD-HTDG-PSHG	63 Baseline Road, Colombo 09	18 Dalada Veediya, Kandy	Kasun Jayawardena	MEDIUM	7.12	CREATED	\N
c00f9b84-7077-4c21-aff4-7543cb4951be	f7e8482a-59b7-4402-a846-6b887ffc18f0	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	ASSIGNED	2026-12-04 20:49:01.000465+00	2026-12-04 20:49:01.000465+00	2026-12-04 18:59:14.039465+00	SD-KS8Y-ZJYM	171 Galle Road, Colombo 04	324 Old Kesbewa Road, Nugegoda	Arun Karunaratne	MEDIUM	9.31	CREATED	\N
bb056682-d73b-4e79-a4ec-dd68f0c952f7	0a0c755b-b054-484b-bb62-2c3dd6d6fb95	acc83374-c809-4c84-968c-d576aaf5482e	22903fbf-0a03-40e2-935d-d9edf9c90d31	ASSIGNED	2026-12-04 19:47:01.000165+00	2026-12-04 19:47:01.000165+00	2026-12-04 19:01:14.031165+00	SD-SS6V-DJ93	146 Havelock Road, Colombo 05	167 Union Place, Colombo 02	Sunil Silva	SMALL	4.62	CREATED	\N
abb6dc2d-0364-4454-823e-35954344248e	12583c4f-1dea-410b-968e-dba57363420a	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	IN_PROGRESS	2026-12-04 19:49:01.000184+00	2026-12-04 19:49:01.000184+00	2026-12-04 20:49:01.001868+00	SD-NRET-732G	141 Parliament Road, Rajagiriya	270 Union Place, Colombo 02	Dulani Nawaz	MEDIUM	6.73	PICKED_UP	\N
09f0ce3d-8c69-4452-9a3c-2c3f2444a2ee	2e2a64a4-34c7-4d69-b59e-4c9b1a375f1a	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-06 07:42:00.000012+00	2026-11-06 07:42:00.000012+00	2026-11-07 05:10:00.002403+00	SD-VB2V-FUKL	51 Peradeniya Road, Kandy	196 Chatham Street, Colombo 01	Shehan Rahman	SMALL	1.22	DELIVERED	\N
ccc446e3-4836-4aee-a2a6-da837f7778c1	f7e2eae1-d845-4147-b605-d60e0359deb4	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 06:32:59.999735+00	2026-11-07 06:32:59.999735+00	2026-11-08 06:28:00.00185+00	SD-B96F-4RCN	105 Maradana Road, Colombo 10	160 Stanley Thilakaratne Mawatha, Nugegoda	Anjali Rajendran	SMALL	3.03	DELIVERED	\N
399515c7-529e-4dd5-88c9-518fc35946e7	558a0cff-1ea4-444c-9ba6-efd28f2020d5	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 08:22:00.000136+00	2026-11-07 08:22:00.000136+00	2026-11-08 04:45:00.001784+00	SD-UAZY-6C7B	180 Kollupitiya Road, Colombo 03	20 Main Street, Negombo	Supuni Liyanage	MEDIUM	5.01	DELIVERED	\N
b90fb113-5dc5-46d0-8104-c8763485d4af	54684923-63fd-4518-9216-8b6ee5520300	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-07 13:00:59.999785+00	2026-11-07 13:00:59.999785+00	2026-11-08 05:55:00.002015+00	SD-7C6V-ZRR4	225 High Level Road, Maharagama	157 Thimbirigasyaya Road, Colombo 05	Anjali Wijesinghe	LARGE	5.24	DELIVERED	\N
b5b0e39f-2893-44de-bf96-6053c62d5565	acc0e432-6a5e-4727-b42e-fb783aabb430	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-07 14:45:59.999859+00	2026-11-07 14:45:59.999859+00	2026-11-09 05:55:00.001847+00	SD-54ES-LGQC	92 Havelock Road, Colombo 05	327 Main Street, Colombo 11	Supuni Bandara	MEDIUM	9.81	DELIVERED	\N
029eb2fa-bb83-409e-bf84-8c075495ed7f	7887e618-009f-4d90-917a-3ae0e0b2d32a	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-08 13:32:59.999596+00	2026-11-08 13:32:59.999596+00	2026-11-09 06:03:00.001854+00	SD-QAXH-W6RY	229 Church Street, Galle Fort	324 Matara Road, Galle	Mohamed Wijesinghe	MEDIUM	4.98	DELIVERED	\N
92bdda50-b0b3-43ad-8d9e-459f12c472a4	fdbf07b4-f33b-4f8c-8337-43800f693681	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-09 13:02:59.999936+00	2026-11-09 13:02:59.999937+00	2026-11-10 05:17:00.00271+00	SD-9TYQ-K6D8	51 Peradeniya Road, Kandy	344 Main Street, Negombo	Lakshmi Fernando	SMALL	4.44	DELIVERED	\N
3c42c862-369e-4cb3-8245-fde7da78edb9	c856f4c0-c7b3-40ec-801c-aac7351f0cb5	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	FAILED	2026-11-10 05:41:59.999868+00	2026-11-10 05:41:59.999868+00	2026-11-10 12:14:00.002339+00	SD-ZGSY-5P2R	105 Maradana Road, Colombo 10	162 Galle Road, Dehiwala	Ravindu Peiris	LARGE	7.00	FAILED	Recipient refused the parcel
bb99ec20-39c0-4b9e-a84e-a4c8c3524530	6d931488-bd40-4bd4-a13b-09f1c66c3c54	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-10 07:28:59.999523+00	2026-11-10 07:28:59.999523+00	2026-11-11 06:05:00.002728+00	SD-L5NZ-S8JD	180 Kollupitiya Road, Colombo 03	221 Dalada Veediya, Kandy	Sajith Sivakumar	SMALL	4.52	DELIVERED	\N
18cdde49-317f-4e7f-9ebb-047857e86da1	5bd3e993-aa3c-433a-b959-17e6aead572d	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-10 14:38:00.000472+00	2026-11-10 14:38:00.000473+00	2026-11-11 07:41:00.002417+00	SD-7TFV-KTNK	225 High Level Road, Maharagama	340 Peradeniya Road, Kandy	Shehan Herath	SMALL	4.10	DELIVERED	\N
8223554f-69d0-4ef1-8c2c-abdb71691626	4f058be4-48fe-45e3-b7c7-65a9d4ab0ba3	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-11 10:25:59.999976+00	2026-11-11 10:25:59.999976+00	2026-11-12 08:04:00.002466+00	SD-JDC9-DXPD	92 Havelock Road, Colombo 05	73 Prince of Wales Avenue, Colombo 14	Pradeep Rathnayake	SMALL	4.53	DELIVERED	\N
7a5d03ea-68dc-41e2-be04-dc9027f16a61	4e73ae40-adf0-4cf4-a473-e0df4b71554e	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-11 10:09:59.999619+00	2026-11-11 10:09:59.999619+00	2026-11-12 06:58:00.002066+00	SD-KK8L-XJCM	229 Church Street, Galle Fort	287 Church Street, Galle Fort	Anjali Dissanayake	MEDIUM	3.81	DELIVERED	\N
e590780b-99e5-4ff4-906e-d2da296c4455	b7288798-922d-400f-8785-863224b6dc06	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-11 10:34:00.00014+00	2026-11-11 10:34:00.00014+00	2026-11-12 08:41:00.002699+00	SD-YSND-3SZJ	51 Peradeniya Road, Kandy	261 Prince of Wales Avenue, Colombo 14	Anjali Silva	SMALL	0.67	DELIVERED	\N
adbbef12-509a-4e63-927b-d031e0eedf72	222ae1d2-8879-4e19-8c8a-8920113d0bb8	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-11 12:49:59.999722+00	2026-11-11 12:49:59.999722+00	2026-11-12 06:55:00.002747+00	SD-7X3X-J92X	105 Maradana Road, Colombo 10	81 Maradana Road, Colombo 10	Sunil Amarasekara	LARGE	8.91	DELIVERED	\N
d660ffb0-eda5-4720-8c28-3b6b96f38ec5	24604bdc-edc9-4a00-8652-f57948eb5a09	57d3c307-9716-48fc-83ee-43235ed9b42c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-12 10:23:59.999884+00	2026-11-12 10:23:59.999884+00	2026-11-13 07:19:00.001648+00	SD-7MY4-LJXY	180 Kollupitiya Road, Colombo 03	3 Marine Drive, Colombo 06	Priya Wijesinghe	LARGE	6.07	DELIVERED	\N
50c8cb4f-90cb-4f0f-bca5-a2c1259ff7a6	eb55c95a-8aa9-4210-8476-743b3060e34a	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-12 14:37:59.999652+00	2026-11-12 14:37:59.999652+00	2026-11-13 05:13:00.001699+00	SD-ET3N-YYFV	225 High Level Road, Maharagama	331 Main Street, Negombo	Hiruni Mendis	SMALL	4.99	DELIVERED	\N
4769bba0-b3ea-45e4-85ca-a3d0b5e266dd	923db0e4-f6c2-471c-891b-0279bc0010e6	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 03:28:00.000258+00	2026-11-13 03:28:00.000258+00	2026-11-14 05:00:00.001196+00	SD-V2WF-Y3QA	92 Havelock Road, Colombo 05	187 York Street, Colombo 01	Tharindu Liyanage	EXTRA_LARGE	16.25	DELIVERED	\N
c8b272b1-861a-4b0a-af9a-b3d4f2a2a335	540f239b-673c-4f69-a3cb-25d7b64ef75d	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 03:47:59.999973+00	2026-11-13 03:47:59.999973+00	2026-11-14 07:39:00.001468+00	SD-THKF-DZKE	229 Church Street, Galle Fort	30 Church Street, Galle Fort	Kasun Liyanage	MEDIUM	2.64	DELIVERED	\N
f587eb74-0d39-4922-9c79-f13566e3f939	b7896fd5-c050-435c-8434-268e0037e8a3	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-13 07:42:00.000208+00	2026-11-13 07:42:00.000208+00	2026-11-14 08:18:00.002048+00	SD-3REZ-RAST	51 Peradeniya Road, Kandy	265 Galle Road, Colombo 04	Malith Cooray	EXTRA_LARGE	26.29	DELIVERED	\N
3379b479-40b6-49ac-b22e-b54ba93e1013	619ad0ef-1803-40e8-b9bd-0491ec5b1f5f	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-13 13:20:00.000255+00	2026-11-13 13:20:00.000256+00	2026-11-14 05:54:00.002571+00	SD-NKW3-GVXQ	105 Maradana Road, Colombo 10	223 Main Street, Negombo	Chathura Rajapaksa	MEDIUM	3.36	DELIVERED	\N
0c4bfc71-46d6-4d71-b1c4-799ce364eea4	57ecf3bc-5c5a-4208-ac1f-894de14febc4	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-14 05:07:00.000103+00	2026-11-14 05:07:00.000104+00	2026-11-14 11:38:00.001534+00	SD-R4FZ-KQ8D	180 Kollupitiya Road, Colombo 03	201 Main Street, Negombo	Nipuni Samarasinghe	MEDIUM	3.25	DELIVERED	\N
04351e36-f6e5-423a-986c-c15cbdcbbfaf	3172ec24-ba8a-4f4a-8119-eb19c738f139	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-14 09:33:59.999772+00	2026-11-14 09:33:59.999772+00	2026-11-15 04:23:00.001928+00	SD-7HJJ-J2YZ	225 High Level Road, Maharagama	186 Hotel Road, Mount Lavinia	Anjali Liyanage	MEDIUM	2.80	DELIVERED	\N
45259d9d-be44-4c51-afc9-e013484d91e7	f49fc728-b1c3-4162-8a1d-ecc3436bbfd9	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-14 10:22:59.99964+00	2026-11-14 10:22:59.99964+00	2026-11-15 07:23:00.002333+00	SD-YTL4-558R	92 Havelock Road, Colombo 05	214 Church Street, Galle Fort	Sahan Ratnayake	MEDIUM	4.01	DELIVERED	\N
b12ff5bd-4ae8-48d8-b62f-bf46f1bf77c4	4110c64f-057e-4cdd-9da1-17d08cbc8ef8	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-15 04:45:00.000416+00	2026-11-15 04:45:00.000416+00	2026-11-16 05:49:00.002417+00	SD-MPJT-B7Y9	229 Church Street, Galle Fort	338 Peradeniya Road, Kandy	Nipuni Rajendran	LARGE	13.34	DELIVERED	\N
36dd65d9-2ed0-4f8a-bb9d-c8787d3497e2	4932d393-ba51-4446-a222-97ac1fefb255	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-15 06:16:00.000352+00	2026-11-15 06:16:00.000352+00	2026-11-16 06:45:00.00189+00	SD-N4BC-YL6S	51 Peradeniya Road, Kandy	142 Pita Kotte Road, Kotte	Dulani Sivakumar	MEDIUM	9.42	DELIVERED	\N
9dacd0b5-4356-48b4-9c8e-0e684e6bf7e4	325c130e-f5d6-4ed5-97b0-da1c9116fbf3	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-15 08:15:00.000374+00	2026-11-15 08:15:00.000374+00	2026-11-16 06:13:00.001785+00	SD-D82L-ZMJF	105 Maradana Road, Colombo 10	289 Stanley Thilakaratne Mawatha, Nugegoda	Kavindi Mendis	EXTRA_LARGE	24.83	DELIVERED	\N
82af069a-8c61-4833-9297-bb2df05ab475	06d2bfec-5ae2-44e2-b7b7-4788022b48d0	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-15 10:05:59.999862+00	2026-11-15 10:05:59.999862+00	2026-11-16 04:37:00.002425+00	SD-GSDQ-ZAN2	180 Kollupitiya Road, Colombo 03	328 Prince of Wales Avenue, Colombo 14	Sunil Mendis	SMALL	3.04	DELIVERED	\N
2ec82981-5e08-47e8-9a47-4068bfce1ecd	0b94dba3-decb-4b78-9495-c27b642798b7	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-15 12:55:59.99961+00	2026-11-15 12:55:59.999611+00	2026-11-16 04:32:00.001896+00	SD-J9V9-2XDD	225 High Level Road, Maharagama	119 Marine Drive, Colombo 06	Ishara Fernando	MEDIUM	4.49	DELIVERED	\N
d709d6e1-c3e5-40f9-b5ad-4b2c118c2061	fd83513f-4b16-4ce3-8669-d135cb18ae12	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-16 08:57:00.000138+00	2026-11-16 08:57:00.000138+00	2026-11-17 05:56:00.002679+00	SD-Q77F-WL6F	92 Havelock Road, Colombo 05	43 Old Kesbewa Road, Nugegoda	Dinuka Jayawardena	LARGE	11.83	DELIVERED	\N
9daf098b-c2eb-4749-8208-ae7a8e21236c	867a0a24-b757-4d8a-9c51-1a739dc168d7	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-16 11:35:59.999834+00	2026-11-16 11:35:59.999834+00	2026-11-17 05:15:00.002224+00	SD-WL65-F6LF	229 Church Street, Galle Fort	157 De Saram Road, Mount Lavinia	Anjali Nawaz	SMALL	1.63	DELIVERED	\N
6f7b9dae-e41d-4d50-88b8-75ca8c887eb4	04d6853c-327a-4daa-a4d5-79533959af7f	1718fe71-dd77-470d-af64-f40b2ed5a013	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-17 12:34:00.00039+00	2026-11-17 12:34:00.00039+00	2026-11-18 05:49:00.001669+00	SD-VT4E-SP3M	51 Peradeniya Road, Kandy	339 Flower Road, Colombo 07	Dilani Dissanayake	LARGE	9.19	DELIVERED	\N
aac5eca7-72ea-4a4f-a5ff-dea8558d79e3	3a9d1510-a7f0-4d87-8667-531382b54d92	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-17 13:31:59.999974+00	2026-11-17 13:31:59.999974+00	2026-11-18 08:00:00.001697+00	SD-RRYE-G4WB	105 Maradana Road, Colombo 10	160 Ward Place, Colombo 07	Priya Dissanayake	LARGE	16.62	DELIVERED	\N
83c5c612-ff99-48c6-b91c-d5587c4d51a3	41f060e9-1c4a-4055-a7e8-4dda87e5b1bc	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-18 08:41:00.00041+00	2026-11-18 08:41:00.00041+00	2026-11-19 04:52:00.003181+00	SD-PZDM-WF2G	180 Kollupitiya Road, Colombo 03	161 Peradeniya Road, Kandy	Supuni Sivakumar	SMALL	2.05	DELIVERED	\N
8be38573-7c82-4c2d-838d-c8afb2859e61	ace57b20-19fd-4a80-865b-461369cf0e5c	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-18 08:44:00.000056+00	2026-11-18 08:44:00.000056+00	2026-11-19 04:46:00.002461+00	SD-3JX3-CLKJ	225 High Level Road, Maharagama	36 Prince of Wales Avenue, Colombo 14	Dilani Rajendran	SMALL	1.34	DELIVERED	\N
dfd80c23-2a55-40d5-b283-2269bd4da77c	47c59aea-00f7-4143-8974-de1b8fff6e46	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-18 13:10:59.999993+00	2026-11-18 13:10:59.999994+00	2026-11-19 06:20:00.002259+00	SD-RLVK-XUB8	92 Havelock Road, Colombo 05	240 Parliament Road, Rajagiriya	Mohamed Herath	SMALL	4.30	DELIVERED	\N
b5ba308c-f3d8-4a4e-bbd0-5906594df763	cc894424-99fd-47a2-920d-e698bf49f29b	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-19 08:08:59.999986+00	2026-11-19 08:08:59.999986+00	2026-11-20 08:33:00.002234+00	SD-77A6-AZW9	229 Church Street, Galle Fort	266 Ramakrishna Road, Colombo 06	Hashini Samarasinghe	SMALL	1.49	FAILED	Recipient not available after two attempts
669473af-c700-41ff-a7cf-af3b5acbe97d	42c3cb99-6c42-4cae-8d7d-d60cad6cabfc	57d3c307-9716-48fc-83ee-43235ed9b42c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-19 12:54:59.999868+00	2026-11-19 12:54:59.999868+00	2026-11-20 06:36:00.002384+00	SD-2VZF-3C4S	51 Peradeniya Road, Kandy	258 Duplication Road, Colombo 03	Ruwan Jayasinghe	SMALL	1.21	DELIVERED	\N
f2dbf823-fc77-4b5c-8593-da22f0cceadb	40eec99a-1d00-44db-816a-7646cddf298f	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	FAILED	2026-11-20 05:08:59.999985+00	2026-11-20 05:08:59.999985+00	2026-11-21 04:57:00.002085+00	SD-B7XE-CPGH	105 Maradana Road, Colombo 10	110 Hotel Road, Mount Lavinia	Nipuni Rajapaksa	LARGE	16.74	FAILED	Recipient refused the parcel
59da14c4-7651-4bd4-bf97-2b61f758b60a	46278c01-f043-4461-8cf6-584c30329d8a	d6674062-82d0-4c97-8125-0e2f5524d126	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-20 07:55:00.000387+00	2026-11-20 07:55:00.000387+00	2026-11-21 05:54:00.00551+00	SD-HY7B-4BSU	180 Kollupitiya Road, Colombo 03	30 High Level Road, Maharagama	Lakshmi Senanayake	LARGE	15.60	DELIVERED	\N
dcbab91e-f2cb-4cdc-a079-b291b0dfd6dc	bd110169-af60-4c8f-8ef5-945e75e6a96f	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-20 10:59:00.000157+00	2026-11-20 10:59:00.000157+00	2026-11-21 03:31:00.001635+00	SD-HF32-TB6X	225 High Level Road, Maharagama	278 De Saram Road, Mount Lavinia	Sajith Jayasinghe	LARGE	13.84	DELIVERED	\N
759daaf5-eb7a-45d2-9143-13611b31ab1e	07950fb1-1bc8-4f46-aa19-9a44b9e7974b	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-20 11:28:00.000123+00	2026-11-20 11:28:00.000123+00	2026-11-21 05:47:00.002424+00	SD-7WWA-5ASJ	92 Havelock Road, Colombo 05	25 Dalada Veediya, Kandy	Thisaru Silva	SMALL	0.30	DELIVERED	\N
ee42e1b9-f38d-459b-9e51-578b76748349	d671bf9f-6912-44d1-b317-f5b3ceec34bf	57d3c307-9716-48fc-83ee-43235ed9b42c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-21 07:07:59.999554+00	2026-11-21 07:07:59.999554+00	2026-11-22 07:00:00.002471+00	SD-J9J4-PQ5J	229 Church Street, Galle Fort	12 Nawala Road, Rajagiriya	Mohamed Abeysekera	LARGE	6.40	DELIVERED	\N
ebb956a6-a4ef-4878-b6c1-2bdd31c8146b	c8abdc43-bdc9-4b10-b3df-555acf03d393	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-21 09:51:00.000322+00	2026-11-21 09:51:00.000322+00	2026-11-22 07:11:00.002748+00	SD-Z3ZW-DQ7H	51 Peradeniya Road, Kandy	128 Galle Road, Dehiwala	Malith Silva	MEDIUM	8.46	DELIVERED	\N
5e7b79b4-a9f3-4343-88ca-f82dacfe0d2e	a1dd675d-f854-4d9a-87c2-b3a7cdc1ba6b	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 04:54:00.000068+00	2026-11-22 04:54:00.000068+00	2026-11-23 06:50:00.002249+00	SD-PCYM-FUCD	105 Maradana Road, Colombo 10	13 Hill Street, Dehiwala	Pradeep Silva	MEDIUM	7.31	DELIVERED	\N
c805df08-994a-4b56-9737-52a524734bf2	5d251682-4a19-429c-8ddb-09cb8d8e7a59	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 11:33:00.000366+00	2026-11-22 11:33:00.000366+00	2026-11-23 06:23:00.002141+00	SD-FD8A-PLBQ	180 Kollupitiya Road, Colombo 03	42 Galle Road, Colombo 04	Senuri Rajapaksa	MEDIUM	8.86	DELIVERED	\N
532dcdb7-e9e9-475e-8f8c-f1a9fd8e052b	07cab514-3739-4b1c-92ca-05c45f32cb40	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-22 11:44:00.000465+00	2026-11-22 11:44:00.000465+00	2026-11-23 04:06:00.001788+00	SD-Z729-5RTY	225 High Level Road, Maharagama	47 De Saram Road, Mount Lavinia	Yasiru Senanayake	SMALL	0.30	DELIVERED	\N
f44530d5-1a2d-4c3c-b2a9-9d1fc1350486	a0567a71-3595-4d30-ad7d-27dc91540c70	4051f26c-7ab6-499e-a175-ef1106ada4af	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-22 13:40:00.000222+00	2026-11-22 13:40:00.000222+00	2026-11-23 04:19:00.00211+00	SD-WKNS-Z2KU	92 Havelock Road, Colombo 05	288 Lewis Place, Negombo	Kamal Dissanayake	SMALL	3.46	DELIVERED	\N
6e273203-cd8f-4739-9be6-434d8d44dbbd	c0550ec0-9b18-45c1-b0ea-81b32be73a6f	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-22 13:50:00.000248+00	2026-11-22 13:50:00.000249+00	2026-11-23 05:03:00.002608+00	SD-DLGR-R3BZ	229 Church Street, Galle Fort	62 Main Street, Colombo 11	Kamal Liyanage	SMALL	4.79	DELIVERED	\N
7c4c09fa-3756-4860-b9a3-c0682bc5f904	329fb574-c8df-42cb-b84d-2babc519836c	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-23 13:17:00.00014+00	2026-11-23 13:17:00.00014+00	2026-11-24 08:20:00.002946+00	SD-L3EE-E4BA	51 Peradeniya Road, Kandy	22 Colombo Road, Negombo	Tharindu Amarasekara	MEDIUM	6.90	DELIVERED	\N
1b6fe37c-ec6d-4786-b8ed-1fb4fd4f9dff	cad5c05a-7240-44ca-9fb8-9c0a9a16468d	ebef6554-ef96-4214-85e8-940cdd774d74	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-24 03:31:59.999523+00	2026-11-24 03:31:59.999523+00	2026-11-25 03:57:00.00233+00	SD-PWYZ-RTRP	105 Maradana Road, Colombo 10	196 Hill Street, Dehiwala	Dinuka Perera	SMALL	3.82	DELIVERED	\N
3e1109a9-b441-475d-bddd-1d3b688fdf7e	482ab31e-d5f1-432c-a6c7-c84318cdc086	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-24 08:29:59.999965+00	2026-11-24 08:29:59.999965+00	2026-11-25 04:51:00.002769+00	SD-2UYV-NL6A	180 Kollupitiya Road, Colombo 03	214 Pita Kotte Road, Kotte	Mohamed Jayawardena	LARGE	7.78	DELIVERED	\N
d305f905-8edf-4309-8a58-fd2df54c3e23	5433b979-692e-4ede-9e19-17a34d8e1a7f	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-24 11:42:00.000274+00	2026-11-24 11:42:00.000274+00	2026-11-25 06:38:00.002199+00	SD-QNVB-76PC	225 High Level Road, Maharagama	63 Ramakrishna Road, Colombo 06	Kasun Amarasekara	LARGE	16.05	DELIVERED	\N
4e12f132-84bd-498f-93f7-cfa0de4bbf7f	256457a8-497c-440c-9594-e940bad68204	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-26 03:38:59.9995+00	2026-11-26 03:38:59.9995+00	2026-11-27 06:51:00.00174+00	SD-K7BL-XWFD	92 Havelock Road, Colombo 05	71 High Level Road, Maharagama	Kavindi Rajendran	SMALL	4.11	DELIVERED	\N
5fba422a-196a-4df6-bd32-d682c80894ff	a4ea0208-4492-4741-8369-930ae37e387c	1718fe71-dd77-470d-af64-f40b2ed5a013	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-27 08:56:00.000059+00	2026-11-27 08:56:00.000059+00	2026-11-28 06:33:00.002227+00	SD-CPA5-6UP8	229 Church Street, Galle Fort	295 Havelock Road, Colombo 05	Kumar Dissanayake	LARGE	19.36	DELIVERED	\N
0d78bb50-fbf6-4ba3-970f-237c250c0cd6	7a85a978-dc40-49ae-83ed-50a79985da61	4051f26c-7ab6-499e-a175-ef1106ada4af	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-28 06:26:00.000304+00	2026-11-28 06:26:00.000304+00	2026-11-29 07:20:00.001799+00	SD-CP9Q-QALJ	51 Peradeniya Road, Kandy	176 Old Kesbewa Road, Nugegoda	Senuri Silva	MEDIUM	8.81	DELIVERED	\N
30a984af-19a5-46d7-823b-663a37f97b24	7f419491-1c68-472e-b1a5-3ff63c8c0863	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-28 12:48:00.00008+00	2026-11-28 12:48:00.00008+00	2026-11-29 06:01:00.003186+00	SD-USPA-VW8U	105 Maradana Road, Colombo 10	256 High Level Road, Maharagama	Sahan Bandara	MEDIUM	3.24	DELIVERED	\N
d8794602-7f93-4436-886d-f8ccc125c27d	482a20a2-958b-48b8-8409-29c69e1773c8	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-28 12:32:00.000098+00	2026-11-28 12:32:00.000098+00	2026-11-29 07:05:00.002854+00	SD-QVQD-ZXMG	180 Kollupitiya Road, Colombo 03	303 Flower Road, Colombo 07	Sahan Silva	EXTRA_LARGE	33.69	DELIVERED	\N
a52fcb3f-cded-438d-9d50-42d055aa1c2e	ee4339a6-78d2-4a4a-a32a-50576c90d7d2	1718fe71-dd77-470d-af64-f40b2ed5a013	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-29 03:14:00.000234+00	2026-11-29 03:14:00.000234+00	2026-11-30 06:46:00.002345+00	SD-3JXC-6YSF	225 High Level Road, Maharagama	85 High Level Road, Maharagama	Malith Dissanayake	MEDIUM	2.64	DELIVERED	\N
76c66bd9-6ea9-4032-bfb3-6341fd97b03d	0ff0fed8-acbc-4616-9cb8-d04fa3532ff3	d6674062-82d0-4c97-8125-0e2f5524d126	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-29 08:26:59.999886+00	2026-11-29 08:26:59.999886+00	2026-11-30 07:28:00.002106+00	SD-3VRU-GXWG	92 Havelock Road, Colombo 05	193 Main Street, Colombo 11	Dimuth Jayawardena	MEDIUM	3.09	DELIVERED	\N
cd2ac775-96e8-4e3a-a844-f78f9835cf77	fa086b5b-bc00-4a36-931e-9f5f4f73679f	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-11-29 12:08:59.999574+00	2026-11-29 12:08:59.999574+00	2026-11-30 03:38:00.001804+00	SD-7QNC-5JGM	229 Church Street, Galle Fort	128 Colombo Road, Negombo	Ayesha Cooray	MEDIUM	6.11	DELIVERED	\N
cff39a82-0a60-4ac8-9c1a-6be747edb281	f0937954-59c7-48af-a00c-ab16896b4971	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-11-30 03:29:59.999772+00	2026-11-30 03:29:59.999772+00	2026-12-01 08:45:00.002088+00	SD-QYPK-Q4X6	51 Peradeniya Road, Kandy	27 Old Kesbewa Road, Nugegoda	Anjali Bandara	SMALL	3.18	FAILED	Address could not be found
26da0029-30e3-437d-a472-74ed0cb16fdb	43d329ee-33c3-4841-a29c-043751582f01	d6674062-82d0-4c97-8125-0e2f5524d126	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-30 04:35:59.999817+00	2026-11-30 04:35:59.999817+00	2026-12-01 07:34:00.001924+00	SD-HBXM-2F78	105 Maradana Road, Colombo 10	300 York Street, Colombo 01	Chamari Rajapaksa	SMALL	3.24	DELIVERED	\N
410a6809-26f3-4ccc-a2ca-b07061f47bbf	0c865547-2d6a-415a-8032-54a706917458	57d3c307-9716-48fc-83ee-43235ed9b42c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-11-30 06:28:00.000441+00	2026-11-30 06:28:00.000441+00	2026-12-01 05:19:00.001935+00	SD-C9KH-JUJB	180 Kollupitiya Road, Colombo 03	26 Station Road, Nugegoda	Sahan Senanayake	LARGE	19.30	DELIVERED	\N
3da942d0-2670-4c04-9e73-7ca3a571893b	7956d548-3b90-4a40-9e41-28f754376e3a	ebef6554-ef96-4214-85e8-940cdd774d74	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-30 07:33:59.999587+00	2026-11-30 07:33:59.999587+00	2026-12-01 08:25:00.002022+00	SD-ZHTU-TPYX	225 High Level Road, Maharagama	43 Dalada Veediya, Kandy	Pradeep Abeysekera	MEDIUM	3.85	DELIVERED	\N
9029684a-4439-4109-9eba-e0ad7b2dcd2c	2c588129-e9f4-4a95-b0ed-6e737281f50e	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-11-30 09:16:59.999594+00	2026-11-30 09:16:59.999594+00	2026-12-01 06:20:00.002019+00	SD-8CCQ-4NTP	92 Havelock Road, Colombo 05	219 Havelock Road, Colombo 05	Isuru Rajendran	MEDIUM	7.18	DELIVERED	\N
1569b88a-7067-4004-bf8e-d8706c0b6366	4f996435-55ee-490a-a127-77d454691230	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-01 04:16:00.000079+00	2026-12-01 04:16:00.000079+00	2026-12-01 13:41:00.002003+00	SD-3G2T-HJWM	229 Church Street, Galle Fort	216 Parliament Road, Rajagiriya	Dilani Fernando	MEDIUM	3.79	DELIVERED	\N
a2e08f46-7cf5-4952-abbe-6d79d9816b2a	341866dd-ee54-45cd-90a7-4030b0578729	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1f336c0d-45b5-4840-829a-9ae56fdd810b	FAILED	2026-12-01 10:38:59.999791+00	2026-12-01 10:38:59.999791+00	2026-12-02 05:39:00.002205+00	SD-WFTG-SK8K	51 Peradeniya Road, Kandy	178 Wakwella Road, Galle	Nipuni Wickramasinghe	LARGE	5.91	FAILED	Recipient not available after two attempts
07d5971d-c6af-412c-a53c-dbcda0024813	4d946f6a-ede4-49f1-a266-c8701adfc9ff	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	COMPLETED	2026-12-02 04:35:00.000367+00	2026-12-02 04:35:00.000367+00	2026-12-03 07:38:00.002192+00	SD-PW6E-BJAL	105 Maradana Road, Colombo 10	224 Havelock Road, Colombo 05	Sanduni Rajendran	MEDIUM	3.85	DELIVERED	\N
03d6f586-5591-41e7-9cbb-8ac97bbb69ec	b960402e-ffbc-46fd-b3d0-90d8454d8bc8	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	FAILED	2026-12-02 11:57:59.999835+00	2026-12-02 11:57:59.999835+00	2026-12-03 07:01:00.001244+00	SD-3SLA-PA4C	180 Kollupitiya Road, Colombo 03	275 Galle Road, Dehiwala	Sachini Rathnayake	SMALL	2.17	FAILED	Recipient refused the parcel
4276f1cd-a762-4cdc-a021-a2c8c34c82c4	5d382944-490c-4381-ad33-a43a671179c2	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-03 07:44:00.000437+00	2026-12-03 07:44:00.000437+00	2026-12-04 05:05:00.002387+00	SD-B77X-VVP6	225 High Level Road, Maharagama	223 William Gopallawa Mawatha, Kandy	Dinuka Senanayake	SMALL	0.30	DELIVERED	\N
5e75aa1c-a86d-47e4-b971-db0106fbe822	9f67acdb-6773-4c96-b8ea-f0c9b4980dc5	acc83374-c809-4c84-968c-d576aaf5482e	1f336c0d-45b5-4840-829a-9ae56fdd810b	COMPLETED	2026-12-03 09:25:00.000243+00	2026-12-03 09:25:00.000243+00	2026-12-04 06:50:00.002343+00	SD-D3VC-5FR4	92 Havelock Road, Colombo 05	109 High Level Road, Maharagama	Priya Rathnayake	LARGE	15.13	DELIVERED	\N
159f0f3e-1f1f-4fbb-a4ca-248aac4e6e4b	89434ed7-e313-4463-b8c7-a51062124a40	0c36b7fa-4c08-44fb-845d-5aed235b135c	22903fbf-0a03-40e2-935d-d9edf9c90d31	COMPLETED	2026-12-03 10:38:00.000304+00	2026-12-03 10:38:00.000304+00	2026-12-04 06:33:00.001512+00	SD-6XXZ-K6C4	229 Church Street, Galle Fort	252 Lewis Place, Negombo	Nadeesha Cooray	SMALL	1.40	DELIVERED	\N
23306418-fb45-4c12-97cb-205686ee3b36	a10dcfd0-10a6-4ea4-a15f-0ed601a426b0	ebef6554-ef96-4214-85e8-940cdd774d74	1f336c0d-45b5-4840-829a-9ae56fdd810b	IN_PROGRESS	2026-12-04 06:32:59.999742+00	2026-12-04 06:32:59.999742+00	2026-12-04 09:25:00.001636+00	SD-RYF2-LYET	51 Peradeniya Road, Kandy	314 Galle Road, Colombo 04	Lahiru Perera	MEDIUM	6.51	IN_TRANSIT	\N
81e2353b-0d0b-43d3-96ab-b22204d62c8f	2ed241bc-2ed5-45e1-ad7f-ef24de423456	acc83374-c809-4c84-968c-d576aaf5482e	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 06:47:00.000281+00	2026-12-04 06:47:00.000281+00	2026-12-04 10:09:00.001549+00	SD-4USL-WC39	105 Maradana Road, Colombo 10	18 High Level Road, Maharagama	Priya Samarasinghe	LARGE	18.96	IN_TRANSIT	\N
ab4d41f5-844a-467d-848f-2b8824ee709e	e388c7f2-a8d4-4c44-b287-7ed291bf81e5	0c36b7fa-4c08-44fb-845d-5aed235b135c	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 09:44:00.000119+00	2026-12-04 09:44:00.000119+00	2026-12-04 13:21:00.001233+00	SD-T9CC-Z9ZH	180 Kollupitiya Road, Colombo 03	192 Pita Kotte Road, Kotte	Ruwan Rathnayake	MEDIUM	3.33	IN_TRANSIT	\N
d5e0ce88-c289-40f8-b309-033ef91a0d66	daff4876-27bb-4637-80ab-476de63b2d2d	ebef6554-ef96-4214-85e8-940cdd774d74	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 17:57:00.999847+00	2026-12-04 17:57:00.999848+00	2026-12-04 20:04:01.001959+00	SD-KU4F-B2ZD	225 High Level Road, Maharagama	7 Old Kesbewa Road, Nugegoda	Kumar Fonseka	EXTRA_LARGE	27.78	PICKED_UP	\N
24c9f9b1-f8f4-4e65-a283-fda2b8962b5e	4bf9404e-77cc-4010-8267-f57cb9a93b47	0c36b7fa-4c08-44fb-845d-5aed235b135c	1f336c0d-45b5-4840-829a-9ae56fdd810b	IN_PROGRESS	2026-12-04 18:03:00.999508+00	2026-12-04 18:03:00.999509+00	2026-12-04 20:32:01.002214+00	SD-SPBF-X8UX	92 Havelock Road, Colombo 05	208 Parliament Road, Rajagiriya	Kumar Gunasekara	LARGE	14.40	PICKED_UP	\N
4851c068-d70d-41a8-99c2-c5418aa27794	6cadee80-4ce2-4733-b508-d0ce7693cafa	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1f336c0d-45b5-4840-829a-9ae56fdd810b	IN_PROGRESS	2026-12-04 17:41:01.000266+00	2026-12-04 17:41:01.000266+00	2026-12-04 19:51:01.001869+00	SD-V8PN-V5MD	229 Church Street, Galle Fort	182 Stanley Thilakaratne Mawatha, Nugegoda	Chathura Herath	MEDIUM	3.49	PICKED_UP	\N
a7537d7f-a830-4acc-8e73-007d62cb4318	54a89927-02c7-43a4-847c-8d3c0bfebf93	4051f26c-7ab6-499e-a175-ef1106ada4af	22903fbf-0a03-40e2-935d-d9edf9c90d31	ASSIGNED	2026-12-04 20:12:01.000002+00	2026-12-04 20:12:01.000002+00	2026-12-04 18:15:15.550002+00	SD-M4YJ-3YV4	51 Peradeniya Road, Kandy	321 Pita Kotte Road, Kotte	Sanduni Karunaratne	SMALL	1.85	CREATED	\N
a3f8d023-4792-47bb-8e9b-215e0d315754	8800b206-f8ba-49e8-b617-807bfec25894	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	8abb9e26-3cf5-4f83-9fd5-e563b67d348d	IN_PROGRESS	2026-12-04 19:35:00.999642+00	2026-12-04 19:35:00.999643+00	2026-12-04 20:44:01.001984+00	SD-SUFM-S3DY	105 Maradana Road, Colombo 10	297 Galle Road, Dehiwala	Lahiru Jayasinghe	SMALL	0.59	PICKED_UP	\N
\.


--
-- Data for Name: couriers; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.couriers (id, user_id, status, created_at, updated_at) FROM stdin;
1718fe71-dd77-470d-af64-f40b2ed5a013	d17469cb-000e-4d3e-86e9-ae3db2f53c92	AVAILABLE	2026-08-19 07:51:00+00	\N
4051f26c-7ab6-499e-a175-ef1106ada4af	cfc42ef9-3161-4833-be70-aacde4852e60	AVAILABLE	2026-08-26 02:37:00+00	\N
d6674062-82d0-4c97-8125-0e2f5524d126	869ee96c-db25-4a26-81d6-9813eeca1fa9	AVAILABLE	2026-09-04 02:33:00+00	\N
0c36b7fa-4c08-44fb-845d-5aed235b135c	41d25631-1381-48b1-a48e-15fd5357f225	AVAILABLE	2026-08-18 11:05:00+00	\N
acc83374-c809-4c84-968c-d576aaf5482e	7422ce53-1539-4cc7-93a8-24197b73052d	AVAILABLE	2026-08-01 04:40:00+00	\N
cf2c75f1-c7f5-4c03-a00d-04834fb4c820	aab05234-96ab-4cf6-8c88-9ad430687b79	AVAILABLE	2026-08-20 12:47:00+00	\N
1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	5194a3e3-b1e9-48bd-97f5-fcd8aafd8190	AVAILABLE	2026-09-19 04:27:00+00	\N
ebef6554-ef96-4214-85e8-940cdd774d74	89e2169c-703d-45c9-8eeb-758b86c51432	AVAILABLE	2026-08-23 12:50:00+00	\N
57d3c307-9716-48fc-83ee-43235ed9b42c	9adb5022-ecfd-424d-ba28-30f6bcea3ac6	AVAILABLE	2026-08-11 10:35:00+00	\N
41fdfb21-9c32-4abe-b329-6e233073272e	7aeac292-c774-46f5-99a7-8e04abedb8c1	OFFLINE	2026-09-08 04:57:00+00	\N
\.


--
-- Data for Name: daily_stats; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.daily_stats (id, date, courier_id, assigned_count, completed_count, failed_count, created_at, updated_at) FROM stdin;
04f078a5-fcc0-481f-b999-206f8684dc89	2026-11-07	1718fe71-dd77-470d-af64-f40b2ed5a013	2	2	0	2026-11-07 08:22:00.000136+00	2026-11-08 06:38:00.003771+00
c939e7a7-5af3-472a-b377-7b07ab32084a	2026-11-26	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-26 04:47:59.999587+00	2026-11-26 09:49:00.002391+00
35381e73-f36f-4926-8d25-32cd5b5a69a3	2026-11-30	1718fe71-dd77-470d-af64-f40b2ed5a013	2	2	0	2026-11-30 10:07:59.999909+00	2026-12-01 06:16:00.001938+00
59c6322e-1d0e-4bb0-a6db-02a350142362	2026-11-07	4051f26c-7ab6-499e-a175-ef1106ada4af	2	2	0	2026-11-07 06:32:59.999735+00	2026-11-08 06:28:00.00185+00
c4d9b971-13e1-434c-a5bb-3803dc3b1e34	2026-12-04	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	0	0	2026-12-04 17:41:01.000266+00	2026-12-04 19:51:01.001869+00
49f3c2ae-4ab6-476d-82ff-a9729a987b6d	2026-11-14	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-14 10:22:59.99964+00	2026-11-15 07:23:00.002333+00
82f74c08-9137-4360-9125-5e2c7a8c2554	2026-11-11	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	0	1	2026-11-11 05:46:59.999846+00	2026-11-12 06:39:00.003164+00
7779ac82-a5c9-443a-bc96-da50f392536f	2026-12-04	57d3c307-9716-48fc-83ee-43235ed9b42c	1	0	0	2026-12-04 06:14:00.000445+00	2026-12-04 07:44:00.001994+00
ba69abb6-e3fa-4c4c-8420-943bfad3e0e2	2026-11-17	57d3c307-9716-48fc-83ee-43235ed9b42c	2	2	0	2026-11-17 08:32:59.999985+00	2026-11-18 06:20:00.00327+00
dd8f48b3-4dfc-4197-8060-9a829ada7888	2026-11-17	1718fe71-dd77-470d-af64-f40b2ed5a013	3	3	0	2026-11-17 13:31:59.999974+00	2026-11-18 08:00:00.001697+00
ded23cc5-de75-4435-be69-3f78067785cf	2026-11-21	ebef6554-ef96-4214-85e8-940cdd774d74	2	2	0	2026-11-21 13:23:59.999595+00	2026-11-22 07:25:00.003153+00
8fd956bc-9aa5-48dc-b7ad-44d254dfd411	2026-11-24	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-24 11:41:00.000006+00	2026-11-25 08:02:00.002348+00
cfe3ac2a-1842-49aa-85d2-7fd81b47b4ef	2026-11-18	d6674062-82d0-4c97-8125-0e2f5524d126	2	2	0	2026-11-18 11:59:00.000106+00	2026-11-19 06:17:00.002982+00
e66e9715-5691-440c-94ea-12eacd999188	2026-11-11	1718fe71-dd77-470d-af64-f40b2ed5a013	3	3	0	2026-11-11 12:49:59.999722+00	2026-11-12 08:41:00.002699+00
dd59cfde-5d59-404d-9108-8a098a405e45	2026-11-07	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-07 11:50:00.000001+00	2026-11-08 04:32:00.003633+00
772d9ae6-d8e8-46a9-b2a9-0d65dee3ca4f	2026-11-12	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-12 14:37:59.999652+00	2026-11-13 05:13:00.001699+00
11e03293-7dad-41cc-ae32-8918b816e2c3	2026-12-05	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	0	0	2026-12-04 19:35:00.999642+00	2026-12-04 20:44:01.001984+00
82ce66d2-94de-45d3-8d49-60e9afbe28cb	2026-11-10	d6674062-82d0-4c97-8125-0e2f5524d126	1	0	1	2026-11-10 13:28:59.999912+00	2026-11-11 05:10:00.003154+00
3c57aeb0-9ec5-40e4-af74-97688858c3f1	2026-11-08	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-08 04:48:00.000346+00	2026-11-09 05:57:00.003438+00
074a59cd-aaf5-41b5-aa14-53d97fcf5218	2026-11-13	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-13 13:22:59.999539+00	2026-11-14 07:20:00.002853+00
a7086043-abc6-4e55-9937-d399fe84d236	2026-11-24	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-24 06:47:59.999585+00	2026-11-25 08:12:00.002774+00
4aed7e85-b1ad-4514-8e67-55c22a7145b8	2026-11-30	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-30 04:35:59.999817+00	2026-12-01 07:34:00.001924+00
f9a3c64c-7db4-4700-a041-4e79d0889f7c	2026-11-17	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-17 10:57:00.000211+00	2026-11-18 07:56:00.002709+00
be311a00-d5bd-4966-9469-fbbeab774064	2026-11-06	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-06 07:41:59.99986+00	2026-11-07 08:01:00.00406+00
d0bf612a-5937-454a-a270-c4fbe2ce44ce	2026-11-25	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-25 06:42:59.999728+00	2026-11-26 06:38:00.002814+00
d2fa9b91-428f-4fc8-b661-15a1d31d528d	2026-11-22	acc83374-c809-4c84-968c-d576aaf5482e	3	3	0	2026-11-22 10:58:59.999955+00	2026-11-23 07:00:00.003105+00
14077ad2-b70a-4374-81ce-3d0b86d2c3d9	2026-11-15	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-15 07:39:59.999999+00	2026-11-16 05:46:00.002624+00
76a1aa88-a7d1-4a2f-bb01-5e876c5cdde6	2026-11-11	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-11 10:25:59.999976+00	2026-11-12 08:04:00.002466+00
e451d670-27db-4495-90d1-51ba18005b77	2026-11-16	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-16 08:57:00.000116+00	2026-11-17 05:06:00.002474+00
26b563f3-7fed-45a1-a043-37193bc23446	2026-11-10	acc83374-c809-4c84-968c-d576aaf5482e	2	1	1	2026-11-10 13:00:59.999873+00	2026-11-11 04:30:00.003014+00
0955d5b0-2513-4ddf-a58c-2cc8b06b7ffc	2026-11-06	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-06 05:19:00.000041+00	2026-11-07 06:53:00.004906+00
3e4b10e3-dff2-4123-ad5d-57a966b67de4	2026-11-17	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-17 03:08:59.999689+00	2026-11-18 07:38:00.002832+00
2bb6c0c7-4a69-462f-8d23-f115c9321e7a	2026-11-10	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-10 07:28:59.999523+00	2026-11-11 06:05:00.002728+00
597becf2-2265-41d9-910d-079ecd36e37e	2026-11-14	d6674062-82d0-4c97-8125-0e2f5524d126	2	2	0	2026-11-14 09:33:59.999772+00	2026-11-15 07:46:00.005774+00
6326d5ea-5667-4e6a-aa67-155efa118e69	2026-11-25	4051f26c-7ab6-499e-a175-ef1106ada4af	3	3	0	2026-11-25 13:26:59.99972+00	2026-11-27 07:18:00.002534+00
606bbb94-80f8-4c23-977b-98fd7b1e7b60	2026-12-03	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-12-03 03:30:00.000485+00	2026-12-04 06:52:00.002781+00
fb55b97d-bb3f-4236-94ce-100ad674f8cf	2026-11-07	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-07 08:05:00.000161+00	2026-11-08 04:06:00.003422+00
577455e1-c985-4422-8234-b956d7236623	2026-11-10	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-10 14:38:00.000472+00	2026-11-11 07:41:00.002417+00
afef4f27-74ec-4058-bda0-2692512a84ec	2026-11-25	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-25 06:48:59.999608+00	2026-11-26 05:25:00.002921+00
63332bfa-0ad1-407a-a986-bd5843dd69db	2026-12-03	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-12-03 03:40:59.999875+00	2026-12-04 06:21:00.002179+00
5ec8b5c5-d599-4d24-93fe-aa6774763528	2026-11-09	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-09 05:16:00.000212+00	2026-11-09 13:04:00.003946+00
71cf7c1f-e5bb-4f84-916a-453f33cf1c31	2026-11-21	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-21 07:30:59.999671+00	2026-11-22 05:58:00.002821+00
de947002-c38c-4dbc-afd6-22a67f4ae064	2026-11-26	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-26 03:38:59.9995+00	2026-11-27 06:51:00.00174+00
f6f618ed-97ac-419c-a560-bd0413b927d7	2026-12-05	57d3c307-9716-48fc-83ee-43235ed9b42c	2	0	0	2026-12-04 20:49:01.000465+00	2026-12-04 20:26:01.00174+00
29a09deb-7fd8-4296-bfe4-2605af7e19da	2026-11-09	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-09 04:27:59.999827+00	2026-11-10 03:41:00.003562+00
d0fa79db-362d-4ac2-8e57-34a6d79523a5	2026-11-14	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-14 05:07:00.000103+00	2026-11-14 11:38:00.001534+00
c6a81675-35e5-434e-98db-63a4b8a5573e	2026-11-29	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-29 03:14:00.000234+00	2026-11-30 06:46:00.002345+00
a4b610a4-bd0f-4dfa-8109-fcb5f6b251b0	2026-12-01	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-12-01 11:37:59.999715+00	2026-12-02 08:06:00.002796+00
990cd44c-b20a-4642-9ec0-296e47d8815f	2026-11-17	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-17 03:45:59.999711+00	2026-11-18 07:20:00.003513+00
6822d62d-6acd-45cc-8f74-7a743e14d06f	2026-11-19	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-19 12:54:59.999868+00	2026-11-20 06:36:00.002384+00
9f3225b2-3f34-4964-95ef-bba9929aff7b	2026-11-29	d6674062-82d0-4c97-8125-0e2f5524d126	2	2	0	2026-11-29 11:37:59.999787+00	2026-11-30 07:28:00.002106+00
6a5285dd-c77a-48c8-8f49-ad790621b119	2026-12-02	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-12-02 12:53:00.000208+00	2026-12-03 05:07:00.003032+00
f4f6ca97-3c7d-4bb9-a675-cc4dab3a9dc1	2026-11-22	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-22 11:44:00.000465+00	2026-11-23 04:06:00.001788+00
867cb571-fc69-47c4-91e8-2aae2916b1af	2026-11-27	0c36b7fa-4c08-44fb-845d-5aed235b135c	2	1	1	2026-11-27 13:42:00.000202+00	2026-11-28 08:17:00.002018+00
03ee0d12-6a75-4398-876f-6abab54f2d29	2026-11-13	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-13 07:25:59.999581+00	2026-11-14 06:06:00.002814+00
23e618ce-46bb-49ef-a038-2e2e60120ae3	2026-11-24	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-24 08:29:59.999965+00	2026-11-25 04:51:00.002769+00
69d441e9-2dc9-46a6-9a70-e12daec9b810	2026-11-23	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-23 13:17:00.00014+00	2026-11-24 08:20:00.002946+00
85758d16-7251-46b1-9d80-e960b386c657	2026-11-12	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-12 10:23:59.999884+00	2026-11-13 07:19:00.001648+00
02693615-cff3-4178-ba2a-ebe9106cc4ce	2026-12-02	1718fe71-dd77-470d-af64-f40b2ed5a013	1	0	1	2026-12-02 08:51:59.999766+00	2026-12-03 07:53:00.002501+00
4cf01981-a07d-4877-828d-e36e403f7834	2026-12-01	4051f26c-7ab6-499e-a175-ef1106ada4af	2	2	0	2026-12-01 15:17:59.999686+00	2026-12-03 06:07:00.006048+00
86e941cf-14cd-40df-a65f-11017a2ba3a9	2026-12-03	0c36b7fa-4c08-44fb-845d-5aed235b135c	2	2	0	2026-12-03 10:38:00.000304+00	2026-12-04 06:33:00.001512+00
6f326e8a-09cf-4dca-a066-d8298958bef3	2026-11-12	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-12 05:31:59.999879+00	2026-11-13 04:21:00.003261+00
334279fb-8a76-44e6-94f3-2b87be401117	2026-12-01	57d3c307-9716-48fc-83ee-43235ed9b42c	2	1	1	2026-12-01 07:03:59.999743+00	2026-12-02 08:39:00.001777+00
6c576245-8e96-4e5d-aadb-a5865281068d	2026-11-21	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-21 07:07:59.999554+00	2026-11-22 07:00:00.002471+00
78e69129-82ec-4b5f-a94b-34fe96a5cd3f	2026-11-24	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-24 05:01:59.999575+00	2026-11-24 12:11:00.002441+00
14bbd96b-d7ee-4903-aca0-8e567f623446	2026-11-12	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	2	2	0	2026-11-12 05:49:59.999632+00	2026-11-13 06:51:00.003785+00
65882449-da2c-4e03-a387-09a1d60e2370	2026-11-18	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-18 10:59:00.000306+00	2026-11-19 08:07:00.003487+00
4ad49bd4-0198-4ea2-a4e2-0ea55a0e06f0	2026-12-02	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-12-02 05:33:59.999884+00	2026-12-03 04:29:00.002771+00
6408a4ab-f695-417f-b562-0aca08eee81e	2026-11-16	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-16 13:26:59.999787+00	2026-11-17 06:33:00.002708+00
76bc331e-eb71-458d-97a2-87f9b5cab8d7	2026-11-24	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-24 09:52:00.000227+00	2026-11-25 06:52:00.002226+00
7c227626-a27c-4c48-ac5b-31205a3e2ad9	2026-11-27	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	2	2	0	2026-11-27 11:07:59.999719+00	2026-11-28 06:22:00.002525+00
3531b5a1-de98-47d8-917d-e217c2855330	2026-11-13	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-13 10:53:59.999763+00	2026-11-14 04:07:00.003243+00
2331d6a5-5dd4-425b-b367-5bf71e54b829	2026-11-23	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-23 04:56:59.999506+00	2026-11-24 07:06:00.002319+00
971da884-705c-4039-b536-962458a9c178	2026-11-29	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-29 08:43:00.000189+00	2026-11-30 05:36:00.002697+00
aaa1f7de-184d-467a-97d8-94857e0095b5	2026-11-15	4051f26c-7ab6-499e-a175-ef1106ada4af	2	2	0	2026-11-15 07:24:00.000221+00	2026-11-16 06:45:00.00189+00
df56108d-8cac-4742-8ade-503ed3cf4c26	2026-11-20	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-20 10:27:00.000377+00	2026-11-21 07:18:00.00269+00
3bcfdec1-220c-4ec3-97f8-779994c735ce	2026-11-24	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	2	2	0	2026-11-24 12:55:00.000491+00	2026-11-25 06:38:00.002199+00
35c9290d-c04c-4f82-8389-e9c92489d004	2026-11-16	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-16 11:35:59.999834+00	2026-11-17 05:15:00.002224+00
ee2dbe9f-f623-43bd-a34d-e086d2c7c464	2026-11-08	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-08 13:32:59.999596+00	2026-11-09 06:03:00.001854+00
743bce8c-3cc2-4186-9783-144b80fe42a9	2026-11-19	ebef6554-ef96-4214-85e8-940cdd774d74	2	0	2	2026-11-19 08:08:59.999986+00	2026-11-20 09:19:00.003146+00
c6aab379-a1d4-4fd3-81e6-dc97b5d39f8a	2026-11-06	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-06 07:15:59.999971+00	2026-11-07 04:55:00.004104+00
5202a0d8-9920-4bbe-97ac-0e7697ba46cc	2026-12-03	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-12-03 06:03:59.999621+00	2026-12-04 04:41:00.001578+00
37c00019-1ad0-44b1-b624-4416f859bbc8	2026-11-23	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-23 08:19:59.999548+00	2026-11-24 08:09:00.002551+00
d88f4e9c-04be-448b-85da-56530e8c5b35	2026-11-30	0c36b7fa-4c08-44fb-845d-5aed235b135c	2	1	1	2026-11-30 09:36:59.999508+00	2026-12-01 08:45:00.002088+00
e883cee3-72eb-4daa-8073-9b2813e9aefe	2026-11-28	4051f26c-7ab6-499e-a175-ef1106ada4af	2	2	0	2026-11-28 08:42:59.999544+00	2026-11-29 07:20:00.001799+00
89a33d57-cc86-4982-9199-0a33f1dca787	2026-11-06	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-06 07:42:00.000012+00	2026-11-07 05:10:00.002403+00
d6e9b4a4-9ddc-43ce-83b7-7bf8c159e035	2026-12-04	0c36b7fa-4c08-44fb-845d-5aed235b135c	4	0	0	2026-12-04 18:06:01.00021+00	2026-12-04 20:32:01.002214+00
b0189d3f-d98f-4ba3-917b-87252627a5b2	2026-11-13	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-13 03:28:00.000258+00	2026-11-14 05:00:00.001196+00
a4a28855-dc81-4fd2-91ee-18bca83712ec	2026-12-04	ebef6554-ef96-4214-85e8-940cdd774d74	3	0	0	2026-12-04 18:12:00.999711+00	2026-12-04 20:10:01.00229+00
69cc7092-fccc-4dcf-b7c1-1a0e661faf6b	2026-11-16	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-16 08:57:00.000138+00	2026-11-17 05:56:00.002679+00
c26d212b-ef70-4a0c-89f1-3e3fb725f6be	2026-11-23	57d3c307-9716-48fc-83ee-43235ed9b42c	2	2	0	2026-11-23 14:31:00.000304+00	2026-11-24 04:07:00.002511+00
e60af84e-9750-4a1e-b005-7bf06f922ade	2026-11-22	ebef6554-ef96-4214-85e8-940cdd774d74	2	2	0	2026-11-22 12:17:59.99954+00	2026-11-23 04:52:00.002887+00
68b795fe-03d5-445d-b0bc-19025cb5d324	2026-12-05	acc83374-c809-4c84-968c-d576aaf5482e	2	0	0	2026-12-04 20:32:00.999952+00	2026-12-04 19:01:14.031165+00
f0312a26-3afc-4c79-a49d-d839554fe67b	2026-11-21	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	2	2	0	2026-11-21 09:39:59.99982+00	2026-11-22 05:18:00.002728+00
e7c720ca-1d98-4745-a060-a3fb92277f13	2026-11-20	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-20 04:35:00.000184+00	2026-11-21 05:54:00.003286+00
e92f7f13-1de3-465a-97bf-6fe1f654ac2d	2026-11-16	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-16 07:49:00.000488+00	2026-11-17 05:20:00.003291+00
beca2a49-497b-4359-b571-218ab9f38bad	2026-12-05	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	0	0	2026-12-04 19:36:00.999988+00	2026-12-04 17:49:14.066989+00
b41d8411-7bc6-4c32-9d5a-9b7b0a57aeea	2026-12-02	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	3	3	0	2026-12-02 08:40:00.000041+00	2026-12-03 07:38:00.002192+00
a2eb5597-5c14-4b32-9de9-6509374bf7aa	2026-11-30	ebef6554-ef96-4214-85e8-940cdd774d74	2	1	1	2026-11-30 09:16:59.999575+00	2026-12-01 08:25:00.002022+00
d1115e1e-cd26-489d-a0f0-73d417b3dfa0	2026-11-20	d6674062-82d0-4c97-8125-0e2f5524d126	3	2	1	2026-11-20 10:59:00.000157+00	2026-11-21 05:54:00.00551+00
e8abb9b9-349c-4226-be14-a62d8c14bfbd	2026-11-13	ebef6554-ef96-4214-85e8-940cdd774d74	4	4	0	2026-11-13 13:20:00.000255+00	2026-11-14 08:18:00.002048+00
4f2e7e65-4fc7-4761-902e-bb40d92f059f	2026-11-08	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-08 13:06:59.999597+00	2026-11-09 05:29:00.002616+00
c2f80a9b-66dc-4679-bc74-6eb1caaf0a2a	2026-11-15	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-15 04:47:59.999668+00	2026-11-16 04:21:00.00357+00
9d711ae3-f316-4053-b139-37dc5fc3f1c1	2026-12-04	acc83374-c809-4c84-968c-d576aaf5482e	1	0	0	2026-12-04 06:47:00.000281+00	2026-12-04 10:09:00.001549+00
7ee6df87-ba5d-4167-801d-a508881d312a	2026-11-09	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-09 10:44:00.000202+00	2026-11-10 07:55:00.00424+00
7cd4a89f-b211-4f58-8816-6f4216d46f39	2026-11-28	d6674062-82d0-4c97-8125-0e2f5524d126	4	4	0	2026-11-28 12:48:00.00008+00	2026-11-29 06:59:00.002521+00
fd0d3132-0d2a-4904-ba7e-823bbe369dbd	2026-12-03	acc83374-c809-4c84-968c-d576aaf5482e	2	2	0	2026-12-03 09:25:00.000243+00	2026-12-04 06:50:00.002343+00
7c43a47c-4056-4181-bfc5-82589d51fe59	2026-11-27	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-27 06:25:00.000368+00	2026-11-28 05:24:00.002158+00
4db95f44-b1b9-4d47-b767-b1c5afdf11c6	2026-11-23	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-23 08:27:00.000345+00	2026-11-23 12:55:00.002555+00
815331a6-2469-45ba-a3ef-aef12a8fdb44	2026-11-18	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-18 13:13:59.999865+00	2026-11-19 06:01:00.003911+00
ae794ba9-6e36-4b4e-afa4-4f88db9b3254	2026-11-20	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-20 08:06:00.000414+00	2026-11-21 04:46:00.002816+00
db3f630d-b985-46b4-881a-95646d3e4f95	2026-11-18	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-18 08:41:00.00041+00	2026-11-19 04:52:00.003181+00
deccf7f4-2832-4dd7-b059-3b736a6a3c8d	2026-11-15	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-15 11:44:00.000367+00	2026-11-16 06:32:00.002285+00
23a4e32b-c8e1-483f-bf6b-d1d9c734cd1b	2026-11-08	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	1	1	0	2026-11-08 13:30:00.000019+00	2026-11-09 08:52:00.00388+00
9593cdb2-d55f-4e53-843d-72f8be40aaa7	2026-11-24	ebef6554-ef96-4214-85e8-940cdd774d74	3	3	0	2026-11-24 13:59:00.000381+00	2026-11-25 08:40:00.003561+00
4563d730-d5a3-4f3e-8229-c15512777859	2026-12-01	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-12-01 10:28:59.999623+00	2026-12-02 03:48:00.002271+00
af1abee4-b49c-4330-9db3-f5be734baf54	2026-11-15	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-15 12:55:59.99961+00	2026-11-16 04:32:00.001896+00
78ca6cbe-d4de-45a1-85a0-86efd6c27e34	2026-11-14	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-11-14 05:33:59.999712+00	2026-11-15 06:08:00.003156+00
bacef659-3de6-4bd4-9e1a-97607d505fab	2026-11-15	0c36b7fa-4c08-44fb-845d-5aed235b135c	2	2	0	2026-11-15 10:05:59.999862+00	2026-11-16 06:13:00.001785+00
6ddb3b8d-9de3-4df1-858e-21fbcde53a6f	2026-11-08	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-08 12:26:00.000203+00	2026-11-09 07:11:00.003591+00
fe4dc349-d2cd-41c6-ab19-2e202e93c744	2026-11-27	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-27 06:22:00.000004+00	2026-11-28 07:28:00.002064+00
0773dd01-a0c5-4980-bf71-58cd7530deb3	2026-11-28	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-28 12:32:00.000098+00	2026-11-29 07:05:00.002854+00
b9fb7b61-b24b-4d00-9f4e-c8e7203a9a06	2026-11-12	acc83374-c809-4c84-968c-d576aaf5482e	2	2	0	2026-11-12 08:52:59.999859+00	2026-11-13 07:05:00.002998+00
fe58866a-e007-4372-8c02-062b72634fde	2026-11-28	0c36b7fa-4c08-44fb-845d-5aed235b135c	2	2	0	2026-11-28 14:27:59.999857+00	2026-11-29 08:07:00.002479+00
f6fcc847-d4f8-49c8-a23a-22510633c1f4	2026-11-25	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-25 06:03:59.999732+00	2026-11-26 06:33:00.002916+00
c4f07bcf-8d35-460d-a022-bc5dc862f647	2026-11-09	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-09 13:02:59.999936+00	2026-11-10 05:17:00.00271+00
0998679f-6061-41e2-ae38-1906d7f78700	2026-11-20	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-20 11:28:00.000123+00	2026-11-21 05:47:00.002424+00
9da1ad19-f7f3-4ef5-ae0c-cc7733904b16	2026-11-14	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-14 05:32:00.000228+00	2026-11-15 06:21:00.003955+00
b5280919-63d4-4432-ac65-3103bc62d674	2026-12-05	d6674062-82d0-4c97-8125-0e2f5524d126	2	0	0	2026-12-04 19:27:01.000033+00	2026-12-04 20:17:01.001483+00
0007108e-a98c-4d33-b4b3-030941d215d5	2026-11-16	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-16 12:20:00.000067+00	2026-11-17 04:30:00.002883+00
9bdc45a0-6ea7-4f8a-afde-ea1c55c6d7d5	2026-12-01	acc83374-c809-4c84-968c-d576aaf5482e	1	1	0	2026-12-01 04:16:00.000079+00	2026-12-01 13:41:00.002003+00
0625b090-6e65-4304-ab7d-f73a56c96e00	2026-11-29	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-29 12:08:59.999574+00	2026-11-30 03:38:00.001804+00
5dc98670-37a9-47f5-af43-d9443a9c8567	2026-11-22	4051f26c-7ab6-499e-a175-ef1106ada4af	3	3	0	2026-11-22 13:50:00.000248+00	2026-11-23 06:23:00.002141+00
27882754-4197-47f0-b32d-4d50d49ba0a1	2026-11-21	acc83374-c809-4c84-968c-d576aaf5482e	2	2	0	2026-11-21 13:43:59.999636+00	2026-11-22 05:08:00.002912+00
5fd8ddf5-7e60-4ad7-9c2f-f5c220fd8d28	2026-12-01	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	4	3	1	2026-12-01 12:32:00.000326+00	2026-12-02 09:09:00.002683+00
bc05a7ac-c608-4c2a-a22b-36c9739e3e4e	2026-11-07	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-07 07:52:59.999875+00	2026-11-08 05:50:00.004287+00
3f68e7b3-d3e8-4d01-a29e-4561bf84fddb	2026-11-21	4051f26c-7ab6-499e-a175-ef1106ada4af	2	2	0	2026-11-21 09:51:00.000322+00	2026-11-22 07:12:00.002406+00
141c6d7e-8643-43f4-bcac-679cab8d656f	2026-12-03	1718fe71-dd77-470d-af64-f40b2ed5a013	1	0	1	2026-12-03 09:20:59.99971+00	2026-12-04 06:54:00.001995+00
d7891b42-1af6-4767-95f5-cf798c402f54	2026-11-25	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	2	1	1	2026-11-25 08:08:59.999886+00	2026-11-26 08:22:00.00226+00
f7d11718-51c3-45b4-b0d5-962d6188e596	2026-11-18	1718fe71-dd77-470d-af64-f40b2ed5a013	2	2	0	2026-11-18 11:20:59.999927+00	2026-11-19 08:55:00.003377+00
9a86c3b8-5e26-4820-b7aa-a93e16e3ee0f	2026-11-23	ebef6554-ef96-4214-85e8-940cdd774d74	1	0	1	2026-11-23 06:41:59.99999+00	2026-11-23 14:13:00.002621+00
6afbb0f0-9034-40b8-b6a1-50abf3cf15b2	2026-11-20	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-20 04:45:59.999882+00	2026-11-20 09:33:00.003056+00
53e9308e-820e-4277-921d-468827320f95	2026-11-10	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-10 04:55:59.999611+00	2026-11-10 11:19:00.004313+00
4a20f545-6c7f-494f-8edb-9c325f8623bb	2026-11-14	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-14 06:35:59.999612+00	2026-11-15 08:29:00.004187+00
aa1173a2-e0c6-4a2f-be83-a23c2374cf08	2026-11-22	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	1	1	0	2026-11-22 07:53:00.000322+00	2026-11-23 09:08:00.002863+00
d4d30623-4d79-473a-865d-85f74d838e0f	2026-11-27	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-27 10:45:59.999524+00	2026-11-28 07:31:00.002581+00
5cc48873-05cf-43eb-88c3-391bdf1b9bf2	2026-11-11	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-11 03:58:00.000487+00	2026-11-12 06:37:00.003738+00
c3b8a9f6-ea59-4deb-b9c6-a4bcfbf350ca	2026-11-15	1718fe71-dd77-470d-af64-f40b2ed5a013	2	2	0	2026-11-15 09:24:00.000463+00	2026-11-16 05:54:00.003+00
a7faaa76-7833-4998-8360-b7a6ad9408ad	2026-11-17	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-11-17 05:23:59.999527+00	2026-11-17 11:52:00.003504+00
1e9b55da-7d5f-43b6-91e4-8f70b8a0b295	2026-12-01	ebef6554-ef96-4214-85e8-940cdd774d74	1	1	0	2026-12-01 08:52:00.000226+00	2026-12-02 07:02:00.001696+00
61e45a59-e748-4518-a89e-e36f074ce5f0	2026-11-07	d6674062-82d0-4c97-8125-0e2f5524d126	2	2	0	2026-11-07 14:45:59.999859+00	2026-11-09 05:55:00.001847+00
283c0689-38e6-4584-88f5-a886a128d13b	2026-11-23	acc83374-c809-4c84-968c-d576aaf5482e	2	2	0	2026-11-23 15:13:00.000133+00	2026-11-24 05:03:00.002086+00
a3b0ff56-9dcb-4432-b4de-fcc26dea4a10	2026-11-30	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	2	2	0	2026-11-30 11:48:00.000018+00	2026-12-01 06:29:00.00276+00
c88ef3ef-e578-4c0b-8fce-3860f319aec2	2026-12-05	1718fe71-dd77-470d-af64-f40b2ed5a013	1	0	0	2026-12-04 18:58:00.999566+00	2026-12-04 20:36:01.002177+00
782cb545-da81-4712-894c-f7e7611a87f7	2026-11-10	4051f26c-7ab6-499e-a175-ef1106ada4af	1	1	0	2026-11-10 08:40:00.000132+00	2026-11-11 04:11:00.003357+00
346ca4bd-89c8-452c-a6bc-c2f036766236	2026-11-09	d6674062-82d0-4c97-8125-0e2f5524d126	1	1	0	2026-11-09 10:16:59.999991+00	2026-11-10 07:44:00.004648+00
899a1b5c-f95a-4df3-a8b3-3107b04caa44	2026-11-19	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	3	3	0	2026-11-19 11:15:59.999904+00	2026-11-20 07:31:00.002107+00
5415c833-8198-4f99-956d-dbfbff963823	2026-11-26	acc83374-c809-4c84-968c-d576aaf5482e	2	2	0	2026-11-26 13:04:00.000427+00	2026-11-27 07:06:00.002335+00
96b4b027-9a95-47d7-9db8-c8268d15b157	2026-11-22	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-22 04:54:00.000068+00	2026-11-23 06:50:00.002249+00
5b6cc3fd-bfc6-40e1-82d9-5e0b9f7f1b56	2026-11-18	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	2	2	0	2026-11-18 13:10:59.999993+00	2026-11-19 06:35:00.00347+00
b25edc81-85f0-425a-8dc5-1ed26c626441	2026-11-30	57d3c307-9716-48fc-83ee-43235ed9b42c	1	1	0	2026-11-30 06:28:00.000441+00	2026-12-01 05:19:00.001935+00
7767e045-42a9-4a94-ab73-66d6bc1390e9	2026-11-09	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-09 05:02:00.000259+00	2026-11-09 12:37:00.00409+00
4ac8a19d-9c2b-408c-be3a-5404707370e8	2026-12-03	1e8b2d67-98fb-4ffe-b44e-bbd3a17100c1	2	2	0	2026-12-03 10:03:59.999774+00	2026-12-04 07:57:00.002223+00
eb89f5b8-e0ca-4c02-bdad-118b89fd5970	2026-12-02	acc83374-c809-4c84-968c-d576aaf5482e	1	0	1	2026-12-02 11:57:59.999835+00	2026-12-03 07:01:00.001244+00
26e21c09-aedd-4bc7-8ad8-fb0684b541c9	2026-12-05	4051f26c-7ab6-499e-a175-ef1106ada4af	3	0	0	2026-12-04 20:15:00.999872+00	2026-12-04 18:58:14.044872+00
c70f04b4-cf3a-4e36-a336-390b3200da9b	2026-11-29	0c36b7fa-4c08-44fb-845d-5aed235b135c	1	1	0	2026-11-29 04:51:00.000151+00	2026-11-30 05:11:00.002502+00
8ac5b303-d519-466a-b7d7-561e2ffc84ab	2026-11-06	d6674062-82d0-4c97-8125-0e2f5524d126	1	0	1	2026-11-06 07:08:00.000317+00	2026-11-06 12:30:00.003851+00
1f0167d2-2c4b-43b5-ba53-eb6c62bf71e3	2026-11-27	1718fe71-dd77-470d-af64-f40b2ed5a013	1	1	0	2026-11-27 08:56:00.000059+00	2026-11-28 06:33:00.002227+00
131d2e1e-e995-4b3e-8375-83f62e034420	2026-12-05	cf2c75f1-c7f5-4c03-a00d-04834fb4c820	2	0	0	2026-12-04 19:49:01.000184+00	2026-12-04 20:49:01.001868+00
\.


--
-- Data for Name: delivery_proofs; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.delivery_proofs (id, assignment_id, object_key, file_name, uploaded_at, created_at, updated_at) FROM stdin;
007979d6-f0fa-4af8-95bc-9f30fa976385	85b15f4a-9646-40b7-8d35-15f025e42819	assignments/85b15f4a-9646-40b7-8d35-15f025e42819/26f0e65a-ad02-47e8-a121-b963d0a7fbf3.png	\N	2026-11-07 06:53:00.004018+00	2026-11-07 06:53:00.004019+00	2026-11-07 06:53:00.00402+00
ab8a80f7-5225-484b-aa55-9e28e61e5ced	45ed8b29-f64f-4d59-a2a6-95c4d90e81cf	assignments/45ed8b29-f64f-4d59-a2a6-95c4d90e81cf/6ca99bb4-e3dd-4bcd-8577-568f680a5bb7.png	\N	2026-11-07 04:55:00.003354+00	2026-11-07 04:55:00.003354+00	2026-11-07 04:55:00.003354+00
3c4c87e4-8f24-4f8b-b6ca-d5950ea59b9a	c4f72547-54f0-416c-bbe1-f2d6626cc7ba	assignments/c4f72547-54f0-416c-bbe1-f2d6626cc7ba/739ee2ce-9df3-4a7e-8997-9bf24303a298.png	\N	2026-11-07 08:01:00.003365+00	2026-11-07 08:01:00.003365+00	2026-11-07 08:01:00.003365+00
66b5af35-bfbd-4060-aa00-e6cd28c0fbbd	4903bf9f-cf8c-431d-8799-7b04173994fd	assignments/4903bf9f-cf8c-431d-8799-7b04173994fd/c757afe7-a1ed-41e7-8a8a-2022b4a307cc.png	\N	2026-11-08 06:24:00.003998+00	2026-11-08 06:24:00.003998+00	2026-11-08 06:24:00.003998+00
71c95e32-631b-4f22-b09b-6bf50ba8b690	1fd3f88e-8710-48ec-941e-8f004a99fecc	assignments/1fd3f88e-8710-48ec-941e-8f004a99fecc/d5be8029-d15d-4430-8e5d-746dc89c2b23.png	\N	2026-11-08 06:38:00.003023+00	2026-11-08 06:38:00.003024+00	2026-11-08 06:38:00.003024+00
dc15e9d0-d22f-404d-ad12-21b2822b7a00	99f50185-08a9-417f-806e-fabb490a09c5	assignments/99f50185-08a9-417f-806e-fabb490a09c5/d84b1587-0cc8-4d36-b5a9-3e3ce9960f15.png	\N	2026-11-08 04:06:00.002859+00	2026-11-08 04:06:00.002859+00	2026-11-08 04:06:00.002859+00
8959b1b5-dcb7-4e55-a777-d2c40da333bf	9ed6f1d5-5a78-480d-b021-8965708e92da	assignments/9ed6f1d5-5a78-480d-b021-8965708e92da/5a4f12fb-ab3a-45b5-9e0c-08da67c130ff.png	\N	2026-11-08 05:50:00.003549+00	2026-11-08 05:50:00.003549+00	2026-11-08 05:50:00.003549+00
e43d579c-31b7-4eb8-9e4e-80d6f466cd06	b76e8349-3496-468a-81a2-1d0254d3f515	assignments/b76e8349-3496-468a-81a2-1d0254d3f515/46607fc5-d08e-486a-bff3-6cdaa22fcf2a.png	\N	2026-11-08 04:32:00.002973+00	2026-11-08 04:32:00.002973+00	2026-11-08 04:32:00.002973+00
1cb9c68d-dc86-4224-8d23-9e32fabec7e8	d034b22c-e7b5-4234-9ed7-d5dbd0ec222c	assignments/d034b22c-e7b5-4234-9ed7-d5dbd0ec222c/9cd8163a-5b2d-4b33-9e92-93efa2a3d663.png	\N	2026-11-09 05:57:00.002797+00	2026-11-09 05:57:00.002797+00	2026-11-09 05:57:00.002797+00
89e45eb8-6365-4977-b90f-c58910e4ca58	acd73433-3906-4166-a87a-87640224b590	assignments/acd73433-3906-4166-a87a-87640224b590/134683a1-4f94-41c9-8385-b68296f72eed.png	\N	2026-11-09 07:11:00.003042+00	2026-11-09 07:11:00.003042+00	2026-11-09 07:11:00.003042+00
e5de100f-8d5b-427a-bbd8-dcb813ac5765	54c63195-e31b-42f1-87dd-3e757fe3d0ef	assignments/54c63195-e31b-42f1-87dd-3e757fe3d0ef/aa26b688-7021-4492-b7a2-3bbbd7647dfe.png	\N	2026-11-09 05:29:00.002047+00	2026-11-09 05:29:00.002047+00	2026-11-09 05:29:00.002047+00
2ce15033-2be5-43f9-904b-cdbbdbc82b5c	a627e082-5206-439b-879d-8d96dc00b188	assignments/a627e082-5206-439b-879d-8d96dc00b188/d7d5d988-3e6a-4826-aaf6-851e46d108a5.png	\N	2026-11-09 08:52:00.003174+00	2026-11-09 08:52:00.003175+00	2026-11-09 08:52:00.003175+00
2a47d4a9-3cc5-4875-aca1-b6ad7a68baba	9e03ab48-552c-45a1-b630-7d046b58ed1c	assignments/9e03ab48-552c-45a1-b630-7d046b58ed1c/10c87255-6582-4190-891a-3d28e9daa348.png	\N	2026-11-10 03:41:00.003007+00	2026-11-10 03:41:00.003008+00	2026-11-10 03:41:00.003008+00
8cf8f9db-1d3e-48e6-a963-b0a219fe342d	e6efe16e-6014-42f7-8157-b70a9b0404ee	assignments/e6efe16e-6014-42f7-8157-b70a9b0404ee/a51ba9f0-f618-4425-a0e2-0850db8c4229.png	\N	2026-11-09 13:04:00.003268+00	2026-11-09 13:04:00.003268+00	2026-11-09 13:04:00.003268+00
cc7ab439-2181-4da6-8f16-2f2f422c88b3	d430c309-419d-4f70-9607-09e00e96ed3c	assignments/d430c309-419d-4f70-9607-09e00e96ed3c/4d6fd514-c6c1-4c42-bae0-20d43e3c8806.png	\N	2026-11-09 12:37:00.00345+00	2026-11-09 12:37:00.00345+00	2026-11-09 12:37:00.00345+00
f8ebed8e-d87b-4ec8-8426-6f3422fcfdec	cca2a2cc-f7c4-49ae-b2f9-f4d19b218a0f	assignments/cca2a2cc-f7c4-49ae-b2f9-f4d19b218a0f/c89194de-1b84-4866-9c89-8dfcc1fb702f.png	\N	2026-11-10 07:55:00.00361+00	2026-11-10 07:55:00.00361+00	2026-11-10 07:55:00.00361+00
19fbc0b9-3db1-49a7-9ec3-e65276c93875	0fc6f59c-bfc1-406b-b1f9-09369bca3bce	assignments/0fc6f59c-bfc1-406b-b1f9-09369bca3bce/15b99ca1-bdba-40e8-ad1d-4c6cdf454348.png	\N	2026-11-10 07:44:00.003858+00	2026-11-10 07:44:00.003859+00	2026-11-10 07:44:00.003859+00
8bd0194a-e350-400e-971f-0d54b21ed0cc	0c313b84-3d26-4514-addb-f63876f8f4da	assignments/0c313b84-3d26-4514-addb-f63876f8f4da/51cb3773-0bf9-4513-af60-52ddb7e26d84.png	\N	2026-11-10 11:19:00.003727+00	2026-11-10 11:19:00.003728+00	2026-11-10 11:19:00.003728+00
eabab7f9-152e-4e1d-93e9-c65bb2483b50	e5b46f3d-e06b-46f1-8320-abc6f5e09eda	assignments/e5b46f3d-e06b-46f1-8320-abc6f5e09eda/0a71016b-1156-470c-bf4a-70b0c12175ab.png	\N	2026-11-11 04:11:00.00284+00	2026-11-11 04:11:00.002841+00	2026-11-11 04:11:00.002841+00
fda036f9-7089-46df-9603-1549baf425fb	567ea1b9-94dd-441f-991b-10d9b15420c3	assignments/567ea1b9-94dd-441f-991b-10d9b15420c3/2eacb8ae-c6fc-4137-8c22-5799b2fdc2bf.png	\N	2026-11-11 04:30:00.002448+00	2026-11-11 04:30:00.002448+00	2026-11-11 04:30:00.002448+00
f4a2ce7a-083e-4e0d-8253-6324035813cc	bd04321f-03a5-4e68-ab5d-6d4ab4dd5cf9	assignments/bd04321f-03a5-4e68-ab5d-6d4ab4dd5cf9/b4871c3f-25a4-4d38-8b50-7653bebaf249.png	\N	2026-11-12 06:37:00.003221+00	2026-11-12 06:37:00.003221+00	2026-11-12 06:37:00.003221+00
bf32e165-e496-4142-805b-1d02f0a40ce0	bc654c55-da8d-4563-a2e3-eaaac095fcd3	assignments/bc654c55-da8d-4563-a2e3-eaaac095fcd3/1a92796d-d3e6-412a-94de-042f81cb2495.png	\N	2026-11-13 06:51:00.003298+00	2026-11-13 06:51:00.003299+00	2026-11-13 06:51:00.003299+00
e73a9494-d30d-4491-8858-b1c98fb6a1a2	fbaa472d-5e7c-4678-a3ba-7e7b0fa4b879	assignments/fbaa472d-5e7c-4678-a3ba-7e7b0fa4b879/09c56ec9-a8d7-42af-8eaf-15f37a9b45e4.png	\N	2026-11-13 04:21:00.002622+00	2026-11-13 04:21:00.002622+00	2026-11-13 04:21:00.002622+00
2198de37-aaf3-4fd0-832d-3115d00ec390	3f2c7fc2-5dcf-4fce-acf4-cc40085c3837	assignments/3f2c7fc2-5dcf-4fce-acf4-cc40085c3837/4cc8fd37-bb38-4a0b-b6f0-a2a1c7a6dd71.png	\N	2026-11-13 05:03:00.002895+00	2026-11-13 05:03:00.002895+00	2026-11-13 05:03:00.002895+00
92a9f5c8-6de1-4637-a489-99f653786acb	8da98652-314c-4ff3-b56a-b59a98e67cd3	assignments/8da98652-314c-4ff3-b56a-b59a98e67cd3/5cf4dfce-ea23-4ca8-b784-1d2e0a7a5bd8.png	\N	2026-11-13 06:44:00.00232+00	2026-11-13 06:44:00.00232+00	2026-11-13 06:44:00.002321+00
ec900adb-52bc-48ef-9d50-7330946afffe	72187f98-0077-434e-8a06-37da96127474	assignments/72187f98-0077-434e-8a06-37da96127474/6058e5a8-9100-4945-9083-7a272f5f7fc7.png	\N	2026-11-13 07:05:00.002469+00	2026-11-13 07:05:00.002469+00	2026-11-13 07:05:00.002469+00
462c8ccb-b4d0-4a42-9869-d0d33ef73ca9	d21c310e-9c7f-41cb-ba86-b4f8085d8487	assignments/d21c310e-9c7f-41cb-ba86-b4f8085d8487/17e0caf3-6a34-4c54-a958-12e818b9c3f0.png	\N	2026-11-14 06:19:00.001969+00	2026-11-14 06:19:00.001969+00	2026-11-14 06:19:00.001969+00
b4b727c3-7e19-4a8e-b40b-c3fcad8279dc	369aae06-1aba-45e3-a742-64f11a361a48	assignments/369aae06-1aba-45e3-a742-64f11a361a48/9e75dc75-13ec-40db-bd00-b1913369a93f.png	\N	2026-11-14 06:06:00.002255+00	2026-11-14 06:06:00.002255+00	2026-11-14 06:06:00.002255+00
73ae2b15-0049-4991-b903-1438ff19273f	b154fcda-aed6-4e95-b589-45e3af09a45e	assignments/b154fcda-aed6-4e95-b589-45e3af09a45e/3f47174c-d602-4e69-85d6-dfcd6aded64b.png	\N	2026-11-14 04:07:00.002548+00	2026-11-14 04:07:00.002548+00	2026-11-14 04:07:00.002548+00
3d1935dc-0d55-41cd-a326-35b346cce184	85dba715-99de-4fbe-9c9c-b925102a47a0	assignments/85dba715-99de-4fbe-9c9c-b925102a47a0/02ad7a46-0710-4843-923b-952f0709c7bb.png	\N	2026-11-14 07:20:00.002399+00	2026-11-14 07:20:00.002399+00	2026-11-14 07:20:00.002399+00
bb01e753-b24e-4177-9dae-c0d553e680dd	4ded0ad3-6a59-43d0-941a-6b66589a4dda	assignments/4ded0ad3-6a59-43d0-941a-6b66589a4dda/30919b3a-447f-46f5-b982-193b22851f49.png	\N	2026-11-15 06:08:00.002585+00	2026-11-15 06:08:00.002585+00	2026-11-15 06:08:00.002585+00
64963304-c300-441d-b218-3c95dd619960	343865dc-f7b9-46ad-87c5-25b4ea2ba538	assignments/343865dc-f7b9-46ad-87c5-25b4ea2ba538/78271dca-5c43-48c1-9dc4-542aace57341.png	\N	2026-11-15 06:21:00.003229+00	2026-11-15 06:21:00.003229+00	2026-11-15 06:21:00.00323+00
4ef5bc11-1410-474b-a3cc-86f66b7170ce	1c069b49-2f94-4a97-b776-b4f420710c6d	assignments/1c069b49-2f94-4a97-b776-b4f420710c6d/5d917c90-482e-4c60-9807-11ff946ccbf3.png	\N	2026-11-15 07:46:00.004234+00	2026-11-15 07:46:00.004236+00	2026-11-15 07:46:00.004237+00
7603071c-aeb4-46ad-b789-76d97e3e3342	4fef2c96-7144-494d-adab-64802ee17bd7	assignments/4fef2c96-7144-494d-adab-64802ee17bd7/70f37ff5-353e-4995-a126-1db949339271.png	\N	2026-11-15 08:29:00.003576+00	2026-11-15 08:29:00.003576+00	2026-11-15 08:29:00.003576+00
2bb370bb-7d63-462d-9c8a-fad5aa416e4d	2d2021bb-3a7a-4711-a542-eb529566bae5	assignments/2d2021bb-3a7a-4711-a542-eb529566bae5/afb173e2-f0e9-445a-b1b1-a8b74e97eb92.png	\N	2026-11-16 04:21:00.0031+00	2026-11-16 04:21:00.0031+00	2026-11-16 04:21:00.0031+00
723c8bad-5741-42e7-91a2-cc7b3e65e3b4	29dbc07b-b953-43c8-a716-bc47774ed9d6	assignments/29dbc07b-b953-43c8-a716-bc47774ed9d6/b1f7c75c-61a8-4f43-9d4a-072f858308c4.png	\N	2026-11-16 05:43:00.003197+00	2026-11-16 05:43:00.003198+00	2026-11-16 05:43:00.003198+00
b6c377bd-f275-4457-8393-e759bcd9b8c1	43bdb89b-8218-4703-9580-3d8aa7e95527	assignments/43bdb89b-8218-4703-9580-3d8aa7e95527/a8ee6f14-183c-42e4-99c6-5a6d642c3096.png	\N	2026-11-16 05:46:00.002158+00	2026-11-16 05:46:00.002158+00	2026-11-16 05:46:00.002158+00
93051aea-d522-4784-bd95-fa81fa485bab	7fe5f925-d302-444e-8f85-a8df22f528c6	assignments/7fe5f925-d302-444e-8f85-a8df22f528c6/7e64c971-b6bb-4489-a13d-5dc2631ef406.png	\N	2026-11-16 05:54:00.002498+00	2026-11-16 05:54:00.002498+00	2026-11-16 05:54:00.002498+00
94701c22-4e14-461c-a56b-ec2897f2b74c	79c5ea9d-2484-435c-b724-5fe2d96690d9	assignments/79c5ea9d-2484-435c-b724-5fe2d96690d9/f867fd32-2431-4f32-9a41-9b26b7383b1f.png	\N	2026-11-16 06:32:00.001901+00	2026-11-16 06:32:00.001901+00	2026-11-16 06:32:00.001901+00
0255b41d-5a13-4e18-b652-1d9a3688f57b	707d970c-0205-40c0-9ccf-2871a5b4d3e9	assignments/707d970c-0205-40c0-9ccf-2871a5b4d3e9/327dc334-1b8d-4ec1-bce4-3bb2a0d3ab0b.png	\N	2026-11-17 05:20:00.002742+00	2026-11-17 05:20:00.002742+00	2026-11-17 05:20:00.002742+00
80cd52b3-e826-408a-aa85-c2c7cee44731	58b7dde1-83e3-4f31-be74-39d4cb2623f4	assignments/58b7dde1-83e3-4f31-be74-39d4cb2623f4/89edaa2d-d1f0-4964-a7ae-59447df56f19.png	\N	2026-11-17 05:06:00.001976+00	2026-11-17 05:06:00.001976+00	2026-11-17 05:06:00.001976+00
a3f06229-fbeb-4261-b797-5981903fde0d	8f36369c-275a-4919-bac2-4b923dfd231c	assignments/8f36369c-275a-4919-bac2-4b923dfd231c/53899dc1-12ea-4c24-815c-4dd6668574ec.png	\N	2026-11-17 04:30:00.002342+00	2026-11-17 04:30:00.002342+00	2026-11-17 04:30:00.002342+00
2c5f0f67-2052-4608-af28-15ea8e8adc16	56315605-96c6-4bc3-8776-eb1b9d49ce91	assignments/56315605-96c6-4bc3-8776-eb1b9d49ce91/afc53e39-177d-47fd-8f6b-77f0c06a26ba.png	\N	2026-11-17 06:33:00.002318+00	2026-11-17 06:33:00.002319+00	2026-11-17 06:33:00.002319+00
76967819-4c42-45ba-a12f-505dab1de5f2	acc6e8df-3552-403a-90d2-12056368f6bb	assignments/acc6e8df-3552-403a-90d2-12056368f6bb/9a44b47b-c2bc-46fb-a218-9122c4326034.png	\N	2026-11-18 07:38:00.002345+00	2026-11-18 07:38:00.002345+00	2026-11-18 07:38:00.002345+00
95d04a86-c797-4922-9952-3024a499ac4b	e643ac07-6476-4b3f-b86f-01e29363148a	assignments/e643ac07-6476-4b3f-b86f-01e29363148a/38fada1e-0f33-42ea-b285-31efe7102566.png	\N	2026-11-18 07:20:00.00308+00	2026-11-18 07:20:00.00308+00	2026-11-18 07:20:00.00308+00
4946669d-243a-476d-adca-3308733eb213	da9ba972-7b4c-4d26-81a0-eba04c27d7ce	assignments/da9ba972-7b4c-4d26-81a0-eba04c27d7ce/188abfd9-e0ff-46c2-8e14-a4f5437af5fb.png	\N	2026-11-18 06:20:00.002857+00	2026-11-18 06:20:00.002857+00	2026-11-18 06:20:00.002857+00
97858db3-9cd8-43f9-962d-6d7a923ecad2	5b89a1b3-e64a-4667-8b50-413ff2f4493b	assignments/5b89a1b3-e64a-4667-8b50-413ff2f4493b/4abc1ad6-3d52-4cdf-abd4-f026570ca227.png	\N	2026-11-17 11:52:00.003045+00	2026-11-17 11:52:00.003045+00	2026-11-17 11:52:00.003045+00
117a7b95-ca7a-4af5-98e0-86f7afad5129	34372674-753c-469f-bbbb-7849f78ca5e7	assignments/34372674-753c-469f-bbbb-7849f78ca5e7/c1c3541a-c55f-4ec1-a38b-2e26a7c0d81c.png	\N	2026-11-18 06:00:00.002581+00	2026-11-18 06:00:00.002581+00	2026-11-18 06:00:00.002581+00
86b2878a-ed7e-4a7f-b14e-34c2132e7556	96885ba0-9ff7-4f93-8472-becd17476c14	assignments/96885ba0-9ff7-4f93-8472-becd17476c14/14a3edec-0a59-4171-8b77-6e4b798316e5.png	\N	2026-11-18 07:21:00.002378+00	2026-11-18 07:21:00.002378+00	2026-11-18 07:21:00.002378+00
bb93570a-224f-454e-94f2-0ca146425b3d	9c9d79be-1215-47a8-a791-1ca5b45ca3aa	assignments/9c9d79be-1215-47a8-a791-1ca5b45ca3aa/fe93994d-22a9-4766-9036-22efd1f56eff.png	\N	2026-11-18 07:56:00.002292+00	2026-11-18 07:56:00.002292+00	2026-11-18 07:56:00.002292+00
bdba62cd-0081-4804-b3e0-c0f9b998b49c	051d117c-8fe2-4698-95b4-0efb6de272ae	assignments/051d117c-8fe2-4698-95b4-0efb6de272ae/aa54c70b-808d-43e6-9b5b-ef3317eebd62.png	\N	2026-11-19 08:23:00.00267+00	2026-11-19 08:23:00.00267+00	2026-11-19 08:23:00.00267+00
f704899a-0bc3-4e52-ae1d-7f7aaeb80073	dccc7283-375b-47ec-9dbd-436e95540106	assignments/dccc7283-375b-47ec-9dbd-436e95540106/9abfc019-67a8-43ca-8a6c-8103ba38890a.png	\N	2026-11-19 06:35:00.002861+00	2026-11-19 06:35:00.002861+00	2026-11-19 06:35:00.002861+00
3d06ccc1-2df5-4449-a7b0-8cae932949d5	89c05bcd-e486-4c0b-b9fa-01528d9b0a9f	assignments/89c05bcd-e486-4c0b-b9fa-01528d9b0a9f/cd126d97-cacc-4f13-993c-6dbdab5c8b8f.png	\N	2026-11-19 08:07:00.00303+00	2026-11-19 08:07:00.00303+00	2026-11-19 08:07:00.00303+00
760050a6-44e6-4565-bbc9-dc963f9e490e	e36c246b-5920-44dd-91b8-cd8d46da5e17	assignments/e36c246b-5920-44dd-91b8-cd8d46da5e17/2e9c0050-74dc-44a1-9916-2173b60d4c6b.png	\N	2026-11-19 08:55:00.002824+00	2026-11-19 08:55:00.002824+00	2026-11-19 08:55:00.002824+00
60a171c4-e09b-493a-b046-a3fd5acb4b47	8c839fe5-ae8e-44fd-aba0-879d95e8e103	assignments/8c839fe5-ae8e-44fd-aba0-879d95e8e103/d749ccdf-d1ce-4056-aabb-be0316bec557.png	\N	2026-11-19 06:01:00.003363+00	2026-11-19 06:01:00.003363+00	2026-11-19 06:01:00.003363+00
26d6f497-9f0d-43b8-a6c8-44be5fea340f	ad8daa48-94d5-4202-bb0e-a87d97135c20	assignments/ad8daa48-94d5-4202-bb0e-a87d97135c20/f80a0445-dc1c-4ae9-b07a-401d2fa5507c.png	\N	2026-11-19 06:17:00.002418+00	2026-11-19 06:17:00.002419+00	2026-11-19 06:17:00.002419+00
b23ce941-d9bf-4b43-b2ee-b8760645bb32	e24b2ca8-dd62-46fb-9a89-6023420aa6c4	assignments/e24b2ca8-dd62-46fb-9a89-6023420aa6c4/d52f0c9f-5458-4da0-9019-fa66ec42e0e9.png	\N	2026-11-20 07:23:00.002184+00	2026-11-20 07:23:00.002184+00	2026-11-20 07:23:00.002184+00
4f799a39-7e49-4467-a9c3-2354414ec248	8363425b-8bfe-4e91-b121-c68ff227b85f	assignments/8363425b-8bfe-4e91-b121-c68ff227b85f/10149ba7-4c42-4c73-982b-741d9b691ebb.png	\N	2026-11-20 07:31:00.001652+00	2026-11-20 07:31:00.001652+00	2026-11-20 07:31:00.001652+00
3736a0b7-46b4-4a2e-89cb-1fa22934dc63	762405ed-640c-435d-ad5a-6be1771f86ae	assignments/762405ed-640c-435d-ad5a-6be1771f86ae/4cfd5932-0f61-41a7-b2fa-f99b0cde7b96.png	\N	2026-11-20 06:25:00.002006+00	2026-11-20 06:25:00.002006+00	2026-11-20 06:25:00.002006+00
c8ab4dcc-7a0e-4376-a296-3da709198f0b	f2f904e8-0ec3-4d45-af42-2227e24064f6	assignments/f2f904e8-0ec3-4d45-af42-2227e24064f6/28ccfb55-8bb3-4c3a-8018-65711cfe14a1.png	\N	2026-11-21 05:54:00.002843+00	2026-11-21 05:54:00.002843+00	2026-11-21 05:54:00.002843+00
d203f1fc-8650-47c0-a227-0f1bbdc7e155	4464269d-882d-4234-9ae8-63d26dc85a51	assignments/4464269d-882d-4234-9ae8-63d26dc85a51/d6783a80-1e0e-40b7-999e-843244f54c0b.png	\N	2026-11-20 09:33:00.002662+00	2026-11-20 09:33:00.002662+00	2026-11-20 09:33:00.002662+00
7186e66e-ac6e-4f88-a925-fd30199bd4d2	dcd3b6ae-9a06-479c-ade7-33f4ae4545a7	assignments/dcd3b6ae-9a06-479c-ade7-33f4ae4545a7/1b346451-a54a-493a-bbb7-a0be2c3ad592.png	\N	2026-11-21 04:46:00.002416+00	2026-11-21 04:46:00.002416+00	2026-11-21 04:46:00.002416+00
898e20bf-7969-4d21-9056-c82fa9eb8323	fcc21ade-d645-439f-bba1-f2c85cef7d4a	assignments/fcc21ade-d645-439f-bba1-f2c85cef7d4a/18e19008-a325-4d2d-a662-aafba4424124.png	\N	2026-11-21 07:18:00.002223+00	2026-11-21 07:18:00.002224+00	2026-11-21 07:18:00.002224+00
8f85a742-5586-45b0-a8ac-8d5254de8f19	3bbb6250-6381-4a0d-a838-1561207c8071	assignments/3bbb6250-6381-4a0d-a838-1561207c8071/c45b7b69-ffc1-41c6-9718-a05bd39f61d7.png	\N	2026-11-22 05:58:00.002191+00	2026-11-22 05:58:00.002191+00	2026-11-22 05:58:00.002191+00
1deda5a9-dcb0-4049-b315-a777ab9870a0	d5ea2d80-f5f6-4b89-b9ea-c0805627f2a9	assignments/d5ea2d80-f5f6-4b89-b9ea-c0805627f2a9/446bfc1c-64ab-4ffc-a991-accda6ef6e22.png	\N	2026-11-22 06:59:00.002155+00	2026-11-22 06:59:00.002155+00	2026-11-22 06:59:00.002156+00
798f4087-ecec-4e38-9295-fd74f30e9f6f	aca1324c-59f3-4012-a8d0-2857a4b52fa5	assignments/aca1324c-59f3-4012-a8d0-2857a4b52fa5/016e0107-c84b-4cc7-8818-97c11f7866a3.png	\N	2026-11-22 04:29:00.001787+00	2026-11-22 04:29:00.001787+00	2026-11-22 04:29:00.001787+00
c67bf0cb-cd24-4d5a-a8cc-32d75949f52e	0edd2311-5cc3-4e1a-a76f-10325e899d9a	assignments/0edd2311-5cc3-4e1a-a76f-10325e899d9a/6bdc86ef-fcb1-432b-9077-f76ccf731385.png	\N	2026-11-22 05:08:00.00236+00	2026-11-22 05:08:00.00236+00	2026-11-22 05:08:00.002361+00
09ce143d-f4c2-4a38-b5db-3bb6c7a97651	e7152060-037f-498c-b662-86f02d347e23	assignments/e7152060-037f-498c-b662-86f02d347e23/15a04e7f-2eac-47fd-9af6-7249aa3abdf5.png	\N	2026-11-22 07:12:00.001967+00	2026-11-22 07:12:00.001967+00	2026-11-22 07:12:00.001967+00
f7f5b13c-4e3d-40f9-9846-06260dc7f1f0	39e56fa9-6c6f-436d-8e80-dc9059c71a91	assignments/39e56fa9-6c6f-436d-8e80-dc9059c71a91/29b2c43e-378a-4105-b924-c49450043887.png	\N	2026-11-22 05:18:00.002246+00	2026-11-22 05:18:00.002247+00	2026-11-22 05:18:00.002247+00
c0bc43ac-23b9-4c53-a3ed-0abef6c257e5	4637e037-b677-465f-893f-2ed289492a8e	assignments/4637e037-b677-465f-893f-2ed289492a8e/6a8d05ad-faf4-46b7-bee6-e96d50890e62.png	\N	2026-11-22 04:30:00.002608+00	2026-11-22 04:30:00.002608+00	2026-11-22 04:30:00.002608+00
564fc982-e9cc-4031-ad95-8060312aed48	0ae54a27-7c70-4eb9-ac06-26598cba2a83	assignments/0ae54a27-7c70-4eb9-ac06-26598cba2a83/8c2c6841-7d7a-4878-8c75-0cd4982e9c58.png	\N	2026-11-22 07:25:00.002761+00	2026-11-22 07:25:00.002761+00	2026-11-22 07:25:00.002761+00
7e150f31-537e-4b48-a221-fc3a6d019eda	4ada5a02-2172-488f-aa8f-3a68fc92204b	assignments/4ada5a02-2172-488f-aa8f-3a68fc92204b/58813fd1-f589-4944-87c8-080a881a7e5a.png	\N	2026-11-23 07:00:00.002614+00	2026-11-23 07:00:00.002614+00	2026-11-23 07:00:00.002614+00
5628acdd-eac6-4784-835d-7a5cf1be7a68	5e224997-30c5-45af-be04-6f02b5bdece7	assignments/5e224997-30c5-45af-be04-6f02b5bdece7/4e943e94-5c14-4bb5-b6bb-353ea687a34e.png	\N	2026-11-23 09:08:00.002394+00	2026-11-23 09:08:00.002394+00	2026-11-23 09:08:00.002394+00
ed36133b-c2db-4363-980d-a8aaf52028fc	f2d5f336-7c27-44b3-8165-cca26567839a	assignments/f2d5f336-7c27-44b3-8165-cca26567839a/e48fdfd2-e7dd-4a28-a04f-1e35ee9d4a48.png	\N	2026-11-23 03:45:00.002303+00	2026-11-23 03:45:00.002303+00	2026-11-23 03:45:00.002303+00
bd63abc1-07c3-4526-853d-fcf644cf4b82	dc598167-c5ed-46ce-98bf-0a739d2417a3	assignments/dc598167-c5ed-46ce-98bf-0a739d2417a3/cff2dca0-eef6-4940-91b0-a1d1692c21e7.png	\N	2026-11-23 04:52:00.002398+00	2026-11-23 04:52:00.002398+00	2026-11-23 04:52:00.002398+00
d05a0f36-f2d3-4048-b3f2-1cf0541ed03f	b831d88a-96af-4f14-b7be-ff2c43fc5d55	assignments/b831d88a-96af-4f14-b7be-ff2c43fc5d55/8b4e65c2-6343-43e2-853f-0961f12a241c.png	\N	2026-11-23 05:55:00.002332+00	2026-11-23 05:55:00.002333+00	2026-11-23 05:55:00.002333+00
0d9e8ac4-00a8-438a-8ccb-8e9ad603c2f1	7bd5ea34-cf46-4227-9345-9f2ef44bcfee	assignments/7bd5ea34-cf46-4227-9345-9f2ef44bcfee/9d9b3272-c8ff-4702-bc61-3a2443f39728.png	\N	2026-11-23 04:22:00.002759+00	2026-11-23 04:22:00.00276+00	2026-11-23 04:22:00.00276+00
fcbf0eb2-5fe8-47ea-889d-48e1073db279	dea39214-1171-4e9a-b5ff-427a16b25370	assignments/dea39214-1171-4e9a-b5ff-427a16b25370/235a4184-ad51-4bce-8670-fd507b437f9a.png	\N	2026-11-24 07:06:00.00202+00	2026-11-24 07:06:00.00202+00	2026-11-24 07:06:00.00202+00
e5260411-8a3b-486f-8689-df576ff3bdc5	b87daa06-a6ac-4b1e-b9f9-941df329a0c0	assignments/b87daa06-a6ac-4b1e-b9f9-941df329a0c0/2ad98ce1-fa75-425e-a547-b40c16cba194.png	\N	2026-11-24 08:09:00.002184+00	2026-11-24 08:09:00.002185+00	2026-11-24 08:09:00.002185+00
aab6748d-5792-4f47-abae-33725ecda636	dac0c7c7-b5f2-4ca5-8e13-b181ea02efc7	assignments/dac0c7c7-b5f2-4ca5-8e13-b181ea02efc7/938c2bed-98d1-43f3-9e9d-67f8f5324844.png	\N	2026-11-23 12:55:00.002273+00	2026-11-23 12:55:00.002273+00	2026-11-23 12:55:00.002274+00
8404a885-b3f0-43b2-9c57-ca6f42a21cce	cb2ba2ea-4cee-42be-a75b-02a7e677d48f	assignments/cb2ba2ea-4cee-42be-a75b-02a7e677d48f/fce55c47-0a41-4d12-8c38-9bda7936e40c.png	\N	2026-11-24 05:03:00.00179+00	2026-11-24 05:03:00.00179+00	2026-11-24 05:03:00.00179+00
f7f653be-7089-4d6d-afdb-f306785a9f04	29fb89f6-4169-49ca-b0f2-c582c6d3a0a6	assignments/29fb89f6-4169-49ca-b0f2-c582c6d3a0a6/354561a1-052a-4577-a1f8-8ea1d9c5deb2.png	\N	2026-11-24 00:07:00.00259+00	2026-11-24 00:07:00.00259+00	2026-11-24 00:07:00.00259+00
543d1c8b-d0f4-48b4-b344-a4922eb60310	a060c3fb-fc1f-4d4e-ad33-bfe1785ef8b1	assignments/a060c3fb-fc1f-4d4e-ad33-bfe1785ef8b1/652d1e12-7e9b-4f65-a672-57757ec55772.png	\N	2026-11-24 04:07:00.002043+00	2026-11-24 04:07:00.002043+00	2026-11-24 04:07:00.002043+00
8dc61012-dd39-4d06-9d29-7ca638b18a3a	c4147f75-f5a0-42ca-894a-e65cef0d85c6	assignments/c4147f75-f5a0-42ca-894a-e65cef0d85c6/873e18ae-f660-4c87-86f5-bc1f6ed1dae8.png	\N	2026-11-23 23:34:00.002591+00	2026-11-23 23:34:00.002591+00	2026-11-23 23:34:00.002591+00
976c7097-be91-49a9-8a81-8b8b3d40b08a	7ea1225c-9787-49c1-b894-8bcb223e5432	assignments/7ea1225c-9787-49c1-b894-8bcb223e5432/266c4fd0-4260-48d6-b1fe-200779d28faa.png	\N	2026-11-24 12:11:00.002095+00	2026-11-24 12:11:00.002096+00	2026-11-24 12:11:00.002096+00
9f628c22-c1bf-4d2b-8dbe-2b43e0de1464	6f6c5122-fb5e-4644-8207-135abe751e0f	assignments/6f6c5122-fb5e-4644-8207-135abe751e0f/0fd907d7-9078-4a10-a57d-18d059567d27.png	\N	2026-11-25 08:12:00.002468+00	2026-11-25 08:12:00.002468+00	2026-11-25 08:12:00.002468+00
7c77ae56-9af4-41f5-945a-ca64a43498b6	48a6dc9f-c5b2-4bf5-b1c7-7f84f8fefad5	assignments/48a6dc9f-c5b2-4bf5-b1c7-7f84f8fefad5/06ae3527-6017-4bfa-bb3a-d161ae46c94c.png	\N	2026-11-25 06:52:00.001832+00	2026-11-25 06:52:00.001832+00	2026-11-25 06:52:00.001832+00
5738c3cc-374c-4e8e-a399-8fb21f5f95c0	a606df57-e549-4d2d-9f15-ff5b19dcbddc	assignments/a606df57-e549-4d2d-9f15-ff5b19dcbddc/90fa2204-1bb5-413f-ad6c-9340d72d47cc.png	\N	2026-11-25 06:19:00.00232+00	2026-11-25 06:19:00.00232+00	2026-11-25 06:19:00.00232+00
2132cd49-144a-4ac3-a529-df04d28158c1	16470513-88f9-4b6f-9815-6630f1790cca	assignments/16470513-88f9-4b6f-9815-6630f1790cca/11d3612f-e33f-4977-9e9f-bd55a3863dfe.png	\N	2026-11-25 08:02:00.001956+00	2026-11-25 08:02:00.001956+00	2026-11-25 08:02:00.001956+00
a83f3b10-0968-4e36-ba7f-ecf25b4055b9	05e8979f-d80c-48e8-86af-44f4204ee611	assignments/05e8979f-d80c-48e8-86af-44f4204ee611/d277f9d2-3679-4054-ba2d-daf3c4f21487.png	\N	2026-11-25 06:09:00.002343+00	2026-11-25 06:09:00.002343+00	2026-11-25 06:09:00.002343+00
e19d180e-9d62-4810-98a5-ef16fdad4e93	18a57bdf-19ef-428e-b002-9a0b03b7ffb5	assignments/18a57bdf-19ef-428e-b002-9a0b03b7ffb5/8653e7b6-661b-4d27-aa5e-081f55c025d2.png	\N	2026-11-25 08:40:00.003042+00	2026-11-25 08:40:00.003042+00	2026-11-25 08:40:00.003042+00
dc2aa29f-f4db-4891-846d-a36a527edd03	c65522ae-70f6-4357-83b0-9726905807b8	assignments/c65522ae-70f6-4357-83b0-9726905807b8/706a1582-32d9-4832-88b0-3a3d53d82b54.png	\N	2026-11-26 06:38:00.002104+00	2026-11-26 06:38:00.002104+00	2026-11-26 06:38:00.002104+00
6ba1e56d-3a49-45ec-90ae-9efb3d467bcd	2f2e36d5-8691-47b1-abba-d0470a11479f	assignments/2f2e36d5-8691-47b1-abba-d0470a11479f/de8945c9-a405-44db-91ce-0614f699b57a.png	\N	2026-11-26 05:25:00.002579+00	2026-11-26 05:25:00.002579+00	2026-11-26 05:25:00.002579+00
b19c76d5-0029-4af7-b123-c0e7c58fcb06	53481de6-cf2e-49a1-8b88-2827b4a12651	assignments/53481de6-cf2e-49a1-8b88-2827b4a12651/4d4d50da-48b7-4417-8c63-60d396e25e74.png	\N	2026-11-26 06:38:00.002456+00	2026-11-26 06:38:00.002457+00	2026-11-26 06:38:00.002457+00
3a3cda12-fe62-4a98-bf8a-7414ba8cb8f6	577f9964-c12b-42cf-b365-ce0726147e31	assignments/577f9964-c12b-42cf-b365-ce0726147e31/ee4c9ed5-2137-4964-9d6a-b23f24b0959a.png	\N	2026-11-26 06:30:00.002365+00	2026-11-26 06:30:00.002365+00	2026-11-26 06:30:00.002365+00
368d2e60-1ac4-4efa-a59c-9696e41f99a9	9117e395-59f3-4ae5-bc30-98a27e23863f	assignments/9117e395-59f3-4ae5-bc30-98a27e23863f/8a743551-1258-481e-bac6-5ff1c3b40854.png	\N	2026-11-26 06:33:00.002467+00	2026-11-26 06:33:00.002467+00	2026-11-26 06:33:00.002467+00
e7a166a2-db56-4ca6-b631-c75d72be5736	6ee3e229-55c0-4fd4-958c-b5e7ffaba58b	assignments/6ee3e229-55c0-4fd4-958c-b5e7ffaba58b/e70f7ded-0ef2-418e-9e27-7c46e4b0ed16.png	\N	2026-11-26 05:00:00.002034+00	2026-11-26 05:00:00.002035+00	2026-11-26 05:00:00.002035+00
dd6ee5ee-632f-4a38-9368-037f3386db46	bbcfefe1-2da2-48b4-b55a-2aefbad44369	assignments/bbcfefe1-2da2-48b4-b55a-2aefbad44369/abe5d179-ed20-43a9-892c-f761972e51c8.png	\N	2026-11-27 07:18:00.002272+00	2026-11-27 07:18:00.002272+00	2026-11-27 07:18:00.002272+00
9b2812e3-80b3-4baa-a601-5aa99853cb3f	ae6f55fd-f54a-4722-8a8f-0a332b891886	assignments/ae6f55fd-f54a-4722-8a8f-0a332b891886/98feae55-5325-4178-a6b0-678aaa6cf8c1.png	\N	2026-11-26 09:49:00.002112+00	2026-11-26 09:49:00.002112+00	2026-11-26 09:49:00.002112+00
c70ce452-999e-421f-a25c-a711241bf19c	8be177fc-4f91-48d3-8a08-be01c3db8aee	assignments/8be177fc-4f91-48d3-8a08-be01c3db8aee/32e3aea3-cb42-4449-a9b5-7e81be95745c.png	\N	2026-11-27 05:02:00.001991+00	2026-11-27 05:02:00.001991+00	2026-11-27 05:02:00.001991+00
af371b49-537b-4983-8a70-bcf262786e73	c42cabdd-2118-4656-b3dd-fdaadad1a798	assignments/c42cabdd-2118-4656-b3dd-fdaadad1a798/f4ebecc1-c26f-4d4a-9425-f1eb1cf77b9b.png	\N	2026-11-27 07:06:00.002072+00	2026-11-27 07:06:00.002072+00	2026-11-27 07:06:00.002072+00
7eae1b1d-67d5-465e-b358-d6b360ec27ba	2c2b2385-efac-483d-b7be-b46e5baffc12	assignments/2c2b2385-efac-483d-b7be-b46e5baffc12/35967def-653a-4973-8690-09a6347154f5.png	\N	2026-11-28 07:28:00.001637+00	2026-11-28 07:28:00.001637+00	2026-11-28 07:28:00.001637+00
e60ef5f2-5383-4e37-9e78-dbba85cdc704	a62cc5a5-8e17-49cc-b966-842bd1730d24	assignments/a62cc5a5-8e17-49cc-b966-842bd1730d24/ec55f159-df99-49cd-8253-224d8fa8ef6a.png	\N	2026-11-28 05:24:00.001891+00	2026-11-28 05:24:00.001891+00	2026-11-28 05:24:00.001891+00
9bd464f7-5514-4270-9827-b2e8b5a8f240	bfff8ce9-0255-49e8-97da-6cf6cacf9e14	assignments/bfff8ce9-0255-49e8-97da-6cf6cacf9e14/83081dad-fd98-4fda-903f-5b454cdd9165.png	\N	2026-11-28 05:48:00.001784+00	2026-11-28 05:48:00.001784+00	2026-11-28 05:48:00.001784+00
162f7bbb-adcc-4c8e-a97c-1345a01d7ff5	41dc45f7-681d-4de1-84fd-08f3f348975c	assignments/41dc45f7-681d-4de1-84fd-08f3f348975c/d5fb84d9-30a2-4de1-bb09-c0266f9f0e3e.png	\N	2026-11-28 06:22:00.002206+00	2026-11-28 06:22:00.002206+00	2026-11-28 06:22:00.002206+00
fcb856b3-ab1f-4448-bb3e-6d6c17717234	7421f2e1-c0f4-4eae-a2d6-278eabe09cf3	assignments/7421f2e1-c0f4-4eae-a2d6-278eabe09cf3/cfd398f3-35cf-4f38-afd5-cf7b04f62edf.png	\N	2026-11-28 07:31:00.002182+00	2026-11-28 07:31:00.002182+00	2026-11-28 07:31:00.002182+00
deb9220e-d50e-4f9c-87c6-2af383d35a14	830c69f2-eae5-4db5-8f5c-41281b8341d9	assignments/830c69f2-eae5-4db5-8f5c-41281b8341d9/6ec81dab-1fcc-463e-a5e1-87bcb838e988.png	\N	2026-11-28 08:17:00.001697+00	2026-11-28 08:17:00.001697+00	2026-11-28 08:17:00.001697+00
c0964639-c890-44a3-8288-57de7ca722f8	57d99a00-f53d-47e1-99e5-af7b22121e1f	assignments/57d99a00-f53d-47e1-99e5-af7b22121e1f/a0a08b74-3a2a-46a8-b521-5e2dadea0170.png	\N	2026-11-28 08:27:00.002372+00	2026-11-28 08:27:00.002372+00	2026-11-28 08:27:00.002372+00
2c155189-46d0-4bc5-aab1-6ef0e27b1106	d8ebbcb6-1b96-4c72-a6da-fb3144adb130	assignments/d8ebbcb6-1b96-4c72-a6da-fb3144adb130/6f04d38d-03f6-4d1a-a1b4-d0705f830ca0.png	\N	2026-11-29 06:59:00.002081+00	2026-11-29 06:59:00.002081+00	2026-11-29 06:59:00.002081+00
634a27d7-bbb9-4e3a-aca5-493976f08f7c	89e71e07-2294-441c-bf25-c45577d66ff9	assignments/89e71e07-2294-441c-bf25-c45577d66ff9/1ecf093a-3087-4ed2-b799-967342c2ad45.png	\N	2026-11-29 04:28:00.002393+00	2026-11-29 04:28:00.002393+00	2026-11-29 04:28:00.002393+00
0608c5d1-e971-4980-b052-4ae8b0456a9b	435a365a-8932-4269-ae30-d1e70bacaeeb	assignments/435a365a-8932-4269-ae30-d1e70bacaeeb/c22c3512-c0a0-4de4-88e8-4451516bbebb.png	\N	2026-11-29 05:08:00.002074+00	2026-11-29 05:08:00.002074+00	2026-11-29 05:08:00.002074+00
63532da1-28d7-4225-ae08-1eefbba92f78	3924d592-3abe-475d-a586-fbaa653126c3	assignments/3924d592-3abe-475d-a586-fbaa653126c3/c06c57d2-2c34-4b3e-8dc1-b7d01f9bb447.png	\N	2026-11-29 04:33:00.002701+00	2026-11-29 04:33:00.002701+00	2026-11-29 04:33:00.002701+00
f5be2445-bbc4-4b43-b055-01a06f567fc0	278672a9-8d65-4a66-9408-0a98f0aa2ac5	assignments/278672a9-8d65-4a66-9408-0a98f0aa2ac5/cdbb80af-17cc-40c8-bb13-aafcbcc64018.png	\N	2026-11-29 08:07:00.002036+00	2026-11-29 08:07:00.002037+00	2026-11-29 08:07:00.002037+00
39155744-05b2-4700-b874-18c580fb7f6f	1db84b7f-0e8f-4367-8d08-0e5fd830a361	assignments/1db84b7f-0e8f-4367-8d08-0e5fd830a361/41b5bea5-49dd-4e86-aa5d-9c4e86055235.png	\N	2026-11-30 05:11:00.002183+00	2026-11-30 05:11:00.002183+00	2026-11-30 05:11:00.002183+00
e0e9696e-8156-4171-8d47-04755b11db86	53ea3836-9f93-401b-a079-1cb6a6f805a7	assignments/53ea3836-9f93-401b-a079-1cb6a6f805a7/1248d635-346b-4a46-bff0-b5af66f0e453.png	\N	2026-11-30 05:36:00.002263+00	2026-11-30 05:36:00.002263+00	2026-11-30 05:36:00.002263+00
13caa625-24b6-49ed-b4a1-bfcdd792d5a2	c25998ae-2360-477f-ab1e-a8a64d2c3861	assignments/c25998ae-2360-477f-ab1e-a8a64d2c3861/3c93299f-63fc-4d1f-94b9-74b94904eaab.png	\N	2026-11-30 05:12:00.00205+00	2026-11-30 05:12:00.00205+00	2026-11-30 05:12:00.00205+00
52bc7398-e51a-48ef-b62e-ef6e7c09327f	6db0d39f-0dc4-49c9-99b0-f5dae9f259b8	assignments/6db0d39f-0dc4-49c9-99b0-f5dae9f259b8/cb251a3b-6268-428b-a53d-50a580365fd1.png	\N	2026-11-30 13:17:00.001781+00	2026-11-30 13:17:00.001781+00	2026-11-30 13:17:00.001781+00
b3a945fe-2830-4f63-a783-e72938325b1b	08aadc68-5958-4659-9a9b-4f48240e5395	assignments/08aadc68-5958-4659-9a9b-4f48240e5395/7262ffeb-74dc-4eea-94c8-ae26c4278b91.png	\N	2026-12-01 07:23:00.001476+00	2026-12-01 07:23:00.001476+00	2026-12-01 07:23:00.001476+00
c830f4f5-59bc-46df-b50e-f6224dfa1d65	7050f9ec-8ec4-4a30-b2fc-7575bd15afe3	assignments/7050f9ec-8ec4-4a30-b2fc-7575bd15afe3/1c85db4d-1e15-4d1e-af02-116fa599a773.png	\N	2026-12-01 06:16:00.001657+00	2026-12-01 06:16:00.001657+00	2026-12-01 06:16:00.001657+00
7ce6e60e-8130-4b68-ab61-ded680d728fd	1b4bbc72-b3f9-452a-bf83-47c8910f26e5	assignments/1b4bbc72-b3f9-452a-bf83-47c8910f26e5/4828e8fb-69d9-4159-8eeb-039f7267a231.png	\N	2026-12-01 06:29:00.002419+00	2026-12-01 06:29:00.002419+00	2026-12-01 06:29:00.002419+00
0a69295f-6719-4638-855a-30f3cdf45331	863d9398-90f9-4be5-8511-46953d86736b	assignments/863d9398-90f9-4be5-8511-46953d86736b/4ff4c367-22cf-418b-845a-8ba18382bab9.png	\N	2026-12-02 09:09:00.002353+00	2026-12-02 09:09:00.002353+00	2026-12-02 09:09:00.002353+00
04ba627f-98d4-4b7e-9b1a-f3b10f3ca616	3cd874ef-37ad-421e-9c8e-76bea16b2677	assignments/3cd874ef-37ad-421e-9c8e-76bea16b2677/af632639-e57d-435a-bf3d-454d79232e6b.png	\N	2026-12-02 08:39:00.001442+00	2026-12-02 08:39:00.001442+00	2026-12-02 08:39:00.001442+00
fc744b9c-c4fe-4862-8551-fedf50458388	501e724b-5d54-4f51-8a57-ff07e0a00f26	assignments/501e724b-5d54-4f51-8a57-ff07e0a00f26/a3b756ad-f6c1-4b65-bc4e-4eae8f6565f6.png	\N	2026-12-02 04:44:00.00204+00	2026-12-02 04:44:00.00204+00	2026-12-02 04:44:00.00204+00
13c22f1f-31c5-4e75-9ab8-c549040f7273	d982b363-6882-485f-bad9-c31147f0244a	assignments/d982b363-6882-485f-bad9-c31147f0244a/71a8c486-2f68-4d36-a779-2627d52c07e1.png	\N	2026-12-02 07:02:00.001433+00	2026-12-02 07:02:00.001434+00	2026-12-02 07:02:00.001434+00
6aa370e4-9a57-46e1-a2ef-9532612c9619	f19480ff-9a3d-42f7-9f8a-b953915cff4f	assignments/f19480ff-9a3d-42f7-9f8a-b953915cff4f/8e97bd35-e2e9-4783-89f6-a44f3077d561.png	\N	2026-12-02 03:48:00.001898+00	2026-12-02 03:48:00.001898+00	2026-12-02 03:48:00.001898+00
eddace74-b972-4237-a75a-298567a05dad	70ad1556-e46c-4a6e-96f8-b1a3cce38d5c	assignments/70ad1556-e46c-4a6e-96f8-b1a3cce38d5c/daa6a53a-faa4-431e-879f-e2e7da54177d.png	\N	2026-12-02 08:06:00.002513+00	2026-12-02 08:06:00.002513+00	2026-12-02 08:06:00.002513+00
12e8c6fd-251c-49ee-98b7-e9caf26c9afd	7f04e500-7a00-4cbd-85f3-0ef1b37cd45c	assignments/7f04e500-7a00-4cbd-85f3-0ef1b37cd45c/1f191dce-a50a-4538-a1e5-396711801965.png	\N	2026-12-02 07:06:00.001996+00	2026-12-02 07:06:00.001996+00	2026-12-02 07:06:00.001996+00
b3c76bbc-ea23-4e0b-8e17-df7431bc741a	ef949efe-40c5-4f34-932f-dc7f21e031e6	assignments/ef949efe-40c5-4f34-932f-dc7f21e031e6/dbc2cacc-5685-4e34-b4ce-d59616a1f84a.png	\N	2026-12-02 07:35:00.001659+00	2026-12-02 07:35:00.001659+00	2026-12-02 07:35:00.001659+00
30cdffb5-6262-4366-8a4d-77311dd5b7fd	17e13665-f0e0-4dde-8fee-c9dfc14805df	assignments/17e13665-f0e0-4dde-8fee-c9dfc14805df/81a0e46b-08b8-4ea0-ab4d-3105b49dfc2d.png	\N	2026-12-03 06:07:00.005474+00	2026-12-03 06:07:00.005474+00	2026-12-03 06:07:00.005474+00
a4f816e0-c083-46a2-ae28-df3132e0d6a1	4ef755f2-eaeb-467a-a3ea-5b7ebaccd547	assignments/4ef755f2-eaeb-467a-a3ea-5b7ebaccd547/5371f525-49de-4b81-adb9-098dad775c3b.png	\N	2026-12-03 07:30:00.003791+00	2026-12-03 07:30:00.003791+00	2026-12-03 07:30:00.003791+00
28faa9b6-d828-4fe6-9fd6-15e268d3311c	577570ae-1d95-4399-b15d-9e25d4902898	assignments/577570ae-1d95-4399-b15d-9e25d4902898/3899fb1a-c2c6-41df-b8ac-6c7cd1fedcd9.png	\N	2026-12-03 04:29:00.002339+00	2026-12-03 04:29:00.002339+00	2026-12-03 04:29:00.002339+00
2e57697f-0857-4c1a-89ac-54ceff6be535	457219d4-9350-44c8-864a-d4b80cf141b1	assignments/457219d4-9350-44c8-864a-d4b80cf141b1/2e53144b-131c-4f36-8f6b-913f5cf20af8.png	\N	2026-12-03 07:23:00.002458+00	2026-12-03 07:23:00.002458+00	2026-12-03 07:23:00.002458+00
284182f4-e84b-4dcc-91b8-6dddf290df2b	cb98f463-e2b6-460e-bba9-18c0e0385430	assignments/cb98f463-e2b6-460e-bba9-18c0e0385430/ff807079-701e-45aa-9d4d-4332b906836a.png	\N	2026-12-03 05:07:00.002643+00	2026-12-03 05:07:00.002643+00	2026-12-03 05:07:00.002643+00
eed2aa71-14d6-4de0-a610-20bf56a90497	52fc6f2b-22cb-4424-a51a-0adb1675bcaf	assignments/52fc6f2b-22cb-4424-a51a-0adb1675bcaf/722a493c-b6c3-4caa-81a6-f869fa3b2471.png	\N	2026-12-04 06:52:00.00243+00	2026-12-04 06:52:00.002431+00	2026-12-04 06:52:00.002431+00
56ba32b5-df62-4d98-9767-5ebcb5ff87db	003083d1-fea2-4cd2-863c-c0a8f65c4929	assignments/003083d1-fea2-4cd2-863c-c0a8f65c4929/cfa285d4-8aa2-4645-b099-9882d141284d.png	\N	2026-12-04 06:21:00.001871+00	2026-12-04 06:21:00.001871+00	2026-12-04 06:21:00.001871+00
ebc25928-9f35-4411-8617-d3460d837981	a65de7c0-fbb0-4610-984f-c0c5f2085bfe	assignments/a65de7c0-fbb0-4610-984f-c0c5f2085bfe/fae6ce32-4915-411e-8962-ec814ed91279.png	\N	2026-12-04 04:41:00.001347+00	2026-12-04 04:41:00.001347+00	2026-12-04 04:41:00.001348+00
53787fb8-8c6a-4e07-aad8-ec17ee762332	a9bb09bc-7ad2-4339-975f-0b7784a394f3	assignments/a9bb09bc-7ad2-4339-975f-0b7784a394f3/a01afa6f-3367-4434-8cc8-8086298abe59.png	\N	2026-12-04 07:57:00.001876+00	2026-12-04 07:57:00.001877+00	2026-12-04 07:57:00.001877+00
b849a582-c7d4-4940-807b-b3c6185fd27c	9fa5c953-9d11-4f9b-8b9d-9c6468027447	assignments/9fa5c953-9d11-4f9b-8b9d-9c6468027447/8578cba0-c405-4777-ac75-5d54f9aaa43f.png	\N	2026-12-04 04:01:00.002615+00	2026-12-04 04:01:00.002615+00	2026-12-04 04:01:00.002615+00
b4f7bf1d-5bd6-4ab8-9d99-d3670becb2e3	eab70f34-9117-4156-a07b-808a26592c9a	assignments/eab70f34-9117-4156-a07b-808a26592c9a/a9cf0332-1dfe-4379-971b-64df0cbe294e.png	\N	2026-12-04 03:26:00.001672+00	2026-12-04 03:26:00.001672+00	2026-12-04 03:26:00.001672+00
a4193402-dc6d-439c-876e-c213c5d6e669	09f0ce3d-8c69-4452-9a3c-2c3f2444a2ee	assignments/09f0ce3d-8c69-4452-9a3c-2c3f2444a2ee/1140a6a9-83dc-4f8d-bf0a-701e6d1d63c2.png	\N	2026-11-07 05:10:00.002136+00	2026-11-07 05:10:00.002136+00	2026-11-07 05:10:00.002136+00
cda3ba86-5b26-499c-ba49-017afbcfc6a4	ccc446e3-4836-4aee-a2a6-da837f7778c1	assignments/ccc446e3-4836-4aee-a2a6-da837f7778c1/dea0ff37-fbd1-473a-aab6-1f8f2ad2f98c.png	\N	2026-11-08 06:28:00.001556+00	2026-11-08 06:28:00.001556+00	2026-11-08 06:28:00.001556+00
942a05ba-5344-4094-b25a-f95dd99b4cc7	399515c7-529e-4dd5-88c9-518fc35946e7	assignments/399515c7-529e-4dd5-88c9-518fc35946e7/406a3add-8446-4869-b504-2052582e1c69.png	\N	2026-11-08 04:45:00.001501+00	2026-11-08 04:45:00.001502+00	2026-11-08 04:45:00.001502+00
9beb5a69-eb75-4d65-846d-b96e0b5f159a	b90fb113-5dc5-46d0-8104-c8763485d4af	assignments/b90fb113-5dc5-46d0-8104-c8763485d4af/560b808a-a89e-4dc6-8dce-dad84d3a9b38.png	\N	2026-11-08 05:55:00.001747+00	2026-11-08 05:55:00.001747+00	2026-11-08 05:55:00.001747+00
4cdd009b-7aa3-4a54-8f0e-d1401d4a597b	b5b0e39f-2893-44de-bf96-6053c62d5565	assignments/b5b0e39f-2893-44de-bf96-6053c62d5565/d20e6cbe-a466-4264-9ff4-52ad7a7772c6.png	\N	2026-11-09 05:55:00.001616+00	2026-11-09 05:55:00.001616+00	2026-11-09 05:55:00.001616+00
7544e3d1-8bb3-4d0d-b4d1-f9a23f0c3876	029eb2fa-bb83-409e-bf84-8c075495ed7f	assignments/029eb2fa-bb83-409e-bf84-8c075495ed7f/94c517f2-585b-469e-8abf-3f15997f389d.png	\N	2026-11-09 06:03:00.001485+00	2026-11-09 06:03:00.001485+00	2026-11-09 06:03:00.001485+00
6a2f0393-08b9-40ae-b2e1-b6c830fcc583	92bdda50-b0b3-43ad-8d9e-459f12c472a4	assignments/92bdda50-b0b3-43ad-8d9e-459f12c472a4/e49181c8-8e43-4bba-ba97-3fe7a1febd45.png	\N	2026-11-10 05:17:00.002265+00	2026-11-10 05:17:00.002266+00	2026-11-10 05:17:00.002266+00
d2ae74c2-1aa2-47f5-a283-ead0254e4ac6	bb99ec20-39c0-4b9e-a84e-a4c8c3524530	assignments/bb99ec20-39c0-4b9e-a84e-a4c8c3524530/de36aecd-7f9a-4b44-8276-38640e82e9ff.png	\N	2026-11-11 06:05:00.002363+00	2026-11-11 06:05:00.002364+00	2026-11-11 06:05:00.002364+00
d0f40078-95a0-417a-9006-2b057c61fdb0	18cdde49-317f-4e7f-9ebb-047857e86da1	assignments/18cdde49-317f-4e7f-9ebb-047857e86da1/a49a8282-9d9a-45cb-9173-1394596ffd1f.png	\N	2026-11-11 07:41:00.002014+00	2026-11-11 07:41:00.002014+00	2026-11-11 07:41:00.002014+00
cbd54b52-b4f5-48c6-a975-5da57031201a	8223554f-69d0-4ef1-8c2c-abdb71691626	assignments/8223554f-69d0-4ef1-8c2c-abdb71691626/399a2283-7666-40be-a74b-6ddf0b5d55f0.png	\N	2026-11-12 08:04:00.002109+00	2026-11-12 08:04:00.00211+00	2026-11-12 08:04:00.00211+00
e1fc0df8-17a1-4be5-ab4d-f77fa8c099b8	7a5d03ea-68dc-41e2-be04-dc9027f16a61	assignments/7a5d03ea-68dc-41e2-be04-dc9027f16a61/54cf46b8-3776-4dfb-863b-08ef80c45fa0.png	\N	2026-11-12 06:58:00.00176+00	2026-11-12 06:58:00.00176+00	2026-11-12 06:58:00.00176+00
b19e1561-12df-491d-91f4-e49769b350b1	e590780b-99e5-4ff4-906e-d2da296c4455	assignments/e590780b-99e5-4ff4-906e-d2da296c4455/3253d7c4-4cfc-429b-9a3a-e309d02542df.png	\N	2026-11-12 08:41:00.002414+00	2026-11-12 08:41:00.002414+00	2026-11-12 08:41:00.002414+00
f822d11e-aa1c-4033-98e8-eb6882988c2d	adbbef12-509a-4e63-927b-d031e0eedf72	assignments/adbbef12-509a-4e63-927b-d031e0eedf72/9c454707-d717-419f-89c1-422009d81ca6.png	\N	2026-11-12 06:55:00.002378+00	2026-11-12 06:55:00.002378+00	2026-11-12 06:55:00.002378+00
50ee3f55-8ef4-4d7c-9466-10dacb92f884	d660ffb0-eda5-4720-8c28-3b6b96f38ec5	assignments/d660ffb0-eda5-4720-8c28-3b6b96f38ec5/b4daadc1-1daa-4042-a017-6e812b9f5fc8.png	\N	2026-11-13 07:19:00.001417+00	2026-11-13 07:19:00.001417+00	2026-11-13 07:19:00.001417+00
5fbccf70-d0c2-4847-ba4c-d1c3f103bac0	50c8cb4f-90cb-4f0f-bca5-a2c1259ff7a6	assignments/50c8cb4f-90cb-4f0f-bca5-a2c1259ff7a6/6056553d-9885-4aad-be5d-0810271b6020.png	\N	2026-11-13 05:13:00.001465+00	2026-11-13 05:13:00.001465+00	2026-11-13 05:13:00.001466+00
67b82ef9-6e41-4627-a55f-a36bb04e90a8	4769bba0-b3ea-45e4-85ca-a3d0b5e266dd	assignments/4769bba0-b3ea-45e4-85ca-a3d0b5e266dd/becd3683-f908-4ba7-8311-306c0a68d6bc.png	\N	2026-11-14 05:00:00.000997+00	2026-11-14 05:00:00.000998+00	2026-11-14 05:00:00.000998+00
07f30d83-d3a5-46ef-ac7a-a4b746ba364b	c8b272b1-861a-4b0a-af9a-b3d4f2a2a335	assignments/c8b272b1-861a-4b0a-af9a-b3d4f2a2a335/4a157e38-c2e6-4937-aafd-9ab8205db100.png	\N	2026-11-14 07:39:00.001245+00	2026-11-14 07:39:00.001245+00	2026-11-14 07:39:00.001245+00
ba780e17-12e2-4569-97be-fe22553ebef4	f587eb74-0d39-4922-9c79-f13566e3f939	assignments/f587eb74-0d39-4922-9c79-f13566e3f939/9e64d7e5-9b37-4a9c-b879-371916c64971.png	\N	2026-11-14 08:18:00.001844+00	2026-11-14 08:18:00.001844+00	2026-11-14 08:18:00.001845+00
ea01273e-b903-4cba-a77d-23773db3e754	3379b479-40b6-49ac-b22e-b54ba93e1013	assignments/3379b479-40b6-49ac-b22e-b54ba93e1013/b4014e51-ce2f-4ae4-b173-81cca3f9d768.png	\N	2026-11-14 05:54:00.00233+00	2026-11-14 05:54:00.00233+00	2026-11-14 05:54:00.00233+00
0de5dd21-6f55-485c-9225-fdf9bc253d7b	0c4bfc71-46d6-4d71-b1c4-799ce364eea4	assignments/0c4bfc71-46d6-4d71-b1c4-799ce364eea4/a02e2b0e-9f19-4c39-a141-0e764e29b880.png	\N	2026-11-14 11:38:00.001289+00	2026-11-14 11:38:00.001289+00	2026-11-14 11:38:00.001289+00
8564a3e5-67d3-4a0f-a3c8-c4bb02d62722	04351e36-f6e5-423a-986c-c15cbdcbbfaf	assignments/04351e36-f6e5-423a-986c-c15cbdcbbfaf/dff48ed9-4fd8-4637-94ed-e2eee35c2450.png	\N	2026-11-15 04:23:00.001707+00	2026-11-15 04:23:00.001707+00	2026-11-15 04:23:00.001707+00
799887ca-2e86-44af-9fe8-cd982bf32624	45259d9d-be44-4c51-afc9-e013484d91e7	assignments/45259d9d-be44-4c51-afc9-e013484d91e7/838c9868-95ee-4815-b158-968196ec195a.png	\N	2026-11-15 07:23:00.002094+00	2026-11-15 07:23:00.002094+00	2026-11-15 07:23:00.002094+00
5ac91a8d-6223-4a57-91ef-587562026f43	b12ff5bd-4ae8-48d8-b62f-bf46f1bf77c4	assignments/b12ff5bd-4ae8-48d8-b62f-bf46f1bf77c4/624d840d-1e44-442b-9c48-dce382fe23a1.png	\N	2026-11-16 05:49:00.002139+00	2026-11-16 05:49:00.002139+00	2026-11-16 05:49:00.002139+00
c3066fc4-93bb-4157-becd-b89a1d689db8	36dd65d9-2ed0-4f8a-bb9d-c8787d3497e2	assignments/36dd65d9-2ed0-4f8a-bb9d-c8787d3497e2/851466be-b784-4104-a589-ae057665c9a4.png	\N	2026-11-16 06:45:00.001647+00	2026-11-16 06:45:00.001648+00	2026-11-16 06:45:00.001648+00
abd7e873-5b26-4e18-bb3d-1a4c79f6d5f2	9dacd0b5-4356-48b4-9c8e-0e684e6bf7e4	assignments/9dacd0b5-4356-48b4-9c8e-0e684e6bf7e4/50d819ba-136f-4621-b78d-a2f97096e4d5.png	\N	2026-11-16 06:13:00.001503+00	2026-11-16 06:13:00.001503+00	2026-11-16 06:13:00.001504+00
49400c2e-a853-44ab-8750-28b446fccb93	82af069a-8c61-4833-9297-bb2df05ab475	assignments/82af069a-8c61-4833-9297-bb2df05ab475/929026c2-0319-4a86-b588-88d3c5f4306c.png	\N	2026-11-16 04:37:00.002215+00	2026-11-16 04:37:00.002216+00	2026-11-16 04:37:00.002216+00
9a2893b1-be48-447e-af22-6ae1bcc99a11	2ec82981-5e08-47e8-9a47-4068bfce1ecd	assignments/2ec82981-5e08-47e8-9a47-4068bfce1ecd/99b6d179-0ade-4e80-a60f-6f6323dd00aa.png	\N	2026-11-16 04:32:00.001645+00	2026-11-16 04:32:00.001645+00	2026-11-16 04:32:00.001645+00
ba97397e-0221-450b-a131-47682110719c	d709d6e1-c3e5-40f9-b5ad-4b2c118c2061	assignments/d709d6e1-c3e5-40f9-b5ad-4b2c118c2061/089f4d6d-93e0-4281-a4b9-f7981ca34360.png	\N	2026-11-17 05:56:00.00243+00	2026-11-17 05:56:00.00243+00	2026-11-17 05:56:00.00243+00
9047b7fe-4c60-4e4c-a139-e6e75c361d02	9daf098b-c2eb-4749-8208-ae7a8e21236c	assignments/9daf098b-c2eb-4749-8208-ae7a8e21236c/0b600f02-64bf-4b80-a003-b00dbca4dbe7.png	\N	2026-11-17 05:15:00.001927+00	2026-11-17 05:15:00.001927+00	2026-11-17 05:15:00.001927+00
b9ac4c45-63ea-4f31-b2a5-87926bece3d0	6f7b9dae-e41d-4d50-88b8-75ca8c887eb4	assignments/6f7b9dae-e41d-4d50-88b8-75ca8c887eb4/8894bc65-3725-46bf-8180-aae859e0cb10.png	\N	2026-11-18 05:49:00.001457+00	2026-11-18 05:49:00.001458+00	2026-11-18 05:49:00.001458+00
90dfbd15-6a67-45f6-87f3-8b90e4339dd8	aac5eca7-72ea-4a4f-a5ff-dea8558d79e3	assignments/aac5eca7-72ea-4a4f-a5ff-dea8558d79e3/4a53395d-05f6-4af3-a9fe-ca0045b4e536.png	\N	2026-11-18 08:00:00.001408+00	2026-11-18 08:00:00.001408+00	2026-11-18 08:00:00.001408+00
7a6a9e02-4489-4526-9893-6229151aaf5b	83c5c612-ff99-48c6-b91c-d5587c4d51a3	assignments/83c5c612-ff99-48c6-b91c-d5587c4d51a3/fe00e098-4bcf-4f8c-b05b-5fd84d26d655.png	\N	2026-11-19 04:52:00.002809+00	2026-11-19 04:52:00.002809+00	2026-11-19 04:52:00.002809+00
2a416c19-f10d-4cbe-bb93-8d12e73b7f00	8be38573-7c82-4c2d-838d-c8afb2859e61	assignments/8be38573-7c82-4c2d-838d-c8afb2859e61/7ce748b4-6329-4ac4-976c-cbf83846e401.png	\N	2026-11-19 04:46:00.002047+00	2026-11-19 04:46:00.002047+00	2026-11-19 04:46:00.002047+00
3a398824-ec1b-4d2a-bdc7-bb6fcd429ce1	dfd80c23-2a55-40d5-b283-2269bd4da77c	assignments/dfd80c23-2a55-40d5-b283-2269bd4da77c/7c6fd358-dfc7-4389-947c-59fecdf59c91.png	\N	2026-11-19 06:20:00.001941+00	2026-11-19 06:20:00.001942+00	2026-11-19 06:20:00.001942+00
9e062cdf-3aab-4fc1-b34c-05694da34b5f	669473af-c700-41ff-a7cf-af3b5acbe97d	assignments/669473af-c700-41ff-a7cf-af3b5acbe97d/456843b6-1f88-4dda-a0df-1462bc44da23.png	\N	2026-11-20 06:36:00.001826+00	2026-11-20 06:36:00.001826+00	2026-11-20 06:36:00.001826+00
e8817879-5a2a-4d4c-b233-6df6f4fbd133	59da14c4-7651-4bd4-bf97-2b61f758b60a	assignments/59da14c4-7651-4bd4-bf97-2b61f758b60a/75327af3-df21-4d80-bbf9-721c3cfc468b.png	\N	2026-11-21 05:54:00.004943+00	2026-11-21 05:54:00.004943+00	2026-11-21 05:54:00.004943+00
5a9d603d-1cbd-47ea-97a2-32907d1fc081	dcbab91e-f2cb-4cdc-a079-b291b0dfd6dc	assignments/dcbab91e-f2cb-4cdc-a079-b291b0dfd6dc/cda37a1d-ca69-431a-8bdb-bce30996f5ed.png	\N	2026-11-21 03:31:00.001427+00	2026-11-21 03:31:00.001427+00	2026-11-21 03:31:00.001427+00
ceb6fb2d-e4d6-4cb0-a20e-f9b2d6782925	759daaf5-eb7a-45d2-9143-13611b31ab1e	assignments/759daaf5-eb7a-45d2-9143-13611b31ab1e/0818c7a3-6322-43cc-8d6d-5c7a170ea049.png	\N	2026-11-21 05:47:00.002192+00	2026-11-21 05:47:00.002192+00	2026-11-21 05:47:00.002193+00
2a3c8009-5c1b-4c47-bc36-e2085686299a	ee42e1b9-f38d-459b-9e51-578b76748349	assignments/ee42e1b9-f38d-459b-9e51-578b76748349/aef748ed-0b2d-41ef-8460-3d27512c972c.png	\N	2026-11-22 07:00:00.002166+00	2026-11-22 07:00:00.002167+00	2026-11-22 07:00:00.002167+00
0bafafa1-e96f-4ac2-84f7-a227bb761f13	ebb956a6-a4ef-4878-b6c1-2bdd31c8146b	assignments/ebb956a6-a4ef-4878-b6c1-2bdd31c8146b/d0e1a2da-06b5-470f-857a-6c5f6221c0df.png	\N	2026-11-22 07:11:00.00241+00	2026-11-22 07:11:00.00241+00	2026-11-22 07:11:00.00241+00
05ecf7c1-d740-4dcd-9dfe-f557e095e388	5e7b79b4-a9f3-4343-88ca-f82dacfe0d2e	assignments/5e7b79b4-a9f3-4343-88ca-f82dacfe0d2e/11786260-1532-4f75-8bfd-700e12f9667f.png	\N	2026-11-23 06:50:00.002038+00	2026-11-23 06:50:00.002039+00	2026-11-23 06:50:00.002039+00
c9ddb9d1-66fc-4892-af60-b3353d70b8d6	c805df08-994a-4b56-9737-52a524734bf2	assignments/c805df08-994a-4b56-9737-52a524734bf2/0f165708-b1ea-4c78-8949-69d53815e6e9.png	\N	2026-11-23 06:23:00.001945+00	2026-11-23 06:23:00.001945+00	2026-11-23 06:23:00.001945+00
56a982cf-fd74-4ee3-9612-c9f56b0066e1	532dcdb7-e9e9-475e-8f8c-f1a9fd8e052b	assignments/532dcdb7-e9e9-475e-8f8c-f1a9fd8e052b/2bdd9778-46b4-4c03-962f-b017e7efbdd6.png	\N	2026-11-23 04:06:00.001602+00	2026-11-23 04:06:00.001602+00	2026-11-23 04:06:00.001602+00
84007c80-80a5-4e6c-bc1e-8a618501c77e	f44530d5-1a2d-4c3c-b2a9-9d1fc1350486	assignments/f44530d5-1a2d-4c3c-b2a9-9d1fc1350486/8a7d8d85-cdce-4717-b8f4-9988598bcec9.png	\N	2026-11-23 04:19:00.001915+00	2026-11-23 04:19:00.001915+00	2026-11-23 04:19:00.001915+00
d443587d-4593-4db1-8fa9-2ff94731f3cd	6e273203-cd8f-4739-9be6-434d8d44dbbd	assignments/6e273203-cd8f-4739-9be6-434d8d44dbbd/aeb7887b-8f49-4f7d-a337-2c7195cc7ca3.png	\N	2026-11-23 05:03:00.00231+00	2026-11-23 05:03:00.00231+00	2026-11-23 05:03:00.00231+00
5eba7dbc-4990-4b60-bee7-75280b6ee9ad	7c4c09fa-3756-4860-b9a3-c0682bc5f904	assignments/7c4c09fa-3756-4860-b9a3-c0682bc5f904/927b6a25-86a0-4406-ab11-630467d2e187.png	\N	2026-11-24 08:20:00.002649+00	2026-11-24 08:20:00.002649+00	2026-11-24 08:20:00.002649+00
07257e34-53b9-4ed2-9f47-e154b31f5eb9	1b6fe37c-ec6d-4786-b8ed-1fb4fd4f9dff	assignments/1b6fe37c-ec6d-4786-b8ed-1fb4fd4f9dff/f2b5d3b9-9a8a-4fc6-9ae3-95a95cdb0ebf.png	\N	2026-11-25 03:57:00.002076+00	2026-11-25 03:57:00.002076+00	2026-11-25 03:57:00.002076+00
68b5382d-fa62-422b-ad35-b87ccde09b6b	3e1109a9-b441-475d-bddd-1d3b688fdf7e	assignments/3e1109a9-b441-475d-bddd-1d3b688fdf7e/8d4720bb-113c-4b5e-8c1c-9c6ae96a8753.png	\N	2026-11-25 04:51:00.002425+00	2026-11-25 04:51:00.002425+00	2026-11-25 04:51:00.002425+00
a5428cfe-aca4-4d91-96a4-a0ab1b571ddf	d305f905-8edf-4309-8a58-fd2df54c3e23	assignments/d305f905-8edf-4309-8a58-fd2df54c3e23/9afe742b-2664-4120-8df6-b0e9582b6a26.png	\N	2026-11-25 06:38:00.001968+00	2026-11-25 06:38:00.001968+00	2026-11-25 06:38:00.001968+00
dd5b946b-f859-4e92-b3d6-0f7a71625ca2	4e12f132-84bd-498f-93f7-cfa0de4bbf7f	assignments/4e12f132-84bd-498f-93f7-cfa0de4bbf7f/8aad443d-7828-4007-b58a-2f984892b802.png	\N	2026-11-27 06:51:00.001483+00	2026-11-27 06:51:00.001483+00	2026-11-27 06:51:00.001483+00
f6c015ae-6a60-4d26-8bef-f9c3837c7461	5fba422a-196a-4df6-bd32-d682c80894ff	assignments/5fba422a-196a-4df6-bd32-d682c80894ff/9a9f03b4-87bb-40e4-8dce-5f38cad98ae6.png	\N	2026-11-28 06:33:00.001954+00	2026-11-28 06:33:00.001954+00	2026-11-28 06:33:00.001954+00
c2da7908-be30-4117-bd64-e248621c8ac8	0d78bb50-fbf6-4ba3-970f-237c250c0cd6	assignments/0d78bb50-fbf6-4ba3-970f-237c250c0cd6/767812fa-9362-4987-a683-d7a2f2423a15.png	\N	2026-11-29 07:20:00.001575+00	2026-11-29 07:20:00.001575+00	2026-11-29 07:20:00.001575+00
631aee67-ad18-4b0b-81f4-6fb0b2592b5b	30a984af-19a5-46d7-823b-663a37f97b24	assignments/30a984af-19a5-46d7-823b-663a37f97b24/8f5bda2d-f69e-49a3-b2e8-87111b4c5eb8.png	\N	2026-11-29 06:01:00.002796+00	2026-11-29 06:01:00.002796+00	2026-11-29 06:01:00.002796+00
9fcb048e-48db-4edb-ac67-c44b0d782f4c	d8794602-7f93-4436-886d-f8ccc125c27d	assignments/d8794602-7f93-4436-886d-f8ccc125c27d/f298ab25-77c3-4e52-af08-20db1557001b.png	\N	2026-11-29 07:05:00.002457+00	2026-11-29 07:05:00.002457+00	2026-11-29 07:05:00.002458+00
8168457e-0fb5-4063-be6d-121ca7ca65d9	a52fcb3f-cded-438d-9d50-42d055aa1c2e	assignments/a52fcb3f-cded-438d-9d50-42d055aa1c2e/097fc2a2-1f44-4874-87a1-53f1106cdd96.png	\N	2026-11-30 06:46:00.002003+00	2026-11-30 06:46:00.002004+00	2026-11-30 06:46:00.002004+00
feadfec3-18fc-47fc-92fa-f4e7fef4d979	76c66bd9-6ea9-4032-bfb3-6341fd97b03d	assignments/76c66bd9-6ea9-4032-bfb3-6341fd97b03d/1d5f89a1-6e56-42e4-aef5-88b1c0819ddd.png	\N	2026-11-30 07:28:00.001846+00	2026-11-30 07:28:00.001846+00	2026-11-30 07:28:00.001847+00
e06d0d7b-d614-4c67-9409-a32a21190d44	cd2ac775-96e8-4e3a-a844-f78f9835cf77	assignments/cd2ac775-96e8-4e3a-a844-f78f9835cf77/e5ebf69d-0c16-4352-808a-d423d62e8af7.png	\N	2026-11-30 03:38:00.00154+00	2026-11-30 03:38:00.00154+00	2026-11-30 03:38:00.00154+00
d1f5760f-06cd-4a5f-8be6-1851f0651917	26da0029-30e3-437d-a472-74ed0cb16fdb	assignments/26da0029-30e3-437d-a472-74ed0cb16fdb/f836a4b4-837d-46b3-826f-e2f5bce9476d.png	\N	2026-12-01 07:34:00.001579+00	2026-12-01 07:34:00.00158+00	2026-12-01 07:34:00.00158+00
0da0d187-0af9-4fce-aa46-44b7c7bb2385	410a6809-26f3-4ccc-a2ca-b07061f47bbf	assignments/410a6809-26f3-4ccc-a2ca-b07061f47bbf/a3ec3a16-0143-4a30-9227-11579bc8ef35.png	\N	2026-12-01 05:19:00.001708+00	2026-12-01 05:19:00.001708+00	2026-12-01 05:19:00.001708+00
9b07cd1c-2614-4f9a-915d-f71d91fc45e5	3da942d0-2670-4c04-9e73-7ca3a571893b	assignments/3da942d0-2670-4c04-9e73-7ca3a571893b/13961bde-93dd-468a-8e39-497fa03c2f0f.png	\N	2026-12-01 08:25:00.001803+00	2026-12-01 08:25:00.001803+00	2026-12-01 08:25:00.001803+00
8406e324-97f9-4be8-bc51-b6e2a0e1e119	9029684a-4439-4109-9eba-e0ad7b2dcd2c	assignments/9029684a-4439-4109-9eba-e0ad7b2dcd2c/f3acfcaa-782a-4392-89cc-e641bb0abaa0.png	\N	2026-12-01 06:20:00.00182+00	2026-12-01 06:20:00.00182+00	2026-12-01 06:20:00.00182+00
f55abb74-b4ae-4807-8b44-20a200e50ee3	1569b88a-7067-4004-bf8e-d8706c0b6366	assignments/1569b88a-7067-4004-bf8e-d8706c0b6366/e10c9107-afd7-454f-8b96-1cf069da6f45.png	\N	2026-12-01 13:41:00.001771+00	2026-12-01 13:41:00.001771+00	2026-12-01 13:41:00.001771+00
ed569108-3f5e-4630-8aa5-54d4f789ba9a	07d5971d-c6af-412c-a53c-dbcda0024813	assignments/07d5971d-c6af-412c-a53c-dbcda0024813/dad94cc1-2cb2-4ea8-a318-e7b8d85a0080.png	\N	2026-12-03 07:38:00.002003+00	2026-12-03 07:38:00.002003+00	2026-12-03 07:38:00.002003+00
eb632fda-bcd6-4426-9727-d7c8b6347519	4276f1cd-a762-4cdc-a021-a2c8c34c82c4	assignments/4276f1cd-a762-4cdc-a021-a2c8c34c82c4/3e345c32-1342-4911-a5d8-2538a097e59e.png	\N	2026-12-04 05:05:00.002192+00	2026-12-04 05:05:00.002192+00	2026-12-04 05:05:00.002192+00
47573b35-2cb2-4f61-b5ff-e503a162a25d	5e75aa1c-a86d-47e4-b971-db0106fbe822	assignments/5e75aa1c-a86d-47e4-b971-db0106fbe822/08e84f7e-c0ac-473a-9cea-7acbd7b43166.png	\N	2026-12-04 06:50:00.002126+00	2026-12-04 06:50:00.002126+00	2026-12-04 06:50:00.002126+00
82193a15-c158-4f9d-886c-cc5f909454c5	159f0f3e-1f1f-4fbb-a4ca-248aac4e6e4b	assignments/159f0f3e-1f1f-4fbb-a4ca-248aac4e6e4b/bed0e930-1173-4541-810c-14b6274dcad8.png	\N	2026-12-04 06:33:00.001338+00	2026-12-04 06:33:00.001338+00	2026-12-04 06:33:00.001338+00
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	create dispatch tables	SQL	V1__create_dispatch_tables.sql	622169515	dispatch	2026-12-04 20:56:50.981871	109	t
2	2	add parcel details to assignments	SQL	V2__add_parcel_details_to_assignments.sql	-174379231	dispatch	2026-12-04 20:56:51.123657	15	t
3	3	add parcel status to assignments	SQL	V3__add_parcel_status_to_assignments.sql	1408546475	dispatch	2026-12-04 20:56:51.155801	4	t
4	4	seed demo courier	SQL	V4__seed_demo_courier.sql	-357519094	dispatch	2026-12-04 20:56:51.166892	3	t
5	5	remove orphan demo courier	SQL	V5__remove_orphan_demo_courier.sql	-1224014215	dispatch	2026-12-04 20:56:51.190109	5	t
6	6	add failure reason to assignments	SQL	V6__add_failure_reason_to_assignments.sql	-75510496	dispatch	2026-12-04 20:56:51.202166	6	t
\.


--
-- Data for Name: processed_events; Type: TABLE DATA; Schema: public; Owner: dispatch
--

COPY public.processed_events (id, event_id, source, processed_at, created_at) FROM stdin;
\.


--
-- Name: assignments assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT assignments_pkey PRIMARY KEY (id);


--
-- Name: couriers couriers_pkey; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.couriers
    ADD CONSTRAINT couriers_pkey PRIMARY KEY (id);


--
-- Name: couriers couriers_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.couriers
    ADD CONSTRAINT couriers_user_id_unique UNIQUE (user_id);


--
-- Name: daily_stats daily_stats_pkey; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.daily_stats
    ADD CONSTRAINT daily_stats_pkey PRIMARY KEY (id);


--
-- Name: daily_stats daily_stats_unique; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.daily_stats
    ADD CONSTRAINT daily_stats_unique UNIQUE (date, courier_id);


--
-- Name: delivery_proofs delivery_proofs_pkey; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.delivery_proofs
    ADD CONSTRAINT delivery_proofs_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: processed_events processed_events_event_id_unique; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.processed_events
    ADD CONSTRAINT processed_events_event_id_unique UNIQUE (event_id);


--
-- Name: processed_events processed_events_pkey; Type: CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.processed_events
    ADD CONSTRAINT processed_events_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_assignments_courier_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_assignments_courier_id ON public.assignments USING btree (courier_id);


--
-- Name: idx_assignments_finished; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_assignments_finished ON public.assignments USING btree (status, updated_at);


--
-- Name: idx_assignments_parcel_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_assignments_parcel_id ON public.assignments USING btree (parcel_id);


--
-- Name: idx_assignments_status; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_assignments_status ON public.assignments USING btree (status);


--
-- Name: idx_couriers_status; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_couriers_status ON public.couriers USING btree (status);


--
-- Name: idx_couriers_user_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_couriers_user_id ON public.couriers USING btree (user_id);


--
-- Name: idx_daily_stats_courier_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_daily_stats_courier_id ON public.daily_stats USING btree (courier_id);


--
-- Name: idx_daily_stats_date; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_daily_stats_date ON public.daily_stats USING btree (date);


--
-- Name: idx_delivery_proofs_assignment_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_delivery_proofs_assignment_id ON public.delivery_proofs USING btree (assignment_id);


--
-- Name: idx_processed_events_event_id; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE INDEX idx_processed_events_event_id ON public.processed_events USING btree (event_id);


--
-- Name: ux_assignments_active_parcel; Type: INDEX; Schema: public; Owner: dispatch
--

CREATE UNIQUE INDEX ux_assignments_active_parcel ON public.assignments USING btree (parcel_id) WHERE ((status)::text = ANY ((ARRAY['ASSIGNED'::character varying, 'IN_PROGRESS'::character varying])::text[]));


--
-- Name: assignments fk_assignments_courier; Type: FK CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.assignments
    ADD CONSTRAINT fk_assignments_courier FOREIGN KEY (courier_id) REFERENCES public.couriers(id) ON DELETE RESTRICT;


--
-- Name: daily_stats fk_daily_stats_courier; Type: FK CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.daily_stats
    ADD CONSTRAINT fk_daily_stats_courier FOREIGN KEY (courier_id) REFERENCES public.couriers(id) ON DELETE CASCADE;


--
-- Name: delivery_proofs fk_delivery_proofs_assignment; Type: FK CONSTRAINT; Schema: public; Owner: dispatch
--

ALTER TABLE ONLY public.delivery_proofs
    ADD CONSTRAINT fk_delivery_proofs_assignment FOREIGN KEY (assignment_id) REFERENCES public.assignments(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict D3DcUo0uHhBkzsjYRWr7dUAg4KUffhS5ZXwWn7xI8WkBEM9TiQRsczpofgMEozN

