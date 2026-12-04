package lk.swiftdrop.dispatch.finished;

import java.time.Instant;
import java.util.UUID;

/**
 * A delivered or failed parcel for the dispatcher's follow-up list.
 *
 * @param courierName   first name, or null when auth-service is unavailable
 * @param failureReason the courier's reason, for failed deliveries recorded after V6
 * @param proofPhoto    whether a proof photo can be opened
 */
public record FinishedDeliveryResponse(
        UUID assignmentId,
        String trackingNo,
        String dropoffAddress,
        String courierName,
        String outcome,
        Instant finishedAt,
        String failureReason,
        boolean proofPhoto) {
}
