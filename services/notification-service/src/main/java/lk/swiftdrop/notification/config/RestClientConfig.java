package lk.swiftdrop.notification.config;

import lk.swiftdrop.common.webhook.WebhookTargetPolicy;
import lk.swiftdrop.common.internal.InternalRestClientFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestClient;
import java.time.Duration;

@Configuration
public class RestClientConfig {

    /**
     * Client for auth-service internal endpoint (GET /internal/users/{id}/contact).
     * Uses InternalRestClientFactory (ADR-010): attaches X-Internal-Token + X-Request-Id,
     * applies 2s/5s timeouts, and maps 404 → NotFoundException, 5xx → ServiceUnavailableException.
     */
    @Bean
    public RestClient authServiceRestClient(
            InternalRestClientFactory clients,
            @Value("${swiftdrop.services.auth-url}") String baseUrl) {
        return clients.create("auth-service", baseUrl);
    }

    /**
     * Client for merchant-service internal endpoint (GET /internal/merchants/{id}/webhook).
     * Uses InternalRestClientFactory (ADR-010): attaches X-Internal-Token + X-Request-Id,
     * applies 2s/5s timeouts, and maps 404 → NotFoundException, 5xx → ServiceUnavailableException.
     */
    @Bean
    @Qualifier("merchantServiceClient")
    public RestClient merchantServiceRestClient(
            InternalRestClientFactory clients,
            @Value("${swiftdrop.services.merchant-url}") String baseUrl) {
        return clients.create("merchant-service", baseUrl);
    }

    /**
     * Client for parcel-service internal endpoint (GET /internal/parcels/{id}/contacts).
     * Uses InternalRestClientFactory (ADR-010): attaches X-Internal-Token + X-Request-Id,
     * applies 2s/5s timeouts, and maps 404 → NotFoundException, 5xx → ServiceUnavailableException.
     */
    @Bean
    @Qualifier("parcelServiceClient")
    public RestClient parcelServiceRestClient(
            InternalRestClientFactory clients,
            @Value("${swiftdrop.services.parcel-url}") String baseUrl) {
        return clients.create("parcel-service", baseUrl);
    }

    /**
     * Outbound webhook client — NOT an internal call. No X-Internal-Token.
     * Longer timeouts to accommodate slower merchant endpoints.
     */
    /** Only public https webhook targets, unless WEBHOOK_ALLOW_PRIVATE_TARGETS=true (local system tests only). */
    @Bean
    public WebhookTargetPolicy webhookTargetPolicy(
            @org.springframework.beans.factory.annotation.Value("${swiftdrop.webhooks.allow-private-targets:false}")
            boolean allowPrivateTargets) {
        return new WebhookTargetPolicy(allowPrivateTargets);
    }

    @Bean
    public RestClient webhookClient() {
        // Redirects are not followed: a redirect could lead to an internal address the target check never saw
        var factory = new SimpleClientHttpRequestFactory() {
            @Override
            protected void prepareConnection(java.net.HttpURLConnection connection, String httpMethod)
                    throws java.io.IOException {
                super.prepareConnection(connection, httpMethod);
                connection.setInstanceFollowRedirects(false);
            }
        };
        factory.setConnectTimeout(Duration.ofSeconds(5));
        factory.setReadTimeout(Duration.ofSeconds(10));
        return RestClient.builder()
                .requestFactory(factory)
                .build();
    }
}
