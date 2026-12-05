package lk.swiftdrop.auth.oauth;

import java.util.List;
import java.util.function.Consumer;
import java.util.regex.Pattern;
import org.springframework.core.convert.converter.Converter;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2ErrorCodes;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2ClientRegistrationAuthenticationContext;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2ClientRegistrationAuthenticationToken;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2ClientRegistrationAuthenticationValidator;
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

    private static final Pattern SCOPE = Pattern.compile("^[A-Za-z0-9:._-]{1,64}$");
    static final int MAX_SCOPES = 10;

    /**
     * Registration checks: the built-in redirect URI and JWK set checks, and well-formed scopes instead of none.
     * Requested scopes are kept so the client can ask for them again; they grant nothing, because access comes
     * from the user's roles.
     */
    public static final Consumer<OAuth2ClientRegistrationAuthenticationContext> VALIDATOR =
            OAuth2ClientRegistrationAuthenticationValidator.DEFAULT_REDIRECT_URI_VALIDATOR
                    .andThen(OAuth2ClientRegistrationAuthenticationValidator.DEFAULT_JWK_SET_URI_VALIDATOR)
                    .andThen(McpClientRegistrationConverter::validateScopes);

    static void validateScopes(OAuth2ClientRegistrationAuthenticationContext context) {
        OAuth2ClientRegistrationAuthenticationToken registration = context.getAuthentication();
        List<String> scopes = registration.getClientRegistration().getScopes();
        if (scopes == null || scopes.isEmpty()) {
            return;
        }
        if (scopes.size() > MAX_SCOPES || !scopes.stream().allMatch(scope -> SCOPE.matcher(scope).matches())) {
            throw new OAuth2AuthenticationException(new OAuth2Error(OAuth2ErrorCodes.INVALID_SCOPE,
                    "Scopes must be letters, digits or :._- (at most " + MAX_SCOPES + ")", null));
        }
    }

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
