package lk.swiftdrop.ai.tools.dto;

import java.math.BigDecimal;

/**
 * One of the signed-in merchant's orders, as returned by {@code my_orders}, in customer words. No recipient name,
 * phone or address: the model does not need them.
 */
public record MerchantOrderSummary(String trackingNo, String status, String statusMeaning, String failureReason,
        BigDecimal fee, String currency, String createdOn, String lastUpdated) {
}
