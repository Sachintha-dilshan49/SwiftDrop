package lk.swiftdrop.auth.oauth;

import org.springframework.boot.autoconfigure.condition.ConditionalOnWebApplication;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.net.URI;
import java.security.Principal;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;
import lk.swiftdrop.auth.account.UserEntity;
import lk.swiftdrop.auth.account.UserRepository;
import org.springframework.http.MediaType;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClient;
import org.springframework.security.oauth2.server.authorization.client.RegisteredClientRepository;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.security.web.savedrequest.HttpSessionRequestCache;
import org.springframework.security.web.savedrequest.SavedRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.stereotype.Controller;
import org.springframework.web.util.HtmlUtils;
import org.springframework.web.util.UriComponentsBuilder;

/**
 * The two pages a person sees when an AI app connects to SwiftDrop: sign in, then allow or deny. Plain HTML from
 * the service, so the flow works without the frontend; styled like the SwiftDrop sign-in page.
 */
@ConditionalOnWebApplication(type = ConditionalOnWebApplication.Type.SERVLET)
@Controller
public class OAuthPagesController {

    public static final String LOGIN_PAGE = "/oauth2/login";
    public static final String CONSENT_PAGE = "/oauth2/consent";

    private final RegisteredClientRepository clients;
    private final UserRepository users;
    private final McpOAuthProperties properties;
    private final HttpSessionRequestCache requestCache = new HttpSessionRequestCache();

    public OAuthPagesController(RegisteredClientRepository clients, UserRepository users,
                                McpOAuthProperties properties) {
        this.clients = clients;
        this.users = users;
        this.properties = properties;
    }

    @GetMapping(path = LOGIN_PAGE, produces = MediaType.TEXT_HTML_VALUE)
    @ResponseBody
    public String login(HttpServletRequest request, HttpServletResponse response,
                        @RequestParam(required = false) String error,
                        @RequestParam(required = false) String logout) {
        noStore(response);
        String app = requestingApp(request);
        CsrfToken csrf = (CsrfToken) request.getAttribute(CsrfToken.class.getName());
        StringBuilder body = new StringBuilder()
                .append("<h1>Sign in to SwiftDrop</h1>")
                .append("<p class=\"lead\">").append(app == null
                        ? "Sign in with your SwiftDrop account."
                        : "<b>" + esc(app) + "</b> wants to connect to your SwiftDrop account. Sign in to continue.")
                .append("</p>");
        if (error != null) {
            body.append("<div class=\"alert\" role=\"alert\">Email or mobile number and password are invalid.</div>");
        }
        if (logout != null) {
            body.append("<div class=\"info\" role=\"status\">You have been signed out.</div>");
        }
        body.append("<form method=\"post\" action=\"").append(LOGIN_PAGE).append("\">")
                .append("<label for=\"username\">Email or mobile</label>")
                .append("<input id=\"username\" name=\"username\" autocomplete=\"username\" required maxlength=\"255\" autofocus>")
                .append("<label for=\"password\">Password</label>")
                .append("<input id=\"password\" name=\"password\" type=\"password\" autocomplete=\"current-password\" required maxlength=\"72\">");
        if (csrf != null) {
            body.append("<input type=\"hidden\" name=\"").append(esc(csrf.getParameterName()))
                    .append("\" value=\"").append(esc(csrf.getToken())).append("\">");
        }
        body.append("<button class=\"primary\" type=\"submit\">Sign in</button></form>")
                .append("<p class=\"small\"><a href=\"").append(esc(properties.issuer()))
                .append("/forgot-password\">Forgot password?</a> · Accounts that use Google sign-in need a password: set one with \"Forgot password?\".</p>");
        return page("Sign in · SwiftDrop", body.toString());
    }

    @GetMapping(path = CONSENT_PAGE, produces = MediaType.TEXT_HTML_VALUE)
    @ResponseBody
    public String consent(HttpServletResponse response, Principal principal,
                          @RequestParam("client_id") String clientId,
                          @RequestParam(name = "scope", required = false) String scope,
                          @RequestParam("state") String state) {
        noStore(response);
        RegisteredClient client = clients.findByClientId(clientId);
        if (client == null) {
            return page("Unknown app · SwiftDrop", "<h1>This app is not registered</h1>"
                    + "<p class=\"lead\">Start the connection again from your AI app.</p>");
        }
        String userName = users.findById(UUID.fromString(principal.getName()))
                .map(UserEntity::getFullName).orElse("your account");
        Set<String> scopes = scope == null || scope.isBlank()
                ? Set.of() : new LinkedHashSet<>(Arrays.asList(scope.trim().split("\\s+")));
        String hosts = client.getRedirectUris().stream().map(OAuthPagesController::host).distinct()
                .reduce((a, b) -> a + ", " + b).orElse("");

        StringBuilder allow = new StringBuilder()
                .append("<form method=\"post\" action=\"/oauth2/authorize\">")
                .append(hidden("client_id", clientId)).append(hidden("state", state))
                .append(hidden(ConsentDecision.PARAMETER, ConsentDecision.ALLOW));
        scopes.forEach(s -> allow.append(hidden("scope", s)));
        allow.append("<button class=\"primary\" type=\"submit\">Allow</button></form>");
        String deny = "<form method=\"post\" action=\"/oauth2/authorize\">" + hidden("client_id", clientId)
                + hidden("state", state) + hidden(ConsentDecision.PARAMETER, "deny")
                + "<button class=\"secondary\" type=\"submit\">Deny</button></form>";

        String body = "<h1>Allow " + esc(client.getClientName()) + "?</h1>"
                + "<p class=\"lead\">Signed in as <b>" + esc(userName) + "</b>.</p>"
                + "<p><b>" + esc(client.getClientName()) + "</b> will be able to use SwiftDrop as you:</p>"
                + "<ul><li>track parcels and see their status history</li>"
                + "<li>list your own parcels</li><li>estimate delivery fees</li><li>search the help articles</li></ul>"
                + "<p class=\"small\">It cannot book, cancel or change anything. It returns to <b>" + esc(hosts)
                + "</b>. You can disconnect it at any time in the app.</p>"
                + "<div class=\"actions\">" + deny + allow + "</div>";
        return page("Allow access · SwiftDrop", body);
    }

    /** Name of the app whose authorization request sent the user here, if any. */
    private String requestingApp(HttpServletRequest request) {
        SavedRequest saved = requestCache.getRequest(request, null);
        if (saved == null) {
            return null;
        }
        String[] clientId = saved.getParameterValues("client_id");
        if (clientId == null || clientId.length != 1) {
            return null;
        }
        RegisteredClient client = clients.findByClientId(clientId[0]);
        return client == null ? null : client.getClientName();
    }

    private static String host(String uri) {
        try {
            String host = URI.create(uri).getHost();
            return host == null ? uri : host;
        } catch (IllegalArgumentException ex) {
            return uri;
        }
    }

    private static void noStore(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-store");
    }

    private static String hidden(String name, String value) {
        return "<input type=\"hidden\" name=\"" + esc(name) + "\" value=\"" + esc(value) + "\">";
    }

    private static String esc(String value) {
        return value == null ? "" : HtmlUtils.htmlEscape(value);
    }

    private static String page(String title, String body) {
        return """
                <!DOCTYPE html>
                <html lang="en"><head><meta charset="utf-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>%s</title>
                <style>
                :root{color-scheme:light}
                *{box-sizing:border-box}
                body{margin:0;min-height:100vh;display:grid;place-items:center;background:#f4f6fa;color:#141b2d;
                  font:16px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif;padding:16px}
                main{width:min(420px,100%%);background:#fff;border:1px solid #e3e7ef;border-radius:14px;padding:32px;
                  box-shadow:0 18px 55px rgba(24,37,59,.09)}
                .brand{display:flex;align-items:center;gap:10px;font-weight:700;font-size:18px;margin-bottom:24px}
                .brand span{display:grid;place-items:center;width:32px;height:32px;border-radius:8px;background:#ff690f;color:#fff}
                h1{font-size:26px;line-height:1.15;margin:0 0 8px}
                .lead{color:#48566c;margin:0 0 18px}
                label{display:block;font-size:14px;font-weight:600;margin:14px 0 6px}
                input:not([type=hidden]){width:100%%;font:inherit;padding:11px 12px;border:1px solid #cfd6e2;border-radius:9px}
                input:focus{outline:3px solid rgba(255,105,15,.25);border-color:#ff9a60}
                button{font:inherit;font-weight:700;min-height:46px;width:100%%;border-radius:10px;cursor:pointer}
                .primary{background:#ff690f;color:#fff;border:0;margin-top:20px}
                .secondary{background:#fff;color:#141b2d;border:1px solid #cfd6e2;margin-top:20px}
                .actions{display:grid;grid-template-columns:1fr 1fr;gap:10px}
                .alert{background:#fdecec;color:#8a1c1c;border:1px solid #f4c4c4;border-radius:9px;padding:10px 12px;font-size:14px}
                .info{background:#eef6ff;color:#18406b;border:1px solid #c9def5;border-radius:9px;padding:10px 12px;font-size:14px}
                .small{font-size:14px;color:#5b667a;margin-top:16px}
                a{color:#c4500b}
                ul{padding-left:20px;margin:6px 0 10px}
                </style></head>
                <body><main><div class="brand"><span aria-hidden="true">S</span>SwiftDrop</div>%s</main></body></html>
                """.formatted(esc(title), body);
    }
}
