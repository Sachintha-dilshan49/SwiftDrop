--
-- PostgreSQL database dump
--

\restrict ZtfSmUhsahnnlZ2C1CUV24wJ22YWAuL3x0wEI8er4efl3kA40Lb3mlkuKTpnKzg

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

ALTER TABLE IF EXISTS ONLY public.merchant_webhook_endpoints DROP CONSTRAINT IF EXISTS merchant_webhook_endpoints_merchant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.merchant_orders DROP CONSTRAINT IF EXISTS merchant_orders_merchant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.merchant_api_keys DROP CONSTRAINT IF EXISTS merchant_api_keys_merchant_id_fkey;
DROP INDEX IF EXISTS public.idx_webhooks_merchant;
DROP INDEX IF EXISTS public.idx_merchants_user_id;
DROP INDEX IF EXISTS public.idx_merchants_status;
DROP INDEX IF EXISTS public.idx_merchants_reg_no;
DROP INDEX IF EXISTS public.idx_merchants_email;
DROP INDEX IF EXISTS public.idx_merchant_orders_tracking;
DROP INDEX IF EXISTS public.idx_merchant_orders_parcel;
DROP INDEX IF EXISTS public.idx_merchant_orders_merchant;
DROP INDEX IF EXISTS public.idx_merchant_orders_idemp;
DROP INDEX IF EXISTS public.idx_api_keys_merchant;
DROP INDEX IF EXISTS public.idx_api_keys_hash;
DROP INDEX IF EXISTS public.flyway_schema_history_s_idx;
ALTER TABLE IF EXISTS ONLY public.processed_events DROP CONSTRAINT IF EXISTS uq_processed_events_event_consumer;
ALTER TABLE IF EXISTS ONLY public.processed_events DROP CONSTRAINT IF EXISTS processed_events_pkey;
ALTER TABLE IF EXISTS ONLY public.merchants DROP CONSTRAINT IF EXISTS merchants_user_id_key;
ALTER TABLE IF EXISTS ONLY public.merchants DROP CONSTRAINT IF EXISTS merchants_pkey;
ALTER TABLE IF EXISTS ONLY public.merchants DROP CONSTRAINT IF EXISTS merchants_email_key;
ALTER TABLE IF EXISTS ONLY public.merchants DROP CONSTRAINT IF EXISTS merchants_business_reg_no_key;
ALTER TABLE IF EXISTS ONLY public.merchant_webhook_endpoints DROP CONSTRAINT IF EXISTS merchant_webhook_endpoints_pkey;
ALTER TABLE IF EXISTS ONLY public.merchant_webhook_endpoints DROP CONSTRAINT IF EXISTS merchant_webhook_endpoints_merchant_id_key;
ALTER TABLE IF EXISTS ONLY public.merchant_orders DROP CONSTRAINT IF EXISTS merchant_orders_pkey;
ALTER TABLE IF EXISTS ONLY public.merchant_api_keys DROP CONSTRAINT IF EXISTS merchant_api_keys_pkey;
ALTER TABLE IF EXISTS ONLY public.merchant_api_keys DROP CONSTRAINT IF EXISTS merchant_api_keys_key_hash_key;
ALTER TABLE IF EXISTS ONLY public.flyway_schema_history DROP CONSTRAINT IF EXISTS flyway_schema_history_pk;
DROP TABLE IF EXISTS public.processed_events;
DROP TABLE IF EXISTS public.merchants;
DROP TABLE IF EXISTS public.merchant_webhook_endpoints;
DROP TABLE IF EXISTS public.merchant_orders;
DROP TABLE IF EXISTS public.merchant_api_keys;
DROP TABLE IF EXISTS public.flyway_schema_history;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: merchant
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


ALTER TABLE public.flyway_schema_history OWNER TO merchant;

--
-- Name: merchant_api_keys; Type: TABLE; Schema: public; Owner: merchant
--

CREATE TABLE public.merchant_api_keys (
    id uuid NOT NULL,
    merchant_id uuid NOT NULL,
    name character varying(100) NOT NULL,
    key_prefix character varying(20) NOT NULL,
    key_hash character varying(64) NOT NULL,
    revoked boolean DEFAULT false NOT NULL,
    revoked_at timestamp with time zone,
    expires_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.merchant_api_keys OWNER TO merchant;

--
-- Name: merchant_orders; Type: TABLE; Schema: public; Owner: merchant
--

CREATE TABLE public.merchant_orders (
    id uuid NOT NULL,
    merchant_id uuid NOT NULL,
    parcel_id uuid NOT NULL,
    tracking_no character varying(50) NOT NULL,
    recipient_name character varying(150) NOT NULL,
    recipient_phone character varying(30) NOT NULL,
    dropoff_address character varying(500) NOT NULL,
    status character varying(30) DEFAULT 'CREATED'::character varying NOT NULL,
    fee_amount numeric(10,2),
    fee_currency character(3) DEFAULT 'LKR'::bpchar NOT NULL,
    idempotency_key character varying(100),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.merchant_orders OWNER TO merchant;

--
-- Name: merchant_webhook_endpoints; Type: TABLE; Schema: public; Owner: merchant
--

CREATE TABLE public.merchant_webhook_endpoints (
    id uuid NOT NULL,
    merchant_id uuid NOT NULL,
    webhook_url character varying(1000) NOT NULL,
    secret character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.merchant_webhook_endpoints OWNER TO merchant;

--
-- Name: merchants; Type: TABLE; Schema: public; Owner: merchant
--

CREATE TABLE public.merchants (
    id uuid NOT NULL,
    user_id uuid,
    business_name character varying(200) NOT NULL,
    business_reg_no character varying(100) NOT NULL,
    contact_name character varying(150) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(30) NOT NULL,
    address character varying(500) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    rejection_reason character varying(500),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT merchants_status_check CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'APPROVED'::character varying, 'REJECTED'::character varying])::text[])))
);


ALTER TABLE public.merchants OWNER TO merchant;

--
-- Name: processed_events; Type: TABLE; Schema: public; Owner: merchant
--

CREATE TABLE public.processed_events (
    id uuid NOT NULL,
    event_id uuid NOT NULL,
    consumer_name character varying(50) NOT NULL,
    processed_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.processed_events OWNER TO merchant;

--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	create merchants	SQL	V1__create_merchants.sql	16135107	merchant	2026-12-04 20:56:51.742278	66	t
2	2	create merchant api keys	SQL	V2__create_merchant_api_keys.sql	1894479372	merchant	2026-12-04 20:56:51.852166	11	t
3	3	create merchant webhook endpoints	SQL	V3__create_merchant_webhook_endpoints.sql	-1702115928	merchant	2026-12-04 20:56:51.878184	17	t
4	4	create merchant orders	SQL	V4__create_merchant_orders.sql	28251337	merchant	2026-12-04 20:56:51.901018	15	t
5	5	create processed events	SQL	V5__create_processed_events.sql	-475888314	merchant	2026-12-04 20:56:51.92115	5	t
\.


--
-- Data for Name: merchant_api_keys; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.merchant_api_keys (id, merchant_id, name, key_prefix, key_hash, revoked, revoked_at, expires_at, created_at, updated_at) FROM stdin;
a1065496-06fc-4096-8791-7ca3e11f9b6a	6deea212-1228-4179-bdc7-a0d21e8b48c4	Online store	sd_live_F2p8iJ_K	8b557b27033341a1587cb111edf96ffcca73224cf589c1bc90a9aaefd38e73cf	f	\N	\N	2026-10-02 14:31:00+00	\N
cad88d02-d4a0-4b51-9969-2db6abd8c041	836e02d6-c348-4c3a-a917-ef45779afdc3	Online store	sd_live_YKj9cQ8G	550fd578999853a602440d115af3af539c88294f5478a826994c6e46f96535cd	f	\N	\N	2026-10-12 06:24:00+00	\N
11b55084-1850-46d7-b27e-ceb5586548c1	314ed6fe-b5c4-467a-9adc-7df748091f73	Online store	sd_live_3hk196LJ	b4e69890b5e6b22da340965a0a15722b8f4e71c4591f8cc13bc16b29b50b8d8e	f	\N	\N	2026-09-20 15:12:00+00	\N
3cc14fa2-99c9-4b4d-8546-1b44fbd1360f	79e38397-6d63-4b8d-abbd-c0d3a79a1043	Online store	sd_live_S9eJknnK	388f9984ce48224c92b974b6524ed3b2f9ddbba43657f7699a5dc2975590f72c	f	\N	\N	2026-09-25 12:02:00+00	\N
0b9fc593-eb94-44fd-84d5-f971c478d66c	057e6dd7-d145-4cd8-834c-c1410b043bf1	Online store	sd_live_m_DKpet-	30ae883e4708faa6e3864bca64be88fee6da4fd303346022a83d492d59296883	f	\N	\N	2026-09-10 06:40:00+00	\N
8c93dd2c-1d45-4f70-8324-cd87dae3af0f	057e6dd7-d145-4cd8-834c-c1410b043bf1	Warehouse system	sd_live_dJrLfOz9	1f02ae49ab28e6c2f1278ad1c9d6255d9254917d9270563ce920307392267f85	f	\N	\N	2026-09-10 06:40:00+00	\N
c86bedbe-e074-4d61-97f0-95472f13ac04	016e2676-e3c6-484c-91d5-db6aa5b9499c	Online store	sd_live_p_ErkshM	88522f25e2aa1492066b99256f242f98c8f42128424def332b1e5f12004d7b30	f	\N	\N	2026-10-08 00:54:00+00	\N
\.


--
-- Data for Name: merchant_orders; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.merchant_orders (id, merchant_id, parcel_id, tracking_no, recipient_name, recipient_phone, dropoff_address, status, fee_amount, fee_currency, idempotency_key, created_at, updated_at) FROM stdin;
efe6b105-be42-47a7-9662-3e2d109358f0	016e2676-e3c6-484c-91d5-db6aa5b9499c	7887e618-009f-4d90-917a-3ae0e0b2d32a	SD-QAXH-W6RY	Mohamed Wijesinghe	0709796350	324 Matara Road, Galle	DELIVERED	910.00	LKR	order-af301316-4745-9c87-c094-f3168d60986a	2026-11-08 12:03:00.002501+00	2026-11-09 06:03:08.407919+00
7667683f-ff2c-4bf9-a85f-e1612760b2f7	057e6dd7-d145-4cd8-834c-c1410b043bf1	acc0e432-6a5e-4727-b42e-fb783aabb430	SD-54ES-LGQC	Supuni Bandara	0746921603	327 Main Street, Colombo 11	DELIVERED	810.00	LKR	order-4a69438b-1169-489e-e799-f1cf6e437c23	2026-11-07 13:12:00.00273+00	2026-11-09 05:55:08.447533+00
296e0d3d-7be0-4079-a869-5d8934e34aa2	6deea212-1228-4179-bdc7-a0d21e8b48c4	fdbf07b4-f33b-4f8c-8337-43800f693681	SD-9TYQ-K6D8	Lakshmi Fernando	0762663353	344 Main Street, Negombo	DELIVERED	810.00	LKR	order-77fea59e-8e11-b064-d8cc-7a822bfa4460	2026-11-09 11:05:00.002325+00	2026-11-10 05:17:08.354172+00
f3ca5d2d-7854-4e2c-bd1e-f7f7f8d469b9	6deea212-1228-4179-bdc7-a0d21e8b48c4	42c3cb99-6c42-4cae-8d7d-d60cad6cabfc	SD-2VZF-3C4S	Ruwan Jayasinghe	0742230345	258 Duplication Road, Colombo 03	DELIVERED	790.00	LKR	order-2cc2d58c-9356-6ef8-f097-832c3b144e8f	2026-11-19 11:16:00.002276+00	2026-11-20 06:36:09.140013+00
167d3dc4-8c50-4d78-bb96-ceec2563ee6a	79e38397-6d63-4b8d-abbd-c0d3a79a1043	bd110169-af60-4c8f-8ef5-945e75e6a96f	SD-HF32-TB6X	Sajith Jayasinghe	0709843157	278 De Saram Road, Mount Lavinia	DELIVERED	1120.00	LKR	order-406cd677-17e5-fbe4-92cd-d30092f845e9	2026-11-20 09:02:00.002911+00	2026-11-21 03:31:08.99136+00
84a8b84f-befc-4e15-9999-4345486fcea7	6deea212-1228-4179-bdc7-a0d21e8b48c4	2e2a64a4-34c7-4d69-b59e-4c9b1a375f1a	SD-VB2V-FUKL	Shehan Rahman	0766522503	196 Chatham Street, Colombo 01	DELIVERED	690.00	LKR	order-94f1e339-ff21-8b58-2e28-0a80a887890a	2026-11-06 07:26:00.007411+00	2026-11-07 05:10:08.602007+00
84f0267d-ea54-40af-829c-c45687ad081c	314ed6fe-b5c4-467a-9adc-7df748091f73	6d931488-bd40-4bd4-a13b-09f1c66c3c54	SD-L5NZ-S8JD	Sajith Sivakumar	0784147266	221 Dalada Veediya, Kandy	DELIVERED	810.00	LKR	order-3713e218-b8cd-ed73-d221-b044ee428a0b	2026-11-10 06:03:00.003177+00	2026-11-11 06:05:09.279067+00
ae62eae7-1ee9-4ac3-ad1d-9c0e67fd3188	836e02d6-c348-4c3a-a917-ef45779afdc3	f7e2eae1-d845-4147-b605-d60e0359deb4	SD-B96F-4RCN	Anjali Rajendran	0786929591	160 Stanley Thilakaratne Mawatha, Nugegoda	DELIVERED	520.00	LKR	order-fcf3c3c0-7c9c-0590-bedb-8e76dc3a2e51	2026-11-07 04:36:00.002901+00	2026-11-08 06:28:08.569646+00
a58b5fa3-d416-4388-a52f-8bb57d552186	314ed6fe-b5c4-467a-9adc-7df748091f73	558a0cff-1ea4-444c-9ba6-efd28f2020d5	SD-UAZY-6C7B	Supuni Liyanage	0747987879	20 Main Street, Negombo	DELIVERED	950.00	LKR	order-f19ce2c5-225f-63df-b216-8f096b5fd6ab	2026-11-07 07:08:00.002878+00	2026-11-08 04:45:08.518676+00
1ee8310f-e4d2-473e-84a8-0bcdeb5e0b3f	79e38397-6d63-4b8d-abbd-c0d3a79a1043	54684923-63fd-4518-9216-8b6ee5520300	SD-7C6V-ZRR4	Anjali Wijesinghe	0715873559	157 Thimbirigasyaya Road, Colombo 05	DELIVERED	850.00	LKR	order-8e4cdd9c-64fe-2319-6817-6ac9fdf8a74e	2026-11-07 12:18:00.003507+00	2026-11-08 05:55:08.48213+00
26b03b3a-c51e-4107-ad19-92f8ad82f94a	836e02d6-c348-4c3a-a917-ef45779afdc3	c856f4c0-c7b3-40ec-801c-aac7351f0cb5	SD-ZGSY-5P2R	Ravindu Peiris	0768539516	162 Galle Road, Dehiwala	FAILED	990.00	LKR	order-fe16f84b-8d62-0532-97a7-20f752051208	2026-11-10 04:30:00.003124+00	2026-11-10 12:14:08.310589+00
36a20450-6828-42c8-a221-2ae7e6378ab9	79e38397-6d63-4b8d-abbd-c0d3a79a1043	5bd3e993-aa3c-433a-b959-17e6aead572d	SD-7TFV-KTNK	Shehan Herath	0725910537	340 Peradeniya Road, Kandy	DELIVERED	810.00	LKR	order-d7a02113-0bb3-43cf-7800-2b99655ff380	2026-11-10 13:02:00.003317+00	2026-11-11 07:41:09.229309+00
fd4ed806-de92-4471-b7ee-6f982493be73	057e6dd7-d145-4cd8-834c-c1410b043bf1	4f058be4-48fe-45e3-b7c7-65a9d4ab0ba3	SD-JDC9-DXPD	Pradeep Rathnayake	0718485830	73 Prince of Wales Avenue, Colombo 14	DELIVERED	510.00	LKR	order-1898462e-8e04-e358-4d76-76f89c68452a	2026-11-11 08:46:00.003489+00	2026-11-12 08:04:09.195708+00
5a60a7d1-ec27-4545-9b48-c4aad200d4d0	016e2676-e3c6-484c-91d5-db6aa5b9499c	4e73ae40-adf0-4cf4-a473-e0df4b71554e	SD-KK8L-XJCM	Anjali Dissanayake	0719348440	287 Church Street, Galle Fort	DELIVERED	870.00	LKR	order-095c5fe9-3f6c-555c-511a-f8407d401674	2026-11-11 09:06:00.002613+00	2026-11-12 06:58:09.165356+00
4298030c-2763-4d68-bf50-2dede71a0a48	6deea212-1228-4179-bdc7-a0d21e8b48c4	b7288798-922d-400f-8785-863224b6dc06	SD-YSND-3SZJ	Anjali Silva	0780820881	261 Prince of Wales Avenue, Colombo 14	DELIVERED	650.00	LKR	order-0936ff1b-71d1-9424-593d-1a2b806a9bbc	2026-11-11 09:31:00.002274+00	2026-11-12 08:41:09.11322+00
0ba3d8d2-2e44-42b3-b84b-dce69a325b2b	836e02d6-c348-4c3a-a917-ef45779afdc3	222ae1d2-8879-4e19-8c8a-8920113d0bb8	SD-7X3X-J92X	Sunil Amarasekara	0782746654	81 Maradana Road, Colombo 10	DELIVERED	870.00	LKR	order-ba42553c-44cb-09a8-9f28-13be1edc1a84	2026-11-11 11:00:00.002507+00	2026-11-12 06:55:09.061092+00
4f9ccc4a-749e-4a39-adc2-a2f4340f2bb6	314ed6fe-b5c4-467a-9adc-7df748091f73	24604bdc-edc9-4a00-8652-f57948eb5a09	SD-7MY4-LJXY	Priya Wijesinghe	0760468591	3 Marine Drive, Colombo 06	DELIVERED	840.00	LKR	order-96f4dfbb-0787-3eaa-a2c6-d8bea28b2942	2026-11-12 08:30:00.002486+00	2026-11-13 07:19:09.029433+00
145882ba-24f4-4b79-b5a7-7a09b8ba907c	79e38397-6d63-4b8d-abbd-c0d3a79a1043	eb55c95a-8aa9-4210-8476-743b3060e34a	SD-ET3N-YYFV	Hiruni Mendis	0788906201	331 Main Street, Negombo	DELIVERED	810.00	LKR	order-f9f38a57-2f23-f0da-00b6-3f89c3721601	2026-11-12 13:27:00.001714+00	2026-11-13 05:13:08.985763+00
be3318bc-321b-4973-ae00-a5f7cada2ea4	057e6dd7-d145-4cd8-834c-c1410b043bf1	923db0e4-f6c2-471c-891b-0279bc0010e6	SD-V2WF-Y3QA	Tharindu Liyanage	0728510636	187 York Street, Colombo 01	DELIVERED	1490.00	LKR	order-27f1db64-daf7-fc14-e046-8eebbeaa6af1	2026-11-13 02:34:00.002872+00	2026-11-14 05:00:08.957326+00
40d59f47-bfc5-41cb-b63d-4be70e6438a3	016e2676-e3c6-484c-91d5-db6aa5b9499c	540f239b-673c-4f69-a3cb-25d7b64ef75d	SD-THKF-DZKE	Kasun Liyanage	0762726452	30 Church Street, Galle Fort	DELIVERED	830.00	LKR	order-a69cd690-9ff9-eb46-7cd5-53a89722bba6	2026-11-13 03:10:00.002335+00	2026-11-14 07:39:08.913423+00
3ae0c696-8f42-4cb6-94d3-45b9b3ab6561	6deea212-1228-4179-bdc7-a0d21e8b48c4	b7896fd5-c050-435c-8434-268e0037e8a3	SD-3REZ-RAST	Malith Cooray	0724785757	265 Galle Road, Colombo 04	DELIVERED	2290.00	LKR	order-4af74d82-206c-5e31-012c-47ae321f1dcc	2026-11-13 06:47:00.001964+00	2026-11-14 08:18:08.882745+00
3e7bb943-f38f-45ad-8b95-3ba27dd5eff4	836e02d6-c348-4c3a-a917-ef45779afdc3	619ad0ef-1803-40e8-b9bd-0491ec5b1f5f	SD-NKW3-GVXQ	Chathura Rajapaksa	0768870530	223 Main Street, Negombo	DELIVERED	870.00	LKR	order-dad65cae-1dad-4ec8-c1a8-0d8e6e040837	2026-11-13 12:42:00.002765+00	2026-11-14 05:54:08.839209+00
7309ed73-945d-466f-b193-c0e1c72c0ff7	314ed6fe-b5c4-467a-9adc-7df748091f73	57ecf3bc-5c5a-4208-ac1f-894de14febc4	SD-R4FZ-KQ8D	Nipuni Samarasinghe	0725172179	201 Main Street, Negombo	DELIVERED	970.00	LKR	order-346ae13c-b968-a129-3db5-c86a43263982	2026-11-14 03:07:00.002872+00	2026-11-14 11:38:08.803644+00
a72d9a65-dceb-400c-a70f-ca5afa549164	79e38397-6d63-4b8d-abbd-c0d3a79a1043	3172ec24-ba8a-4f4a-8119-eb19c738f139	SD-7HJJ-J2YZ	Anjali Liyanage	0769500812	186 Hotel Road, Mount Lavinia	DELIVERED	530.00	LKR	order-917e9d15-89be-17c1-0acd-7a8a9d194328	2026-11-14 08:12:00.00267+00	2026-11-15 04:23:08.761325+00
c86fb431-240f-4ba8-81e3-ede7ec639d27	057e6dd7-d145-4cd8-834c-c1410b043bf1	f49fc728-b1c3-4162-8a1d-ecc3436bbfd9	SD-YTL4-558R	Sahan Ratnayake	0787582224	214 Church Street, Galle Fort	DELIVERED	1010.00	LKR	order-c65eb134-4726-9cd5-e539-2f5bcbbb459d	2026-11-14 09:07:00.002652+00	2026-11-15 07:23:08.724166+00
77a8b9c7-7d24-46ff-bd7e-f64bbdc4fd97	016e2676-e3c6-484c-91d5-db6aa5b9499c	4110c64f-057e-4cdd-9da1-17d08cbc8ef8	SD-MPJT-B7Y9	Nipuni Rajendran	0728436360	338 Peradeniya Road, Kandy	DELIVERED	1420.00	LKR	order-b4bfd820-9351-fd72-5047-89f44b8b2655	2026-11-15 02:57:00.001649+00	2026-11-16 05:49:08.684666+00
772ac327-e7e1-4093-bf94-2dc4fd90a23c	6deea212-1228-4179-bdc7-a0d21e8b48c4	4932d393-ba51-4446-a222-97ac1fefb255	SD-N4BC-YL6S	Dulani Sivakumar	0777460837	142 Pita Kotte Road, Kotte	DELIVERED	1110.00	LKR	order-c9d58b53-5226-8296-cc54-57bb1e8187e9	2026-11-15 05:47:00.00269+00	2026-11-16 06:45:08.648358+00
4ded6043-55f7-4d6f-bff8-845e5307fbc1	836e02d6-c348-4c3a-a917-ef45779afdc3	325c130e-f5d6-4ed5-97b0-da1c9116fbf3	SD-D82L-ZMJF	Kavindi Mendis	0719011504	289 Stanley Thilakaratne Mawatha, Nugegoda	DELIVERED	1860.00	LKR	order-bed31bc2-665d-6db9-d40d-5305785fac61	2026-11-15 07:06:00.00238+00	2026-11-16 06:13:08.610694+00
80e39962-0dd6-4fa7-85f7-6bed399963fc	314ed6fe-b5c4-467a-9adc-7df748091f73	06d2bfec-5ae2-44e2-b7b7-4788022b48d0	SD-GSDQ-ZAN2	Sunil Mendis	0705098179	328 Prince of Wales Avenue, Colombo 14	DELIVERED	570.00	LKR	order-b052d170-e492-ca64-05fa-3dc916bbceb6	2026-11-15 09:47:00.00229+00	2026-11-16 04:37:08.573887+00
059aae79-7f55-4eda-9c46-b188e58f7396	79e38397-6d63-4b8d-abbd-c0d3a79a1043	0b94dba3-decb-4b78-9495-c27b642798b7	SD-J9V9-2XDD	Ishara Fernando	0723533502	119 Marine Drive, Colombo 06	DELIVERED	660.00	LKR	order-bc6ada50-c0e1-156b-af99-d01e9c411244	2026-11-15 12:39:00.002361+00	2026-11-16 04:32:08.537426+00
820926d4-9f0e-4994-bc7c-954ea06b6fad	057e6dd7-d145-4cd8-834c-c1410b043bf1	fd83513f-4b16-4ce3-8669-d135cb18ae12	SD-Q77F-WL6F	Dinuka Jayawardena	0708909025	43 Old Kesbewa Road, Nugegoda	DELIVERED	1090.00	LKR	order-1c2a4a31-5e1f-2491-012f-54d1d8d4f340	2026-11-16 08:08:00.002799+00	2026-11-17 05:56:08.502228+00
b2456553-fe76-404d-8150-d6858e8065fe	016e2676-e3c6-484c-91d5-db6aa5b9499c	867a0a24-b757-4d8a-9c51-1a739dc168d7	SD-WL65-F6LF	Anjali Nawaz	0784284161	157 De Saram Road, Mount Lavinia	DELIVERED	790.00	LKR	order-66d0c303-2f65-9ead-2b49-a2daee8fc4d9	2026-11-16 10:09:00.001846+00	2026-11-17 05:15:08.46573+00
ccd2db80-27a2-44f1-95b0-b3010c4a555e	6deea212-1228-4179-bdc7-a0d21e8b48c4	04d6853c-327a-4daa-a4d5-79533959af7f	SD-VT4E-SP3M	Dilani Dissanayake	0742758272	339 Flower Road, Colombo 07	DELIVERED	1360.00	LKR	order-1fb3059d-e53e-7448-97bc-2261023eaf42	2026-11-17 11:31:00.002435+00	2026-11-18 05:49:08.421768+00
e0767b5a-cdd1-4120-93c6-87d7928ff562	836e02d6-c348-4c3a-a917-ef45779afdc3	3a9d1510-a7f0-4d87-8667-531382b54d92	SD-RRYE-G4WB	Priya Dissanayake	0728124534	160 Ward Place, Colombo 07	DELIVERED	1290.00	LKR	order-9dba3264-ddb4-a562-fa85-6ef985e6a6c6	2026-11-17 11:53:00.002872+00	2026-11-18 08:00:08.375522+00
5535cd50-990c-4b45-9890-d667334d2dfa	314ed6fe-b5c4-467a-9adc-7df748091f73	41f060e9-1c4a-4055-a7e8-4dda87e5b1bc	SD-PZDM-WF2G	Supuni Sivakumar	0748242024	161 Peradeniya Road, Kandy	DELIVERED	730.00	LKR	order-9898bcc9-ca34-db97-5f2a-7d72d04e8be8	2026-11-18 06:58:00.002895+00	2026-11-19 04:52:08.329166+00
469ca753-b002-4896-be51-4870e664844b	79e38397-6d63-4b8d-abbd-c0d3a79a1043	ace57b20-19fd-4a80-865b-461369cf0e5c	SD-3JX3-CLKJ	Dilani Rajendran	0743784340	36 Prince of Wales Avenue, Colombo 14	DELIVERED	440.00	LKR	order-5ad58393-1885-c677-345e-775f07794e7b	2026-11-18 07:15:00.002652+00	2026-11-19 04:46:08.288781+00
c1a57444-8409-4080-ab7a-5d801f95d6e6	057e6dd7-d145-4cd8-834c-c1410b043bf1	47c59aea-00f7-4143-8974-de1b8fff6e46	SD-RLVK-XUB8	Mohamed Herath	0770828152	240 Parliament Road, Rajagiriya	DELIVERED	660.00	LKR	order-b7bd48a2-fccd-268e-8311-ddb81d2c4460	2026-11-18 12:22:00.002121+00	2026-11-19 06:20:09.218249+00
8407157b-f353-41b7-af4c-21d4ca1206e7	016e2676-e3c6-484c-91d5-db6aa5b9499c	cc894424-99fd-47a2-920d-e698bf49f29b	SD-77A6-AZW9	Hashini Samarasinghe	0703373622	266 Ramakrishna Road, Colombo 06	FAILED	690.00	LKR	order-81a12067-dd67-afd2-b224-79c70ecac43c	2026-11-19 06:49:00.002783+00	2026-11-20 08:33:09.180248+00
c74613da-c3f1-4e7c-8a38-3a13b5b282b5	836e02d6-c348-4c3a-a917-ef45779afdc3	40eec99a-1d00-44db-816a-7646cddf298f	SD-B7XE-CPGH	Nipuni Rajapaksa	0710936099	110 Hotel Road, Mount Lavinia	FAILED	1290.00	LKR	order-b2b86dba-f579-d3fb-eee8-de83e9b0a277	2026-11-20 04:30:00.002197+00	2026-11-21 04:57:09.098878+00
97154d4d-657d-4486-ac9a-ea842dbed11a	314ed6fe-b5c4-467a-9adc-7df748091f73	46278c01-f043-4461-8cf6-584c30329d8a	SD-HY7B-4BSU	Lakshmi Senanayake	0742387913	30 High Level Road, Maharagama	DELIVERED	1250.00	LKR	order-f05e00c9-8158-6a03-3a84-671b4517268e	2026-11-20 06:14:00.002828+00	2026-11-21 05:54:09.039329+00
5ecbf0be-a43f-4539-9f33-6265e96dcd02	057e6dd7-d145-4cd8-834c-c1410b043bf1	07950fb1-1bc8-4f46-aa19-9a44b9e7974b	SD-7WWA-5ASJ	Thisaru Silva	0725061099	25 Dalada Veediya, Kandy	DELIVERED	650.00	LKR	order-f8aa0905-88b0-1293-d4c8-aecf19f4cb38	2026-11-20 10:06:00.00178+00	2026-11-21 05:47:08.948369+00
1d470bb3-67c5-4105-94da-31edf7bbd69e	016e2676-e3c6-484c-91d5-db6aa5b9499c	d671bf9f-6912-44d1-b317-f5b3ceec34bf	SD-J9J4-PQ5J	Mohamed Abeysekera	0748714842	12 Nawala Road, Rajagiriya	DELIVERED	1140.00	LKR	order-63948cd2-b31e-a727-2bdb-a6f30e9165ee	2026-11-21 05:37:00.002215+00	2026-11-22 07:00:08.915371+00
3101810e-8868-448d-9a0f-ec4efbd1a6fe	6deea212-1228-4179-bdc7-a0d21e8b48c4	c8abdc43-bdc9-4b10-b3df-555acf03d393	SD-Z3ZW-DQ7H	Malith Silva	0778512003	128 Galle Road, Dehiwala	DELIVERED	1170.00	LKR	order-8b90ada9-9014-20ad-db14-5608e31430f8	2026-11-21 08:18:00.002828+00	2026-11-22 07:11:08.874287+00
25f93a0b-438a-4302-8f7a-1a2a01acd991	836e02d6-c348-4c3a-a917-ef45779afdc3	a1dd675d-f854-4d9a-87c2-b3a7cdc1ba6b	SD-PCYM-FUCD	Pradeep Silva	0764256402	13 Hill Street, Dehiwala	DELIVERED	780.00	LKR	order-d9fb0ec5-01a1-e20d-aaea-20e6044ff6a9	2026-11-22 03:44:00.002515+00	2026-11-23 06:50:08.842184+00
bcd09b12-96d2-4516-b0b8-3bdd12af4f1d	314ed6fe-b5c4-467a-9adc-7df748091f73	5d251682-4a19-429c-8ddb-09cb8d8e7a59	SD-FD8A-PLBQ	Senuri Rajapaksa	0742654922	42 Galle Road, Colombo 04	DELIVERED	770.00	LKR	order-337cface-c901-313d-0daf-a0466914104b	2026-11-22 10:24:00.002478+00	2026-11-23 06:23:08.808932+00
7115a36d-bfde-4db4-91bd-0b8a2b5ba6f8	79e38397-6d63-4b8d-abbd-c0d3a79a1043	07cab514-3739-4b1c-92ca-05c45f32cb40	SD-Z729-5RTY	Yasiru Senanayake	0707266328	47 De Saram Road, Mount Lavinia	DELIVERED	350.00	LKR	order-dbd122ca-23f2-8e6f-dedd-8c6cd174cafe	2026-11-22 10:28:00.00469+00	2026-11-23 04:06:08.773437+00
c15b12ae-29a9-475b-b15d-35aaef9ed136	057e6dd7-d145-4cd8-834c-c1410b043bf1	a0567a71-3595-4d30-ad7d-27dc91540c70	SD-WKNS-Z2KU	Kamal Dissanayake	0784349135	288 Lewis Place, Negombo	DELIVERED	770.00	LKR	order-a6ad77a6-8b37-894d-15af-a68f5ceda489	2026-11-22 12:33:00.002374+00	2026-11-23 04:19:08.733011+00
cb37e2de-3a89-4f80-8738-d47c8d61048c	016e2676-e3c6-484c-91d5-db6aa5b9499c	c0550ec0-9b18-45c1-b0ea-81b32be73a6f	SD-DLGR-R3BZ	Kamal Liyanage	0765935827	62 Main Street, Colombo 11	DELIVERED	810.00	LKR	order-7368c959-3129-f3ef-7bd4-80c4dafbc550	2026-11-22 12:41:00.002687+00	2026-11-23 05:03:08.702866+00
c081b78a-0952-43aa-8c1c-9b9f35405ae5	6deea212-1228-4179-bdc7-a0d21e8b48c4	329fb574-c8df-42cb-b84d-2babc519836c	SD-L3EE-E4BA	Tharindu Amarasekara	0775851101	22 Colombo Road, Negombo	DELIVERED	990.00	LKR	order-e32b4186-9ef6-4c83-f269-9b41518165f4	2026-11-23 12:27:00.003333+00	2026-11-24 08:20:08.660666+00
46b96b5d-d975-4f50-a7a6-5882a12d0486	836e02d6-c348-4c3a-a917-ef45779afdc3	cad5c05a-7240-44ca-9fb8-9c0a9a16468d	SD-PWYZ-RTRP	Dinuka Perera	0725341914	196 Hill Street, Dehiwala	DELIVERED	520.00	LKR	order-abcdd9f4-bcd5-f125-62b6-1c59583c8ae7	2026-11-24 03:17:00.002754+00	2026-11-25 03:57:08.622571+00
f90eb6bc-a9e4-4484-9521-82179a08473b	314ed6fe-b5c4-467a-9adc-7df748091f73	482ab31e-d5f1-432c-a6c7-c84318cdc086	SD-2UYV-NL6A	Mohamed Jayawardena	0727639426	214 Pita Kotte Road, Kotte	DELIVERED	930.00	LKR	order-c0973cdc-0f96-124b-65cb-c6e459e54feb	2026-11-24 07:09:00.002833+00	2026-11-25 04:51:10.592182+00
af85e3ba-3cdc-49f2-9d99-81c164b876a3	79e38397-6d63-4b8d-abbd-c0d3a79a1043	5433b979-692e-4ede-9e19-17a34d8e1a7f	SD-QNVB-76PC	Kasun Amarasekara	0782988159	63 Ramakrishna Road, Colombo 06	DELIVERED	1290.00	LKR	order-4d124abe-8baa-cc16-67f4-f121cbb7f4fe	2026-11-24 09:51:00.002636+00	2026-11-25 06:38:10.54736+00
9042491c-333e-4895-9931-239a6efd0e64	057e6dd7-d145-4cd8-834c-c1410b043bf1	256457a8-497c-440c-9594-e940bad68204	SD-K7BL-XWFD	Kavindi Rajendran	0726148765	71 High Level Road, Maharagama	DELIVERED	560.00	LKR	order-58ea1743-c08e-ae07-b891-a392f005368c	2026-11-26 03:20:00.00271+00	2026-11-27 06:51:10.519408+00
9fea2c64-1e76-4d0f-8ba9-c0cc1b05f476	016e2676-e3c6-484c-91d5-db6aa5b9499c	a4ea0208-4492-4741-8369-930ae37e387c	SD-CPA5-6UP8	Kumar Dissanayake	0749245321	295 Havelock Road, Colombo 05	DELIVERED	1660.00	LKR	order-49d138ad-f834-a890-d895-2d09aa9ca7c8	2026-11-27 07:51:00.002143+00	2026-11-28 06:33:10.477404+00
98314d46-5159-428b-8978-ee2c1a441f28	6deea212-1228-4179-bdc7-a0d21e8b48c4	7a85a978-dc40-49ae-83ed-50a79985da61	SD-CP9Q-QALJ	Senuri Silva	0710828238	176 Old Kesbewa Road, Nugegoda	DELIVERED	1170.00	LKR	order-a8ed2e83-3fc2-f16d-a2d4-d33a490b9e54	2026-11-28 04:42:00.00227+00	2026-11-29 07:20:10.43072+00
830bf1fc-7849-4f56-8cf2-fa503272dc2a	836e02d6-c348-4c3a-a917-ef45779afdc3	7f419491-1c68-472e-b1a5-3ff63c8c0863	SD-USPA-VW8U	Sahan Bandara	0748549742	256 High Level Road, Maharagama	DELIVERED	620.00	LKR	order-907e70d7-18d9-e3f7-63ff-3d2b1a853c76	2026-11-28 11:03:00.002535+00	2026-11-29 06:01:10.399701+00
65d23591-380e-486b-a68b-a94a7bdb22dc	314ed6fe-b5c4-467a-9adc-7df748091f73	482a20a2-958b-48b8-8409-29c69e1773c8	SD-QVQD-ZXMG	Sahan Silva	0740623452	303 Flower Road, Colombo 07	DELIVERED	2270.00	LKR	order-849b6be9-a155-219e-7fe2-98a03fa5f3b8	2026-11-28 11:24:00.002161+00	2026-11-29 07:05:10.364796+00
2c0f5f50-4628-48f1-ab20-dc6758b68c79	79e38397-6d63-4b8d-abbd-c0d3a79a1043	ee4339a6-78d2-4a4a-a32a-50576c90d7d2	SD-3JXC-6YSF	Malith Dissanayake	0728322488	85 High Level Road, Maharagama	DELIVERED	480.00	LKR	order-64cbc718-5d3d-0cd7-f9c1-691af2dc310b	2026-11-29 02:48:00.002055+00	2026-11-30 06:46:10.302018+00
6bc703d6-0c1f-4747-8eed-f26ad5fc848c	057e6dd7-d145-4cd8-834c-c1410b043bf1	0ff0fed8-acbc-4616-9cb8-d04fa3532ff3	SD-3VRU-GXWG	Dimuth Jayawardena	0788076243	193 Main Street, Colombo 11	DELIVERED	570.00	LKR	order-1c3a7051-0362-337c-35e0-ee5b3218eb85	2026-11-29 06:30:00.00276+00	2026-11-30 07:28:11.269763+00
0c7d60c1-e585-410b-b451-7a23c7904370	016e2676-e3c6-484c-91d5-db6aa5b9499c	fa086b5b-bc00-4a36-931e-9f5f4f73679f	SD-7QNC-5JGM	Ayesha Cooray	0774193038	128 Colombo Road, Negombo	DELIVERED	1090.00	LKR	order-b7d7ba8f-398d-6481-3281-c301e4e9f4c5	2026-11-29 10:20:00.002988+00	2026-11-30 03:38:11.221015+00
58d9a2be-ede3-4943-bedc-56f280e806e7	6deea212-1228-4179-bdc7-a0d21e8b48c4	f0937954-59c7-48af-a00c-ab16896b4971	SD-QYPK-Q4X6	Anjali Bandara	0702339414	27 Old Kesbewa Road, Nugegoda	FAILED	770.00	LKR	order-8fcce0f9-98e2-7fa9-a373-ec1b502f7ad1	2026-11-30 02:35:00.003001+00	2026-12-01 08:45:11.182797+00
7c1a40d8-586e-41d6-bbbd-99ced6fa9bba	836e02d6-c348-4c3a-a917-ef45779afdc3	43d329ee-33c3-4841-a29c-043751582f01	SD-HBXM-2F78	Chamari Rajapaksa	0709264143	300 York Street, Colombo 01	DELIVERED	470.00	LKR	order-07f33066-556f-a366-b80c-8ca4cc30565f	2026-11-30 03:22:00.00227+00	2026-12-01 07:34:11.139771+00
2692778c-1f0f-41ce-9366-07c3a5969e79	314ed6fe-b5c4-467a-9adc-7df748091f73	0c865547-2d6a-415a-8032-54a706917458	SD-C9KH-JUJB	Sahan Senanayake	0785145987	26 Station Road, Nugegoda	DELIVERED	1410.00	LKR	order-20eef4c6-03bf-e426-a9c8-50b8b1dc6c00	2026-11-30 05:16:00.002165+00	2026-12-01 05:19:11.092888+00
01cc6658-13ab-4f44-8a60-7745d4e2409b	79e38397-6d63-4b8d-abbd-c0d3a79a1043	7956d548-3b90-4a40-9e41-28f754376e3a	SD-ZHTU-TPYX	Pradeep Abeysekera	0764679215	43 Dalada Veediya, Kandy	DELIVERED	870.00	LKR	order-47a9e222-0725-ff12-7d9b-64d60330c275	2026-11-30 06:29:00.00267+00	2026-12-01 08:25:11.063612+00
594557ac-ad5a-40f4-8b25-24e8356bace8	057e6dd7-d145-4cd8-834c-c1410b043bf1	2c588129-e9f4-4a95-b0ed-6e737281f50e	SD-8CCQ-4NTP	Isuru Rajendran	0741771741	219 Havelock Road, Colombo 05	DELIVERED	680.00	LKR	order-2922b583-4e6e-3296-2c88-7998758b5ec6	2026-11-30 08:41:00.002194+00	2026-12-01 06:20:11.023786+00
29edaea9-2662-47db-913e-1bd156d94d7e	016e2676-e3c6-484c-91d5-db6aa5b9499c	4f996435-55ee-490a-a127-77d454691230	SD-3G2T-HJWM	Dilani Fernando	0784217089	216 Parliament Road, Rajagiriya	DELIVERED	970.00	LKR	order-05b792a8-fcca-a182-fece-40fd4fcc11a3	2026-12-01 02:43:00.001792+00	2026-12-01 13:41:10.992291+00
2325620e-5c06-415c-9ef3-6833000ddbc2	6deea212-1228-4179-bdc7-a0d21e8b48c4	341866dd-ee54-45cd-90a7-4030b0578729	SD-WFTG-SK8K	Nipuni Wickramasinghe	0771682242	178 Wakwella Road, Galle	FAILED	1100.00	LKR	order-4aea20cd-9604-7c89-802d-13e4bdeee796	2026-12-01 09:44:00.002078+00	2026-12-02 05:39:10.953653+00
f3447505-a301-47b1-8377-8c5e481b70e9	836e02d6-c348-4c3a-a917-ef45779afdc3	4d946f6a-ede4-49f1-a266-c8701adfc9ff	SD-PW6E-BJAL	Sanduni Rajendran	0763450437	224 Havelock Road, Colombo 05	DELIVERED	570.00	LKR	order-c3fcfc4b-1654-3eb6-3dfe-bb841bb9b777	2026-12-02 04:05:00.00197+00	2026-12-03 07:38:10.913793+00
12ce6340-55ce-4e8c-b197-2007761bb718	314ed6fe-b5c4-467a-9adc-7df748091f73	b960402e-ffbc-46fd-b3d0-90d8454d8bc8	SD-3SLA-PA4C	Sachini Rathnayake	0763239439	275 Galle Road, Dehiwala	FAILED	580.00	LKR	order-975d6c86-60bf-3873-9c95-61e3e0b71865	2026-12-02 11:32:00.002738+00	2026-12-03 07:01:10.876999+00
9691c58c-d5d8-46b8-8120-b0d27b35d709	79e38397-6d63-4b8d-abbd-c0d3a79a1043	5d382944-490c-4381-ad33-a43a671179c2	SD-B77X-VVP6	Dinuka Senanayake	0772156162	223 William Gopallawa Mawatha, Kandy	DELIVERED	650.00	LKR	order-9329f57b-da7a-15d2-747a-efc4ee3b2b10	2026-12-03 06:23:00.002031+00	2026-12-04 05:05:10.842515+00
3f6ad3d7-b2da-4e55-9567-35a2d1c62c5c	057e6dd7-d145-4cd8-834c-c1410b043bf1	9f67acdb-6773-4c96-b8ea-f0c9b4980dc5	SD-D3VC-5FR4	Priya Rathnayake	0781422584	109 High Level Road, Maharagama	DELIVERED	1250.00	LKR	order-540faaf6-e4c0-90a4-4d9f-cb4a06e4cb0d	2026-12-03 08:43:00.00253+00	2026-12-04 06:50:10.806896+00
540a26a3-0b95-456e-b824-8b14b9b4cd00	016e2676-e3c6-484c-91d5-db6aa5b9499c	89434ed7-e313-4463-b8c7-a51062124a40	SD-6XXZ-K6C4	Nadeesha Cooray	0785293326	252 Lewis Place, Negombo	DELIVERED	690.00	LKR	order-0086d2c5-4a56-3622-14a5-14da0929e180	2026-12-03 09:50:00.001831+00	2026-12-04 06:33:10.77036+00
9e587158-7fa6-4aab-af7d-5f43b0249393	6deea212-1228-4179-bdc7-a0d21e8b48c4	a10dcfd0-10a6-4ea4-a15f-0ed601a426b0	SD-RYF2-LYET	Lahiru Perera	0704128436	314 Galle Road, Colombo 04	IN_TRANSIT	990.00	LKR	order-2ecd3a68-2930-bb26-60fa-a433053a6e39	2026-12-04 05:49:00.002374+00	2026-12-04 09:25:08.72825+00
9fbff0b1-dbdb-4f1e-a944-54de2dc582c0	836e02d6-c348-4c3a-a917-ef45779afdc3	2ed241bc-2ed5-45e1-ad7f-ef24de423456	SD-4USL-WC39	Priya Samarasinghe	0712092465	18 High Level Road, Maharagama	IN_TRANSIT	1370.00	LKR	order-42e23fd2-3106-4c45-9b15-d17ea4f6c7d8	2026-12-04 06:10:00.002212+00	2026-12-04 10:09:08.705891+00
e58e4d52-98d0-49b7-9691-1c32edcc7a85	314ed6fe-b5c4-467a-9adc-7df748091f73	e388c7f2-a8d4-4c44-b287-7ed291bf81e5	SD-T9CC-Z9ZH	Ruwan Rathnayake	0761303469	192 Pita Kotte Road, Kotte	IN_TRANSIT	720.00	LKR	order-21257e51-efbc-2148-58cf-dda441eeef88	2026-12-04 08:29:00.001578+00	2026-12-04 13:21:08.687572+00
3bb99f74-ce6e-48c6-b9f3-efc24a44336e	79e38397-6d63-4b8d-abbd-c0d3a79a1043	daff4876-27bb-4637-80ab-476de63b2d2d	SD-KU4F-B2ZD	Kumar Fonseka	0728906850	7 Old Kesbewa Road, Nugegoda	PICKED_UP	1880.00	LKR	order-dec5a8d7-c3ca-63c7-6454-4ea088df831b	2026-12-04 17:01:01.00324+00	2026-12-04 20:04:08.685158+00
8c042e16-401f-47ce-a7a4-2305a116bdbd	057e6dd7-d145-4cd8-834c-c1410b043bf1	4bf9404e-77cc-4010-8267-f57cb9a93b47	SD-SPBF-X8UX	Kumar Gunasekara	0700482031	208 Parliament Road, Rajagiriya	PICKED_UP	1210.00	LKR	order-eb05ca26-758b-08e8-17ac-73560bae2674	2026-12-04 17:13:01.002513+00	2026-12-04 20:32:08.671984+00
1633d986-0e11-4ba1-af62-1f439c284426	016e2676-e3c6-484c-91d5-db6aa5b9499c	6cadee80-4ce2-4733-b508-d0ce7693cafa	SD-V8PN-V5MD	Chathura Herath	0708654467	182 Stanley Thilakaratne Mawatha, Nugegoda	PICKED_UP	870.00	LKR	order-b3dc0260-c8e2-b2f5-9238-79b4080772c8	2026-12-04 17:23:01.002365+00	2026-12-04 19:51:08.656978+00
dd976c47-9dfa-49f4-aa36-26b12796f39a	6deea212-1228-4179-bdc7-a0d21e8b48c4	54a89927-02c7-43a4-847c-8d3c0bfebf93	SD-M4YJ-3YV4	Sanduni Karunaratne	0717517692	321 Pita Kotte Road, Kotte	CREATED	690.00	LKR	order-f17381e9-f543-db2b-8e6c-51aacd80aca9	2026-12-04 18:15:01.002665+00	\N
614f5cab-45fb-4f81-965c-ceec05bfcdb4	836e02d6-c348-4c3a-a917-ef45779afdc3	8800b206-f8ba-49e8-b617-807bfec25894	SD-SUFM-S3DY	Lahiru Jayasinghe	0728553609	297 Galle Road, Dehiwala	PICKED_UP	500.00	LKR	order-ec6c96f4-f42b-e76c-1748-6c702cb185a6	2026-12-04 18:20:01.002335+00	2026-12-04 20:44:08.638026+00
\.


--
-- Data for Name: merchant_webhook_endpoints; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.merchant_webhook_endpoints (id, merchant_id, webhook_url, secret, is_active, created_at, updated_at) FROM stdin;
1b195529-bd12-46fc-8c07-1174e66718be	6deea212-1228-4179-bdc7-a0d21e8b48c4	https://example.com/swiftdrop-webhooks/kandy-spice-house	whsec_nM5grWRwoIfkV_N0nfjm8XQh13_4EPBMw_prpfv1_7o	t	2026-10-02 15:31:00+00	\N
61d292e5-9061-40ec-844d-c8ef323818c9	836e02d6-c348-4c3a-a917-ef45779afdc3	https://example.com/swiftdrop-webhooks/colombo-threads	whsec_L1ZLIppz9UIrwzTerd3PqKh6plg7hla_nLgemEdCmgc	t	2026-10-12 07:24:00+00	\N
2ee05e8d-bf88-4dfa-8434-d15a65978e27	314ed6fe-b5c4-467a-9adc-7df748091f73	https://example.com/swiftdrop-webhooks/techlanka-gadgets	whsec_ZUFFmw830zFEoYOon26QkdnO-c4-sReNrPA79EjKHmI	t	2026-09-20 16:12:00+00	\N
942dad78-4419-4d9a-a345-8cc7088f333b	79e38397-6d63-4b8d-abbd-c0d3a79a1043	https://example.com/swiftdrop-webhooks/ceylon-tea-corner	whsec_cA9mXIc5H5EV7R2MIB-MoylQgGDMUqqpzHolWXBUCvc	t	2026-09-25 13:02:00+00	\N
4337e7ce-766b-45a0-9872-ed65ae50bfde	057e6dd7-d145-4cd8-834c-c1410b043bf1	https://example.com/swiftdrop-webhooks/booknook-lanka	whsec_K_ZTd_bvtpey5knwcwBQu_yl6GXLkkuuaOEgbG9UcrA	t	2026-09-10 07:40:00+00	\N
c7d4191b-86aa-4126-82cb-f87a966e1f93	016e2676-e3c6-484c-91d5-db6aa5b9499c	https://example.com/swiftdrop-webhooks/galle-fort-crafts	whsec_5B0gnAStt61EVMfluNsBBtHoeKoP-kw6BIDo9WgPBc0	t	2026-10-08 01:54:00+00	\N
\.


--
-- Data for Name: merchants; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.merchants (id, user_id, business_name, business_reg_no, contact_name, email, phone, address, status, rejection_reason, created_at, updated_at) FROM stdin;
6deea212-1228-4179-bdc7-a0d21e8b48c4	74624803-bcff-4031-962a-bcd1602a2c44	Kandy Spice House	PV252555	Chamari Peiris	chamari.peiris@merchant.example.com	0782401774	51 Peradeniya Road, Kandy	APPROVED	\N	2026-09-30 16:31:00+00	2026-10-02 13:31:00+00
836e02d6-c348-4c3a-a917-ef45779afdc3	12829a55-3e0e-4dc9-a624-2c896d299463	Colombo Threads	PV389562	Sajith Karunaratne	sajith.karunaratne@merchant.example.com	0774891635	105 Maradana Road, Colombo 10	APPROVED	\N	2026-10-10 10:24:00+00	2026-10-12 05:24:00+00
314ed6fe-b5c4-467a-9adc-7df748091f73	932235d6-f4ea-4de1-b9d0-6a0a920c4ff5	TechLanka Gadgets	PV932564	Lahiru Senanayake	lahiru.senanayake@merchant.example.com	0770480984	180 Kollupitiya Road, Colombo 03	APPROVED	\N	2026-09-19 12:12:00+00	2026-09-20 14:12:00+00
79e38397-6d63-4b8d-abbd-c0d3a79a1043	824644d3-5ff4-4214-83c2-aa748b101515	Ceylon Tea Corner	PV702007	Lahiru Wijesinghe	lahiru.wijesinghe@merchant.example.com	0782262943	225 High Level Road, Maharagama	APPROVED	\N	2026-09-23 12:02:00+00	2026-09-25 11:02:00+00
057e6dd7-d145-4cd8-834c-c1410b043bf1	61113f5b-86e9-40e5-8cf7-1421d992c2a9	BookNook Lanka	PV575560	Chathura Perera	chathura.perera@merchant.example.com	0770943404	92 Havelock Road, Colombo 05	APPROVED	\N	2026-09-09 08:40:00+00	2026-09-10 05:40:00+00
016e2676-e3c6-484c-91d5-db6aa5b9499c	f4506832-5b73-4156-8cc0-b0891f8ba49b	Galle Fort Crafts	PV473435	Pradeep Wickramasinghe	pradeep.wickramasinghe@merchant.example.com	0760290556	229 Church Street, Galle Fort	APPROVED	\N	2026-10-07 11:54:00+00	2026-10-07 23:54:00+00
e7825381-1f79-4ba4-b9cc-65669b7fbcc4	d1a1fcad-77c8-4fd9-a74f-d158dadfe9ef	Negombo Fresh Fish	PV550730	Pradeep Rajapaksa	pradeep.rajapaksa@merchant.example.com	0726996524	231 Colombo Road, Negombo	PENDING	\N	2026-09-12 13:20:00+00	\N
00ba5078-7a2b-42da-8415-9c1746f36794	84b00ac6-d108-4169-8008-70bd2e2465bf	QuickFix Mobile Parts	PV632320	Oshada Weerasinghe	oshada.weerasinghe@merchant.example.com	0787692766	5 Parliament Road, Rajagiriya	REJECTED	Business registration certificate could not be verified	2026-10-07 09:56:00+00	2026-10-07 20:56:00+00
\.


--
-- Data for Name: processed_events; Type: TABLE DATA; Schema: public; Owner: merchant
--

COPY public.processed_events (id, event_id, consumer_name, processed_at) FROM stdin;
ececa1b8-69aa-4159-a6e3-6e6b58139ae7	f8d762ed-dbd9-4da3-8885-fbf9b58e5b26	merchant-orders	2026-12-04 20:57:36.404231+00
dd9f473a-4a01-459f-94d8-f04bb4c91363	97925d58-848f-42c5-a58a-32f55a1962d3	merchant-orders	2026-12-04 20:57:36.408952+00
c3f67134-8c35-4c23-8d80-d80c6f694ec0	3ae0a708-b543-465b-b729-8e69b68179f7	merchant-orders	2026-12-04 20:57:36.41276+00
e7f8db98-faf2-48f1-aa00-672a229d2319	81bb87e6-be13-439e-81c0-a236099e25e1	merchant-orders	2026-12-04 20:57:36.416351+00
94fb6519-29b4-460e-a2ea-c0877f8c034a	b10e2113-f461-4b89-8b4f-9ffd9254d3fb	merchant-orders	2026-12-04 20:57:36.419175+00
8fbb5464-58be-4a9f-acc6-8ee42ac0df01	9edb9228-a94e-44f8-b05e-eff99352f18b	merchant-orders	2026-12-04 20:57:36.42202+00
89f50ab3-333e-408a-bde9-597057e4a481	28260b83-b330-45cb-a457-23524ff76e78	merchant-orders	2026-12-04 20:57:36.424959+00
0548afdd-200a-4bb9-b5bd-c6d6fd10bc15	8d7c4cff-3723-4b72-9e5d-84cb6b3592e5	merchant-orders	2026-12-04 20:57:36.427598+00
68f58d71-584d-4926-87db-eae2671f4dab	59d2d453-0229-474a-8782-f6df2f5f7944	merchant-orders	2026-12-04 20:57:36.429896+00
290bc3b5-e41c-4533-965a-99512277264c	34115ed0-b183-460b-82f5-b0e3c3cfb6f9	merchant-orders	2026-12-04 20:57:36.4318+00
8f1d7bf7-d94b-4292-a74c-821376717267	7b383395-bbae-4e71-a068-e89714efe690	merchant-orders	2026-12-04 20:57:36.433985+00
901d43bb-66df-40a6-93f4-d2f90df0a170	84f76f54-5482-4856-8016-10656e8d72a2	merchant-orders	2026-12-04 20:57:36.435911+00
2909b025-090a-4816-abce-747693c941dc	24db1bf2-f0ed-4f08-8e0e-f823b757a3e3	merchant-orders	2026-12-04 20:57:36.437912+00
ad466ae6-c0e1-4774-a8d5-9b7078c0ce62	99655543-8962-4826-8f91-bac893036324	merchant-orders	2026-12-04 20:57:36.439728+00
c0d29f4a-83df-4ae9-b85b-9d4ea59f3bc9	21a0e00e-9d11-49bf-98a5-09ee57b63d51	merchant-orders	2026-12-04 20:57:36.441719+00
69a2e7a9-fd3e-444e-ace8-778ecf8445dc	d381edd1-ebf9-4af9-9f72-0573dced97ec	merchant-orders	2026-12-04 20:57:36.443891+00
d23b1cbb-029f-4db3-8a37-eb91f12dff50	17125793-9e41-4613-ac88-fb8c7af5ce32	merchant-orders	2026-12-04 20:57:36.446032+00
28279823-de47-423c-8b7f-defe9405cc1b	eb304663-c897-477d-b316-278d87c3603d	merchant-orders	2026-12-04 20:57:36.448473+00
cf70558f-1597-42a8-bd6f-1f0d915a5cab	b98d348f-2c91-4cf2-bd1f-122053a87d62	merchant-orders	2026-12-04 20:57:36.450521+00
1402f564-9cf2-403f-ab3c-acf6cf53902e	019926e5-883b-410c-9d19-6125e48d4c9d	merchant-orders	2026-12-04 20:57:36.452615+00
2b9e2bab-3f35-42ec-a496-579440480bd2	a08c55a7-4d09-4fa3-84ef-9d03ff14c32a	merchant-orders	2026-12-04 20:57:36.455297+00
bd0502c1-3ed9-4a22-8949-5305e76ebc04	0648e938-6751-4f70-9a6e-8bd8da7313fa	merchant-orders	2026-12-04 20:57:36.457402+00
cc475206-02c2-4071-83d3-abf2cf378bec	943e69b4-cf34-4963-98ae-4a7b81129dc7	merchant-orders	2026-12-04 20:57:36.460272+00
0d0b1ef3-8206-4511-99ef-258926758479	dcd3e05d-687f-404b-bfb7-81d9290b10ab	merchant-orders	2026-12-04 20:57:36.462394+00
034c9633-169e-4959-b11e-4139dfda2293	431612a0-171a-4991-b9ad-2b4fa98aebde	merchant-orders	2026-12-04 20:57:36.464295+00
1aa44bdc-f52e-4a24-a09c-645a505fa55a	d70e3ce6-7a06-45e4-9192-13bb72471842	merchant-orders	2026-12-04 20:57:36.466177+00
6b57c7f8-7032-4695-9aa2-8748b10d2ef7	3ad682f5-256a-4813-8dd7-e6e9671687e3	merchant-orders	2026-12-04 20:57:36.468311+00
46996147-8602-4945-a0b8-90f1c57890ba	3a12dd22-05c9-4c1d-826e-f373c0c1c7d3	merchant-orders	2026-12-04 20:57:36.470542+00
a243f2a2-7ac7-4639-a679-ac2d4343921d	514ca2a6-2e7f-4e14-9e59-baa0ce004d35	merchant-orders	2026-12-04 20:57:36.472831+00
d8558570-2dbd-481c-9c84-4e4fc05d0a2b	58a32e44-ace0-48ba-a104-a78033c668a5	merchant-orders	2026-12-04 20:57:36.474777+00
98733260-0a74-4af8-a152-6245fd116cee	2b08667c-3996-4f01-93d1-9d040a2b00ad	merchant-orders	2026-12-04 20:57:36.476602+00
f6bdf6cf-d79a-44b8-8b6c-88faabae7565	8520fd58-6896-4213-8837-2a3d8d393173	merchant-orders	2026-12-04 20:57:36.478567+00
cf48dd02-51be-4ec8-833c-5304033c2ca3	c795a996-edc1-4c7a-af7c-845d5f310715	merchant-orders	2026-12-04 20:57:36.480288+00
6f9b1445-fb41-4c84-9e2a-3c7a0b409213	7ef46a2a-023b-439d-bedb-1ea5def1edd3	merchant-orders	2026-12-04 20:57:36.482+00
5d6a08e2-7c7b-4e27-99de-cc5a352a15cc	618d41be-9573-4adc-b378-6347ac5dce67	merchant-orders	2026-12-04 20:57:37.436556+00
373ac2b8-9df3-4b0d-ba3d-2792e72bd481	bd50ff8f-33e8-477c-b1c6-f3dd780622c2	merchant-orders	2026-12-04 20:57:37.441987+00
4783403e-040a-4cdb-9bcf-91c549243d3c	3405ccc6-7b35-47da-8b4e-e9e614ee8fe5	merchant-orders	2026-12-04 20:57:37.44665+00
97049225-9df4-4218-b6db-9ba53429b60f	b4df62dc-7a4c-4b87-918b-819b0b65037a	merchant-orders	2026-12-04 20:57:37.451319+00
f66ac2de-4663-4f74-9426-bbdbab84cfb1	55cf4328-2cbb-4581-a8bc-bed10a4cda63	merchant-orders	2026-12-04 20:57:37.45428+00
cb3d7130-d7a3-4f13-b03d-8892301acafa	5fdaad7e-6730-435f-bdac-1e26887d22a6	merchant-orders	2026-12-04 20:57:37.456725+00
c788923c-d5da-4aaf-b3eb-3588ee40dc65	92224c35-40cd-4aca-9979-59cbe003382b	merchant-orders	2026-12-04 20:57:37.459014+00
07b6c899-9c89-469f-8272-156391b4941e	9445e9db-bf13-462b-82d2-8455ae30aeb5	merchant-orders	2026-12-04 20:57:37.461196+00
c3f98801-5ab5-4b67-ab10-92f61dea9bf9	c6ff9d3e-7466-4128-ab52-dec8d3ab55e6	merchant-orders	2026-12-04 20:57:37.463249+00
88ed30bf-2444-4c46-b990-ad95aa660646	7786c31c-ab55-41a2-be4d-b27b634f43e3	merchant-orders	2026-12-04 20:57:37.464904+00
3f11e59d-d351-4699-a858-51e7e193d12f	f49e6adf-8172-4f5b-af52-4c13caa1a065	merchant-orders	2026-12-04 20:57:37.466703+00
a86534f2-1250-448d-82fd-fd12e2a213a6	c220a23e-6680-4680-95c6-776cff732eb5	merchant-orders	2026-12-04 20:57:37.468458+00
64a0eeac-4817-4bd9-8c5c-fdcb40267325	29ef1e9d-8e95-49f4-acb7-9e844a1afe1e	merchant-orders	2026-12-04 20:57:37.470362+00
5f756587-fd1c-4c17-a710-065f9dcfc556	6b819e57-58fb-40f0-adfb-d50b0cc3686e	merchant-orders	2026-12-04 20:57:37.472341+00
6f941f67-b342-4da0-8ec1-ed6d0af11680	f30a6140-c0ab-4e25-afae-34449a494ae9	merchant-orders	2026-12-04 20:57:37.474268+00
e0dcf5b5-35df-4440-837d-6492fc3ee18c	1c68fc87-76bd-410f-8667-35717760b768	merchant-orders	2026-12-04 20:57:37.476145+00
52f222c6-828d-4577-8aa7-926f9129042a	0b12d7af-8b6a-4860-aec3-5d9e839b7314	merchant-orders	2026-12-04 20:57:37.477887+00
3f7c4119-9794-40d5-8584-6acb46d9155f	be9e6ef3-0b22-4f8a-980b-617ac3c3d9b7	merchant-orders	2026-12-04 20:57:37.479442+00
75c0e1b1-372f-4ec4-b0b4-1565080aadb6	d428191d-c3da-4f07-8c66-4639d87ae834	merchant-orders	2026-12-04 20:57:37.481138+00
577a454b-ed17-4b36-b240-c5d4b135b8cb	ef3b314f-6a5f-44a9-8f19-4dafb2c0d6b7	merchant-orders	2026-12-04 20:57:37.482866+00
e8af7ee2-10cf-45a6-9979-bef1c25e105e	47430924-973d-486a-ab8d-46a78f61bd35	merchant-orders	2026-12-04 20:57:37.484931+00
bc0fbb1a-8e38-4ac6-8e6f-eb840836aa2c	4e4d1d4c-9484-4665-87da-5e08009839da	merchant-orders	2026-12-04 20:57:37.486876+00
cab69c0a-892c-4b26-89d8-407fb79c2d8d	fa905102-2945-4fd5-9b21-f0e09149b098	merchant-orders	2026-12-04 20:57:37.488737+00
c78f9305-05a1-43d2-b44e-765d1e9cf7c5	8c28b54a-8cd0-43c3-84b1-87b99dcaefd5	merchant-orders	2026-12-04 20:57:37.490373+00
10b50b88-945c-4935-a452-cfda31b46ccb	5d8b9af6-b003-41c9-a9ae-6711b788f0f3	merchant-orders	2026-12-04 20:57:37.492166+00
c66bc0a4-2a41-41f1-aabe-ee880a971947	5c8da48f-fa3f-46ba-8675-85be5e945f30	merchant-orders	2026-12-04 20:57:37.49368+00
ea8be87a-9aeb-4cd5-a5ba-43c5e2f33254	028d3b85-b534-4c62-9bd8-2b50b63ef358	merchant-orders	2026-12-04 20:57:37.494903+00
ce8635d2-693e-4e80-a626-d9e13838a878	4be1f119-8d86-42dd-a6f9-133d3c691a5e	merchant-orders	2026-12-04 20:57:37.496329+00
d9476841-d93a-4880-a574-fe9ef7941cd1	864034c3-61c6-4460-ac66-7218c3c5fb9a	merchant-orders	2026-12-04 20:57:37.4979+00
3984f4e2-9be2-4a05-b276-738a5e9e14ed	5420c6e7-81ee-4682-a387-53e2105e9519	merchant-orders	2026-12-04 20:57:37.499537+00
21f467de-dc70-4393-a6c5-eafa0aeb8c87	802a631d-8079-4ce4-bf2b-05acadf4cc8d	merchant-orders	2026-12-04 20:57:37.501643+00
ecb517d1-cae1-47d7-82bf-c4b3506d94b5	ca09e45b-0783-4982-a156-f4431203982e	merchant-orders	2026-12-04 20:57:37.503252+00
f6757042-06dd-4a2a-b839-ba5fc2c24521	7eb97261-517d-4669-aaee-613a541524ec	merchant-orders	2026-12-04 20:57:37.504656+00
5e7c7ff5-76d5-4c8a-a33c-ed097c099426	7ddea542-54f0-4864-a45b-114edfc8fed4	merchant-orders	2026-12-04 20:57:37.506183+00
0d16dedd-b321-4c51-9054-30107fd5b81d	f3ba57e2-0fac-4f57-b268-4d738b2497ce	merchant-orders	2026-12-04 20:57:37.50823+00
04d47b2a-649b-4c09-9727-bd9281ac400d	b4bbe2a1-85d0-408c-bb0d-43dd66572385	merchant-orders	2026-12-04 20:57:37.510328+00
ede82a32-91d0-447a-8746-db07b2a07ac6	e410c1a2-ad67-4855-b42a-54923de1e4dd	merchant-orders	2026-12-04 20:57:37.512245+00
bb8fc9c1-b6ec-43b0-b007-9ba860e7046d	d3edee64-9d8c-4740-a1b5-5d9a58e6450b	merchant-orders	2026-12-04 20:57:37.514106+00
62b26ae4-b5ed-4272-a210-8a520bfc2ac0	8885afb4-3cd0-4eb7-8357-96348ce6f0e7	merchant-orders	2026-12-04 20:57:37.515847+00
6f8eac2e-7f9b-4514-b6f0-0213d620a84d	edf94709-f51a-4df6-8901-1765c8adae66	merchant-orders	2026-12-04 20:57:37.517556+00
a8be1ca8-c3c3-403b-845d-8466b7068552	fdaa943e-da7e-425f-ba41-e457fba6ecad	merchant-orders	2026-12-04 20:57:37.519187+00
192d82c3-f289-4e68-abe3-4f80c4c234c0	7f5eba24-4c06-4178-90de-138580af6502	merchant-orders	2026-12-04 20:57:37.520587+00
f7bc2e44-d869-4cfe-9404-f7382d8b2651	997ac714-c139-4162-bf92-5ab471a444c2	merchant-orders	2026-12-04 20:57:37.521956+00
bc68ec30-95a2-454a-bda4-0610997023cb	28c6fa05-cc61-4fb8-9634-3aff2a41cdfd	merchant-orders	2026-12-04 20:57:37.523433+00
4d891cc9-50da-45a9-837d-9c536f23b243	6d7f0084-f75d-4830-ac42-ce2f4c79bc73	merchant-orders	2026-12-04 20:57:37.524826+00
a6370824-fd4a-4b1c-8bae-40a39d8c667f	961a7cd4-a94b-48a4-8234-14761fa684a1	merchant-orders	2026-12-04 20:57:37.526062+00
6adea35c-fef7-47e0-88c1-a2fd86ed4611	9cd2c966-10a8-4fed-9708-862cdecddd8f	merchant-orders	2026-12-04 20:57:52.915754+00
0d3c97bb-588f-451c-a4ba-926e0113250d	c6f07dde-c531-4ce5-b59a-bb0c969766b3	merchant-orders	2026-12-04 20:57:52.921095+00
e4c65b53-d47f-4563-ae5a-513177384d0c	e32150cc-0cac-4e89-ad11-5f4c210cf450	merchant-orders	2026-12-04 20:57:52.92427+00
f66e84dc-9035-4a30-a4e2-b747c2f8f9df	e3ff7dea-b37c-4481-bf9b-73e72df32319	merchant-orders	2026-12-04 20:57:52.929869+00
79678cb5-c13e-4390-8d4a-da83b32682a7	fff4bb32-42ac-4771-9fb8-f98c24ad392e	merchant-orders	2026-12-04 20:57:52.934636+00
98788696-af9f-4850-9257-1361f3d2d006	9a06ec8a-3440-495d-9dfd-0cfa3c3bb12d	merchant-orders	2026-12-04 20:57:52.938702+00
bb7d7834-bf7e-4ee6-9759-a77a2cd062f2	9409f1d1-9afe-4965-841a-61682bf2f0b1	merchant-orders	2026-12-04 20:57:52.941881+00
e024c25e-8fa5-4f24-ba12-2f9955fd8096	bfaeacdb-fa0d-4d30-a982-9020b1218889	merchant-orders	2026-12-04 20:57:52.944573+00
a2d85114-bdaf-4dac-b1e3-23e45ca89f20	b7185564-e4cc-4107-a711-5cc81b5ad128	merchant-orders	2026-12-04 20:57:53.972047+00
c0c2e9a1-e1e6-4811-b4a9-6d8f39ba2c8c	0a9355a7-2072-41c2-a89d-9ae92fa893c3	merchant-orders	2026-12-04 20:57:53.979284+00
56a5c7c0-7e11-4eed-9ccf-c78fba2bca7e	e93b379a-32dc-43eb-9e65-b25408f9bcf9	merchant-orders	2026-12-04 20:57:53.982684+00
1df83902-b746-44ac-bc06-01be63af4ed0	81252cc3-c760-4a50-bc03-13fdb665b532	merchant-orders	2026-12-04 20:57:53.985671+00
91eb66c4-1448-440d-90ee-3c2ca6c59dff	bf903364-8bc4-43bb-8de7-018122088de6	merchant-orders	2026-12-04 20:57:53.988521+00
1922ffde-0b0f-4ec3-8abb-9ce585b0c078	a95b2e02-132c-4656-9346-6b3398264356	merchant-orders	2026-12-04 20:57:53.991331+00
ba6f071e-1ce3-4c34-842a-df40bad8d595	7595e8a9-04bd-458b-9f9f-22a441794dd7	merchant-orders	2026-12-04 20:57:53.993945+00
00c23962-7984-46d5-b417-cd9328bc7f07	3765a375-449e-483a-8227-1a6260a9b4cb	merchant-orders	2026-12-04 20:57:53.996522+00
46946cea-572f-49cb-9ab6-1ffaab3b6915	205242c4-fe7d-452c-ada8-983e7b989b07	merchant-orders	2026-12-04 20:57:53.998645+00
63f3a1e7-648d-410c-9260-63dbaf7cf0a7	1866fac7-e9a6-4113-bd81-748e4f4991d2	merchant-orders	2026-12-04 20:57:54.001005+00
9103ffd6-da13-4039-b763-6ffdced2a350	f8ee4137-64ac-4697-907c-fec842dc9acc	merchant-orders	2026-12-04 20:57:54.003337+00
39189793-2832-4b8e-974e-8133ea96db02	cc7aea2f-e771-4623-b9a9-04a814679014	merchant-orders	2026-12-04 20:57:54.00581+00
7752a089-95b3-45ca-9f9e-177a264266fc	0e0b3e36-43dd-467b-8cee-9a48146bec56	merchant-orders	2026-12-04 20:57:54.007964+00
959edbde-7a4e-4cf4-bf68-d64c460d4df1	8f31e764-f973-4b8f-9d54-fd93972a0b3f	merchant-orders	2026-12-04 20:57:54.010244+00
e5788eab-670d-4f3c-b6d6-86635520a48f	63ca2049-25bf-48e2-b04c-c7df5d7974c8	merchant-orders	2026-12-04 20:57:54.012394+00
76fb1d65-2431-4890-b387-0c38c219874f	9928c1c2-2c03-4e91-bebc-62898e2d7707	merchant-orders	2026-12-04 20:57:54.014249+00
4b30e571-f031-4782-af61-6f6f01346159	a199f976-9be8-4fe3-9af7-c952eb15a663	merchant-orders	2026-12-04 20:57:54.016029+00
9c3c8f16-9f34-4318-892d-648d7749a907	1973a32a-de05-487d-b506-05628a724258	merchant-orders	2026-12-04 20:57:54.017976+00
94c1ae38-3568-42b4-9740-e748b787fb55	cbf49f80-5950-42ba-9389-97ea8b898e64	merchant-orders	2026-12-04 20:57:54.019844+00
ea183efe-485c-4cef-88b6-a53b20aed04c	cc63d691-0deb-40ad-bb85-0e1044c7e67c	merchant-orders	2026-12-04 20:57:54.021783+00
c5757b41-adff-4d44-a1db-c31c4486b2bd	5b23ddb3-c016-423c-82dd-2aab2e22fe11	merchant-orders	2026-12-04 20:57:54.023856+00
25461483-1df7-4aee-97e5-4981f1236c01	ee7aa47e-2e30-4fc3-8c19-70e7b7ef15d7	merchant-orders	2026-12-04 20:57:54.025691+00
53969c58-2e92-4a07-a227-9a5cb8c42dbc	ea8d4b60-dd85-4a18-86d2-a04117e9ce21	merchant-orders	2026-12-04 20:57:54.027345+00
8c63f869-c45d-47a5-8c2a-04c21706320b	d55a723d-db6c-4e6b-a390-bcd6953af531	merchant-orders	2026-12-04 20:57:54.028996+00
846f3e26-7b05-43aa-9fa2-c9fa8622624e	a34b648a-2ea6-49e3-82d7-46a1aaac30a9	merchant-orders	2026-12-04 20:57:54.030958+00
9d58d1e4-710e-4f7e-b18d-8bb9952e376e	0acc9f28-7d2a-4914-afc8-6fe9ed78ba11	merchant-orders	2026-12-04 20:57:54.03339+00
4b354ce4-ae9a-482a-a892-bc4f93ef01ff	0c2dd637-8508-475a-8c4d-ea638dfb1298	merchant-orders	2026-12-04 20:57:54.036585+00
45bbf78c-c28a-471c-af9c-b5340d8c7e33	d04f0f6f-4a6f-4697-8dd5-dafb71927562	merchant-orders	2026-12-04 20:57:54.042144+00
01686575-d2b2-4876-86de-1d088827e818	a2937739-e995-4321-a220-25f45bdd5a2d	merchant-orders	2026-12-04 20:57:54.046479+00
bc81059c-4492-48bb-9638-4536c1ea89c3	435262fd-27ba-42e3-bf55-f091e953268b	merchant-orders	2026-12-04 20:57:54.050495+00
68217ac3-b2d4-4ce5-a9c3-398b6c0dc724	b39d1007-0ffe-4b46-83ab-22283fc9d6cd	merchant-orders	2026-12-04 20:57:54.054527+00
d44862b3-77f4-45ad-a3a8-7f4d97bfad48	46c314d6-ad81-4119-b3a7-4b7f0f6818d8	merchant-orders	2026-12-04 20:57:54.057565+00
5c4f945c-9e6f-46ee-ac96-b0c41b34bb4e	4547ad77-fc58-4b99-8430-0f7e000a4e6b	merchant-orders	2026-12-04 20:57:54.060928+00
9469f09a-4265-441a-8469-75c58e81ca40	7c6cdf1e-9d43-4f83-bee0-28cb02748c5a	merchant-orders	2026-12-04 20:57:54.063411+00
56708000-6e39-405b-84cb-a53a8515907f	80da7690-94a5-4ff5-af9e-ff4aa2ea474d	merchant-orders	2026-12-04 20:57:55.015505+00
f255242e-911a-4893-9296-4626c314d0af	4feef88b-f3cf-4561-a525-a07c83e6e46b	merchant-orders	2026-12-04 20:57:55.020659+00
bd88c129-db53-4669-9280-80eee63b3902	a08a0853-d211-4c88-9df6-d171c76b54ea	merchant-orders	2026-12-04 20:57:55.024735+00
878d3acc-2239-4bd6-bef7-0fb9484ceb2d	bca78970-9647-413c-8531-f4eb4ca432df	merchant-orders	2026-12-04 20:57:55.028715+00
31dbaa5f-2fa1-4e79-82fe-96c20a703175	fd92dbba-9c6c-45de-9dfe-3eeb5b39bad8	merchant-orders	2026-12-04 20:57:55.031801+00
1ceaced8-dad3-438c-857b-465092525051	d4ea31a9-697c-4b42-a1b4-219239d47c76	merchant-orders	2026-12-04 20:57:55.034717+00
146c1169-99e0-466e-9269-4d6db27ef829	dbf07b0e-7d8c-4b7e-a5be-d12722dee65b	merchant-orders	2026-12-04 20:57:55.03764+00
9621dfaf-795e-4959-8b7d-2c1ad2e2cf63	67b74c9e-3637-4de3-85ab-f10dd47551ec	merchant-orders	2026-12-04 20:57:55.040006+00
bb7ae612-7619-4929-9b94-15a0b068f679	66d15712-7777-439b-9af3-fd0451ef817b	merchant-orders	2026-12-04 20:57:55.04206+00
2070a44a-5260-4584-9972-925bf482a75b	15768d0d-25b6-4c2a-ad36-15aafaca0645	merchant-orders	2026-12-04 20:57:55.043847+00
acd78a20-20bf-4325-9c20-bacf6451cac5	262ff058-9da7-44e7-b11b-c83642fbafdf	merchant-orders	2026-12-04 20:57:55.045522+00
ee7fd900-8576-47df-b8e0-d674bf66b475	eb0d3b5f-5976-433f-8833-1a3f383ef5b4	merchant-orders	2026-12-04 20:57:55.047244+00
d6bac008-8f4d-4564-906d-dfe846774834	21691b46-7e97-47f8-bfb8-2779be0bad12	merchant-orders	2026-12-04 20:57:55.048973+00
52f16c00-5f67-464f-81f9-94f77d14094d	1de548cc-224e-4172-8e7a-121c1de942a1	merchant-orders	2026-12-04 20:57:55.050934+00
6a8a6a19-d6af-47f8-bf96-898fc74543be	62c3f3ab-1671-428a-9a07-5c8ae9a002c9	merchant-orders	2026-12-04 20:57:55.052417+00
53ab186a-48ea-4f97-8616-1123b715b41f	a99a0580-9997-4d66-b83f-4ac6029642b8	merchant-orders	2026-12-04 20:57:55.053723+00
4da957cd-8608-43f7-91c9-b5393bee2813	638236e8-be2b-4969-8ae4-3c71a315da16	merchant-orders	2026-12-04 20:57:55.055098+00
cf216e2c-8c26-40c3-b393-70d6b9eb040c	e668551a-4dd6-42a4-9023-77a47432df11	merchant-orders	2026-12-04 20:57:55.056638+00
330c5884-c9bc-4ab8-9b20-5e96a2c19580	9654d777-e939-4b73-9ae0-4692161ac504	merchant-orders	2026-12-04 20:57:55.0582+00
4915280f-5033-4613-8303-a19bf35dbe33	7e0b58b7-39a9-41d4-b77d-877b04aa37ce	merchant-orders	2026-12-04 20:57:55.05977+00
59308e8e-c0c8-47b7-a537-9491cfdaeaf7	096c2385-4f8b-4022-b82a-2bcb0a72a4c5	merchant-orders	2026-12-04 20:57:55.061345+00
aa41b6df-5e56-4043-9f62-6b656ddb0f7a	69b49ce1-dbd9-48ee-bf35-beb37f199b07	merchant-orders	2026-12-04 20:57:55.063143+00
d74f6bf0-b445-42f8-8944-e31fa08c63c7	83ee8286-fc40-4e9a-8413-7919caac4cef	merchant-orders	2026-12-04 20:57:55.065306+00
e00b3253-d71a-49cb-9371-876ac6f221a2	a5aa92c7-3ad4-4c28-9daa-81706f2a549e	merchant-orders	2026-12-04 20:57:55.066586+00
c41d86b0-910b-4daa-86af-e908eec38648	cd1f63de-c708-4e3a-b248-0eaf8023ddf8	merchant-orders	2026-12-04 20:57:55.067998+00
ca136b34-e5bd-45e5-990f-c5d47555364b	79b23759-4d1c-4144-98f8-13a5298376cf	merchant-orders	2026-12-04 20:57:55.069332+00
bc7e0ad2-0d37-4b04-ae48-8c050c2ce950	dd78e4a4-cb33-4c7a-941d-e3b9da64a3dd	merchant-orders	2026-12-04 20:57:55.071124+00
22348286-170d-4cc5-aaf9-2ed2adb930a1	600e69b7-9af7-48aa-95ab-481ad7347009	merchant-orders	2026-12-04 20:57:55.072526+00
3eefa6a2-474e-419b-96c0-44a335c3003a	7f9accae-f3af-45e0-959f-8af4ef07f6b6	merchant-orders	2026-12-04 20:57:55.073852+00
1838382b-9fbc-4694-a468-71985e106eea	5904f961-71ca-4e4e-a6f7-7e5681cb6a74	merchant-orders	2026-12-04 20:57:55.075301+00
fd0e4d4f-dbee-4def-b9ed-318048f38039	39cc8930-1d98-4a5c-b37a-2ab5eb6f3446	merchant-orders	2026-12-04 20:57:55.077091+00
40b44c7b-ede9-4347-a0b8-2827a9ee5040	7c20793b-b266-43c0-b950-64f6d9245ee1	merchant-orders	2026-12-04 20:57:55.078733+00
58e20019-85c7-460c-85b2-9ebf642fe7ed	4158a5b5-b1c7-4507-9dfd-76d6399aa4ac	merchant-orders	2026-12-04 20:57:55.08023+00
c7577f56-717c-4b7e-a91a-8ee5626737fe	ea9d398a-9fdf-4b65-923f-240d18bbec6d	merchant-orders	2026-12-04 20:57:55.081661+00
6c90064c-2e77-46b6-b626-5f3c4ea889a8	15c76485-cdc4-4805-8a70-c0f030ad5b29	merchant-orders	2026-12-04 20:57:55.083049+00
4636a98a-5668-44d2-a5e1-9ea733375754	27d4c744-e50d-441b-b94c-e91c2480cf63	merchant-orders	2026-12-04 20:57:55.084618+00
a161b78b-dd26-4e96-b100-2e29a087149d	8079b5bd-8ce2-466d-921e-d67e03e639e7	merchant-orders	2026-12-04 20:57:55.086404+00
0848626c-ad2d-4232-a64b-513d10dd87e7	a1dd86d2-24a7-4139-9dd9-8b3f85047cbd	merchant-orders	2026-12-04 20:57:55.088164+00
1d33a146-dd0c-4a9b-8868-e9b42fee0a18	ec223b63-44e6-4c0b-aa96-94d67968a8d8	merchant-orders	2026-12-04 20:57:55.089744+00
cdf2ec60-d8ab-4e41-8f1d-84103337fdf3	b9500c58-0244-4d11-86d6-77a1e64dee26	merchant-orders	2026-12-04 20:57:55.091552+00
97a9c095-aaba-4a60-a28e-79b00f93f378	ea5d286f-b62c-4d03-9eb7-9dc4797f2323	merchant-orders	2026-12-04 20:57:55.093302+00
96657686-0775-4fe8-bbc7-71ca989420ea	11b324ca-13f7-40a5-8b63-8c48ed31d81a	merchant-orders	2026-12-04 20:57:55.094738+00
66ab6ac1-6c88-49f8-8596-6f33df764b68	b6c0f4a3-68d2-43c9-88f0-49cdf3f57c3f	merchant-orders	2026-12-04 20:57:55.096167+00
51aabb0b-162a-40a7-aaae-e09cb5fe5c27	0dbef2a5-c6e6-4879-84cc-bc394127df91	merchant-orders	2026-12-04 20:57:55.098067+00
eea380df-51c6-4d78-867a-b3e0c152ccbc	5314f9fb-d55a-4755-88ea-11984549ea40	merchant-orders	2026-12-04 20:57:55.099904+00
f6151326-cd60-418d-a914-e5520a232ec3	aa7450c9-25ed-4921-aacf-d83b330c146b	merchant-orders	2026-12-04 20:57:55.101764+00
5618533e-c7a6-40f1-929a-80960a09b701	9d684ca3-d8c4-42a3-be8c-cbfb46a83ad1	merchant-orders	2026-12-04 20:57:55.103795+00
eeb855cd-2c2b-4941-8e1b-20d3ec93f084	2e7f24e7-f96e-480e-8f41-d6689a2f3fd9	merchant-orders	2026-12-04 20:57:55.10539+00
079154c1-ef1d-4db7-937f-3ae34a5297ed	012fa3ca-ed21-4766-b134-ee10c02015d3	merchant-orders	2026-12-04 20:57:55.107205+00
cca51a38-b37a-407b-abc6-c8d327eedb40	1123ca0d-f34a-4c29-92ac-0646a1ed60a1	merchant-orders	2026-12-04 20:57:55.109193+00
3cb0a339-9e57-4e5c-9a00-bd7c9cc6bc27	4aafd7c8-b033-4faa-9988-315de5b0b40d	merchant-orders	2026-12-04 20:57:56.048381+00
6fc40e9d-44e8-4bda-a915-88e9b6bb72a1	458cf1ce-13c3-487a-a222-d86d9cccef8d	merchant-orders	2026-12-04 20:57:56.054062+00
da0fbfeb-b38d-4729-91fe-df94da2b408a	349c2b13-bea6-4a3e-a87a-37d8f05055df	merchant-orders	2026-12-04 20:57:56.057661+00
75b745ad-3b8c-4dfd-be3a-63115f11b5ea	2dd1455c-e28d-4400-a334-93c76ff3b48a	merchant-orders	2026-12-04 20:57:56.061178+00
436b18a0-6c9b-496b-932d-df034056bf76	6c9b85f4-b4a0-49d1-8366-f5bd1dd04bb3	merchant-orders	2026-12-04 20:57:56.064119+00
1dcf0495-0771-4df2-846f-5abf5cde24dd	0659b4ec-2abe-4c4d-b338-9fe899b5724e	merchant-orders	2026-12-04 20:57:56.066638+00
df68d84c-5849-4c97-88a1-b6d38c3d8d94	11c41146-c30e-4f63-b03f-59dd1ffea4d3	merchant-orders	2026-12-04 20:57:56.068865+00
94cbc4ea-f2c6-4ec5-b0ef-53bbb231b2a0	5beeb537-ed93-4b85-9697-848fd687ee52	merchant-orders	2026-12-04 20:57:56.071177+00
a3552062-1ea3-4054-a7fd-ffb7ef9fb0b0	d764dd46-290b-40d7-b13d-283a085e20da	merchant-orders	2026-12-04 20:57:56.073687+00
a3e47930-f31a-44fa-b006-a97fc8aa4ca0	7e907e8b-a398-4d53-92cb-3dbc8e5dd4ce	merchant-orders	2026-12-04 20:57:56.076414+00
5d2f5cf9-1fcb-441d-be02-007d876533c7	a5ec2cef-e6cd-42ac-8a9b-b2be2748bf8c	merchant-orders	2026-12-04 20:57:56.078587+00
e3b27e67-ea77-4aa0-99d8-79ea80ec3093	0283f0c7-cd50-4391-b795-c9097fbcdeb8	merchant-orders	2026-12-04 20:57:56.080353+00
a9e67cdc-53b1-47e3-b19c-65a0ab0391f4	c2e8ff9d-6b73-4a09-9ab3-1956bd7b0da9	merchant-orders	2026-12-04 20:57:56.082283+00
68c573c6-84d8-45ff-bec9-118bf63ba9b4	6c09ec4a-8dff-4e16-b38d-0a5af59538e9	merchant-orders	2026-12-04 20:57:56.084131+00
d1ceeab3-cbee-4750-81a8-0415cd396a9c	543320c0-3715-4e3f-b192-78a54361d38b	merchant-orders	2026-12-04 20:57:56.086236+00
2e889f0c-bfd3-4d69-9930-f65235580248	d921ceaf-c833-48c0-ab89-2064285c6f83	merchant-orders	2026-12-04 20:57:56.088103+00
469c099f-5b55-4d0a-bde1-306bbba1c03c	516910ce-1f08-4663-a88c-0c329b2cfdda	merchant-orders	2026-12-04 20:57:56.08959+00
07499d8e-50f4-45fb-bd64-b59be6958ae3	9ab4d011-cb3b-4f3a-ad91-5f5cebfa0881	merchant-orders	2026-12-04 20:57:56.091123+00
3a1f5edf-8f36-489a-a188-5bbfca3f5685	99beb971-921b-469c-8a8c-27a2eeac36f1	merchant-orders	2026-12-04 20:57:56.09276+00
007d3f02-901b-4979-a295-53b2e5329a11	37da31e5-4c5d-466b-b411-e0bd63ec05b6	merchant-orders	2026-12-04 20:57:56.094278+00
9c36d890-5e33-44c4-a256-daa45d8bff0e	2cb30f65-536b-44c1-986a-79948b36443a	merchant-orders	2026-12-04 20:57:56.096012+00
8bb53f6a-c603-4357-b232-ef4b13d98413	f31c090b-493d-4e6b-accf-23777d9512bb	merchant-orders	2026-12-04 20:57:56.097674+00
80262354-06af-428c-a7c8-ed409f539c99	b84182ff-24b8-46d8-92e8-6a9e175b840b	merchant-orders	2026-12-04 20:57:56.099148+00
e4c2903a-2d69-410c-88db-56b99d5d7044	ada7b4e0-018f-413a-a973-9e06a1702873	merchant-orders	2026-12-04 20:57:56.100817+00
bf650c1c-2755-4606-b676-d90367735f4e	521ca009-f342-4e2b-b704-0fc436f2c53e	merchant-orders	2026-12-04 20:57:56.102318+00
88a8a7da-1f3f-4e21-8599-aa290de4e03d	13515782-88df-4496-a824-c5a148bc9152	merchant-orders	2026-12-04 20:57:56.103833+00
26404d99-a6da-49b9-8881-8bebf3e3b9af	5ceb60a1-8a30-42f9-b597-33ccc2ebdd42	merchant-orders	2026-12-04 20:57:56.105393+00
af981cf5-3ac9-4cbf-b9aa-748e155ee881	79d8d181-1030-4792-9c7d-2a6bfcc90b59	merchant-orders	2026-12-04 20:57:56.107066+00
fd95ce8d-d2b7-4245-adfc-549c77427420	0c3d34c7-1382-48fa-b26a-c6d4a2016131	merchant-orders	2026-12-04 20:57:56.108531+00
cab2c338-61fe-47b1-bd05-61cead9605df	b116b7ee-20b2-4972-a005-e2e0b63d51df	merchant-orders	2026-12-04 20:57:56.110412+00
14217cd2-a321-4dcd-81cc-202c16c7c20f	cd845f20-0f2e-496f-9ace-9d6fadc6cb1f	merchant-orders	2026-12-04 20:57:56.111926+00
e503d4ba-483e-4717-9fde-639b9249c413	16338488-a861-4618-bb93-6c73845d5399	merchant-orders	2026-12-04 20:57:56.113666+00
9b17c770-44ed-40b7-b114-408a6b1e7b76	3cb13aa0-41d1-4e4f-92e9-b9da4f78fc23	merchant-orders	2026-12-04 20:57:56.115255+00
371d58d0-487a-4e99-a406-b2d35fbb845b	a1a07b00-d589-4c52-b0aa-17cc3f213309	merchant-orders	2026-12-04 20:57:56.116938+00
4f264985-3ba6-48ac-98f5-8c4504ebd3c9	62adb2ae-6409-4f3e-bb65-69dc2add2204	merchant-orders	2026-12-04 20:57:56.118356+00
8b6db8b8-e8ed-4fa0-a8a9-9cf979cd484b	91f2343f-d7c2-493b-9522-c8a2a9b4399d	merchant-orders	2026-12-04 20:57:56.119873+00
052a5b2b-132a-4d04-b5a5-1f6f0cb5eaee	e7c0462a-d4d9-4589-a51a-223cefdf60f6	merchant-orders	2026-12-04 20:57:56.121575+00
96cc13fa-684a-49d1-9671-196b532db49e	64bb6fe2-523f-41d1-8ffb-b821d3f3fe68	merchant-orders	2026-12-04 20:57:56.122811+00
6d838398-051b-4ac7-a001-7526351a1db2	4ce1b139-ab39-4399-9ae5-5755535db71f	merchant-orders	2026-12-04 20:57:56.124295+00
7239e8ff-b4e1-4872-b2e0-0b153336a23a	9c2f7430-fcc4-4448-9c68-7b643f50b833	merchant-orders	2026-12-04 20:57:56.125771+00
10421edc-c9af-429c-9b27-c31896a868d4	177c282e-0285-4f4f-a179-4407dd8c3b53	merchant-orders	2026-12-04 20:57:56.126968+00
9ee91466-eac2-45e0-9574-a2e9a97fccc6	16e58c52-18aa-4e00-b805-dfefbcec7976	merchant-orders	2026-12-04 20:57:56.128415+00
73e375a9-f081-4ab0-87da-67b1cfa411ca	bb293265-c3f1-401e-a7d6-81a1f6f92e42	merchant-orders	2026-12-04 20:57:56.130003+00
19b61471-6e2d-4531-aa99-2da0220d34c8	338ae7a1-ac69-4ea9-a9f0-85fa0138f48d	merchant-orders	2026-12-04 20:57:56.131444+00
38f99db4-d996-47fd-8253-206ba55b4ef3	2806a36b-2fd5-4d25-bfde-13760efdc487	merchant-orders	2026-12-04 20:57:56.132921+00
4b1b437d-aaaa-40ed-897d-484ae792b43c	f5e34c5c-6dbc-4e5b-8731-a3a477b4b90f	merchant-orders	2026-12-04 20:57:56.134235+00
9d13c49b-321e-4fc1-b726-a8f1985d6766	caaaae31-14e1-41ee-b699-6d5e659660b6	merchant-orders	2026-12-04 20:57:56.135383+00
ecc18c11-5c69-4e97-b076-6b0d4ca808f5	fa52863c-ca71-458b-a341-697c15ed67e1	merchant-orders	2026-12-04 20:57:56.136697+00
da49f2a5-7d04-4772-a0c3-c3a7a14877ff	efeadbd5-4f16-42e3-a4c4-d27c560901b8	merchant-orders	2026-12-04 20:57:56.138293+00
b550a2d1-452f-4458-9120-8fa49679b27d	d2023f04-2590-4f53-a632-d898d021a7d8	merchant-orders	2026-12-04 20:57:56.139917+00
9df4ab89-73a0-4217-a042-dfff2ca44f27	a6ecab86-b3d5-4412-b697-f23fde9b9ee0	merchant-orders	2026-12-04 20:57:57.079377+00
b6ad2208-59b5-4875-9e31-e1af53ac8f1b	5002c0f1-1275-42c8-8f71-f9e59b00107b	merchant-orders	2026-12-04 20:57:57.084549+00
a4c59e6e-a877-4db9-9f56-6c1bc9d0b183	3aecfcbb-6275-4704-b0a4-07069b143618	merchant-orders	2026-12-04 20:57:57.090661+00
f093d121-bfd6-4ca3-bb6c-cd7608083c8f	be62176e-743c-4ba0-8121-2b8f0d437b9c	merchant-orders	2026-12-04 20:57:57.094627+00
d11c8dcb-52be-4b1d-83df-60115273daeb	c86d1368-3266-4920-84c9-c7ff720b2f87	merchant-orders	2026-12-04 20:57:57.097319+00
f321137c-1cea-40af-a3fa-48ee8952bf8f	b5fa9e50-4cf8-4898-85de-aa07f6dbe959	merchant-orders	2026-12-04 20:57:57.099919+00
c1c17365-aed5-47f9-906b-88009824b890	e2bf9e6b-e6da-42f2-9abf-2df8ab36e63f	merchant-orders	2026-12-04 20:57:57.102182+00
dc92aa70-800f-45b1-aed6-75343fc28c8d	c0c50216-bc22-49c9-9c85-68e7b6a962e6	merchant-orders	2026-12-04 20:57:57.104149+00
ff98739c-9d41-48de-bc76-68e774b19a42	c606b611-6352-465d-816c-bf73b70badad	merchant-orders	2026-12-04 20:57:57.106087+00
1f2e6ddd-43b8-4afc-ad6f-d6aaef7b1b82	3fa6490e-369e-4072-91f7-ebf4cf1dd13a	merchant-orders	2026-12-04 20:57:57.108059+00
d79794ff-e4d4-4ba2-857e-47362dd34268	0ea90039-a6f2-4d6d-b691-98e63b221c05	merchant-orders	2026-12-04 20:57:57.109935+00
b7a31e7c-b950-4ce0-aadc-1794ff2881fa	65fa3378-d272-4738-8567-394e13faca88	merchant-orders	2026-12-04 20:57:57.111544+00
5cb373ac-58e3-4ee8-8bc1-72e024f70a13	265641f7-47dc-4b66-9543-cfc98e399949	merchant-orders	2026-12-04 20:57:57.113113+00
13ebf0b5-b6b1-47b5-86a0-40718ca4738b	750c141b-3efc-4791-80e3-2a16970e9b9f	merchant-orders	2026-12-04 20:57:57.114446+00
989a17b0-0cc8-461d-9703-ddd02479f94d	5ec555d9-3121-4959-a5e9-f84a593dedc1	merchant-orders	2026-12-04 20:57:57.115923+00
4732cc8d-b65f-4105-8794-297ffd3ea876	904ca277-4b04-4a4f-a446-eb97299b724a	merchant-orders	2026-12-04 20:57:57.117441+00
794ad654-e23d-477a-b5ca-d9ca3728d7dd	e7ba385e-3fff-4150-9a0e-7808ef53e55e	merchant-orders	2026-12-04 20:57:57.119148+00
fe7efe95-8570-4f60-bb51-733d184f29b1	4b5aaa28-87a7-4b18-8b56-ecda2a8e6cf6	merchant-orders	2026-12-04 20:57:57.120519+00
c9321d8a-4344-43ec-903f-54d6fa96e527	144c8928-db26-484a-a936-09c698ce5ece	merchant-orders	2026-12-04 20:57:57.121723+00
63c522ee-bca0-458d-a47a-a6d86b9cb817	ae4a388d-12db-4211-8e2e-c174ffd6683a	merchant-orders	2026-12-04 20:57:57.123115+00
348046f3-a2e8-4343-80d5-bd9481e0b32b	34f5f12f-087e-4c2f-8eca-bc7c1dcd2789	merchant-orders	2026-12-04 20:57:57.125021+00
58b0054a-46e1-437c-aeff-98449dedd993	88e54f1d-8430-486b-aa8a-55a8fc9d0891	merchant-orders	2026-12-04 20:57:57.12655+00
9822b630-2e24-44a3-9ad6-ec190a6f5ed6	d7c620b7-20f5-4d35-aeec-79080fad97d0	merchant-orders	2026-12-04 20:57:57.127932+00
d7f17035-05d7-404c-9af4-bb056bed03c5	05af0d1a-006d-4c6f-8726-a19e59eba532	merchant-orders	2026-12-04 20:57:57.129336+00
d77b3796-a901-492a-ad55-ef872e88e261	db9f984e-715e-4a68-af00-3b5c410e3558	merchant-orders	2026-12-04 20:57:57.130566+00
b3210bf3-a8d3-4aef-81aa-353ac64ea8e4	57542885-3042-48ad-8074-fb91a24d9fb4	merchant-orders	2026-12-04 20:57:57.131627+00
59ba497f-3a61-4684-bb07-a733f00733a5	4819767a-cfcc-4d33-8d08-70affc0049f5	merchant-orders	2026-12-04 20:57:57.132611+00
4fb3bd7e-1e55-4a20-81b9-4e799db454b9	6ec84b7d-1b76-4638-9b54-8b789ee0416b	merchant-orders	2026-12-04 20:57:57.13385+00
c3f9a117-9efd-47df-8116-09910da68eb8	a576c577-ca41-44fd-9040-7f7de1760bea	merchant-orders	2026-12-04 20:57:57.135248+00
032b8bb5-66fa-4afc-82bf-1e06fb102c0e	008c8813-7d9f-4c98-aaf2-40408edb15af	merchant-orders	2026-12-04 20:57:57.136404+00
69ccc8af-0b21-40ad-9aa0-bdacccf41d82	61523cb0-dad4-4993-ac1d-f79f25e3e8e5	merchant-orders	2026-12-04 20:57:57.137541+00
c0177165-0a20-4c7e-b9e4-fdf39aaaaadf	97c24b50-22af-4fd4-81b7-da999372f72d	merchant-orders	2026-12-04 20:57:57.138896+00
be8ea233-ab61-4d57-99ce-c1f8fff2540e	38d5a5a5-aedc-490e-ada3-c82651b6bdef	merchant-orders	2026-12-04 20:57:57.140312+00
77bc29d4-9461-430f-99ec-40928ed8f223	fe05eb8d-f7a2-48fc-a96c-03a253c16c62	merchant-orders	2026-12-04 20:57:57.141779+00
e6ae847c-af1b-40ce-a0c7-91338e43f9ad	1f7d8d2c-f8e0-416e-8bce-5102889ae352	merchant-orders	2026-12-04 20:57:57.143467+00
64e6ac86-8921-48f2-84d3-1e109cfd9382	9d186d0d-122e-4cde-9184-67db8b305145	merchant-orders	2026-12-04 20:57:57.145001+00
b271decc-a930-42a6-99ac-e01210adca90	2098a488-93a6-4973-b51b-f4f87bda8a9b	merchant-orders	2026-12-04 20:57:57.146541+00
2fdf375e-5466-45c0-80c4-d5c333581690	50162a62-d8ae-408c-b934-750e3bec139c	merchant-orders	2026-12-04 20:57:57.148035+00
8087e86c-6d8a-4c13-bf65-712299d32a28	7d8fb817-13e6-4b7f-ad54-842874b3e952	merchant-orders	2026-12-04 20:57:57.149474+00
5f5be6a4-0655-4cf2-8578-f5b940999cef	d922eb78-8c6d-4a78-bf77-5e8cadf526ac	merchant-orders	2026-12-04 20:57:57.150986+00
248e5750-6d3b-41e1-8fc1-8737f8db7496	e1768b20-bb69-40b3-8b39-72d2c7606ca9	merchant-orders	2026-12-04 20:57:57.152368+00
78aa03ac-0b98-4a28-bfa0-99a0494ab6b1	6dcf1ee4-6409-4caa-a032-356379acd8a8	merchant-orders	2026-12-04 20:57:57.153729+00
07db0880-8364-43e5-848e-17afc048527a	bbafca1d-f9c2-4e75-9d08-a9a8c476406f	merchant-orders	2026-12-04 20:57:57.154946+00
cc802dc3-dc76-41f3-bb98-f1d728e91e75	0e42603d-ffa8-4b8d-8bd8-2b72cb7316ba	merchant-orders	2026-12-04 20:57:57.156316+00
6c3b8446-e625-4c1c-9301-0c8765b3d58b	4ba5ee91-a1be-4e4f-aaf2-1d82d10943be	merchant-orders	2026-12-04 20:57:57.157627+00
4bc39985-9870-4af9-b4f0-a61cd710aa8d	e04e0400-5c73-4327-8d68-19a60621ddd2	merchant-orders	2026-12-04 20:57:57.158967+00
45f811b8-bac4-4f23-ab76-68fc9a341142	80da147d-c3d2-42f4-88fb-9f149f690fd6	merchant-orders	2026-12-04 20:57:57.160388+00
bc7d418b-0faf-48f8-8ba1-ad86da55dfbb	fb33eb6d-82b2-449d-8afb-d6fb81e1a858	merchant-orders	2026-12-04 20:57:57.161623+00
a33fd8fc-c773-47ac-bcea-477889c00f06	c7e6b88e-a20e-48c7-affc-ade10659f42e	merchant-orders	2026-12-04 20:57:57.16322+00
3c59a3c3-d66f-41b3-b336-21ba2d23a176	ee74d434-8f48-4c38-b059-274fe8c6df63	merchant-orders	2026-12-04 20:57:57.164519+00
cd799c48-e902-48d6-bcac-e25b19430832	07ad9883-a42c-4118-9263-982af7ff3cb5	merchant-orders	2026-12-04 20:57:58.109631+00
cb13f25a-d587-4c20-936d-d27d9d2458e8	25d760d3-1282-4de9-94ef-550481754871	merchant-orders	2026-12-04 20:57:58.11466+00
e36dd81f-563c-4633-8077-8bd4f67e668e	244a6dc3-a3b8-4d29-9240-478a5133afd3	merchant-orders	2026-12-04 20:57:58.118579+00
ee6847ed-b872-4dd5-a4a8-aefc73547fa7	4e03dee0-3569-4987-8c1f-0ffb4a9b35e3	merchant-orders	2026-12-04 20:57:58.12144+00
a31991e1-70c7-4dae-ba41-655ac048a948	7f1b1c4b-81aa-4ce5-8550-15ee9d8cc789	merchant-orders	2026-12-04 20:57:58.12396+00
713d8c78-ee73-4466-a27f-3cbc92ade9a9	df01db68-22ec-4be4-9aea-73d91de0c7cb	merchant-orders	2026-12-04 20:57:58.126092+00
80260fd4-f2eb-4c24-a2c4-3e6b0ce7c6a1	752fa7b6-3196-4b0a-abd1-52c155fcf769	merchant-orders	2026-12-04 20:57:58.127968+00
f8ef6d83-ec29-4bd5-b89e-c1ef880dc31c	2fb412ab-dc92-47c8-af91-a2c509bf57b9	merchant-orders	2026-12-04 20:57:58.130033+00
a3fd1057-527b-41ca-b993-7d48d75852e0	4402a002-2d56-4d24-8e06-59e9169eb150	merchant-orders	2026-12-04 20:57:58.13206+00
87f4a9a0-49fa-4583-b8c9-45975434a788	66f0509e-305e-4952-ab2b-072a25719bbc	merchant-orders	2026-12-04 20:57:58.133817+00
1c48fbed-c324-4790-8314-28edbc3fe4d6	1739a18f-6afc-44a2-a5a3-7d1d21d894e9	merchant-orders	2026-12-04 20:57:58.135775+00
cf4fae8a-3dfb-48fb-972d-59ed76133e9f	86a3ae08-6951-479f-8fa5-745fdf713482	merchant-orders	2026-12-04 20:57:58.137648+00
06e99ac5-bcf2-492a-b2db-2bdf1ca341cc	b18abb4e-0173-4bbf-b35e-c857af7fad15	merchant-orders	2026-12-04 20:57:58.13921+00
4d10fb68-5010-4e51-a457-9c125ead9c88	81b6a85b-0f4e-4cbb-93e1-00497f4cd526	merchant-orders	2026-12-04 20:57:58.142424+00
f794b8c4-bad1-4aa6-b55d-5b62b312473e	467e4b3c-a02e-4c0b-8a39-ca8325a46df2	merchant-orders	2026-12-04 20:57:58.144428+00
d7e20921-af89-4b28-8804-26d32d213f1e	391662bc-000c-4ba3-b94b-e3eaf0fc2d04	merchant-orders	2026-12-04 20:57:58.145962+00
dec676f6-04dd-4164-843c-36e21cade94a	0e46fe9d-cfa6-492b-8f34-f2f3b52196b1	merchant-orders	2026-12-04 20:57:58.147383+00
699d98f9-fd86-4132-ad97-21ae7c59b31b	2b25a154-dfdc-49dc-af8a-9abbbaf67e4e	merchant-orders	2026-12-04 20:57:58.148928+00
71c05e41-d438-43ea-aa88-dae77de507fe	7b56638e-e701-449f-ba5c-6b2730c0985d	merchant-orders	2026-12-04 20:57:58.150561+00
5f27fcc8-5f59-488d-ab70-318c087a83d4	b1ad9f79-6d4c-4f00-8534-14c96a3d3cf4	merchant-orders	2026-12-04 20:57:58.152028+00
5cea241c-65b7-4f38-a58f-77adcf33a5b6	2a5818cd-9cf6-426c-8ab9-8325eeb8be38	merchant-orders	2026-12-04 20:57:58.153756+00
ee96e2b4-2f41-4fc0-a7da-83bb2fcc5b0d	d60960b6-2952-43ac-aec3-510ad241f386	merchant-orders	2026-12-04 20:57:58.155441+00
5628af01-2975-4b30-a8f8-ce515f8ad738	6c7f69d9-0dc9-4ab3-866e-3c36927e0cb9	merchant-orders	2026-12-04 20:57:58.157228+00
2a22b507-9957-428d-8da4-a70e52b9902f	485ea1d8-3103-442b-a423-0c0ae95ff6aa	merchant-orders	2026-12-04 20:57:58.15903+00
272421c5-4ddf-45de-b4d0-ca5030a2cd57	e0542a69-dadb-40dd-9ee9-5b2ae47bb266	merchant-orders	2026-12-04 20:57:58.160618+00
612f3ece-de49-47e1-bd3f-5351905f7ac3	e11a93f3-154b-4ee1-a6ef-3cb7ab17264d	merchant-orders	2026-12-04 20:57:58.161982+00
da42ac48-553b-453d-8179-22b10c27a0ac	8cc3cb07-a73e-4be5-94ef-7f956d38f23a	merchant-orders	2026-12-04 20:57:58.16343+00
3b3550b2-57ba-47eb-af47-1f00e735cb9d	13a1f880-3c0b-437c-aacc-e5e5fcc765e3	merchant-orders	2026-12-04 20:57:58.164913+00
51f826cb-0e1c-4146-ad68-6a7489da4075	236c584d-4e0b-4a75-ac1e-48d51819c739	merchant-orders	2026-12-04 20:57:58.166266+00
8facf670-c9d4-4ae3-b8a2-b201f56af282	90bc4a6a-3758-427e-9cf3-3b6b3bfed94e	merchant-orders	2026-12-04 20:57:58.167798+00
1e983c29-69a2-477e-984a-5dd6ffd9d44b	e87ef7da-ef01-4275-9196-34dfcbfa795d	merchant-orders	2026-12-04 20:57:58.169054+00
602e26bb-7556-421c-8b94-b495bb331348	f9c41d7c-025e-4238-ac64-602ba5d7b06c	merchant-orders	2026-12-04 20:57:58.17047+00
41575935-12c3-4df6-8952-a0420874f0ec	417289b0-316e-44bd-b5c6-83011e660b63	merchant-orders	2026-12-04 20:57:58.171886+00
4fc33528-38c2-4cc9-afdd-4a1e9e2cb6a7	e7ce075f-598e-4807-908b-ecdfc3935497	merchant-orders	2026-12-04 20:57:58.173535+00
c6c3ae95-8af0-4caa-8cef-eff81d999e36	4e7d89cf-2981-4654-b4e2-a4176f87f2e2	merchant-orders	2026-12-04 20:57:58.175151+00
2684601f-9949-4176-a9eb-0fc9318406fe	db404eb7-e6d7-43de-bc15-61967423a49a	merchant-orders	2026-12-04 20:57:58.176833+00
949883ec-17cc-4295-b1e7-76f4f7dd5f8e	ffb6d934-b5d5-44c8-b0a2-63325305c16a	merchant-orders	2026-12-04 20:57:58.178302+00
6e6525bd-acec-4428-ac2d-a848f678aac2	45260a51-a75c-4e7b-9070-87fb9c6974c6	merchant-orders	2026-12-04 20:57:58.179812+00
19c43f6c-07bd-4fa5-bc87-7cb027cf8150	7794ebae-8cdf-484e-99f1-bd374990b647	merchant-orders	2026-12-04 20:57:58.181177+00
81375370-4f42-4e5d-a6a6-e052b2ccecf9	45c65dbb-701c-4040-80a2-f36530cc92ef	merchant-orders	2026-12-04 20:57:58.182685+00
8b5f112c-7020-4eb4-ba76-c796f9eb5066	4248dd34-6201-400a-8438-51121f732eed	merchant-orders	2026-12-04 20:57:58.184008+00
385ccb1c-ce89-4887-a4db-66bde51be616	67d3a266-29de-4fa4-bf13-9beae2e2b97a	merchant-orders	2026-12-04 20:57:58.185373+00
ef76be75-4423-4c57-b1fc-d238f3bc567d	4ac5470d-e092-4ce0-8ef6-f8f33573f9a1	merchant-orders	2026-12-04 20:57:58.186791+00
875c2eb2-7680-442f-8f0e-1e7e402dfccf	d7bd8cd1-0228-4301-9422-1fff9767c428	merchant-orders	2026-12-04 20:57:58.188787+00
89b2c202-0ef4-43df-a01a-8551f1bf5f5e	1e874183-f074-4105-b2fc-8177a324c72a	merchant-orders	2026-12-04 20:57:58.190695+00
9b70b403-00d1-4dfa-8737-f410063ab9f8	b797b1b2-1373-4baf-ae78-e1668f547c09	merchant-orders	2026-12-04 20:57:59.135524+00
81a2ed19-a24e-4378-99ea-534f0cc9c3f9	7011c8a0-d636-4a6c-8722-521b0f84af72	merchant-orders	2026-12-04 20:57:59.138826+00
3809e527-e13d-4fc8-ad13-56a6f9226e28	0131951b-125f-493e-a2dc-0d7ae6aab59f	merchant-orders	2026-12-04 20:57:59.141336+00
55928034-22f3-4220-86c2-321208775e07	b19cbbb5-0eec-43a2-a041-cdc8ae41d3da	merchant-orders	2026-12-04 20:57:59.143235+00
0d78e0d9-4bba-435d-b798-308418002c30	49dc37b0-a0b4-4e16-94b5-b4230680e2f0	merchant-orders	2026-12-04 20:57:59.144898+00
2d86ad85-0ef1-43d5-aad8-bd9ee701d779	dccdfcb6-1bcd-461a-a1c9-04c6feeee524	merchant-orders	2026-12-04 20:57:59.146532+00
660aac4a-f5a2-4b2c-96e1-07aa5060fd95	ea41072f-7e3d-4144-9119-36006ebb5e21	merchant-orders	2026-12-04 20:57:59.148099+00
df7c7cc0-d823-4d7d-b08c-1a9b897d1142	5a3fced2-7890-48bf-a620-856ec6b5cada	merchant-orders	2026-12-04 20:57:59.149802+00
305187b8-f81d-444c-89d8-b11cb0c2e8c5	1e4da105-c9c9-47d5-ab0c-dde53d0e70f7	merchant-orders	2026-12-04 20:57:59.151383+00
2f051e23-11ae-4e38-8e80-4cd7dd08a030	8a34b999-5322-47e9-87bc-6c245f0c4112	merchant-orders	2026-12-04 20:57:59.15266+00
52a7beb9-437f-4eeb-8e6a-2ff11997d65d	2e45ff7d-bb40-4ae4-a751-0834a6ae7a65	merchant-orders	2026-12-04 20:57:59.15392+00
5e3c87ce-6b2e-490f-9bde-cd71c000ae46	924f9f53-eae4-4e20-aba7-5900e8434be3	merchant-orders	2026-12-04 20:57:59.155297+00
3cf1b2f3-afc0-420b-8c43-a7fe17d0f303	77d77f93-baf9-4ade-824c-c39f78870467	merchant-orders	2026-12-04 20:57:59.157144+00
b808b0b1-82d2-4608-a963-002ca32d60ac	a74be8f1-1826-44b6-94ea-40c8ae1767db	merchant-orders	2026-12-04 20:57:59.158673+00
d27fba3f-9100-45a3-8125-70d3c6b61d6c	c3e7ef77-8f5c-4111-b9ed-8e18167418e0	merchant-orders	2026-12-04 20:57:59.160078+00
0c24acfa-284f-465a-a374-5aedc2c69b41	aa5c40df-ed78-4bf8-ae5e-3eb5ba5b28e2	merchant-orders	2026-12-04 20:57:59.161284+00
d090d3c1-6dda-4e14-9c5b-cc1f7624e5e2	ddbda6f6-2a10-4651-8a38-6e489f5bab76	merchant-orders	2026-12-04 20:57:59.162463+00
e4725bc3-aaec-4bd9-85f5-483c1fb8b844	48a27f79-ea1f-4046-bf08-f0ff30337543	merchant-orders	2026-12-04 20:57:59.163833+00
0100d46c-3f3a-4c22-829a-f2597ebb4727	f1ec9f0d-2d4b-4f73-b81a-4dbfe553acbc	merchant-orders	2026-12-04 20:57:59.16517+00
547932a9-4572-4ec2-afbf-716a7f6c81b1	5ffae265-b071-47a3-94d9-13150580c773	merchant-orders	2026-12-04 20:57:59.166671+00
fb505761-b1a9-4c06-aa00-cefe71d11fa8	c8399da2-181c-40e5-89da-af28cda7194f	merchant-orders	2026-12-04 20:57:59.167958+00
50d82b5e-2b4a-4382-bc61-c75bbaa36d25	53ee4919-6130-4905-8fa2-2a13743f7244	merchant-orders	2026-12-04 20:57:59.169435+00
d44de4f0-757f-499c-aa5c-2a996984f6fa	b6d604ea-8c25-4dc6-88dd-efdcf0bdc2e8	merchant-orders	2026-12-04 20:57:59.170628+00
bf59fa60-06a0-4a74-a9b7-0eba80e934bc	f831e789-4a36-40c9-8dcc-98fa20eed021	merchant-orders	2026-12-04 20:57:59.172026+00
4161d468-4e5f-471f-a8e3-8b270487f493	b8ec26b1-3a8d-495d-a0d1-7caf4c67be1a	merchant-orders	2026-12-04 20:57:59.173351+00
189154ae-3200-40e4-a085-3e3f4414e295	87f3c175-7713-4414-80ad-6dcd36a650f0	merchant-orders	2026-12-04 20:58:00.15147+00
f4048c1e-7b59-4762-a37e-6fff3c003d8b	6db1e244-d7b8-48f1-8abb-b6ca3d44b318	merchant-orders	2026-12-04 20:58:00.155779+00
fc8066c6-1c23-4dce-a630-f6488f394985	088e4608-42c4-4f2e-8487-d0cef07191e6	merchant-orders	2026-12-04 20:58:00.158273+00
b20caca3-c613-469f-939a-d4b8cc22be5f	9bb4437b-cbac-4cb6-bbef-f41cd28c45aa	merchant-orders	2026-12-04 20:58:00.160671+00
9df4d795-78a5-4aa5-8b51-c92e17d42a66	4391fe71-9d40-41f4-903a-78fe4c65e138	merchant-orders	2026-12-04 20:58:00.163066+00
7dde9028-969f-4c96-8f2b-4ea1ed365fff	b17de694-fbc3-467f-be17-90ac2d8258aa	merchant-orders	2026-12-04 20:58:00.165093+00
3b352a60-d6f8-4b8f-9c04-6b02a3055c91	a4ce7f23-76df-4383-9900-00821ec4d504	merchant-orders	2026-12-04 20:58:00.167238+00
ccfd396b-f9d4-4fb1-a5a7-d8dbe00cbb0f	9b27536c-8543-4881-a797-73f524333df3	merchant-orders	2026-12-04 20:58:00.169396+00
2c80cf1d-b26d-4336-98ad-82280a4ad3c2	b507bdfd-8a4b-4ec8-809d-6277cbfd1085	merchant-orders	2026-12-04 20:58:00.171365+00
9ce34c96-315f-464a-8c65-19262bc0f276	62db8b1d-60cd-4aa6-b7ac-0b664322722f	merchant-orders	2026-12-04 20:58:00.173137+00
e95fb0f7-0b94-4a29-b0c3-5ca4a9de9312	56e4087c-18dc-4de6-8fbd-0461754b0c6f	merchant-orders	2026-12-04 20:58:00.174624+00
3bcc8999-a857-46d8-b9a2-67d1289be76b	6f9eb171-5169-49b4-869a-bf53cae65725	merchant-orders	2026-12-04 20:58:00.17617+00
4da53f71-d920-45d4-93d0-b600a35c660e	9d282320-e068-4464-ab4e-4e334ed0c529	merchant-orders	2026-12-04 20:58:00.17784+00
30a066c5-8d55-4f14-b401-d0aed25cc849	8887d3a0-c490-4545-a4c5-ddcaed19116a	merchant-orders	2026-12-04 20:58:00.179533+00
7ce620c6-d027-4087-bb47-c3e9f1391b9f	c90f99fd-7d78-45df-ac88-0fbddcf06672	merchant-orders	2026-12-04 20:58:00.181206+00
b99b4291-7408-49b6-92a3-a63f56546adb	da2a9f13-25ad-4c5c-a1b2-8ae550609aa3	merchant-orders	2026-12-04 20:58:00.182719+00
e563c940-f983-41bd-a4e1-8e372843c05f	91407a43-de89-418c-8e82-571ccdb5a185	merchant-orders	2026-12-04 20:58:00.184121+00
9aa3b0d7-4989-4915-9aa9-84d225df8cf6	60107094-a271-4d93-8918-65bf6364bb16	merchant-orders	2026-12-04 20:58:00.185662+00
57cca363-2c93-4d33-8c8b-992078f1bf5b	6c4d2b81-35e5-4ef2-9080-ffc3f0cdada9	merchant-orders	2026-12-04 20:58:00.187155+00
605f224a-cd12-4e30-b553-1ce4c3e6eee1	929a4d07-4a81-4163-af9e-0d1769681225	merchant-orders	2026-12-04 20:58:00.188548+00
ccdad56e-a406-4863-9552-abf7534ed1e8	02270ea0-4fa2-45cc-b7b7-832e765b2ed1	merchant-orders	2026-12-04 20:58:00.189974+00
8ddd19de-d2e3-4614-9cbf-16b7b58cf7d7	1e276e8e-6785-4276-a139-2d1b0da0ea66	merchant-orders	2026-12-04 20:58:00.191483+00
67c5921f-5fce-4010-ac29-0751988eff17	b6580ffb-057d-407c-964a-801176516cad	merchant-orders	2026-12-04 20:58:01.17027+00
77f34710-6382-4681-92ce-42d3e03b3293	2676f7f3-7ecb-4149-8f94-c5ddedd96f2b	merchant-orders	2026-12-04 20:58:01.173438+00
ba86a1df-a014-4787-b4bb-00f554805d27	4ffd61ae-1afd-4f50-8364-6e032595f2f8	merchant-orders	2026-12-04 20:58:01.175622+00
074036b3-ed77-48d0-a202-98c4dc06f08c	c6ecc4c2-6d05-4d0c-a6cf-7ce277b81ab2	merchant-orders	2026-12-04 20:58:01.177514+00
f4e3f39a-26f2-40cd-994e-c8907cf4bde7	e8161807-3bf6-47e6-9fd9-2f7a021d3e27	merchant-orders	2026-12-04 20:58:01.179499+00
dd4172f4-2869-401f-9f58-da80d15d0af6	6215c29e-6ad6-4c10-9fd9-b8e5bb2b818e	merchant-orders	2026-12-04 20:58:01.181442+00
cb43a608-72ea-4789-868f-37cc55ad74ad	fb28ff27-1b1f-4552-8813-ae0cb0705356	merchant-orders	2026-12-04 20:58:01.183353+00
91433000-fb4f-4251-985f-10c7f696f093	110f00c3-8a43-4e4b-a65d-23b5e6b17c2a	merchant-orders	2026-12-04 20:58:01.185089+00
3ab7dd5e-2ea9-4f7e-9028-a19384a00188	f41a8c75-48c9-4e00-8ed7-1b7bfba5a8e4	merchant-orders	2026-12-04 20:58:01.186475+00
a1d9ada8-7388-4d21-8e9a-9b31027a954f	8fe35c75-e510-4f1a-b663-c542cbdeb9ba	merchant-orders	2026-12-04 20:58:01.187623+00
27e640d6-6f60-4643-977f-34166350d494	a7454b1c-68e8-43be-b7f8-f08da4b3094a	merchant-orders	2026-12-04 20:58:01.188834+00
e622aa4e-8c81-4e93-95e9-c32ac5a0d1a9	b8d97498-5239-482c-8427-ebe50bff8762	merchant-orders	2026-12-04 20:58:01.190306+00
ad24ace2-06d1-4e0c-b731-7374dadfe4f8	2d0adf48-ef91-45ad-b2ce-f88717200142	merchant-orders	2026-12-04 20:58:01.191667+00
15d43b36-f23a-4e88-9685-46fe73476be7	df190947-4a38-4fe7-826e-449d652ff812	merchant-orders	2026-12-04 20:58:01.193163+00
\.


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: merchant_api_keys merchant_api_keys_key_hash_key; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_api_keys
    ADD CONSTRAINT merchant_api_keys_key_hash_key UNIQUE (key_hash);


--
-- Name: merchant_api_keys merchant_api_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_api_keys
    ADD CONSTRAINT merchant_api_keys_pkey PRIMARY KEY (id);


--
-- Name: merchant_orders merchant_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_orders
    ADD CONSTRAINT merchant_orders_pkey PRIMARY KEY (id);


--
-- Name: merchant_webhook_endpoints merchant_webhook_endpoints_merchant_id_key; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_webhook_endpoints
    ADD CONSTRAINT merchant_webhook_endpoints_merchant_id_key UNIQUE (merchant_id);


--
-- Name: merchant_webhook_endpoints merchant_webhook_endpoints_pkey; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_webhook_endpoints
    ADD CONSTRAINT merchant_webhook_endpoints_pkey PRIMARY KEY (id);


--
-- Name: merchants merchants_business_reg_no_key; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_business_reg_no_key UNIQUE (business_reg_no);


--
-- Name: merchants merchants_email_key; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_email_key UNIQUE (email);


--
-- Name: merchants merchants_pkey; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_pkey PRIMARY KEY (id);


--
-- Name: merchants merchants_user_id_key; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchants
    ADD CONSTRAINT merchants_user_id_key UNIQUE (user_id);


--
-- Name: processed_events processed_events_pkey; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.processed_events
    ADD CONSTRAINT processed_events_pkey PRIMARY KEY (id);


--
-- Name: processed_events uq_processed_events_event_consumer; Type: CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.processed_events
    ADD CONSTRAINT uq_processed_events_event_consumer UNIQUE (event_id, consumer_name);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_api_keys_hash; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_api_keys_hash ON public.merchant_api_keys USING btree (key_hash);


--
-- Name: idx_api_keys_merchant; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_api_keys_merchant ON public.merchant_api_keys USING btree (merchant_id);


--
-- Name: idx_merchant_orders_idemp; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchant_orders_idemp ON public.merchant_orders USING btree (merchant_id, idempotency_key);


--
-- Name: idx_merchant_orders_merchant; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchant_orders_merchant ON public.merchant_orders USING btree (merchant_id);


--
-- Name: idx_merchant_orders_parcel; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchant_orders_parcel ON public.merchant_orders USING btree (parcel_id);


--
-- Name: idx_merchant_orders_tracking; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchant_orders_tracking ON public.merchant_orders USING btree (tracking_no);


--
-- Name: idx_merchants_email; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchants_email ON public.merchants USING btree (email);


--
-- Name: idx_merchants_reg_no; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchants_reg_no ON public.merchants USING btree (business_reg_no);


--
-- Name: idx_merchants_status; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchants_status ON public.merchants USING btree (status);


--
-- Name: idx_merchants_user_id; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_merchants_user_id ON public.merchants USING btree (user_id);


--
-- Name: idx_webhooks_merchant; Type: INDEX; Schema: public; Owner: merchant
--

CREATE INDEX idx_webhooks_merchant ON public.merchant_webhook_endpoints USING btree (merchant_id);


--
-- Name: merchant_api_keys merchant_api_keys_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_api_keys
    ADD CONSTRAINT merchant_api_keys_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id) ON DELETE CASCADE;


--
-- Name: merchant_orders merchant_orders_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_orders
    ADD CONSTRAINT merchant_orders_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id) ON DELETE CASCADE;


--
-- Name: merchant_webhook_endpoints merchant_webhook_endpoints_merchant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: merchant
--

ALTER TABLE ONLY public.merchant_webhook_endpoints
    ADD CONSTRAINT merchant_webhook_endpoints_merchant_id_fkey FOREIGN KEY (merchant_id) REFERENCES public.merchants(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict ZtfSmUhsahnnlZ2C1CUV24wJ22YWAuL3x0wEI8er4efl3kA40Lb3mlkuKTpnKzg

