package lk.swiftdrop.notification.webhook.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import lk.swiftdrop.common.webhook.WebhookTargetPolicy;
import java.time.Instant;

@Service
public class WebhookSender {

    private static final Logger log = LoggerFactory.getLogger(WebhookSender.class);
    /** Stored and shown to admins; a merchant's error page can be large and is not ours to keep in full. */
    static final int MAX_STORED_BODY = 500;

    private final RestClient restClient;
    private final WebhookSigningService signingService;
    private final WebhookTargetPolicy targetPolicy;

    public WebhookSender(@Qualifier("webhookClient") RestClient restClient,
                         WebhookSigningService signingService,
                         WebhookTargetPolicy targetPolicy) {
        this.restClient = restClient;
        this.signingService = signingService;
        this.targetPolicy = targetPolicy;
    }

    public WebhookSendResult send(String url, String body, String secret, String eventId) {
        // Checked again before every send: the host may have been re-pointed since the merchant saved it (SSRF)
        var problem = targetPolicy.problem(url);
        if (problem.isPresent()) {
            log.warn("Webhook not sent: the target is not a public https address");
            return new WebhookSendResult(false, 0, null, problem.get());
        }
        String signature = signingService.sign(body, secret);
        try {
            ResponseEntity<String> response = restClient.post()
                    .uri(url)
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("X-SwiftDrop-Signature", signature)
                    .header("X-SwiftDrop-Event-Id", eventId)
                    .header("X-SwiftDrop-Timestamp", Instant.now().toString())
                    .body(body)
                    .retrieve()
                    .toEntity(String.class);

            int statusCode = response.getStatusCode().value();
            if (response.getStatusCode().is2xxSuccessful()) {
                log.info("Webhook delivered to {} — HTTP {}", url, statusCode);
                return new WebhookSendResult(true, statusCode, truncate(response.getBody()), null);
            }
            log.warn("Webhook to {} returned non-2xx: {}", url, statusCode);
            return new WebhookSendResult(false, statusCode, truncate(response.getBody()),
                    "Non-2xx response: " + statusCode);
        } catch (RestClientResponseException e) {
            // The merchant's server answered: keep its real status, not 0
            int statusCode = e.getStatusCode().value();
            log.warn("Webhook to {} returned non-2xx: {}", url, statusCode);
            return new WebhookSendResult(false, statusCode, truncate(e.getResponseBodyAsString()),
                    "Non-2xx response: " + statusCode);
        } catch (RestClientException e) {
            log.error("Webhook to {} failed: {}", url, e.getClass().getSimpleName());
            return new WebhookSendResult(false, 0, null, "No response: " + e.getClass().getSimpleName());
        }
    }

    static String truncate(String body) {
        if (body == null || body.length() <= MAX_STORED_BODY) {
            return body;
        }
        return body.substring(0, MAX_STORED_BODY) + "…";
    }

    public record WebhookSendResult(boolean success, int httpStatus,
                                    String responseBody, String failureReason) {}
}
