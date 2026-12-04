package lk.swiftdrop.merchant.service;

import java.util.Optional;
import lk.swiftdrop.common.error.ValidationException;
import lk.swiftdrop.common.webhook.WebhookTargetPolicy;
import java.util.UUID;
import lk.swiftdrop.common.error.NotFoundException;
import lk.swiftdrop.merchant.dto.InternalMerchantWebhookResponse;
import lk.swiftdrop.merchant.dto.UpdateWebhookRequest;
import lk.swiftdrop.merchant.dto.WebhookCreatedResponse;
import lk.swiftdrop.merchant.dto.WebhookSettingsResponse;
import lk.swiftdrop.merchant.entity.MerchantWebhookEndpoint;
import lk.swiftdrop.merchant.repository.MerchantRepository;
import lk.swiftdrop.merchant.repository.MerchantWebhookEndpointRepository;
import lk.swiftdrop.merchant.security.ApiKeyGenerator;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class WebhookService {

    private static final Logger log = LoggerFactory.getLogger(WebhookService.class);

    private final MerchantWebhookEndpointRepository webhookRepository;
    private final MerchantRepository merchantRepository;
    private final ApiKeyGenerator apiKeyGenerator;
    private final WebhookTargetPolicy targetPolicy;

    public WebhookService(MerchantWebhookEndpointRepository webhookRepository,
                          MerchantRepository merchantRepository,
                          ApiKeyGenerator apiKeyGenerator,
                          WebhookTargetPolicy targetPolicy) {
        this.webhookRepository = webhookRepository;
        this.merchantRepository = merchantRepository;
        this.apiKeyGenerator = apiKeyGenerator;
        this.targetPolicy = targetPolicy;
    }

    @Transactional(readOnly = true)
    public WebhookSettingsResponse getWebhookSettings(UUID merchantId) {
        MerchantWebhookEndpoint endpoint = webhookRepository.findByMerchantId(merchantId)
                .orElseThrow(() -> new NotFoundException("Webhook settings not found for merchant: " + merchantId));
        return WebhookSettingsResponse.from(endpoint);
    }

    @Transactional
    public WebhookCreatedResponse updateWebhookSettings(UUID merchantId, UpdateWebhookRequest request) {
        if (!merchantRepository.existsById(merchantId)) {
            throw new NotFoundException("Merchant not found: " + merchantId);
        }

        // Only public https targets: the merchant picks the URL and SwiftDrop's servers call it (no SSRF)
        targetPolicy.problem(request.webhookUrl()).ifPresent(problem -> {
            throw new ValidationException(problem);
        });

        Optional<MerchantWebhookEndpoint> existing = webhookRepository.findByMerchantId(merchantId);
        boolean newSecret = existing.isEmpty() || request.rotateSecret();
        MerchantWebhookEndpoint endpoint = existing
                .orElseGet(() -> new MerchantWebhookEndpoint(
                        UUID.randomUUID(),
                        merchantId,
                        request.webhookUrl(),
                        apiKeyGenerator.generateWebhookSecret()
                ));

        endpoint.setWebhookUrl(request.webhookUrl());
        if (existing.isPresent() && request.rotateSecret()) {
            endpoint.setSecret(apiKeyGenerator.generateWebhookSecret());
            log.info("Rotated webhook secret for merchantId: {}", merchantId);
        }

        MerchantWebhookEndpoint saved = webhookRepository.save(endpoint);
        log.info("Updated webhook settings for merchantId: {}", merchantId);

        // The secret is shown once, when it is created or rotated; a plain URL change does not reveal it again
        return new WebhookCreatedResponse(
                saved.getId(),
                saved.getWebhookUrl(),
                newSecret ? saved.getSecret() : null,
                saved.isActive(),
                saved.getCreatedAt()
        );
    }

    @Transactional(readOnly = true)
    public InternalMerchantWebhookResponse getInternalWebhook(UUID merchantId) {
        MerchantWebhookEndpoint endpoint = webhookRepository.findByMerchantId(merchantId)
                .orElseThrow(() -> new NotFoundException("Webhook endpoint not found for merchant: " + merchantId));

        if (!endpoint.isActive()) {
            throw new NotFoundException("Webhook endpoint is disabled for merchant: " + merchantId);
        }

        return new InternalMerchantWebhookResponse(
                endpoint.getWebhookUrl(),
                endpoint.getSecret()
        );
    }
}
