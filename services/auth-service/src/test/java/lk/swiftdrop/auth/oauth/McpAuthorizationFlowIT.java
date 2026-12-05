package lk.swiftdrop.auth.oauth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.nimbusds.jwt.SignedJWT;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.security.MessageDigest;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import lk.swiftdrop.auth.account.RoleName;
import lk.swiftdrop.auth.account.RoleRepository;
import lk.swiftdrop.auth.account.UserEntity;
import lk.swiftdrop.auth.account.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.web.util.UriComponentsBuilder;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.postgresql.PostgreSQLContainer;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * The whole "connect an AI app" flow an MCP client such as Claude runs: discovery, dynamic client registration,
 * sign-in, consent, authorization code with PKCE, and rotating refresh tokens for a public client.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Testcontainers
class McpAuthorizationFlowIT {

    private static final String ISSUER = "https://swiftdrop.test";
    private static final String REDIRECT = "http://localhost:6274/oauth/callback";
    private static final String VERIFIER = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXkdBjftJeZ4CVP";
    private static final String TEST_PRIVATE_KEY_BASE64 = testPrivateKey();

    @Container
    @ServiceConnection
    static final PostgreSQLContainer POSTGRES = new PostgreSQLContainer("postgres:16-alpine");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("swiftdrop.jwt.private-key-base64", () -> TEST_PRIVATE_KEY_BASE64);
        registry.add("swiftdrop.internal.token", () -> "auth-service-integration-test-token");
        registry.add("swiftdrop.oauth.issuer", () -> ISSUER);
    }

    @Autowired private MockMvc mvc;
    @Autowired private UserRepository users;
    @Autowired private RoleRepository roles;
    @Autowired private PasswordEncoder passwordEncoder;
    private final JsonMapper json = JsonMapper.builder().build();
    private UserEntity customer;

    @BeforeEach
    void customer() {
        customer = users.findByEmailIgnoreCase("mcp.flow@example.test").orElseGet(() -> {
            UserEntity user = new UserEntity("Mcp Flow", "mcp.flow@example.test", null,
                    passwordEncoder.encode("mcp-flow-password-1"));
            user.addRole(roles.findByName(RoleName.CUSTOMER).orElseThrow());
            return users.saveAndFlush(user);
        });
    }

    @Test
    void publishesAuthorizationServerMetadataForMcpClients() throws Exception {
        JsonNode metadata = readJson(mvc.perform(get("/.well-known/oauth-authorization-server"))
                .andExpect(status().isOk()).andReturn());
        assertThat(metadata.path("issuer").asString()).isEqualTo(ISSUER);
        assertThat(metadata.path("authorization_endpoint").asString()).isEqualTo(ISSUER + "/oauth2/authorize");
        assertThat(metadata.path("token_endpoint").asString()).isEqualTo(ISSUER + "/oauth2/token");
        assertThat(metadata.path("registration_endpoint").asString()).isEqualTo(ISSUER + "/oauth2/register");
        assertThat(metadata.path("code_challenge_methods_supported").toString()).contains("S256");
    }

    @Test
    void aiAppConnectsSignsInAndRefreshesWithRotation() throws Exception {
        String clientId = register();
        MockHttpSession session = new MockHttpSession();

        // 1. Not signed in: the authorize request sends the browser to the SwiftDrop sign-in page
        MvcResult authorize = mvc.perform(authorizeRequest(clientId, "mcp").session(session))
                .andExpect(status().is3xxRedirection()).andReturn();
        assertThat(authorize.getResponse().getRedirectedUrl()).isEqualTo(ISSUER + "/oauth2/login");

        // 2. The sign-in page names the app that asked
        String loginPage = mvc.perform(get("/oauth2/login").session(session))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        assertThat(loginPage).contains("Claude").contains("wants to connect to your SwiftDrop account");

        // 3. Wrong password stays on the sign-in page with an error
        mvc.perform(post("/oauth2/login").session(session).with(csrf())
                        .param("username", "mcp.flow@example.test").param("password", "wrong-password-123"))
                .andExpect(status().is3xxRedirection())
                .andExpect(result -> assertThat(result.getResponse().getRedirectedUrl())
                        .isEqualTo(ISSUER + "/oauth2/login?error"));

        // 4. Sign in, then continue the authorization request on the public address
        MvcResult login = mvc.perform(post("/oauth2/login").session(session).with(csrf())
                        .param("username", "MCP.Flow@example.test").param("password", "mcp-flow-password-1"))
                .andExpect(status().is3xxRedirection()).andReturn();
        assertThat(login.getResponse().getRedirectedUrl()).startsWith(ISSUER + "/oauth2/authorize?");

        // 5. Consent is asked once
        MvcResult toConsent = mvc.perform(authorizeRequest(clientId, "mcp").session(session))
                .andExpect(status().is3xxRedirection()).andReturn();
        URI consentUri = URI.create(toConsent.getResponse().getRedirectedUrl());
        assertThat(consentUri.toString()).startsWith(ISSUER + "/oauth2/consent?");
        Map<String, String> consentParams = query(consentUri);
        String consentPage = mvc.perform(get("/oauth2/consent").session(session)
                        .param("client_id", clientId).param("scope", "mcp").param("state", consentParams.get("state")))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        assertThat(consentPage).contains("Allow Claude?").contains("Mcp Flow").contains("cannot book, cancel");

        MvcResult allowed = mvc.perform(post("/oauth2/authorize").session(session)
                        .param("client_id", clientId).param("state", consentParams.get("state"))
                        .param("scope", "mcp").param("decision", "allow"))
                .andExpect(status().is3xxRedirection()).andReturn();
        Map<String, String> callback = query(URI.create(allowed.getResponse().getRedirectedUrl()));
        assertThat(allowed.getResponse().getRedirectedUrl()).startsWith(REDIRECT);
        assertThat(callback.get("state")).isEqualTo("app-state");

        // 6. Code + PKCE verifier → tokens; the access token works like the app's own
        JsonNode tokens = readJson(mvc.perform(post("/oauth2/token")
                        .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                        .param("grant_type", "authorization_code").param("code", callback.get("code"))
                        .param("redirect_uri", REDIRECT).param("client_id", clientId)
                        .param("code_verifier", VERIFIER))
                .andExpect(status().isOk()).andReturn());
        SignedJWT jwt = SignedJWT.parse(tokens.path("access_token").asString());
        assertThat(jwt.getJWTClaimsSet().getSubject()).isEqualTo(customer.getId().toString());
        assertThat(jwt.getJWTClaimsSet().getStringListClaim("roles")).containsExactly("CUSTOMER");
        assertThat(jwt.getJWTClaimsSet().getIssuer()).isEqualTo("swiftdrop-auth");
        assertThat(jwt.getJWTClaimsSet().getAudience()).containsExactly(ISSUER + "/mcp");
        String refresh = tokens.path("refresh_token").asString();
        assertThat(refresh).isNotBlank();

        // 7. A public client refreshes with its client_id; the old refresh token stops working (rotation)
        JsonNode refreshed = readJson(mvc.perform(post("/oauth2/token")
                        .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                        .param("grant_type", "refresh_token").param("refresh_token", refresh)
                        .param("client_id", clientId))
                .andExpect(status().isOk()).andReturn());
        assertThat(refreshed.path("access_token").asString()).isNotBlank();
        assertThat(refreshed.path("refresh_token").asString()).isNotEqualTo(refresh);
        mvc.perform(post("/oauth2/token").contentType(MediaType.APPLICATION_FORM_URLENCODED)
                        .param("grant_type", "refresh_token").param("refresh_token", refresh)
                        .param("client_id", clientId))
                .andExpect(status().isBadRequest());
    }

    @Test
    void denyingAccessReturnsAccessDeniedToTheApp() throws Exception {
        String clientId = register();
        MockHttpSession session = new MockHttpSession();
        mvc.perform(authorizeRequest(clientId, null).session(session)).andExpect(status().is3xxRedirection());
        mvc.perform(post("/oauth2/login").session(session).with(csrf())
                .param("username", "mcp.flow@example.test").param("password", "mcp-flow-password-1"));
        MvcResult toConsent = mvc.perform(authorizeRequest(clientId, null).session(session))
                .andExpect(status().is3xxRedirection()).andReturn();
        String state = query(URI.create(toConsent.getResponse().getRedirectedUrl())).get("state");

        MvcResult denied = mvc.perform(post("/oauth2/authorize").session(session)
                        .param("client_id", clientId).param("state", state).param("decision", "deny"))
                .andExpect(status().is3xxRedirection()).andReturn();
        assertThat(denied.getResponse().getRedirectedUrl()).startsWith(REDIRECT).contains("error=access_denied");
    }

    @Test
    void appWithoutScopeCanStillBeAllowed() throws Exception {
        String clientId = register();
        MockHttpSession session = new MockHttpSession();
        mvc.perform(authorizeRequest(clientId, null).session(session));
        mvc.perform(post("/oauth2/login").session(session).with(csrf())
                .param("username", "mcp.flow@example.test").param("password", "mcp-flow-password-1"));
        MvcResult toConsent = mvc.perform(authorizeRequest(clientId, null).session(session)).andReturn();
        String state = query(URI.create(toConsent.getResponse().getRedirectedUrl())).get("state");

        MvcResult allowed = mvc.perform(post("/oauth2/authorize").session(session)
                        .param("client_id", clientId).param("state", state).param("decision", "allow"))
                .andExpect(status().is3xxRedirection()).andReturn();
        assertThat(query(URI.create(allowed.getResponse().getRedirectedUrl()))).containsKey("code");
    }

    @Test
    void claudeCanRegisterWithAScopeAndAuthorizeWithIt() throws Exception {
        // Claude registers with a scope (from scopes_supported, or its own); refusing it broke the connection
        JsonNode client = readJson(mvc.perform(post("/oauth2/register").contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"client_name":"Claude","redirect_uris":["%s"],
                                 "grant_types":["authorization_code","refresh_token"],"response_types":["code"],
                                 "token_endpoint_auth_method":"none","scope":"mcp claudeai"}
                                """.formatted(REDIRECT)))
                .andExpect(status().isCreated()).andReturn());
        assertThat(client.path("scope").asString()).contains("mcp").contains("claudeai");

        MockHttpSession session = new MockHttpSession();
        mvc.perform(authorizeRequest(client.path("client_id").asString(), "claudeai").session(session))
                .andExpect(status().is3xxRedirection())
                .andExpect(result -> assertThat(result.getResponse().getRedirectedUrl()).isEqualTo(ISSUER + "/oauth2/login"));
    }

    @Test
    void registrationWithMalformedScopeIsRefused() throws Exception {
        mvc.perform(post("/oauth2/register").contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"client_name":"Bad","redirect_uris":["%s"],"token_endpoint_auth_method":"none",
                                 "scope":"mcp <script>"}
                                """.formatted(REDIRECT)))
                .andExpect(status().isBadRequest());
    }

    private String register() throws Exception {
        JsonNode client = readJson(mvc.perform(post("/oauth2/register").contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"client_name":"Claude","redirect_uris":["%s"],
                                 "grant_types":["authorization_code","refresh_token"],
                                 "response_types":["code"],"token_endpoint_auth_method":"none"}
                                """.formatted(REDIRECT)))
                .andExpect(status().isCreated()).andReturn());
        assertThat(client.has("client_secret")).isFalse();
        return client.path("client_id").asString();
    }

    private org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder authorizeRequest(
            String clientId, String scope) throws Exception {
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(VERIFIER.getBytes(StandardCharsets.US_ASCII));
        UriComponentsBuilder uri = UriComponentsBuilder.fromPath("/oauth2/authorize")
                .queryParam("response_type", "code").queryParam("client_id", clientId)
                .queryParam("redirect_uri", REDIRECT).queryParam("state", "app-state")
                .queryParam("resource", ISSUER + "/mcp")
                .queryParam("code_challenge", Base64.getUrlEncoder().withoutPadding().encodeToString(digest))
                .queryParam("code_challenge_method", "S256");
        if (scope != null) {
            uri.queryParam("scope", scope);
        }
        // The authorization endpoint reads GET parameters from the query string only
        return get(uri.encode().build().toUri()).accept(MediaType.TEXT_HTML);
    }

    private JsonNode readJson(MvcResult result) throws Exception {
        return json.readTree(result.getResponse().getContentAsString());
    }

    private static Map<String, String> query(URI uri) {
        return UriComponentsBuilder.fromUri(uri).build().getQueryParams().toSingleValueMap().entrySet().stream()
                .collect(java.util.stream.Collectors.toMap(Map.Entry::getKey,
                        e -> java.net.URLDecoder.decode(e.getValue(), StandardCharsets.UTF_8)));
    }

    private static String testPrivateKey() {
        try {
            KeyPairGenerator generator = KeyPairGenerator.getInstance("RSA");
            generator.initialize(2048);
            return Base64.getEncoder().encodeToString(generator.generateKeyPair().getPrivate().getEncoded());
        } catch (java.security.GeneralSecurityException exception) {
            throw new IllegalStateException(exception);
        }
    }
}
