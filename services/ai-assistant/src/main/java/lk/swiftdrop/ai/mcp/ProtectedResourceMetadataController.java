package lk.swiftdrop.ai.mcp;

import java.util.List;
import java.util.Map;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * OAuth 2.0 Protected Resource Metadata (RFC 9728) for {@code /mcp}: tells an MCP client which authorization
 * server to sign in with. Clients find it from the {@code WWW-Authenticate} header of a 401, or at the
 * well-known path for {@code /mcp}.
 */
@RestController
public class ProtectedResourceMetadataController {

    private final McpOAuthProperties properties;

    public ProtectedResourceMetadataController(McpOAuthProperties properties) {
        this.properties = properties;
    }

    @GetMapping(path = {McpOAuthProperties.METADATA_PATH, McpOAuthProperties.METADATA_PATH + "/mcp"},
            produces = "application/json")
    public ResponseEntity<Map<String, Object>> metadata() {
        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(java.time.Duration.ofHours(1)).cachePublic())
                .body(Map.of(
                        "resource", properties.resource(),
                        "authorization_servers", List.of(properties.publicBaseUrl()),
                        "scopes_supported", List.of("mcp"),
                        "bearer_methods_supported", List.of("header"),
                        "resource_name", "SwiftDrop",
                        "resource_documentation", properties.publicBaseUrl()));
    }
}
