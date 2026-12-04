package lk.swiftdrop.notification.webhook.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

import java.net.InetAddress;
import lk.swiftdrop.common.webhook.WebhookTargetPolicy;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;

class WebhookSenderTest {

    private MockRestServiceServer server;
    private WebhookSender sender;

    @BeforeEach
    void setUp() {
        RestClient.Builder builder = RestClient.builder();
        server = MockRestServiceServer.bindTo(builder).build();
        WebhookTargetPolicy policy = new WebhookTargetPolicy(false, host -> new InetAddress[] {
                InetAddress.getByName(host.equals("shop.example.com") ? "93.184.216.34" : "10.0.0.9")});
        sender = new WebhookSender(builder.build(), new WebhookSigningService(), policy);
    }

    @Test
    void deliversSignedWebhookToPublicHttpsTarget() {
        server.expect(requestTo("https://shop.example.com/hook"))
                .andExpect(header("X-SwiftDrop-Event-Id", "evt-1"))
                .andRespond(withSuccess("ok", MediaType.TEXT_PLAIN));

        WebhookSender.WebhookSendResult result = sender.send("https://shop.example.com/hook", "{}", "whsec_x", "evt-1");

        assertThat(result.success()).isTrue();
        assertThat(result.httpStatus()).isEqualTo(200);
        server.verify();
    }

    @Test
    void recordsTheMerchantsRealStatusAndOnlyPartOfALargeBody() {
        server.expect(requestTo("https://shop.example.com/hook"))
                .andRespond(withStatus(HttpStatus.INTERNAL_SERVER_ERROR).body("x".repeat(5_000)));

        WebhookSender.WebhookSendResult result = sender.send("https://shop.example.com/hook", "{}", "whsec_x", "evt-2");

        assertThat(result.success()).isFalse();
        assertThat(result.httpStatus()).isEqualTo(500);
        assertThat(result.responseBody()).hasSize(WebhookSender.MAX_STORED_BODY + 1);
        assertThat(result.failureReason()).isEqualTo("Non-2xx response: 500");
    }

    @Test
    void neverCallsAnInternalAddressEvenIfItWasSavedEarlier() {
        WebhookSender.WebhookSendResult result = sender.send("https://intranet.example.com/hook", "{}", "whsec_x", "evt-3");

        assertThat(result.success()).isFalse();
        assertThat(result.httpStatus()).isZero();
        assertThat(result.failureReason()).contains("public internet address");
        server.verify();
    }
}
