package lk.swiftdrop.ai.tools.dto;

import java.math.BigDecimal;
import java.util.List;

/**
 * One of the caller's own parcels, as returned by {@code my_parcel_details}: status with its meaning, the courier's
 * reason when the delivery failed, fee and the full history, in customer words. Names, phone numbers, addresses and
 * courier notes are not copied.
 */
public record ParcelDetails(
        String trackingNo,
        String status,
        String statusMeaning,
        String failureReason,
        String bookedOn,
        String lastUpdated,
        String size,
        BigDecimal weightKg,
        BigDecimal fee,
        String currency,
        List<TrackingResult.HistoryEntry> history) {
}
