package lk.swiftdrop.common.webhook;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.InetAddress;
import java.net.UnknownHostException;
import java.util.Map;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.junit.jupiter.api.Test;

class WebhookTargetPolicyTest {

    private static final Map<String, String> DNS = Map.of(
            "shop.example.com", "93.184.216.34",
            "rebind.example.com", "10.0.0.5",
            "metadata.example.com", "169.254.169.254",
            "cgnat.example.com", "100.64.1.1");

    private final WebhookTargetPolicy policy = new WebhookTargetPolicy(false, host -> {
        String ip = DNS.get(host);
        if (ip == null && host.matches("[0-9.]+|[0-9a-fA-F:]+")) {
            return new InetAddress[] {InetAddress.getByName(host)};
        }
        if (ip == null) {
            throw new UnknownHostException(host);
        }
        return new InetAddress[] {InetAddress.getByName(ip)};
    });

    @Test
    void merchantHttpsUrlOnPublicHostIsAllowed() {
        assertThat(policy.problem("https://shop.example.com/swiftdrop/webhook")).isEmpty();
    }

    @ParameterizedTest
    @ValueSource(strings = {
            "http://shop.example.com/webhook",          // plain http
            "https://localhost/webhook",
            "https://ai-assistant:8087/mcp",            // internal service name
            "https://127.0.0.1/x", "https://10.1.2.3/x", "https://192.168.1.10/x", "https://172.16.0.1/x",
            "https://169.254.169.254/latest/meta-data", // cloud metadata
            "https://[::1]/x", "https://[fd00::1]/x",
            "https://rebind.example.com/x",             // public name, private address
            "https://metadata.example.com/x", "https://cgnat.example.com/x",
            "https://unknown.example.com/x",            // does not resolve
            "ftp://shop.example.com/x", "not a url", ""})
    void internalOrUnsafeTargetsAreRefused(String url) {
        assertThat(policy.problem(url)).isPresent();
    }

    @Test
    void systemTestsMayAllowInternalHttpReceivers() {
        WebhookTargetPolicy testPolicy = new WebhookTargetPolicy(true, host -> {
            throw new UnknownHostException(host);
        });
        assertThat(testPolicy.problem("http://webhook-receiver:8080/hooks/abc")).isEmpty();
        assertThat(testPolicy.problem("ftp://webhook-receiver/x")).isPresent();
    }
}
