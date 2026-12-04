package lk.swiftdrop.auth.oauth;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import lk.swiftdrop.auth.account.UserRepository;
import lk.swiftdrop.auth.config.JwtProperties;
import org.springframework.security.oauth2.server.authorization.OAuth2TokenType;
import org.springframework.security.oauth2.server.authorization.token.JwtEncodingContext;
import org.springframework.security.oauth2.server.authorization.token.OAuth2TokenCustomizer;
import org.springframework.transaction.annotation.Transactional;

/**
 * Makes access tokens issued to MCP clients look like the app's own: same issuer, the user id as subject and a
 * {@code roles} claim read from the database at issue time, so every service accepts them unchanged. The audience
 * is the MCP resource, so ai-assistant can tell them apart.
 */
public class McpAccessTokenCustomizer implements OAuth2TokenCustomizer<JwtEncodingContext> {

    private final UserRepository userRepository;
    private final JwtProperties jwtProperties;
    private final McpOAuthProperties oauthProperties;

    public McpAccessTokenCustomizer(UserRepository userRepository, JwtProperties jwtProperties,
                                    McpOAuthProperties oauthProperties) {
        this.userRepository = userRepository;
        this.jwtProperties = jwtProperties;
        this.oauthProperties = oauthProperties;
    }

    @Override
    @Transactional(readOnly = true)
    public void customize(JwtEncodingContext context) {
        if (!OAuth2TokenType.ACCESS_TOKEN.equals(context.getTokenType())) {
            return;
        }
        String userId = context.getPrincipal().getName();
        List<String> roles = userRepository.findById(UUID.fromString(userId))
                .map(user -> user.getRoles().stream().map(role -> role.getName().name()).sorted()
                        .collect(java.util.stream.Collectors.toCollection(ArrayList::new)))
                .orElseGet(ArrayList::new);
        // Mutable lists: the claims are stored with the authorization, and the JSON reader only accepts known types
        context.getClaims()
                .issuer(jwtProperties.getIssuer())
                .subject(userId)
                .audience(new ArrayList<>(List.of(oauthProperties.mcpResource())))
                .claim("roles", roles);
    }
}
