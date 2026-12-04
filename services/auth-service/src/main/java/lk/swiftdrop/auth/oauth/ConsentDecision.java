package lk.swiftdrop.auth.oauth;

import java.util.function.Consumer;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2AuthorizationConsentAuthenticationContext;
import org.springframework.security.oauth2.server.authorization.authentication.OAuth2AuthorizationConsentAuthenticationToken;

/**
 * Records the user's "Allow" from the consent page. Clients may ask for no scope at all; without this the
 * consent would hold no authority and the authorization server would treat "Allow" as "Deny".
 */
public class ConsentDecision implements Consumer<OAuth2AuthorizationConsentAuthenticationContext> {

    public static final String PARAMETER = "decision";
    public static final String ALLOW = "allow";
    static final String AUTHORITY = "CONSENT_MCP";

    @Override
    public void accept(OAuth2AuthorizationConsentAuthenticationContext context) {
        OAuth2AuthorizationConsentAuthenticationToken consent = context.getAuthentication();
        Object decision = consent.getAdditionalParameters().get(PARAMETER);
        if (ALLOW.equals(decision)) {
            context.getAuthorizationConsent().authority(new SimpleGrantedAuthority(AUTHORITY));
        } else {
            context.getAuthorizationConsent().authorities(authorities -> authorities.clear());
        }
    }
}
