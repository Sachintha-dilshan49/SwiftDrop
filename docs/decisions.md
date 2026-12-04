# Architecture Decision Log

Short records of decisions that shape the system. Add a new entry instead of editing an accepted one; mark old entries as superseded.

Format: **ID · title · status · date**, then context, decision, consequences.

---

## ADR-001 · Microservices behind an API gateway · Accepted · 2026-10-21

**Context.** Nine members, each needing a clear, demonstrable part. The brief marks integration patterns and offers a Kubernetes bonus.

**Decision.** Seven Spring Boot services plus a Spring Cloud Gateway. No service registry or config server; one PostgreSQL instance with a database per service; shared `common` library; Maven monorepo.

**Consequences.** Clear ownership and real integration boundaries. More moving parts to run locally, so Docker Compose must start everything with one command and services need timeouts on remote calls.

**Alternatives considered (2026-10-25).** The brief also allows a layered architecture or a modular monolith with a BFF. A modular monolith (one Spring Boot app, a schema per module, separate notification and AI services) would be simpler to run and debug. The team chose microservices because each member owns and demonstrates an independent service, the broker and webhook integration cross real service boundaries, and the Kubernetes bonus deploys several independent workloads. Reconfirmed by the team on 2026-10-25.

## ADR-002 · RabbitMQ for status events · Accepted · 2026-10-21

**Context.** Status changes must trigger notifications and merchant webhooks asynchronously, with retry.

**Decision.** RabbitMQ topic exchange `parcel.events`, one queue per consumer, retry via TTL queues and a dead-letter exchange, parking queue after three retries.

**Consequences.** Simple to run and demo (management UI). Kafka-style replay of history is not available; not needed for this scope.

## ADR-003 · Server-Sent Events for live tracking · Proposed · 2026-10-21

**Context.** Tracking updates flow only from server to browser.

**Decision.** SSE endpoint in parcel-service, routed through the gateway; the browser uses `EventSource`.

**Consequences.** Simpler than WebSockets, automatic reconnect, works through the gateway and ingress (with buffering off). No client-to-server messages, which we do not need.

## ADR-004 · API keys for merchant API access · Proposed · 2026-10-21

**Context.** The brief allows API keys or OAuth 2.0 client credentials.

**Decision.** Per-merchant API keys in the `X-API-Key` header, stored hashed, rate-limited per key.

**Consequences.** Easy for merchants to test with curl/Postman. OAuth 2.0 is still covered by Google login.

## ADR-005 · Transactional outbox in parcel-service · Proposed · 2026-10-21

**Context.** If RabbitMQ is down when a status changes, the event would be lost.

**Decision.** Write the event to `outbox_events` in the same transaction as the status change; a scheduled relay publishes and marks rows as sent.

**Consequences.** No lost events; extra table and relay job; consumers must be idempotent (they are anyway).

## ADR-006 · Custom auth-service instead of Keycloak · Proposed · 2026-10-21

**Context.** Keycloak would provide login, Google federation, roles and client credentials out of the box.

**Decision.** Build auth-service with Spring Security (BCrypt, RS256 JWT with JWKS, Google OAuth 2.0 client). Revisit only if auth-service falls behind schedule.

**Consequences.** The auth owner has real code to explain and test, which the demo and viva require. Lighter local setup (Keycloak needs ~1 GB RAM and its own database). More code to write and secure ourselves.

## ADR-007 · Spring Boot 4.0 line · Superseded by ADR-009 · 2026-10-21

**Context.** Spring Boot 4.0 is the current generation, with Spring Cloud 2025.1 and Spring AI 2.x built for it. Many tutorials still show Boot 3.

**Decision.** Use Spring Boot 4.0.x, Spring Cloud 2025.1.x, Spring AI 2.x, pinned in the root `pom.xml`.

**Consequences.** Supported versions and a single compatible set. Some starters and package names differ from older tutorials (e.g. Jackson 3, the Gateway server starter name); the team lead documents fixes in this repo as they come up.

## ADR-008 · Database per service, migrations reviewed by the team lead · Accepted · 2026-10-25

**Context.** The team considered one shared database with a single person writing all migrations, to keep the schema consistent.

**Decision.** Keep a database per service (one PostgreSQL server, separate databases and users). Each service owner writes their own Flyway migrations; the team lead reviews every migration through CODEOWNERS. No foreign keys or queries across service databases.

**Consequences.** Services stay independent, which is the point of ADR-001; a shared database would couple them and invite cross-service joins. Owners can explain their own tables in the viva. No single person blocks seven others. Consistency comes from `docs/conventions.md` §3 and the lead's review rather than from one author.

**Reconfirmed** by the team on 2026-10-29; one database with a schema per service was considered and rejected.

## ADR-009 · Spring Boot 4.1 line · Accepted · 2026-10-25

Supersedes ADR-007 (the version line only; the rest of ADR-007 still applies).

**Context.** When the Maven build was set up, Spring Boot 4.1.2 was the current release. Open-source support for Boot 4.0 ends on 31 December 2026, before the project ends. Spring AI 2.0.x and springdoc-openapi 3.2 are built against Boot 4.1. start.spring.io lists Spring Cloud 2025.1.4 and Spring AI 2.0.x as compatible with Boot 4.0 and 4.1.

**Decision.** Use Spring Boot 4.1.x, Spring Cloud 2025.1.x, Spring AI 2.0.x, Testcontainers 2.0.x, pinned in the root `pom.xml`. Code targets Java 21 (`maven.compiler.release=21`), so a newer local JDK still produces Java 21 bytecode.

**Consequences.** Supported until mid-2027 without a mid-project upgrade. Spring Cloud and Spring AI versions are unchanged from ADR-007. Boot 4 differences to know about (also in `docs/conventions.md`):

- Starters are modular: `spring-boot-starter-webmvc` (not `-web`), `spring-boot-starter-flyway` is needed for Flyway auto-configuration, test slices need `spring-boot-starter-webmvc-test`, and `@WebMvcTest` lives in `org.springframework.boot.webmvc.test.autoconfigure`.
- Jackson 3: `tools.jackson.databind.json.JsonMapper`; annotations stay in `com.fasterxml.jackson.annotation`.
- Spring Security 7 adds a `FACTOR_BEARER` authority to JWT logins and a `resource_metadata` parameter to the `WWW-Authenticate` header.
- The gateway uses `spring-cloud-starter-gateway-server-webflux`.
- Testcontainers 2 modules are named `testcontainers-<module>` and containers moved to module packages, e.g. `org.testcontainers.postgresql.PostgreSQLContainer`.

## ADR-010 · Shared internal token for service-to-service calls · Accepted · 2026-10-29

**Context.** Services call each other's `/internal/**` endpoints directly on the private network (contacts for notifications, webhook settings, parcel creation and status changes). The gateway never routes `/internal/**`, but anything on the network could still call them, and some calls (notification consumers, outbox relays) have no user JWT to forward. A user's JWT would also be the wrong credential: it would let a customer's token reach service-only endpoints.

**Decision.** Every `/internal/**` request carries `X-Internal-Token`, equal to the environment variable `INTERNAL_API_TOKEN` (same value in all services). `common` enforces it in every servlet service with a dedicated security filter chain ordered before the JWT chain: constant-time comparison, `ROLE_INTERNAL_SERVICE` for the caller, 401 ProblemDetail otherwise; a JWT alone does not open `/internal/**`, and the internal token opens nothing else. Services refuse to start without the token. Outgoing calls use `InternalRestClientFactory`, which adds the token and request ID, applies the 2 s / 5 s timeouts and maps errors (404, 409, 503). Spring test contexts get a fixed test token automatically.

**Consequences.** One small, testable mechanism the whole team can use now, with no extra infrastructure. It is coarse: every service can call every internal endpoint, there is no per-caller identity, and rotating the token means restarting all services together. The token is a secret (`.env` locally, a Kubernetes Secret in the cluster) and is never logged. A later upgrade is OAuth 2.0 client credentials: auth-service issues short-lived service tokens with per-service scopes, and the internal chain verifies them like user JWTs; callers would change only inside `InternalRestClientFactory`.

## ADR-011 · Identity-only auth_db, public fee estimate, OAuth paths without prefix · Accepted · 2026-10-31

**Context.** Role 2's first auth migration also created `merchant_profiles` and `courier_profiles`, which duplicate data owned by merchant-service and dispatch-service. The architecture listed the fee estimate as public in §8 but not in the gateway's public routes. Spring Security's Google login uses `/oauth2/authorization/google` and `/login/oauth2/code/google`, which did not match the gateway's `/api/v1/oauth2/**` route.

**Decision.** `auth_db` holds identity only (users, roles, user roles, refresh tokens, Google accounts, one-time login codes); merchant details live in `merchant_db`, courier details in `dispatch_db`, and the two profile tables are removed in a later auth migration. `GET /api/v1/pricing/estimate` is public for guests and the AI assistant, rate-limited per client at the gateway; booking still needs a login. The gateway forwards `/oauth2/**` and `/login/oauth2/**` to auth-service unchanged, so Spring's default redirect URI works. The merchant order path is `/api/v1/merchant-api/orders`.

**Consequences.** Each fact has one owning service (ADR-008). Guests can price a delivery before signing up. The OAuth paths are the only public routes without the `/api/v1` prefix. Follow-up work: an auth migration to drop the profile tables, the gateway routes, and the merchant controller path.

## ADR-012 · Frontend without extra libraries · Accepted · 2026-11-11

**Context.** The docs planned Tailwind, React Router, TanStack Query, react-hook-form + zod and Recharts for the frontend. The screens built so far use none of them, and the deadline is 15 November. Adopting them now would mean learning them and migrating the existing screens in the last days of the project.

**Decision.** The frontend uses React 18, Vite and TypeScript (strict) only.

- Data fetching: `fetch` through the clients in `src/api/`, with `useState`/`useEffect` in the component or a shared hook.
- Forms: controlled inputs and hand-written validation that mirrors the backend Bean Validation rules.
- Styling: plain CSS files per feature, with the `:root` variables in `src/style.css` as design tokens.
- Routing: one small in-house router in `src/routes/`, with role guards and 403 and 404 pages.
- ESLint and Prettier are allowed as dev tools only.
- Any new runtime dependency needs a new ADR.

**Consequences.** Less to learn and nothing to migrate. More hand-written code for routing, caching and validation; it lives in shared modules (`src/routes/`, `src/api/`, `src/hooks/`, `src/lib/`) so each piece is written once.

## ADR-013 · "Sign in with SwiftDrop" for MCP clients (OAuth 2.1) · Accepted · 2026-12-04

**Context.** ai-assistant exposes its tools over MCP at `/mcp`. Until now a client needed a SwiftDrop access token pasted into its configuration, and that token expires after 15 minutes. Real users cannot do that, and Claude's "Add custom connector" only works with servers that follow the MCP authorization specification: OAuth 2.1 with discovery (RFC 9728 and RFC 8414), dynamic client registration (RFC 7591) and PKCE.

**Decision.** auth-service becomes an OAuth 2.1 authorization server with Spring Security's authorization server (`spring-boot-starter-security-oauth2-authorization-server`, part of Spring Security 7.1, no extra version to manage). The issuer is the public address (`PUBLIC_BASE_URL`, `https://swiftdrop.space` in production).

- **Discovery.** `/mcp` answers 401 with `WWW-Authenticate: Bearer resource_metadata=".../.well-known/oauth-protected-resource/mcp"`. ai-assistant serves that document, naming auth-service as the authorization server. auth-service serves `/.well-known/oauth-authorization-server`.
- **Clients.** Open dynamic registration at `/oauth2/register`. Every registered client gets: authorization code with PKCE, the user's consent, the `mcp` scope, and refresh tokens that rotate on every use. That includes public clients without a secret, which OAuth 2.1 allows.
- **People.** Sign-in and consent are two server-rendered pages in auth-service (`/oauth2/login`, `/oauth2/consent`), with email or mobile and password like the app.
- **Tokens.** Access tokens are JWTs signed with the existing key, with the same issuer, subject (user id) and `roles` claim as the app's own tokens, plus audience `<PUBLIC_BASE_URL>/mcp`. Every service accepts them unchanged, and the tools keep calling the API as the user.
- **Storage.** Clients, authorizations and consents live in `auth_db` (migration V6). The gateway routes `/oauth2/**` and the two `/.well-known/oauth-*` documents, and leaves the token check on `/mcp` to ai-assistant so the 401 keeps the header. The Ingress and the frontend's nginx route the same paths.

**Consequences.**
- **What users do:** paste `https://swiftdrop.space/mcp` into Claude (or any MCP client), sign in once, click Allow. The connection renews by itself for 30 days of inactivity.
- **Risks:** open registration lets anyone register a client, so the consent page names the app and where it returns to, and tokens can only read. Google-only accounts need to set a password ("Forgot password?") to connect. Sign-in sessions live in auth-service's memory, which is fine with one replica; more replicas need sticky sessions or a shared session store.
- **Token passthrough:** the tools forward the user's token to SwiftDrop's own APIs. That is acceptable within one trust domain, but a token issued for `/mcp` is also valid on the other services. A later step is token exchange, or an audience check per service.
