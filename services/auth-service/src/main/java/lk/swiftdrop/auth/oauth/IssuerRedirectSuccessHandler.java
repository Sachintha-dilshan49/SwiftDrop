package lk.swiftdrop.auth.oauth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URI;
import org.springframework.security.core.Authentication;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.security.web.savedrequest.HttpSessionRequestCache;
import org.springframework.security.web.savedrequest.RequestCache;
import org.springframework.security.web.savedrequest.SavedRequest;

/**
 * After sign-in, continues the authorization request that was interrupted, on the public address. The saved URL
 * is built from what this service sees behind the proxies (internal host or http), so only its path and query
 * are kept.
 */
public class IssuerRedirectSuccessHandler implements AuthenticationSuccessHandler {

    private final RequestCache requestCache = new HttpSessionRequestCache();
    private final String issuer;

    public IssuerRedirectSuccessHandler(String issuer) {
        this.issuer = issuer;
    }

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request, HttpServletResponse response,
                                        Authentication authentication) throws IOException {
        SavedRequest saved = requestCache.getRequest(request, response);
        String target = issuer + "/";
        if (saved != null) {
            requestCache.removeRequest(request, response);
            URI uri = URI.create(saved.getRedirectUrl());
            if (uri.getRawPath() != null && uri.getRawPath().startsWith("/oauth2/")) {
                target = issuer + uri.getRawPath() + (uri.getRawQuery() == null ? "" : "?" + uri.getRawQuery());
            }
        }
        response.sendRedirect(target);
    }
}
