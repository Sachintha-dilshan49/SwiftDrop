package lk.swiftdrop.ai.mcp;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Where MCP clients sign in ({@code swiftdrop.mcp}, ADR-013).
 *
 * @param publicBaseUrl public address of SwiftDrop, e.g. {@code https://swiftdrop.space}. The MCP resource is
 *                      {@code publicBaseUrl + "/mcp"} and auth-service's authorization server uses the same
 *                      address as its issuer.
 */
@ConfigurationProperties("swiftdrop.mcp")
public record McpOAuthProperties(String publicBaseUrl) {

    public static final String METADATA_PATH = "/.well-known/oauth-protected-resource";

    public McpOAuthProperties {
        String base = publicBaseUrl == null || publicBaseUrl.isBlank() ? "http://localhost:3000" : publicBaseUrl.trim();
        publicBaseUrl = base.endsWith("/") ? base.substring(0, base.length() - 1) : base;
    }

    public String resource() {
        return publicBaseUrl + "/mcp";
    }

    public String metadataUrl() {
        return publicBaseUrl + METADATA_PATH + "/mcp";
    }
}
