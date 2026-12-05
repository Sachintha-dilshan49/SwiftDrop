package lk.swiftdrop.auth.oauth;

import org.springframework.boot.autoconfigure.condition.ConditionalOnWebApplication;
import java.time.Clock;
import lk.swiftdrop.auth.account.UserRepository;
import lk.swiftdrop.auth.config.JwtProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.oauth2.server.authorization.OAuth2AuthorizationServerConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.server.authorization.JdbcOAuth2AuthorizationConsentService;
import org.springframework.security.oauth2.server.authorization.JdbcOAuth2AuthorizationService;
import org.springframework.security.oauth2.server.authorization.OAuth2AuthorizationConsentService;
import org.springframework.security.oauth2.server.authorization.OAuth2AuthorizationService;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2AuthorizationConsentAuthenticationProvider;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2ClientRegistrationAuthenticationProvider;
import org.springframework.security.oauth2.server.authorization.client.JdbcRegisteredClientRepository;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClientRepository;
import org.springframework.security.oauth2.server.authorization.settings.AuthorizationServerSettings;
import org.springframework.security.oauth2.server.authorization.token.DelegatingOAuth2TokenGenerator;
import org.springframework.security.oauth2.server.authorization.token.JwtGenerator;
import org.springframework.security.oauth2.server.authorization.token.OAuth2AccessTokenGenerator;
import org.springframework.security.oauth2.server.authorization.token.OAuth2TokenGenerator;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.LoginUrlAuthenticationEntryPoint;
import org.springframework.security.web.util.matcher.MediaTypeRequestMatcher;

/**
 * OAuth 2.1 authorization server for MCP clients (ADR-013). An app such as Claude registers itself
 * ({@code POST /oauth2/register}), sends the user to {@code /oauth2/authorize}, where they sign in on
 * {@link OAuthPagesController#LOGIN_PAGE} and allow access, then exchanges the code with PKCE at
 * {@code /oauth2/token}. Access tokens are signed with the app's JWT key and carry the user's roles, so
 * ai-assistant accepts them on {@code /mcp}. Clients, authorizations and consents are stored in auth_db.
 */
@ConditionalOnWebApplication(type = ConditionalOnWebApplication.Type.SERVLET)
@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(McpOAuthProperties.class)
public class AuthorizationServerConfig {

    /** The authorization server's own endpoints, before every other chain. */
    @Bean
    @Order(-20)
    SecurityFilterChain authorizationServerFilterChain(HttpSecurity http, RegisteredClientRepository clients,
            McpOAuthProperties properties, OAuth2TokenGenerator<?> mcpTokenGenerator) throws Exception {
        OAuth2AuthorizationServerConfigurer authorizationServer = new OAuth2AuthorizationServerConfigurer();
        http.securityMatcher(authorizationServer.getEndpointsMatcher())
                .with(authorizationServer, server -> server
                        .tokenGenerator(mcpTokenGenerator)
                        .authorizationEndpoint(endpoint -> endpoint
                                .consentPage(properties.issuer() + OAuthPagesController.CONSENT_PAGE)
                                .authenticationProviders(providers -> providers.forEach(provider -> {
                                    if (provider instanceof OAuth2AuthorizationConsentAuthenticationProvider consent) {
                                        consent.setAuthorizationConsentCustomizer(new ConsentDecision());
                                    }
                                })))
                        .clientAuthentication(authentication -> authentication
                                .authenticationConverters(converters ->
                                        converters.add(0, new PublicClientRefreshAuthentication.Converter()))
                                .authenticationProviders(providers ->
                                        providers.add(0, new PublicClientRefreshAuthentication.Provider(clients))))
                        .clientRegistrationEndpoint(registration -> registration
                                .openRegistrationAllowed(true)
                                .authenticationProviders(providers -> providers.forEach(provider -> {
                                    if (provider instanceof OAuth2ClientRegistrationAuthenticationProvider dcr) {
                                        dcr.setRegisteredClientConverter(new McpClientRegistrationConverter(properties));
                                        // MCP clients such as Claude send a scope when they register; the default
                                        // validator refuses any scope, which made Claude's registration fail
                                        dcr.setAuthenticationValidator(McpClientRegistrationConverter.VALIDATOR);
                                    }
                                }))))
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers(HttpMethod.POST, "/oauth2/register").permitAll()
                        .anyRequest().authenticated())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED))
                .exceptionHandling(exceptions -> exceptions.defaultAuthenticationEntryPointFor(
                        new LoginUrlAuthenticationEntryPoint(properties.issuer() + OAuthPagesController.LOGIN_PAGE),
                        new MediaTypeRequestMatcher(MediaType.TEXT_HTML)));
        return http.build();
    }

    /** The sign-in and consent pages: a browser session that only lives for the connection flow. */
    @Bean
    @Order(-19)
    SecurityFilterChain oauthPagesFilterChain(HttpSecurity http, UserRepository users,
            PasswordEncoder passwordEncoder, McpOAuthProperties properties) throws Exception {
        DaoAuthenticationProvider provider = new DaoAuthenticationProvider(new SwiftDropUserDetailsService(users));
        provider.setPasswordEncoder(passwordEncoder);
        AuthenticationManager signIn = new ProviderManager(provider);
        http.securityMatcher(OAuthPagesController.LOGIN_PAGE, OAuthPagesController.CONSENT_PAGE)
                .authenticationManager(signIn)
                .authorizeHttpRequests(requests -> requests
                        .requestMatchers(OAuthPagesController.LOGIN_PAGE).permitAll()
                        .anyRequest().authenticated())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.IF_REQUIRED))
                .formLogin(form -> form
                        .loginPage(OAuthPagesController.LOGIN_PAGE)
                        .loginProcessingUrl(OAuthPagesController.LOGIN_PAGE)
                        .successHandler(new IssuerRedirectSuccessHandler(properties.issuer()))
                        .failureUrl(properties.issuer() + OAuthPagesController.LOGIN_PAGE + "?error"))
                .exceptionHandling(exceptions -> exceptions.authenticationEntryPoint(
                        new LoginUrlAuthenticationEntryPoint(properties.issuer() + OAuthPagesController.LOGIN_PAGE)));
        return http.build();
    }

    @Bean
    RegisteredClientRepository registeredClientRepository(JdbcOperations jdbc) {
        return new JdbcRegisteredClientRepository(jdbc);
    }

    @Bean
    OAuth2AuthorizationService authorizationService(JdbcOperations jdbc, RegisteredClientRepository clients) {
        return new JdbcOAuth2AuthorizationService(jdbc, clients);
    }

    @Bean
    OAuth2AuthorizationConsentService authorizationConsentService(JdbcOperations jdbc,
            RegisteredClientRepository clients) {
        return new JdbcOAuth2AuthorizationConsentService(jdbc, clients);
    }

    @Bean
    AuthorizationServerSettings authorizationServerSettings(McpOAuthProperties properties) {
        return AuthorizationServerSettings.builder().issuer(properties.issuer()).build();
    }

    @Bean
    OAuth2TokenGenerator<?> mcpTokenGenerator(JwtEncoder jwtEncoder, UserRepository users,
            JwtProperties jwtProperties, McpOAuthProperties properties, Clock clock) {
        JwtGenerator jwtGenerator = new JwtGenerator(jwtEncoder);
        jwtGenerator.setJwtCustomizer(new McpAccessTokenCustomizer(users, jwtProperties, properties));
        return new DelegatingOAuth2TokenGenerator(jwtGenerator, new OAuth2AccessTokenGenerator(),
                new RotatingRefreshTokenGenerator(clock));
    }
}
