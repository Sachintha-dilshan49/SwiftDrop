--
-- PostgreSQL database dump
--

\restrict Sk0zcOjrq8OlulxrXD29OMzoPrh51HrpuGmNJQoZwvgEUJBadVNAg8NkiftUIEZ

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

ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_reviewed_by_fkey;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_replaced_by_fkey;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.oauth_login_codes DROP CONSTRAINT IF EXISTS oauth_login_codes_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.oauth_accounts DROP CONSTRAINT IF EXISTS oauth_accounts_user_id_fkey;
DROP INDEX IF EXISTS public.uq_users_mobile_number;
DROP INDEX IF EXISTS public.uq_users_email_lower;
DROP INDEX IF EXISTS public.uq_oauth2_registered_client_client_id;
DROP INDEX IF EXISTS public.idx_user_roles_role_id;
DROP INDEX IF EXISTS public.idx_refresh_tokens_user_id;
DROP INDEX IF EXISTS public.idx_password_reset_tokens_user_id;
DROP INDEX IF EXISTS public.idx_oauth_login_codes_expires_at;
DROP INDEX IF EXISTS public.idx_oauth_accounts_user_id;
DROP INDEX IF EXISTS public.idx_oauth2_authorization_principal;
DROP INDEX IF EXISTS public.flyway_schema_history_s_idx;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.user_roles DROP CONSTRAINT IF EXISTS user_roles_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth_accounts DROP CONSTRAINT IF EXISTS uq_oauth_provider_account;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_name_key;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_token_hash_key;
ALTER TABLE IF EXISTS ONLY public.refresh_tokens DROP CONSTRAINT IF EXISTS refresh_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_token_hash_key;
ALTER TABLE IF EXISTS ONLY public.password_reset_tokens DROP CONSTRAINT IF EXISTS password_reset_tokens_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth_login_codes DROP CONSTRAINT IF EXISTS oauth_login_codes_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth_login_codes DROP CONSTRAINT IF EXISTS oauth_login_codes_code_hash_key;
ALTER TABLE IF EXISTS ONLY public.oauth_accounts DROP CONSTRAINT IF EXISTS oauth_accounts_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth2_registered_client DROP CONSTRAINT IF EXISTS oauth2_registered_client_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth2_authorization DROP CONSTRAINT IF EXISTS oauth2_authorization_pkey;
ALTER TABLE IF EXISTS ONLY public.oauth2_authorization_consent DROP CONSTRAINT IF EXISTS oauth2_authorization_consent_pkey;
ALTER TABLE IF EXISTS ONLY public.flyway_schema_history DROP CONSTRAINT IF EXISTS flyway_schema_history_pk;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_roles;
DROP TABLE IF EXISTS public.roles;
DROP TABLE IF EXISTS public.refresh_tokens;
DROP TABLE IF EXISTS public.password_reset_tokens;
DROP TABLE IF EXISTS public.oauth_login_codes;
DROP TABLE IF EXISTS public.oauth_accounts;
DROP TABLE IF EXISTS public.oauth2_registered_client;
DROP TABLE IF EXISTS public.oauth2_authorization_consent;
DROP TABLE IF EXISTS public.oauth2_authorization;
DROP TABLE IF EXISTS public.flyway_schema_history;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: auth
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


ALTER TABLE public.flyway_schema_history OWNER TO auth;

--
-- Name: oauth2_authorization; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.oauth2_authorization (
    id character varying(100) NOT NULL,
    registered_client_id character varying(100) NOT NULL,
    principal_name character varying(200) NOT NULL,
    authorization_grant_type character varying(100) NOT NULL,
    authorized_scopes character varying(1000) DEFAULT NULL::character varying,
    attributes text,
    state character varying(500) DEFAULT NULL::character varying,
    authorization_code_value text,
    authorization_code_issued_at timestamp with time zone,
    authorization_code_expires_at timestamp with time zone,
    authorization_code_metadata text,
    access_token_value text,
    access_token_issued_at timestamp with time zone,
    access_token_expires_at timestamp with time zone,
    access_token_metadata text,
    access_token_type character varying(100) DEFAULT NULL::character varying,
    access_token_scopes character varying(1000) DEFAULT NULL::character varying,
    oidc_id_token_value text,
    oidc_id_token_issued_at timestamp with time zone,
    oidc_id_token_expires_at timestamp with time zone,
    oidc_id_token_metadata text,
    refresh_token_value text,
    refresh_token_issued_at timestamp with time zone,
    refresh_token_expires_at timestamp with time zone,
    refresh_token_metadata text,
    user_code_value text,
    user_code_issued_at timestamp with time zone,
    user_code_expires_at timestamp with time zone,
    user_code_metadata text,
    device_code_value text,
    device_code_issued_at timestamp with time zone,
    device_code_expires_at timestamp with time zone,
    device_code_metadata text
);


ALTER TABLE public.oauth2_authorization OWNER TO auth;

--
-- Name: oauth2_authorization_consent; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.oauth2_authorization_consent (
    registered_client_id character varying(100) NOT NULL,
    principal_name character varying(200) NOT NULL,
    authorities character varying(1000) NOT NULL
);


ALTER TABLE public.oauth2_authorization_consent OWNER TO auth;

--
-- Name: oauth2_registered_client; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.oauth2_registered_client (
    id character varying(100) NOT NULL,
    client_id character varying(100) NOT NULL,
    client_id_issued_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    client_secret character varying(200) DEFAULT NULL::character varying,
    client_secret_expires_at timestamp with time zone,
    client_name character varying(200) NOT NULL,
    client_authentication_methods character varying(1000) NOT NULL,
    authorization_grant_types character varying(1000) NOT NULL,
    redirect_uris character varying(1000) DEFAULT NULL::character varying,
    post_logout_redirect_uris character varying(1000) DEFAULT NULL::character varying,
    scopes character varying(1000) NOT NULL,
    client_settings character varying(2000) NOT NULL,
    token_settings character varying(2000) NOT NULL
);


ALTER TABLE public.oauth2_registered_client OWNER TO auth;

--
-- Name: oauth_accounts; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.oauth_accounts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    provider character varying(30) NOT NULL,
    provider_user_id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.oauth_accounts OWNER TO auth;

--
-- Name: oauth_login_codes; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.oauth_login_codes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    code_hash character varying(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.oauth_login_codes OWNER TO auth;

--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.password_reset_tokens (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    token_hash character varying(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.password_reset_tokens OWNER TO auth;

--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.refresh_tokens (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    token_hash character varying(255) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    replaced_by uuid,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.refresh_tokens OWNER TO auth;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(30) NOT NULL,
    CONSTRAINT chk_roles_name CHECK (((name)::text = ANY ((ARRAY['CUSTOMER'::character varying, 'MERCHANT'::character varying, 'COURIER'::character varying, 'DISPATCHER'::character varying, 'ADMIN'::character varying])::text[])))
);


ALTER TABLE public.roles OWNER TO auth;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: auth
--

ALTER TABLE public.roles ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.user_roles (
    user_id uuid NOT NULL,
    role_id bigint NOT NULL,
    assignment_status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    assigned_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    reviewed_at timestamp with time zone,
    reviewed_by uuid,
    CONSTRAINT chk_user_roles_status CHECK (((assignment_status)::text = ANY ((ARRAY['PENDING'::character varying, 'ACTIVE'::character varying, 'REJECTED'::character varying, 'SUSPENDED'::character varying])::text[])))
);


ALTER TABLE public.user_roles OWNER TO auth;

--
-- Name: users; Type: TABLE; Schema: public; Owner: auth
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    full_name character varying(150) NOT NULL,
    email character varying(255) NOT NULL,
    mobile_number character varying(30),
    password_hash character varying(255),
    account_status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    email_verified boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    password_reset_email character varying(255),
    CONSTRAINT chk_users_account_status CHECK (((account_status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'SUSPENDED'::character varying, 'DISABLED'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO auth;

--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	create auth tables	SQL	V1__create_auth_tables.sql	427391598	auth	2026-12-04 20:56:48.056434	90	t
2	2	create oauth login codes	SQL	V2__create_oauth_login_codes.sql	-2005132465	auth	2026-12-04 20:56:48.177395	10	t
3	3	unique user mobile numbers	SQL	V3__unique_user_mobile_numbers.sql	1535160245	auth	2026-12-04 20:56:48.203512	3	t
4	4	drop profile tables	SQL	V4__drop_profile_tables.sql	934928446	auth	2026-12-04 20:56:48.216295	8	t
5	5	password reset	SQL	V5__password_reset.sql	-1382884001	auth	2026-12-04 20:56:48.244839	10	t
6	6	oauth authorization server	SQL	V6__oauth_authorization_server.sql	-543459544	auth	2026-12-04 20:56:48.264574	35	t
\.


--
-- Data for Name: oauth2_authorization; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.oauth2_authorization (id, registered_client_id, principal_name, authorization_grant_type, authorized_scopes, attributes, state, authorization_code_value, authorization_code_issued_at, authorization_code_expires_at, authorization_code_metadata, access_token_value, access_token_issued_at, access_token_expires_at, access_token_metadata, access_token_type, access_token_scopes, oidc_id_token_value, oidc_id_token_issued_at, oidc_id_token_expires_at, oidc_id_token_metadata, refresh_token_value, refresh_token_issued_at, refresh_token_expires_at, refresh_token_metadata, user_code_value, user_code_issued_at, user_code_expires_at, user_code_metadata, device_code_value, device_code_issued_at, device_code_expires_at, device_code_metadata) FROM stdin;
\.


--
-- Data for Name: oauth2_authorization_consent; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.oauth2_authorization_consent (registered_client_id, principal_name, authorities) FROM stdin;
\.


--
-- Data for Name: oauth2_registered_client; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.oauth2_registered_client (id, client_id, client_id_issued_at, client_secret, client_secret_expires_at, client_name, client_authentication_methods, authorization_grant_types, redirect_uris, post_logout_redirect_uris, scopes, client_settings, token_settings) FROM stdin;
\.


--
-- Data for Name: oauth_accounts; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.oauth_accounts (id, user_id, provider, provider_user_id, created_at) FROM stdin;
\.


--
-- Data for Name: oauth_login_codes; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.oauth_login_codes (id, user_id, code_hash, expires_at, consumed_at, created_at) FROM stdin;
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.password_reset_tokens (id, user_id, token_hash, expires_at, used_at, created_at) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.refresh_tokens (id, user_id, token_hash, expires_at, revoked_at, replaced_by, created_at) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.roles (id, name) FROM stdin;
1	CUSTOMER
2	MERCHANT
3	COURIER
4	DISPATCHER
5	ADMIN
\.


--
-- Data for Name: user_roles; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.user_roles (user_id, role_id, assignment_status, assigned_at, reviewed_at, reviewed_by) FROM stdin;
4b2398aa-c15d-4893-bea1-de1f330c0e79	5	ACTIVE	2026-06-30 12:15:00+00	2026-06-30 18:15:00+00	\N
2966605e-7b57-40bb-bf9b-126c70d3ac61	5	ACTIVE	2026-07-08 03:30:00+00	2026-07-08 22:30:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
1f336c0d-45b5-4840-829a-9ae56fdd810b	4	ACTIVE	2026-08-27 11:37:00+00	2026-08-27 16:37:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
22903fbf-0a03-40e2-935d-d9edf9c90d31	4	ACTIVE	2026-08-17 12:18:00+00	2026-08-17 21:18:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
8abb9e26-3cf5-4f83-9fd5-e563b67d348d	4	ACTIVE	2026-08-26 12:24:00+00	2026-08-27 16:24:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
d17469cb-000e-4d3e-86e9-ae3db2f53c92	3	ACTIVE	2026-08-19 07:51:00+00	2026-08-20 07:51:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
cfc42ef9-3161-4833-be70-aacde4852e60	3	ACTIVE	2026-08-26 02:37:00+00	2026-08-26 16:37:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
869ee96c-db25-4a26-81d6-9813eeca1fa9	3	ACTIVE	2026-09-04 02:33:00+00	2026-09-04 13:33:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
41d25631-1381-48b1-a48e-15fd5357f225	3	ACTIVE	2026-08-18 11:05:00+00	2026-08-18 15:05:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
7422ce53-1539-4cc7-93a8-24197b73052d	3	ACTIVE	2026-08-01 04:40:00+00	2026-08-01 19:40:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
aab05234-96ab-4cf6-8c88-9ad430687b79	3	ACTIVE	2026-08-20 12:47:00+00	2026-08-21 15:47:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
5194a3e3-b1e9-48bd-97f5-fcd8aafd8190	3	ACTIVE	2026-09-19 04:27:00+00	2026-09-19 07:27:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
89e2169c-703d-45c9-8eeb-758b86c51432	3	ACTIVE	2026-08-23 12:50:00+00	2026-08-23 17:50:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
9adb5022-ecfd-424d-ba28-30f6bcea3ac6	3	ACTIVE	2026-08-11 10:35:00+00	2026-08-12 16:35:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
7aeac292-c774-46f5-99a7-8e04abedb8c1	3	ACTIVE	2026-09-08 04:57:00+00	2026-09-08 21:57:00+00	4b2398aa-c15d-4893-bea1-de1f330c0e79
74624803-bcff-4031-962a-bcd1602a2c44	1	ACTIVE	2026-09-30 10:31:00+00	\N	\N
74624803-bcff-4031-962a-bcd1602a2c44	2	ACTIVE	2026-09-30 10:31:00+00	\N	\N
12829a55-3e0e-4dc9-a624-2c896d299463	1	ACTIVE	2026-10-10 05:24:00+00	\N	\N
12829a55-3e0e-4dc9-a624-2c896d299463	2	ACTIVE	2026-10-10 05:24:00+00	\N	\N
932235d6-f4ea-4de1-b9d0-6a0a920c4ff5	1	ACTIVE	2026-09-19 10:12:00+00	\N	\N
932235d6-f4ea-4de1-b9d0-6a0a920c4ff5	2	ACTIVE	2026-09-19 10:12:00+00	\N	\N
824644d3-5ff4-4214-83c2-aa748b101515	1	ACTIVE	2026-09-23 08:02:00+00	\N	\N
824644d3-5ff4-4214-83c2-aa748b101515	2	ACTIVE	2026-09-23 08:02:00+00	\N	\N
61113f5b-86e9-40e5-8cf7-1421d992c2a9	1	ACTIVE	2026-09-09 05:40:00+00	\N	\N
61113f5b-86e9-40e5-8cf7-1421d992c2a9	2	ACTIVE	2026-09-09 05:40:00+00	\N	\N
f4506832-5b73-4156-8cc0-b0891f8ba49b	1	ACTIVE	2026-10-07 05:54:00+00	\N	\N
f4506832-5b73-4156-8cc0-b0891f8ba49b	2	ACTIVE	2026-10-07 05:54:00+00	\N	\N
d1a1fcad-77c8-4fd9-a74f-d158dadfe9ef	1	ACTIVE	2026-09-12 07:20:00+00	\N	\N
84b00ac6-d108-4169-8008-70bd2e2465bf	1	ACTIVE	2026-10-07 05:56:00+00	\N	\N
1f201567-55ed-412d-a25d-60557fb490c7	1	ACTIVE	2026-10-03 04:40:00+00	\N	\N
b4b34d50-014d-4434-aa9f-f08979bf57af	1	ACTIVE	2026-10-28 05:43:00+00	\N	\N
2b0a9282-f911-4a40-90cf-6890a4f11cdf	1	ACTIVE	2026-10-14 08:15:00+00	\N	\N
ddc58e3b-a993-481e-8917-ba40d9158a24	1	ACTIVE	2026-10-02 10:21:00+00	\N	\N
5bdcb809-80f7-46f9-86a9-50e0a9e0f647	1	ACTIVE	2026-10-05 04:14:00+00	\N	\N
7eeab156-0165-4f09-a112-7a40ec4d07a2	1	ACTIVE	2026-10-26 02:45:00+00	\N	\N
f39a97d1-fb3c-4024-9f29-801bb85bf4e6	1	ACTIVE	2026-10-01 10:50:00+00	\N	\N
1510ef70-66f2-4c5c-8dc1-3b7ac7ecbb3e	1	ACTIVE	2026-08-24 12:36:00+00	\N	\N
75e3eff2-9b9b-4ecf-a0f3-2fd4f268f5ec	1	ACTIVE	2026-10-29 03:49:00+00	\N	\N
fde402fe-27ad-4e34-937b-24fa8501cdd9	1	ACTIVE	2026-10-27 06:19:00+00	\N	\N
2ac6e993-a15a-4368-8c3a-2414ad1bca84	1	ACTIVE	2026-11-05 13:26:00+00	\N	\N
c0a1b443-9f1b-4350-9988-5938850e17d6	1	ACTIVE	2026-10-18 11:37:00+00	\N	\N
fb3ca26b-3be3-4628-af44-2f92a369fc80	1	ACTIVE	2026-08-20 11:30:00+00	\N	\N
fabfdf23-23f1-41f7-b1ca-028ebd6c69a9	1	ACTIVE	2026-10-05 03:27:00+00	\N	\N
fe11b0e4-768c-4a1d-aa44-5145bdbea98f	1	ACTIVE	2026-09-09 10:34:00+00	\N	\N
9232e643-3427-4911-b6b4-73948ec456f2	1	ACTIVE	2026-08-29 08:51:00+00	\N	\N
e51e3e72-e314-43a1-a141-f98bd5efbe3f	1	ACTIVE	2026-08-24 12:05:00+00	\N	\N
133a1530-4ce3-404f-913a-d56bd228136b	1	ACTIVE	2026-10-05 05:47:00+00	\N	\N
37f489e3-fcfc-451e-8502-71419e62d6cd	1	ACTIVE	2026-09-19 10:55:00+00	\N	\N
3d8b222b-0bb8-4cf5-b70f-fcbcf0603015	1	ACTIVE	2026-08-30 09:14:00+00	\N	\N
84886b7e-5800-44a3-ae32-2edc7348b871	1	ACTIVE	2026-09-06 09:43:00+00	\N	\N
51fd3caa-bb8b-48c9-b3eb-ae6b8565d6be	1	ACTIVE	2026-10-30 11:55:00+00	\N	\N
eb4e82b5-70c2-42bd-9f20-ab3512ef6e2d	1	ACTIVE	2026-08-30 02:32:00+00	\N	\N
aa640e02-e95a-4b86-ac49-6888156ec0fc	1	ACTIVE	2026-09-14 05:18:00+00	\N	\N
c4e4e9e4-c8dd-4532-800a-67d224d6edc5	1	ACTIVE	2026-08-31 13:23:00+00	\N	\N
363c3771-cfbc-4b8f-87f5-20a0023aac09	1	ACTIVE	2026-08-26 10:07:00+00	\N	\N
c0f4b582-8c99-4a66-b3a2-d47e543a1658	1	ACTIVE	2026-09-29 12:01:00+00	\N	\N
f8651779-660b-4700-9c5f-0ea614707d9b	1	ACTIVE	2026-10-16 03:34:00+00	\N	\N
163aaacb-c177-490c-a80a-3cf3826eb64b	1	ACTIVE	2026-10-03 10:10:00+00	\N	\N
9310e8be-12df-4055-ac82-4e581d41e9b4	1	ACTIVE	2026-10-17 10:06:00+00	\N	\N
ce36c068-cd6e-4c45-9fed-901bf162b1a9	1	ACTIVE	2026-09-09 03:30:00+00	\N	\N
eb0cc09b-f809-4521-bb6c-13ec7fa1f1da	1	ACTIVE	2026-08-31 12:55:00+00	\N	\N
615a8acd-88ac-4825-8021-648192c97bb6	1	ACTIVE	2026-10-20 07:34:00+00	\N	\N
49411eb7-fecb-4874-a5c5-2d9e582d05d6	1	ACTIVE	2026-09-05 06:47:00+00	\N	\N
d282c238-6acd-4d88-9d38-ff13936f0fce	1	ACTIVE	2026-08-20 07:15:00+00	\N	\N
9707feb3-e2a9-4c4d-99ad-faad681d8e74	1	ACTIVE	2026-08-18 04:11:00+00	\N	\N
73e83973-af52-44a9-b70e-97173081afe4	1	ACTIVE	2026-09-26 10:15:00+00	\N	\N
0691133d-d826-41a6-a2ab-32d998556e34	1	ACTIVE	2026-10-10 08:00:00+00	\N	\N
0d75bb5d-0780-4b7b-98a3-b91ab88e6607	1	ACTIVE	2026-10-10 08:00:00+00	\N	\N
aaa7ac8e-9485-4916-b159-c474a83d0cfe	1	ACTIVE	2026-10-07 10:35:00+00	\N	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: auth
--

COPY public.users (id, full_name, email, mobile_number, password_hash, account_status, email_verified, created_at, updated_at, password_reset_email) FROM stdin;
74624803-bcff-4031-962a-bcd1602a2c44	Chamari Peiris	chamari.peiris@merchant.example.com	0782401774	$2a$12$l9gjoa7B50buXpH7Tx8DFeYBqsNWkbzY6ZuIbt90nCZfRk.gF9rhO	ACTIVE	t	2026-09-30 10:31:00+00	2026-09-30 10:31:00+00	\N
12829a55-3e0e-4dc9-a624-2c896d299463	Sajith Karunaratne	sajith.karunaratne@merchant.example.com	0774891635	$2a$12$aL.RzZMr9mQKWWrJOTsdgOb4R.hlg5uMamHwvWziC32H7oafpiA1W	ACTIVE	t	2026-10-10 05:24:00+00	2026-10-10 05:24:00+00	\N
932235d6-f4ea-4de1-b9d0-6a0a920c4ff5	Lahiru Senanayake	lahiru.senanayake@merchant.example.com	0770480984	$2a$12$e29qOrIIaH9pDRZj4.EY.ejE.4xF2xgMGX5EM4o0sONPzW/DlUmQ2	ACTIVE	t	2026-09-19 10:12:00+00	2026-09-19 10:12:00+00	\N
824644d3-5ff4-4214-83c2-aa748b101515	Lahiru Wijesinghe	lahiru.wijesinghe@merchant.example.com	0782262943	$2a$12$hlnERD/QDuE6DhJ52oTpSeNtyOTTwIClcOtYE/Nz09tyDb7PN90vW	ACTIVE	t	2026-09-23 08:02:00+00	2026-09-23 08:02:00+00	\N
4b2398aa-c15d-4893-bea1-de1f330c0e79	Sachintha Dilshan	admin@swiftdrop.example.com	0703897827	$2a$12$Rd8aoDoXwYxpWyoAMG63XOtBboy/ywsCZctuTc1hP0bbfBr5ygPza	ACTIVE	t	2026-06-30 12:15:00+00	2026-06-30 12:15:00+00	\N
2966605e-7b57-40bb-bf9b-126c70d3ac61	Ops Admin	ops.admin@swiftdrop.example.com	0707362069	$2a$12$YT3rWmQVNy8tanjT.XFr3eKdf6MuPmy4Nwj7WypFxtDwY3rZ2vZXe	ACTIVE	t	2026-07-08 03:30:00+00	2026-07-08 03:30:00+00	\N
1f336c0d-45b5-4840-829a-9ae56fdd810b	Hiruni Nawaz	dispatcher1@swiftdrop.example.com	0766643372	$2a$12$/.05cQkcn0p1SASeRWmAGOvMqJPTCkpwN7yzJ.Tf2wtSrzzH6dEBe	ACTIVE	t	2026-08-27 11:37:00+00	2026-08-27 11:37:00+00	\N
22903fbf-0a03-40e2-935d-d9edf9c90d31	Hiruni Weerasinghe	dispatcher2@swiftdrop.example.com	0763536741	$2a$12$RP6tZgLTiTLsVxJfMiIFC.tDKnrRJRevQoM8zmLPtDKug4FsiH9vm	ACTIVE	t	2026-08-17 12:18:00+00	2026-08-17 12:18:00+00	\N
8abb9e26-3cf5-4f83-9fd5-e563b67d348d	Sajith Wijesinghe	dispatcher3@swiftdrop.example.com	0765276291	$2a$12$ke3HYkpWgZqRD.O7tEuX6ODWMpkk747yviZfnDzyYMWbVIyDVp.M.	ACTIVE	t	2026-08-26 12:24:00+00	2026-08-26 12:24:00+00	\N
d17469cb-000e-4d3e-86e9-ae3db2f53c92	Malith Wijesinghe	courier01@swiftdrop.example.com	0705825274	$2a$12$VzNPUpPJnzK2.OnxpTxmCeIVat2aXZfiYXxOs/Di6TU6marqqTcZ6	ACTIVE	t	2026-08-19 07:51:00+00	2026-08-19 07:51:00+00	\N
cfc42ef9-3161-4833-be70-aacde4852e60	Supuni Jayasinghe	courier02@swiftdrop.example.com	0744232026	$2a$12$A3tKMKFb74qCMwsYqDsCNOJyYgj6fAYOKQEOQtTUrhK52EoWw6AIO	ACTIVE	t	2026-08-26 02:37:00+00	2026-08-26 02:37:00+00	\N
869ee96c-db25-4a26-81d6-9813eeca1fa9	Mohamed Weerasinghe	courier03@swiftdrop.example.com	0745692595	$2a$12$bQkZsqiGrqir93UhD1wSPu4W82ppF0lpIWWkDN8vaTa.YhQu7Px2K	ACTIVE	t	2026-09-04 02:33:00+00	2026-09-04 02:33:00+00	\N
41d25631-1381-48b1-a48e-15fd5357f225	Dimuth Nawaz	courier04@swiftdrop.example.com	0728377257	$2a$12$BVuToS9tBfEYVIszK8ph3uXY4OcLn29lyFIy7b6c/40CNyD3Xy6Mm	ACTIVE	t	2026-08-18 11:05:00+00	2026-08-18 11:05:00+00	\N
7422ce53-1539-4cc7-93a8-24197b73052d	Ishara Rahman	courier05@swiftdrop.example.com	0778737854	$2a$12$cUKlbMyIdF21AqRGSaLo.e5HWxLmhaSfARX6DgAb3Sv7VDsiM1zc2	ACTIVE	t	2026-08-01 04:40:00+00	2026-08-01 04:40:00+00	\N
aab05234-96ab-4cf6-8c88-9ad430687b79	Sachini Fonseka	courier06@swiftdrop.example.com	0767793065	$2a$12$jPbeCYsbhBxBDmRFsf2XvefPIuJrZu664EuzmD8qr0nNAL97m4CQ2	ACTIVE	t	2026-08-20 12:47:00+00	2026-08-20 12:47:00+00	\N
5194a3e3-b1e9-48bd-97f5-fcd8aafd8190	Thisaru Liyanage	courier07@swiftdrop.example.com	0746284855	$2a$12$IKNXEBcG7snML0tq/l3av.fKkil.r0ynqQjUEtTFzGFYfjJwdGmOq	ACTIVE	t	2026-09-19 04:27:00+00	2026-09-19 04:27:00+00	\N
89e2169c-703d-45c9-8eeb-758b86c51432	Nimal de Silva	courier08@swiftdrop.example.com	0742761137	$2a$12$z/tTUPlYsiy7ZaNM.YWCY.bUqjgoDly4HQR/xBl059StSOqwwJHB.	ACTIVE	t	2026-08-23 12:50:00+00	2026-08-23 12:50:00+00	\N
9adb5022-ecfd-424d-ba28-30f6bcea3ac6	Ruwan Weerasinghe	courier09@swiftdrop.example.com	0712894471	$2a$12$0a.OcxvK7/iLsv3ZwCDOy.UAwpb/cb3xWAMXlLJPwIDalJUMtdp6W	ACTIVE	t	2026-08-11 10:35:00+00	2026-08-11 10:35:00+00	\N
7aeac292-c774-46f5-99a7-8e04abedb8c1	Hiruni Liyanage	courier10@swiftdrop.example.com	0700451752	$2a$12$BMHKNdco54zAI8kbAKdzxeXQIwIKipk4lMoV/.760FLFKCJ6gLPFq	ACTIVE	t	2026-09-08 04:57:00+00	2026-09-08 04:57:00+00	\N
75e3eff2-9b9b-4ecf-a0f3-2fd4f268f5ec	Lahiru Nawaz	lahiru.nawaz@example.com	0700341717	$2a$12$pl7VgpRASJgWuxKLnOBfHewvNWBIG3U.5nbWd0sVxPWkTlB3sMLEu	ACTIVE	t	2026-10-29 03:49:00+00	2026-10-29 03:49:00+00	\N
fde402fe-27ad-4e34-937b-24fa8501cdd9	Tharindu Rahman	tharindu.rahman@example.com	0786177595	$2a$12$RdTAQhUMZhVEezg..r5rs.H42Issx1vUjDeLxGUj1uGOrP2il0I7e	ACTIVE	t	2026-10-27 06:19:00+00	2026-10-27 06:19:00+00	\N
2ac6e993-a15a-4368-8c3a-2414ad1bca84	Methmi Peiris	methmi.peiris@example.com	0717295928	$2a$12$8XcV6YP9jXYHP8ImI/YW/eBqyoQP81xO1BQXu..8zPsoDtq0EImfK	ACTIVE	t	2026-11-05 13:26:00+00	2026-11-05 13:26:00+00	\N
61113f5b-86e9-40e5-8cf7-1421d992c2a9	Chathura Perera	chathura.perera@merchant.example.com	0770943404	$2a$12$UZXfxEZCJpt/sPutgyy2Iu7w6kHS3BaJlg24d3IplqhwiUlGi3d/O	ACTIVE	t	2026-09-09 05:40:00+00	2026-09-09 05:40:00+00	\N
f4506832-5b73-4156-8cc0-b0891f8ba49b	Pradeep Wickramasinghe	pradeep.wickramasinghe@merchant.example.com	0760290556	$2a$12$0tsFJ4dXUiHgnMmWiKOPMOCdOMWKekypNSoD55pYaBd31mYoyBrle	ACTIVE	t	2026-10-07 05:54:00+00	2026-10-07 05:54:00+00	\N
d1a1fcad-77c8-4fd9-a74f-d158dadfe9ef	Pradeep Rajapaksa	pradeep.rajapaksa@merchant.example.com	0726996524	$2a$12$slviirCG0RaHSeTY4kj.OevYNm2rkGh/CTs0cGw4IGT14V6E.LIuy	ACTIVE	t	2026-09-12 07:20:00+00	2026-09-12 07:20:00+00	\N
84b00ac6-d108-4169-8008-70bd2e2465bf	Oshada Weerasinghe	oshada.weerasinghe@merchant.example.com	0787692766	$2a$12$tA9VrAMq.Q.Gq.OHorKeROpJdJrKtGdCsbyqIRKFxhdOflTmi6X1G	ACTIVE	t	2026-10-07 05:56:00+00	2026-10-07 05:56:00+00	\N
1f201567-55ed-412d-a25d-60557fb490c7	Demo Customer	customer@example.com	0702392760	$2a$12$F1Le1NZepOtnY8CEHOYuu.v0HBNwJ2OoJyuJjFCFGq.e2A7ocYmBu	ACTIVE	t	2026-10-03 04:40:00+00	2026-10-03 04:40:00+00	\N
b4b34d50-014d-4434-aa9f-f08979bf57af	Anjali Fernando	anjali.fernando@example.com	0761737195	$2a$12$n7tHmDv7QmzJyTf2eC8DOu8I0NPd04TTD58zZCcoX997mZtDDbyPm	ACTIVE	t	2026-10-28 05:43:00+00	2026-10-28 05:43:00+00	\N
2b0a9282-f911-4a40-90cf-6890a4f11cdf	Thisaru Senanayake	thisaru.senanayake@example.com	0703171384	$2a$12$UnAdo3rmdzR3LNOKY1UR8uzxHiy7D8IR/yXKlQM1uimb0VQ4Lpjga	ACTIVE	t	2026-10-14 08:15:00+00	2026-10-14 08:15:00+00	\N
ddc58e3b-a993-481e-8917-ba40d9158a24	Ishara Gunasekara	ishara.gunasekara@example.com	0774426117	$2a$12$PCkyNSxRZwfzjrzymQY9D.IqIyyogXQ3yG.bFBeleuB2htPP4iR2y	ACTIVE	t	2026-10-02 10:21:00+00	2026-10-02 10:21:00+00	\N
5bdcb809-80f7-46f9-86a9-50e0a9e0f647	Tharushi de Silva	tharushi.de.silva@example.com	0706451756	$2a$12$/vl9.QnHopIpYWtm/ZmV3ucLlqAnMvOBPLU8KzCBwZDWdifb0e0YG	ACTIVE	t	2026-10-05 04:14:00+00	2026-10-05 04:14:00+00	\N
7eeab156-0165-4f09-a112-7a40ec4d07a2	Nipuni Liyanage	nipuni.liyanage@example.com	0767872240	$2a$12$IgUxIe7dNfK6y0Dbxl253OyEFOTfAp2ubSlnPTcAWjsAeNdPuYds6	ACTIVE	t	2026-10-26 02:45:00+00	2026-10-26 02:45:00+00	\N
f39a97d1-fb3c-4024-9f29-801bb85bf4e6	Malith de Silva	malith.de.silva@example.com	0701418621	$2a$12$g1SBFw5pn5Z2SqtH/1yLnegyCOeqm7wRGXxxjcqvS7uRJ2M/Iq4..	ACTIVE	t	2026-10-01 10:50:00+00	2026-10-01 10:50:00+00	\N
1510ef70-66f2-4c5c-8dc1-3b7ac7ecbb3e	Thisaru Wickramasinghe	thisaru.wickramasinghe@example.com	0721896886	$2a$12$pFbq78NWOKCvlAjiXsZsoOy5cf1StAZx2XvT8Hq5WVORIb5MPIdAC	ACTIVE	t	2026-08-24 12:36:00+00	2026-08-24 12:36:00+00	\N
c0a1b443-9f1b-4350-9988-5938850e17d6	Hashini Weerasinghe	hashini.weerasinghe@example.com	0785757443	$2a$12$OU7Ua1CS/9xC2mzI/YtaseKUXCP8VoGKk37kRb4ZGmFy16lLq98GG	ACTIVE	t	2026-10-18 11:37:00+00	2026-10-18 11:37:00+00	\N
fb3ca26b-3be3-4628-af44-2f92a369fc80	Methmi Cooray	methmi.cooray@example.com	0765663118	$2a$12$RbiunFMyd/itebSe7AeUeOHjm/6A2JVMu26gxIXJLNo4p9tWaRQAK	ACTIVE	t	2026-08-20 11:30:00+00	2026-08-20 11:30:00+00	\N
fabfdf23-23f1-41f7-b1ca-028ebd6c69a9	Sanduni Silva	sanduni.silva@example.com	0727631910	$2a$12$EydnfGL2zwPjrjLd22x2yuhE2GUknXuI7ELQrFa0CsJ5T5T8my4iu	ACTIVE	t	2026-10-05 03:27:00+00	2026-10-05 03:27:00+00	\N
fe11b0e4-768c-4a1d-aa44-5145bdbea98f	Amaya Senanayake	amaya.senanayake@example.com	0721398560	$2a$12$knvprryAYz6K44WyTJ7a9eT5xK5Y4AN2tc7.PPFY13x7iQosPVOk.	ACTIVE	t	2026-09-09 10:34:00+00	2026-09-09 10:34:00+00	\N
9232e643-3427-4911-b6b4-73948ec456f2	Sanduni Perera	sanduni.perera@example.com	0789265864	$2a$12$ZKfpnDjjyhxrO/BAq5doU.ArHloJI5Y5LjrwieLlHH.SbeCZJG7iK	ACTIVE	t	2026-08-29 08:51:00+00	2026-08-29 08:51:00+00	\N
e51e3e72-e314-43a1-a141-f98bd5efbe3f	Dulani Jayawardena	dulani.jayawardena@example.com	0767207213	$2a$12$WbLEb3e3PgdgV5Qo8j7JLuGxMNqQnRrvh.xt75IlitYrxkEO5CWlK	ACTIVE	t	2026-08-24 12:05:00+00	2026-08-24 12:05:00+00	\N
133a1530-4ce3-404f-913a-d56bd228136b	Dinuka Ratnayake	dinuka.ratnayake@example.com	0709621201	$2a$12$mQM91jpJqTisk1wGn9VVgOtafrANL8kthjxsSjeEhLuMZIHJyqrju	ACTIVE	t	2026-10-05 05:47:00+00	2026-10-05 05:47:00+00	\N
37f489e3-fcfc-451e-8502-71419e62d6cd	Rizwan Jayawardena	rizwan.jayawardena@example.com	0746337605	$2a$12$5uk/UqCmh1BbKesHw9g8HeQNdO/coTWQTzojpSnuDDfLwod0WQvZ2	ACTIVE	t	2026-09-19 10:55:00+00	2026-09-19 10:55:00+00	\N
3d8b222b-0bb8-4cf5-b70f-fcbcf0603015	Senuri Gunasekara	senuri.gunasekara@example.com	0769629453	$2a$12$iXnoh8T4lHA5SYWpU6JdqesX5jHqWOIrCButZK5UL4egYnKPheDf2	ACTIVE	t	2026-08-30 09:14:00+00	2026-08-30 09:14:00+00	\N
84886b7e-5800-44a3-ae32-2edc7348b871	Yasiru Amarasekara	yasiru.amarasekara@example.com	0788162462	$2a$12$cmKH6UY5flWgKOQjbrUtjeJZMlyc2R0TYZpiOPjOECju4h5QV/DSK	ACTIVE	t	2026-09-06 09:43:00+00	2026-09-06 09:43:00+00	\N
51fd3caa-bb8b-48c9-b3eb-ae6b8565d6be	Senuri Karunaratne	senuri.karunaratne@example.com	0705100214	$2a$12$rxfCafBJxwenkAuOt.zp1uPNSwd/pW/iHiRqWV8xjM0jZqOod5Zw2	ACTIVE	t	2026-10-30 11:55:00+00	2026-10-30 11:55:00+00	\N
eb4e82b5-70c2-42bd-9f20-ab3512ef6e2d	Ayesha Amarasekara	ayesha.amarasekara@example.com	0712374484	$2a$12$RuzducN8cywTArBuG8EE.e/bfYyuWzM6VdbVNMaC2a.C2adRJf8UW	ACTIVE	t	2026-08-30 02:32:00+00	2026-08-30 02:32:00+00	\N
aa640e02-e95a-4b86-ac49-6888156ec0fc	Ishara Karunaratne	ishara.karunaratne@example.com	0761346321	$2a$12$lSjLx/J6mQwcE2re8LdRWuBwv/6rohZzTE1/y8jDQV8.08YeZubSe	ACTIVE	t	2026-09-14 05:18:00+00	2026-09-14 05:18:00+00	\N
c4e4e9e4-c8dd-4532-800a-67d224d6edc5	Ayesha Herath	ayesha.herath@example.com	0770296518	$2a$12$.NptnmiUgXMdIyN/lHF//OzEKKzfSU3VqufAcPAc9WqCBD.VGoA6q	ACTIVE	t	2026-08-31 13:23:00+00	2026-08-31 13:23:00+00	\N
363c3771-cfbc-4b8f-87f5-20a0023aac09	Isuru Senanayake	isuru.senanayake@example.com	0769558037	$2a$12$R1IvpD99TTCsSXDjn5a2R.RgYPHPByAf3yv.M1Nq2s4bAdcot509C	ACTIVE	t	2026-08-26 10:07:00+00	2026-08-26 10:07:00+00	\N
c0f4b582-8c99-4a66-b3a2-d47e543a1658	Tharindu Silva	tharindu.silva@example.com	0788424029	$2a$12$wvPp8VmkTzCEsk0eAdJaDe4uFb48lJsx2Nai9XXdY5yKTQvI6MTzy	ACTIVE	t	2026-09-29 12:01:00+00	2026-09-29 12:01:00+00	\N
f8651779-660b-4700-9c5f-0ea614707d9b	Kavindi Nawaz	kavindi.nawaz@example.com	0710147275	$2a$12$Uv8g4822fpKGyS/czhqXzuox2tHRPgmsAGlZg8LCw8u7vmlelQ8/u	ACTIVE	t	2026-10-16 03:34:00+00	2026-10-16 03:34:00+00	\N
163aaacb-c177-490c-a80a-3cf3826eb64b	Hashini Wijesinghe	hashini.wijesinghe@example.com	0727662295	$2a$12$2uO6KyKm1QY4fZ7ySWF.F.A0xZW2M7xBduIilFYizcTIgOkm3AR9i	ACTIVE	t	2026-10-03 10:10:00+00	2026-10-03 10:10:00+00	\N
9707feb3-e2a9-4c4d-99ad-faad681d8e74	Ravindu Rathnayake	ravindu.rathnayake@example.com	0740016725	$2a$12$YhyPfiakPAekyd1Mi9JC8OXKXQfUhLNZJC2ISqvYmDI9IsItz2oeq	ACTIVE	t	2026-08-18 04:11:00+00	2026-08-18 04:11:00+00	\N
73e83973-af52-44a9-b70e-97173081afe4	Ayesha Mendis	ayesha.mendis@example.com	0747126364	$2a$12$nn9aUFGQLruEI8lwi115vOC3eH.xQDsdKIS8NfxArdMUOemv9Q8Dm	ACTIVE	t	2026-09-26 10:15:00+00	2026-09-26 10:15:00+00	\N
0691133d-d826-41a6-a2ab-32d998556e34	Fathima Dissanayake	fathima.dissanayake@example.com	0705590580	$2a$12$bfYhV1XpZgm0sPWoajUJgOHh9krQMywGgf9jmZ1Y4OZR6iurJYTzC	ACTIVE	t	2026-10-10 08:00:00+00	2026-10-10 08:00:00+00	\N
0d75bb5d-0780-4b7b-98a3-b91ab88e6607	Hiruni Senanayake	hiruni.senanayake@example.com	0712744719	$2a$12$mKdmnutqJ7ilCxjH3R/wzeUNoSg5rT1gfiwt3/ADDUzxZwHky5eRS	ACTIVE	t	2026-10-10 08:00:00+00	2026-10-10 08:00:00+00	\N
aaa7ac8e-9485-4916-b159-c474a83d0cfe	Chamari Samarasinghe	chamari.samarasinghe@example.com	0784546580	$2a$12$yS/zEx9/ycwveozvRl.RPO7vSENHwSmCt6alq6FIecJ6/FYLQcD86	ACTIVE	t	2026-10-07 10:35:00+00	2026-10-07 10:35:00+00	\N
9310e8be-12df-4055-ac82-4e581d41e9b4	Pradeep Nawaz	pradeep.nawaz@example.com	0704877974	$2a$12$4vDvllh4XQB.GafgixP9i.q94GJzI5DpZXr4QtdTbglS2mI1.L/pW	ACTIVE	t	2026-10-17 10:06:00+00	2026-10-17 10:06:00+00	\N
ce36c068-cd6e-4c45-9fed-901bf162b1a9	Nipuni Karunaratne	nipuni.karunaratne@example.com	0760873486	$2a$12$WjkDb31.is6e1VOC/CJ6FO6XwFzP2kEBBBCFusFWfIloGknVSKxPW	ACTIVE	t	2026-09-09 03:30:00+00	2026-09-09 03:30:00+00	\N
eb0cc09b-f809-4521-bb6c-13ec7fa1f1da	Tharushi Sivakumar	tharushi.sivakumar@example.com	0764929388	$2a$12$GzMiewtEKDOkckWT75gP1uQd65s5HlNyyc6FwRuge8nvA6rIRpsse	ACTIVE	t	2026-08-31 12:55:00+00	2026-08-31 12:55:00+00	\N
615a8acd-88ac-4825-8021-648192c97bb6	Isuru Perera	isuru.perera@example.com	0707429766	$2a$12$oBrxEDVJu8YokO/oquAMwOVu0M4EkrE.cmIQdEbKhN11AhUIkia8a	ACTIVE	t	2026-10-20 07:34:00+00	2026-10-20 07:34:00+00	\N
49411eb7-fecb-4874-a5c5-2d9e582d05d6	Ishara de Silva	ishara.de.silva@example.com	0768566616	$2a$12$IajZUsSjiSH6/nte3lkp9ermUNfpy0mneDUV46al86NjoxLMsw8MG	ACTIVE	t	2026-09-05 06:47:00+00	2026-09-05 06:47:00+00	\N
d282c238-6acd-4d88-9d38-ff13936f0fce	Pradeep Ratnayake	pradeep.ratnayake@example.com	0706415858	$2a$12$P8ojhjXDU5q7KFhQCI2vEeuqtuyjP989c.l1U16LV7TAKliICKRgS	ACTIVE	t	2026-08-20 07:15:00+00	2026-08-20 07:15:00+00	\N
\.


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: auth
--

SELECT pg_catalog.setval('public.roles_id_seq', 5, true);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: oauth2_authorization_consent oauth2_authorization_consent_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth2_authorization_consent
    ADD CONSTRAINT oauth2_authorization_consent_pkey PRIMARY KEY (registered_client_id, principal_name);


--
-- Name: oauth2_authorization oauth2_authorization_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth2_authorization
    ADD CONSTRAINT oauth2_authorization_pkey PRIMARY KEY (id);


--
-- Name: oauth2_registered_client oauth2_registered_client_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth2_registered_client
    ADD CONSTRAINT oauth2_registered_client_pkey PRIMARY KEY (id);


--
-- Name: oauth_accounts oauth_accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_accounts
    ADD CONSTRAINT oauth_accounts_pkey PRIMARY KEY (id);


--
-- Name: oauth_login_codes oauth_login_codes_code_hash_key; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_login_codes
    ADD CONSTRAINT oauth_login_codes_code_hash_key UNIQUE (code_hash);


--
-- Name: oauth_login_codes oauth_login_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_login_codes
    ADD CONSTRAINT oauth_login_codes_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: oauth_accounts uq_oauth_provider_account; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_accounts
    ADD CONSTRAINT uq_oauth_provider_account UNIQUE (provider, provider_user_id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, role_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_oauth2_authorization_principal; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_oauth2_authorization_principal ON public.oauth2_authorization USING btree (registered_client_id, principal_name);


--
-- Name: idx_oauth_accounts_user_id; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_oauth_accounts_user_id ON public.oauth_accounts USING btree (user_id);


--
-- Name: idx_oauth_login_codes_expires_at; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_oauth_login_codes_expires_at ON public.oauth_login_codes USING btree (expires_at);


--
-- Name: idx_password_reset_tokens_user_id; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_password_reset_tokens_user_id ON public.password_reset_tokens USING btree (user_id);


--
-- Name: idx_refresh_tokens_user_id; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_refresh_tokens_user_id ON public.refresh_tokens USING btree (user_id);


--
-- Name: idx_user_roles_role_id; Type: INDEX; Schema: public; Owner: auth
--

CREATE INDEX idx_user_roles_role_id ON public.user_roles USING btree (role_id);


--
-- Name: uq_oauth2_registered_client_client_id; Type: INDEX; Schema: public; Owner: auth
--

CREATE UNIQUE INDEX uq_oauth2_registered_client_client_id ON public.oauth2_registered_client USING btree (client_id);


--
-- Name: uq_users_email_lower; Type: INDEX; Schema: public; Owner: auth
--

CREATE UNIQUE INDEX uq_users_email_lower ON public.users USING btree (lower((email)::text));


--
-- Name: uq_users_mobile_number; Type: INDEX; Schema: public; Owner: auth
--

CREATE UNIQUE INDEX uq_users_mobile_number ON public.users USING btree (mobile_number) WHERE ((mobile_number IS NOT NULL) AND (btrim((mobile_number)::text) <> ''::text));


--
-- Name: oauth_accounts oauth_accounts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_accounts
    ADD CONSTRAINT oauth_accounts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: oauth_login_codes oauth_login_codes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.oauth_login_codes
    ADD CONSTRAINT oauth_login_codes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: password_reset_tokens password_reset_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_replaced_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_replaced_by_fkey FOREIGN KEY (replaced_by) REFERENCES public.refresh_tokens(id);


--
-- Name: refresh_tokens refresh_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_roles user_roles_reviewed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES public.users(id);


--
-- Name: user_roles user_roles_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: auth
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict Sk0zcOjrq8OlulxrXD29OMzoPrh51HrpuGmNJQoZwvgEUJBadVNAg8NkiftUIEZ

