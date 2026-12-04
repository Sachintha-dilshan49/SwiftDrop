package lk.swiftdrop.merchant.config;

import lk.swiftdrop.common.webhook.WebhookTargetPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration(proxyBeanMethods = false)
public class WebhookTargetConfig {

    /** Only public https webhook URLs, unless WEBHOOK_ALLOW_PRIVATE_TARGETS=true (local system tests only). */
    @Bean
    WebhookTargetPolicy webhookTargetPolicy(
            @Value("${swiftdrop.webhooks.allow-private-targets:false}") boolean allowPrivateTargets) {
        return new WebhookTargetPolicy(allowPrivateTargets);
    }
}
