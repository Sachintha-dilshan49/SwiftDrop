package lk.swiftdrop.auth.oauth;

import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Sign-in for MCP clients such as Claude ({@code swiftdrop.oauth}, ADR-013).
 *
 * @param issuer           public address of SwiftDrop, e.g. {@code https://swiftdrop.space}; the authorization
 *                         server's endpoints and the MCP resource ({@code issuer + "/mcp"}) are built from it
 * @param accessTokenTtl   lifetime of an access token issued to an MCP client
 * @param refreshTokenTtl  lifetime of a refresh token; each refresh issues a new one (rotation)
 */
@ConfigurationProperties("swiftdrop.oauth")
public record McpOAuthProperties(String issuer, Duration accessTokenTtl, Duration refreshTokenTtl) {

    public static final String MCP_SCOPE = "mcp";

    public McpOAuthProperties {
        issuer = issuer == null || issuer.isBlank() ? "http://localhost:3000" : stripSlash(issuer.trim());
        accessTokenTtl = accessTokenTtl == null ? Duration.ofHours(1) : accessTokenTtl;
        refreshTokenTtl = refreshTokenTtl == null ? Duration.ofDays(30) : refreshTokenTtl;
    }

    /** The MCP server's resource identifier, used as the access token audience. */
    public String mcpResource() {
        return issuer + "/mcp";
    }

    private static String stripSlash(String value) {
        return value.endsWith("/") ? value.substring(0, value.length() - 1) : value;
    }
}
