package lk.swiftdrop.common.webhook;

import java.net.Inet6Address;
import java.net.InetAddress;
import java.net.URI;
import java.net.UnknownHostException;
import java.util.Locale;
import java.util.Optional;

/**
 * Where SwiftDrop may send a merchant's webhooks. A merchant chooses the URL, so without a check a merchant could
 * make SwiftDrop's servers call its own internal services or the cloud metadata address (server-side request
 * forgery). Used when the URL is saved (merchant-service) and again before every send (notification-service),
 * because a host can be re-pointed after it was saved.
 *
 * <p>Allowed: {@code https} URLs whose host resolves only to public addresses. With {@code allowPrivateTargets}
 * (local system tests only, {@code WEBHOOK_ALLOW_PRIVATE_TARGETS=true}) any {@code http} or {@code https} URL
 * with a host is allowed.
 */
public final class WebhookTargetPolicy {

    /** Looks up a host's addresses; replaceable in tests. */
    @FunctionalInterface
    public interface Resolver {
        InetAddress[] resolve(String host) throws UnknownHostException;
    }

    public static final Resolver DNS = InetAddress::getAllByName;

    private final boolean allowPrivateTargets;
    private final Resolver resolver;

    public WebhookTargetPolicy(boolean allowPrivateTargets) {
        this(allowPrivateTargets, DNS);
    }

    public WebhookTargetPolicy(boolean allowPrivateTargets, Resolver resolver) {
        this.allowPrivateTargets = allowPrivateTargets;
        this.resolver = resolver;
    }

    /** Why the URL may not receive webhooks, in words a merchant understands; empty if it may. */
    public Optional<String> problem(String url) {
        URI uri;
        try {
            uri = URI.create(url == null ? "" : url.trim());
        } catch (IllegalArgumentException ex) {
            return Optional.of("The webhook URL is not a valid URL.");
        }
        String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase(Locale.ROOT);
        String host = uri.getHost();
        if (host == null || host.isBlank() || !(scheme.equals("https") || scheme.equals("http"))) {
            return Optional.of("The webhook URL must start with https:// and name a host.");
        }
        if (allowPrivateTargets) {
            return Optional.empty();
        }
        if (!scheme.equals("https")) {
            return Optional.of("The webhook URL must use https://.");
        }
        String bare = host.startsWith("[") ? host.substring(1, host.length() - 1) : host;
        if (bare.equalsIgnoreCase("localhost") || bare.toLowerCase(Locale.ROOT).endsWith(".localhost")
                || (!bare.contains(".") && !bare.contains(":"))) {
            return Optional.of("The webhook URL must be a public internet address.");
        }
        InetAddress[] addresses;
        try {
            addresses = resolver.resolve(bare);
        } catch (UnknownHostException ex) {
            return Optional.of("The webhook host could not be found.");
        }
        for (InetAddress address : addresses) {
            if (!isPublic(address)) {
                return Optional.of("The webhook URL must be a public internet address.");
            }
        }
        return Optional.empty();
    }

    static boolean isPublic(InetAddress address) {
        if (address.isAnyLocalAddress() || address.isLoopbackAddress() || address.isLinkLocalAddress()
                || address.isSiteLocalAddress() || address.isMulticastAddress()) {
            return false;
        }
        byte[] b = address.getAddress();
        if (address instanceof Inet6Address) {
            // fc00::/7 unique local; ::ffff:a.b.c.d mapped addresses are checked as IPv4 by Java already
            return (b[0] & 0xfe) != 0xfc;
        }
        int first = b[0] & 0xff;
        int second = b[1] & 0xff;
        // 100.64.0.0/10 carrier-grade NAT, 0.0.0.0/8, 192.0.0.0/24, 198.18.0.0/15 benchmarking
        return !(first == 0
                || (first == 100 && second >= 64 && second <= 127)
                || (first == 192 && second == 0 && (b[2] & 0xff) == 0)
                || (first == 198 && (second == 18 || second == 19)));
    }
}
