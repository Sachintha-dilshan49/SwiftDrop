package lk.swiftdrop.ai.tools.dto;

import java.math.BigDecimal;

/**
 * One of the caller's parcels, as returned by {@code my_parcels}, in customer words. No recipient name, phone or
 * address data.
 */
public record ParcelSummary(
        String trackingNo,
        String status,
        String bookedOn,
        String lastUpdated,
        String size,
        BigDecimal weightKg,
        BigDecimal fee,
        String currency) {
}
