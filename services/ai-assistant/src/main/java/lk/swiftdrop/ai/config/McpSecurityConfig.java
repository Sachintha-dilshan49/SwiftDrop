package lk.swiftdrop.ai.config;

import lk.swiftdrop.common.autoconfigure.SwiftDropSecurityAutoConfiguration;
import lk.swiftdrop.common.security.ProblemDetailAccessDeniedHandler;
import lk.swiftdrop.ai.mcp.McpOAuthProperties;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Lazy;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.servlet.HandlerExceptionResolver;

/**
 * {@code /mcp} is a router function, so {@code @PreAuthorize} cannot guard it. This chain requires
 * the same SwiftDrop roles as the chat endpoints; everything else falls through to the common chain.
 *
 * <p>A 401 carries {@code WWW-Authenticate: Bearer resource_metadata=...}, so MCP clients such as Claude find
 * SwiftDrop's sign-in by themselves (ADR-013). Tokens from that sign-in and the app's own tokens are both
 * accepted: they are signed with the same key and carry the same {@code roles} claim.
 */
@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(McpOAuthProperties.class)
public class McpSecurityConfig {

    @Bean
    @Order(SwiftDropSecurityAutoConfiguration.FILTER_CHAIN_ORDER - 1)
    SecurityFilterChain mcpSecurityFilterChain(HttpSecurity http, JwtAuthenticationConverter jwtConverter,
            @Lazy @Qualifier("handlerExceptionResolver") HandlerExceptionResolver resolver,
            McpOAuthProperties oauth, ProblemDetailAccessDeniedHandler accessDeniedHandler) throws Exception {
        McpAuthenticationEntryPoint entryPoint = new McpAuthenticationEntryPoint(resolver, oauth);
        http.securityMatcher("/mcp", "/mcp/**")
                .csrf(AbstractHttpConfigurer::disable)
                .httpBasic(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(requests -> requests
                        .anyRequest().hasAnyRole("CUSTOMER", "MERCHANT", "COURIER", "DISPATCHER", "ADMIN"))
                .oauth2ResourceServer(resourceServer -> resourceServer
                        .jwt(jwt -> jwt.jwtAuthenticationConverter(jwtConverter))
                        .authenticationEntryPoint(entryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint(entryPoint)
                        .accessDeniedHandler(accessDeniedHandler));
        return http.build();
    }

    /**
     * The RFC 9728 metadata is public and served by {@code ProtectedResourceMetadataController} with the public
     * address. A resource-server chain would answer it first with Spring Security's built-in filter, which uses
     * the address this service sees behind the gateway.
     */
    @Bean
    @Order(SwiftDropSecurityAutoConfiguration.FILTER_CHAIN_ORDER - 2)
    SecurityFilterChain protectedResourceMetadataFilterChain(HttpSecurity http) throws Exception {
        http.securityMatcher(McpOAuthProperties.METADATA_PATH, McpOAuthProperties.METADATA_PATH + "/**")
                .csrf(AbstractHttpConfigurer::disable)
                .httpBasic(AbstractHttpConfigurer::disable)
                .formLogin(AbstractHttpConfigurer::disable)
                .logout(AbstractHttpConfigurer::disable)
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(requests -> requests.anyRequest().permitAll());
        return http.build();
    }
}
