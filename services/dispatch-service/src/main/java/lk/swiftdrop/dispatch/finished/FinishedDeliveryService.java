package lk.swiftdrop.dispatch.finished;

import java.time.Clock;
import java.time.Duration;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import lk.swiftdrop.common.error.NotFoundException;
import lk.swiftdrop.dispatch.assignment.Assignment;
import lk.swiftdrop.dispatch.assignment.AssignmentRepository;
import lk.swiftdrop.dispatch.assignment.AssignmentStatus;
import lk.swiftdrop.dispatch.courier.AuthServiceClient;
import lk.swiftdrop.dispatch.courier.CourierRepository;
import lk.swiftdrop.dispatch.proof.DeliveryProof;
import lk.swiftdrop.dispatch.proof.DeliveryProofRepository;
import lk.swiftdrop.dispatch.proof.ProofStorage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Recently delivered and failed parcels, and their proof photos, for dispatchers and admins. */
@Service
public class FinishedDeliveryService {

    static final int MAX_ROWS = 200;
    private static final Logger log = LoggerFactory.getLogger(FinishedDeliveryService.class);

    private final AssignmentRepository assignments;
    private final CourierRepository couriers;
    private final DeliveryProofRepository proofs;
    private final ProofStorage proofStorage;
    private final AuthServiceClient authServiceClient;
    private final Clock clock;

    public FinishedDeliveryService(AssignmentRepository assignments, CourierRepository couriers,
            DeliveryProofRepository proofs, ProofStorage proofStorage, AuthServiceClient authServiceClient, Clock clock) {
        this.assignments = assignments;
        this.couriers = couriers;
        this.proofs = proofs;
        this.proofStorage = proofStorage;
        this.authServiceClient = authServiceClient;
        this.clock = clock;
    }

    /**
     * @param days        how far back, 1 to 30
     * @param failedOnly  only failed deliveries
     */
    @Transactional(readOnly = true)
    public List<FinishedDeliveryResponse> list(int days, boolean failedOnly) {
        List<AssignmentStatus> statuses = failedOnly
                ? List.of(AssignmentStatus.FAILED) : List.of(AssignmentStatus.COMPLETED, AssignmentStatus.FAILED);
        List<Assignment> finished = assignments.findFinishedSince(statuses,
                clock.instant().minus(Duration.ofDays(days)), PageRequest.of(0, MAX_ROWS));
        Map<UUID, String> names = new HashMap<>();
        boolean namesAvailable = true;
        List<FinishedDeliveryResponse> result = new ArrayList<>();
        for (Assignment assignment : finished) {
            String name = null;
            if (namesAvailable) {
                try {
                    name = names.computeIfAbsent(assignment.getCourierId(), this::courierFirstName);
                } catch (RuntimeException e) {
                    // Names are a nicety: show the list without them rather than fail
                    log.warn("Courier names unavailable for the finished deliveries list");
                    namesAvailable = false;
                }
            }
            var details = assignment.getParcelDetails();
            result.add(new FinishedDeliveryResponse(
                    assignment.getId(),
                    details == null ? null : details.trackingNo(),
                    details == null ? null : details.dropoffAddress(),
                    name,
                    assignment.getStatus() == AssignmentStatus.FAILED ? "FAILED" : "DELIVERED",
                    assignment.getUpdatedAt(),
                    assignment.getFailureReason(),
                    !proofs.findByAssignmentId(assignment.getId()).isEmpty()));
        }
        return result;
    }

    /** The most recent proof photo of a delivery. */
    @Transactional(readOnly = true)
    public ProofImage proof(UUID assignmentId) {
        DeliveryProof proof = proofs.findByAssignmentId(assignmentId).stream()
                .max(java.util.Comparator.comparing(DeliveryProof::getUploadedAt,
                        java.util.Comparator.nullsFirst(java.util.Comparator.naturalOrder())))
                .orElseThrow(() -> new NotFoundException("proof-not-found", "No proof photo",
                        "This delivery has no proof photo."));
        String key = proof.getObjectKey();
        String contentType = key.endsWith(".png") ? "image/png" : key.endsWith(".webp") ? "image/webp" : "image/jpeg";
        return new ProofImage(proofStorage.read(key), contentType);
    }

    private String courierFirstName(UUID courierId) {
        return couriers.findById(courierId)
                .flatMap(courier -> authServiceClient.firstName(courier.getUserId()))
                .orElse(null);
    }

    public record ProofImage(byte[] content, String contentType) {
    }
}
