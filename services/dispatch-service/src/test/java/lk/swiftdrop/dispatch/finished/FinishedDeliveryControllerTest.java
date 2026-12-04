package lk.swiftdrop.dispatch.finished;

import static org.mockito.BDDMockito.given;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

@WebMvcTest(FinishedDeliveryController.class)
class FinishedDeliveryControllerTest {

    @Autowired private MockMvc mockMvc;
    @MockitoBean private FinishedDeliveryService service;
    @MockitoBean private JwtDecoder jwtDecoder;

    @Test
    void dispatcherSeesFailedDeliveriesWithTheCouriersReason() throws Exception {
        UUID id = UUID.randomUUID();
        given(service.list(7, true)).willReturn(List.of(new FinishedDeliveryResponse(id, "SD-AAAA-0001",
                "5 Station Road, Nugegoda", "Malith", "FAILED", Instant.parse("2026-12-04T10:00:00Z"),
                "Nobody at home", false)));

        mockMvc.perform(get("/api/v1/dispatch/finished").param("failedOnly", "true").with(user("DISPATCHER")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].assignmentId").value(id.toString()))
                .andExpect(jsonPath("$[0].outcome").value("FAILED"))
                .andExpect(jsonPath("$[0].failureReason").value("Nobody at home"))
                .andExpect(jsonPath("$[0].courierName").value("Malith"));
    }

    @Test
    void daysOutsideOneToThirtyIsRejected() throws Exception {
        mockMvc.perform(get("/api/v1/dispatch/finished").param("days", "90").with(user("ADMIN")))
                .andExpect(status().isBadRequest());
        verifyNoInteractions(service);
    }

    @Test
    void courierCannotSeeOtherCouriersFinishedDeliveries() throws Exception {
        mockMvc.perform(get("/api/v1/dispatch/finished").with(user("COURIER")))
                .andExpect(status().isForbidden());
        verifyNoInteractions(service);
    }

    @Test
    void dispatcherOpensTheProofPhotoWhichIsNeverCached() throws Exception {
        UUID id = UUID.randomUUID();
        byte[] jpeg = {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, 0x01};
        given(service.proof(id)).willReturn(new FinishedDeliveryService.ProofImage(jpeg, "image/jpeg"));

        mockMvc.perform(get("/api/v1/dispatch/finished/{id}/proof", id).with(user("DISPATCHER")))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Type", "image/jpeg"))
                .andExpect(header().string("Cache-Control", "no-store"))
                .andExpect(content().bytes(jpeg));
    }

    @Test
    void customerCannotOpenAProofPhoto() throws Exception {
        mockMvc.perform(get("/api/v1/dispatch/finished/{id}/proof", UUID.randomUUID()).with(user("CUSTOMER")))
                .andExpect(status().isForbidden());
    }

    private static RequestPostProcessor user(String role) {
        return jwt().jwt(token -> token.subject(UUID.randomUUID().toString()).claim("roles", List.of(role)))
                .authorities(new SimpleGrantedAuthority("ROLE_" + role));
    }
}
