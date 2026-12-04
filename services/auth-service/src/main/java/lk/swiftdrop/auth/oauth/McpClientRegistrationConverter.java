package lk.swiftdrop.auth.oauth;

import org.springframework.core.convert.converter.Converter;
import org.springframework.security.oauth2.core.AuthorizationGrantType;
import org.springframework.security.oauth2.server.authorization.OAuth2ClientRegistration;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClient;
import org.springframework.security.oauth2.server.authorization.converter.OAuth2ClientRegistrationRegisteredClientConverter;
import org.springframework.security.oauth2.server.authorization.settings.ClientSettings;
import org.springframework.security.oauth2.server.authorization.settings.OAuth2TokenFormat;
import org.springframework.security.oauth2.server.authorization.settings.TokenSettings;

/**
 * Applies SwiftDrop's rules to every dynamically registered MCP client, whatever it asked for: authorization code
 * with PKCE and the user's consent, rotating refresh tokens, and the {@code mcp} scope.
 */
public class McpClientRegistrationConverter implements Converter<OAuth2ClientRegistration, RegisteredClient> {

    private final OAuth2ClientRegistrationRegisteredClientConverter delegate =
            new OAuth2ClientRegistrationRegisteredClientConverter();
    private final McpOAuthProperties properties;

    public McpClientRegistrationConverter(McpOAuthProperties properties) {
        this.properties = properties;
    }

    @Override
    public RegisteredClient convert(OAuth2ClientRegistration registration) {
        RegisteredClient client = delegate.convert(registration);
        return RegisteredClient.from(client)
                .clientName(client.getClientName() == null || client.getClientName().isBlank()
                        ? "An AI app" : client.getClientName())
                .authorizationGrantTypes(types -> {
                    types.clear();
                    types.add(AuthorizationGrantType.AUTHORIZATION_CODE);
                    types.add(AuthorizationGrantType.REFRESH_TOKEN);
                })
                .scopes(scopes -> scopes.add(McpOAuthProperties.MCP_SCOPE))
                .clientSettings(ClientSettings.builder()
                        .requireProofKey(true)
                        .requireAuthorizationConsent(true)
                        .build())
                .tokenSettings(TokenSettings.builder()
                        .accessTokenFormat(OAuth2TokenFormat.SELF_CONTAINED)
                        .accessTokenTimeToLive(properties.accessTokenTtl())
                        .refreshTokenTimeToLive(properties.refreshTokenTtl())
                        .reuseRefreshTokens(false)
                        .build())
                .build();
    }
}
