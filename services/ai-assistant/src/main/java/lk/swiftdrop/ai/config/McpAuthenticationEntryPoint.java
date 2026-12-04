package lk.swiftdrop.ai.config;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import lk.swiftdrop.ai.mcp.McpOAuthProperties;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.oauth2.server.resource.web.BearerTokenAuthenticationEntryPoint;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.web.servlet.HandlerExceptionResolver;

/**
 * 401 on {@code /mcp}: the usual ProblemDetail body plus
 * {@code WWW-Authenticate: Bearer resource_metadata="https://.../.well-known/oauth-protected-resource/mcp"},
 * which is how MCP clients discover where to sign in (MCP authorization, RFC 9728). The URL is the public
 * address, not what this service sees behind the gateway.
 */
public class McpAuthenticationEntryPoint implements AuthenticationEntryPoint {

    private final BearerTokenAuthenticationEntryPoint bearer = new BearerTokenAuthenticationEntryPoint();
    private final HandlerExceptionResolver resolver;

    public McpAuthenticationEntryPoint(HandlerExceptionResolver resolver, McpOAuthProperties properties) {
        this.resolver = resolver;
        bearer.setResourceMetadataParameterResolver(request -> properties.metadataUrl());
    }

    @Override
    public void commence(HttpServletRequest request, HttpServletResponse response, AuthenticationException ex)
            throws IOException {
        bearer.commence(request, response, ex);
        resolver.resolveException(request, response, null, ex);
    }
}
