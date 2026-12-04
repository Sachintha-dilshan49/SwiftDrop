package lk.swiftdrop.dispatch.finished;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.List;
import java.util.UUID;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@Validated
@RequestMapping("/api/v1/dispatch/finished")
@PreAuthorize("hasAnyRole('DISPATCHER', 'ADMIN')")
public class FinishedDeliveryController {

    private final FinishedDeliveryService service;

    public FinishedDeliveryController(FinishedDeliveryService service) {
        this.service = service;
    }

    /** Delivered and failed parcels of the last {@code days} days, newest first (at most 200). */
    @GetMapping
    public List<FinishedDeliveryResponse> list(
            @RequestParam(defaultValue = "7") @Min(1) @Max(30) int days,
            @RequestParam(defaultValue = "false") boolean failedOnly) {
        return service.list(days, failedOnly);
    }

    /** The delivery's proof photo; private, never cached by shared caches. */
    @GetMapping("/{assignmentId}/proof")
    public ResponseEntity<byte[]> proof(@PathVariable UUID assignmentId) {
        FinishedDeliveryService.ProofImage image = service.proof(assignmentId);
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(image.contentType()))
                .cacheControl(CacheControl.noStore())
                .body(image.content());
    }
}
