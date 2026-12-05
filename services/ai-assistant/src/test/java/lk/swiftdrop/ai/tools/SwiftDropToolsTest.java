package lk.swiftdrop.ai.tools;

import static com.github.tomakehurst.wiremock.client.WireMock.absent;
import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalTo;
import static com.github.tomakehurst.wiremock.client.WireMock.get;
import static com.github.tomakehurst.wiremock.client.WireMock.getRequestedFor;
import static com.github.tomakehurst.wiremock.client.WireMock.okJson;
import static com.github.tomakehurst.wiremock.client.WireMock.urlPathEqualTo;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.wireMockConfig;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.catchThrowable;

import com.github.tomakehurst.wiremock.WireMockServer;
import io.modelcontextprotocol.common.McpTransportContext;
import java.math.BigDecimal;
import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lk.swiftdrop.ai.config.GatewayClientConfig;
import lk.swiftdrop.ai.tools.client.GatewayClient;
import lk.swiftdrop.ai.tools.client.GatewayProperties;
import lk.swiftdrop.ai.tools.dto.FeeEstimate;
import lk.swiftdrop.ai.tools.dto.MerchantOrderSummary;
import lk.swiftdrop.ai.tools.dto.ParcelDetails;
import lk.swiftdrop.ai.tools.dto.ParcelSummary;
import lk.swiftdrop.ai.tools.dto.TrackingResult;
import lk.swiftdrop.common.event.ParcelStatus;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.ai.chat.model.ToolContext;
import org.springframework.ai.support.ToolCallbacks;
import org.springframework.ai.tool.ToolCallback;
import org.springframework.ai.tool.execution.DefaultToolExecutionExceptionProcessor;
import org.springframework.ai.tool.execution.ToolExecutionException;
import org.springframework.ai.tool.execution.ToolExecutionExceptionProcessor;
import org.springframework.web.client.RestClient;

class SwiftDropToolsTest {

    private static final String TOKEN = "user-jwt";
    // Same fields as pricing-service's PricingQuoteResponse
    private static final String QUOTE = """
            {"routeType":"INTER_CITY","baseFee":650.00,"weightFee":40.00,"sizeFee":500.00,"expressFee":60.00,
             "discount":0.00,"total":1250.00,"currency":"LKR"}""";

    private static WireMockServer gateway;
    private SwiftDropTools tools;

    @BeforeAll
    static void startGateway() {
        gateway = new WireMockServer(wireMockConfig().dynamicPort());
        gateway.start();
    }

    @AfterAll
    static void stopGateway() {
        gateway.stop();
    }

    @BeforeEach
    void setUp() {
        gateway.resetAll();
        GatewayProperties properties = new GatewayProperties(gateway.baseUrl(), Duration.ofSeconds(2),
                Duration.ofMillis(500));
        RestClient restClient = new GatewayClientConfig().gatewayRestClient(properties);
        tools = new SwiftDropTools(new GatewayClient(restClient));
    }

    @Test
    void trackParcelForwardsTokenAndDropsPersonalData() {
        // Same fields as parcel-service's PublicTrackingResponse, plus personal data that must never pass through
        gateway.stubFor(get("/api/v1/track/SD-7K3Q-9P2M").willReturn(okJson("""
                {"trackingNo":"SD-7K3Q-9P2M","status":"OUT_FOR_DELIVERY","size":"SMALL","weightKg":1.20,
                 "createdAt":"2026-10-31T08:00:00Z",
                 "recipientName":"Nimal Perera","recipientPhone":"0771234567","dropoffAddress":"12 Galle Rd",
                 "history":[{"status":"CREATED","occurredAt":"2026-10-31T08:00:00Z","note":"call 0771234567"},
                            {"status":"OUT_FOR_DELIVERY","occurredAt":"2026-11-01T09:15:00Z"}]}""")));

        TrackingResult result = tools.trackParcel(" sd-7k3q-9p2m ", chatContext(new ToolCallTracker()));

        // Customer words and Sri Lanka time (UTC+5:30), never the raw codes or ISO timestamps
        assertThat(result.status()).isEqualTo("Out for delivery");
        assertThat(result.statusMeaning()).contains("courier is bringing the parcel");
        assertThat(result.history()).extracting(TrackingResult.HistoryEntry::status)
                .containsExactly("Booked", "Out for delivery");
        assertThat(result.history()).extracting(TrackingResult.HistoryEntry::time)
                .containsExactly("31 Oct 2026, 1:30 pm", "1 Nov 2026, 2:45 pm");
        assertThat(result.lastUpdated()).isEqualTo("1 Nov 2026, 2:45 pm");
        assertThat(result.toString()).doesNotContain("OUT_FOR_DELIVERY", "2026-11-01T");
        assertThat(result.toString()).doesNotContain("Nimal", "0771234567", "Galle");
        gateway.verify(getRequestedFor(urlPathEqualTo("/api/v1/track/SD-7K3Q-9P2M"))
                .withHeader("Authorization", equalTo("Bearer " + TOKEN)));
    }

    @Test
    void trackParcelWithoutHistoryUsesCreationTime() {
        gateway.stubFor(get("/api/v1/track/SD-AAAA-BBBB").willReturn(okJson("""
                {"trackingNo":"SD-AAAA-BBBB","status":"CREATED","createdAt":"2026-11-01T08:00:00Z","history":[]}""")));

        assertThat(tools.trackParcel("SD-AAAA-BBBB", chatContext(new ToolCallTracker())).lastUpdated())
                .isEqualTo("1 Nov 2026, 1:30 pm");
    }

    @Test
    void trackParcelWorksWithoutToken() {
        gateway.stubFor(get("/api/v1/track/SD-AAAA-BBBB")
                .willReturn(okJson("{\"trackingNo\":\"SD-AAAA-BBBB\",\"status\":\"CREATED\",\"history\":[]}")));

        TrackingResult result = tools.trackParcel("SD-AAAA-BBBB", new ToolContext(Map.of()));

        assertThat(result.status()).isEqualTo("Booked");
        assertThat(result.lastUpdated()).isNull();
        gateway.verify(getRequestedFor(urlPathEqualTo("/api/v1/track/SD-AAAA-BBBB"))
                .withHeader("Authorization", absent()));
    }

    @Test
    void trackParcelRejectsMalformedTrackingNumberWithoutCallingGateway() {
        assertThatThrownBy(() -> tools.trackParcel("12345", chatContext(new ToolCallTracker())))
                .isInstanceOf(ToolFailureException.class)
                .hasMessageContaining("SD-7K3Q-9P2M");
        assertThat(gateway.getAllServeEvents()).isEmpty();
    }

    @Test
    void unknownParcelBecomesShortMessage() {
        gateway.stubFor(get("/api/v1/track/SD-AAAA-BBBB")
                .willReturn(aResponse().withStatus(404).withBody("{\"detail\":\"internal detail\"}")));

        assertThatThrownBy(() -> tools.trackParcel("SD-AAAA-BBBB", chatContext(new ToolCallTracker())))
                .isInstanceOf(ToolFailureException.class)
                .hasMessage("Nothing was found for that request.");
    }

    @Test
    void slowGatewayBecomesUnavailableMessage() {
        gateway.stubFor(get("/api/v1/track/SD-AAAA-BBBB")
                .willReturn(okJson("{}").withFixedDelay(2_000)));

        assertThatThrownBy(() -> tools.trackParcel("SD-AAAA-BBBB", chatContext(new ToolCallTracker())))
                .isInstanceOf(ToolFailureException.class)
                .hasMessageContaining("not available");
    }

    @Test
    void estimateFeeSendsZoneCodesAndReadsTotal() {
        stubZones();
        gateway.stubFor(get(urlPathEqualTo("/api/v1/pricing/estimate"))
                .withQueryParam("pickupZone", equalTo("COLOMBO_SOUTH"))
                .withQueryParam("dropoffZone", equalTo("KANDY"))
                .withQueryParam("weightKg", equalTo("2.0"))
                .withQueryParam("size", equalTo("EXTRA_LARGE"))
                .withQueryParam("speed", equalTo("EXPRESS"))
                .willReturn(okJson(QUOTE)));

        FeeEstimate estimate = tools.estimateFee("Colombo South", "kandy", new BigDecimal("2.0"), "extra large",
                "express", chatContext(new ToolCallTracker()));

        assertThat(estimate.amount()).isEqualByComparingTo("1250.00");
        assertThat(estimate.currency()).isEqualTo("LKR");
        assertThat(estimate.size()).isEqualTo("Extra large");
        assertThat(estimate.speed()).isEqualTo("Express");
        assertThat(estimate.pickupZone()).isEqualTo("Colombo South");
        assertThat(estimate.dropoffZone()).isEqualTo("Kandy");
    }

    @Test
    void estimateFeeDefaultsToStandardSpeed() {
        stubZones();
        gateway.stubFor(get(urlPathEqualTo("/api/v1/pricing/estimate"))
                .withQueryParam("speed", equalTo("STANDARD"))
                .willReturn(okJson(QUOTE)));

        assertThat(tools.estimateFee("COLOMBO_SOUTH", "KANDY", BigDecimal.ONE, "SMALL", null,
                chatContext(new ToolCallTracker())).speed()).isEqualTo("Standard");
    }

    @Test
    void estimateFeeFindsZoneFromDistrictOrNameWithSymbol() {
        stubZones();
        gateway.stubFor(get(urlPathEqualTo("/api/v1/pricing/estimate"))
                .withQueryParam("pickupZone", equalTo("NUGEGODA_MAHARAGAMA"))
                .withQueryParam("dropoffZone", equalTo("COLOMBO_SOUTH"))
                .willReturn(okJson(QUOTE)));

        assertThat(tools.estimateFee("Maharagama", "Colombo 4", BigDecimal.ONE, "SMALL", null,
                chatContext(new ToolCallTracker())).pickupZone()).isEqualTo("Nugegoda & Maharagama");
        assertThat(tools.estimateFee("Nugegoda & Maharagama", "colombo 04", BigDecimal.ONE, "SMALL", null,
                chatContext(new ToolCallTracker())).dropoffZone()).isEqualTo("Colombo South");
    }

    @Test
    void estimateFeeUnknownZoneListsTheRealZones() {
        stubZones();

        assertThatThrownBy(() -> tools.estimateFee("Jaffna", "Kandy", BigDecimal.ONE, "SMALL", null,
                chatContext(new ToolCallTracker())))
                .isInstanceOf(ToolFailureException.class)
                .hasMessageContaining("Jaffna")
                .hasMessageContaining("Colombo South, Kandy");
        gateway.verify(0, getRequestedFor(urlPathEqualTo("/api/v1/pricing/estimate")));
    }

    @Test
    void estimateFeeRoundsWeightToTwoDecimals() {
        stubZones();
        gateway.stubFor(get(urlPathEqualTo("/api/v1/pricing/estimate"))
                .withQueryParam("weightKg", equalTo("1.24"))
                .willReturn(okJson(QUOTE)));

        assertThat(tools.estimateFee("Kandy", "Kandy", new BigDecimal("1.2371"), "SMALL", null,
                chatContext(new ToolCallTracker())).weightKg()).isEqualByComparingTo("1.24");
    }

    @Test
    void estimateFeeRejectsInvalidArguments() {
        ToolContext context = chatContext(new ToolCallTracker(10));

        assertThatThrownBy(() -> tools.estimateFee("Colombo", "Kandy", new BigDecimal("41"), "SMALL", null, context))
                .hasMessageContaining("at most 40 kg");
        assertThatThrownBy(() -> tools.estimateFee("Colombo", "Kandy", BigDecimal.ZERO, "SMALL", null, context))
                .hasMessageContaining("more than 0 kg");
        assertThatThrownBy(() -> tools.estimateFee("Colombo", "Kandy", BigDecimal.ONE, "HUGE", null, context))
                .hasMessageContaining("SMALL, MEDIUM");
        assertThatThrownBy(() -> tools.estimateFee("Colombo", "Kandy", BigDecimal.ONE, "SMALL", "TOMORROW", context))
                .hasMessageContaining("EXPRESS, STANDARD");
        assertThatThrownBy(() -> tools.estimateFee(" ", "Kandy", BigDecimal.ONE, "SMALL", null, context))
                .hasMessageContaining("pickup zone");
        assertThat(gateway.getAllServeEvents()).isEmpty();
    }

    @Test
    void estimateFeeRejectsUnexpectedResponse() {
        stubZones();
        gateway.stubFor(get(urlPathEqualTo("/api/v1/pricing/estimate")).willReturn(okJson("{\"fee\":\"?\"}")));

        assertThatThrownBy(() -> tools.estimateFee("Kandy", "Kandy", BigDecimal.ONE, "SMALL", null,
                chatContext(new ToolCallTracker())))
                .hasMessage(SwiftDropTools.UNEXPECTED_RESPONSE);
    }

    @Test
    void myParcelsReadsPageAndDropsPersonalData() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels"))
                .withQueryParam("size", equalTo("2"))
                .withQueryParam("status", equalTo("IN_TRANSIT"))
                .willReturn(okJson("""
                        {"content":[
                          {"trackingNo":"SD-AAAA-0001","status":"IN_TRANSIT","createdAt":"2026-10-30T10:00:00Z",
                           "recipientPhone":"0771234567"},
                          {"trackingNo":"SD-AAAA-0002","status":"IN_TRANSIT","createdAt":"2026-10-31T10:00:00Z"},
                          {"trackingNo":"SD-AAAA-0003","status":"IN_TRANSIT","createdAt":"2026-11-01T10:00:00Z"}]}""")));

        List<ParcelSummary> parcels = tools.myParcels(ParcelStatus.IN_TRANSIT, 2, chatContext(new ToolCallTracker()));

        assertThat(parcels).extracting(ParcelSummary::trackingNo).containsExactly("SD-AAAA-0001", "SD-AAAA-0002");
        assertThat(parcels.getFirst().trackingNo()).isEqualTo("SD-AAAA-0001");
        assertThat(parcels.getFirst().status()).isEqualTo("In transit");
        assertThat(parcels.getFirst().bookedOn()).isEqualTo("30 Oct 2026, 3:30 pm");
        assertThat(parcels.toString()).doesNotContain("0771234567");
    }

    @Test
    void myParcelsAcceptsPlainArrayAndClampsLimit() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).withQueryParam("size", equalTo("10"))
                .willReturn(okJson("[{\"trackingNo\":\"SD-AAAA-0001\",\"status\":\"CREATED\"}]")));

        assertThat(tools.myParcels(null, 50, chatContext(new ToolCallTracker()))).hasSize(1);
    }

    @Test
    void myParcelsIncludesFeeSizeAndLastUpdateButNoPersonalData() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).willReturn(okJson("""
                {"content":[{"id":"p-1","trackingNo":"SD-AAAA-0001","status":"FAILED","size":"SMALL","weightKg":1.4,
                  "feeAmount":480,"feeCurrency":"LKR","recipientName":"Methmi Karunaratne","recipientPhone":"0771234567",
                  "dropoffAddress":"49 Hotel Road","createdAt":"2026-12-02T07:40:00Z","updatedAt":"2026-12-03T10:00:00Z"}]}""")));

        ParcelSummary parcel = tools.myParcels(ParcelStatus.FAILED, 1, chatContext(new ToolCallTracker())).getFirst();

        assertThat(parcel).isEqualTo(new ParcelSummary("SD-AAAA-0001", "Delivery failed", "2 Dec 2026, 1:10 pm",
                "3 Dec 2026, 3:30 pm", "Small", new java.math.BigDecimal("1.4"), new java.math.BigDecimal("480.00"), "LKR"));
        assertThat(parcel.toString()).doesNotContain("Methmi").doesNotContain("0771234567").doesNotContain("Hotel Road");
        gateway.verify(getRequestedFor(urlPathEqualTo("/api/v1/parcels")).withQueryParam("status", equalTo("FAILED")));
    }

    @Test
    void myParcelDetailsGivesTheFailureReasonAndHistoryOfTheUsersOwnParcel() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).withQueryParam("size", equalTo("100")).willReturn(okJson("""
                {"content":[{"id":"p-9","trackingNo":"SD-AAAA-2229","status":"FAILED"}]}""")));
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels/p-9")).willReturn(okJson("""
                {"id":"p-9","trackingNo":"SD-AAAA-2229","status":"FAILED","failureReason":"Nobody at home",
                 "size":"MEDIUM","weightKg":3,"feeAmount":650,"feeCurrency":"LKR",
                 "recipientName":"Nimal Perera","recipientPhone":"0771234567","dropoffAddress":"5 Station Road",
                 "createdAt":"2026-12-02T04:00:00Z","updatedAt":"2026-12-02T12:00:00Z",
                 "history":[{"status":"CREATED","note":"Delivery booking created","createdAt":"2026-12-02T04:00:00Z"},
                            {"status":"FAILED","note":"Gate locked, called Nimal","createdAt":"2026-12-02T12:00:00Z"}]}""")));

        ParcelDetails details = tools.myParcelDetails(" sd-aaaa-2229 ", chatContext(new ToolCallTracker()));

        assertThat(details.status()).isEqualTo("Delivery failed");
        assertThat(details.failureReason()).isEqualTo("Nobody at home");
        assertThat(details.fee()).isEqualByComparingTo("650.00");
        assertThat(details.history()).extracting(TrackingResult.HistoryEntry::status).containsExactly("Booked", "Delivery failed");
        assertThat(details.toString()).doesNotContain("Nimal").doesNotContain("0771234567").doesNotContain("Station")
                .doesNotContain("Gate locked");
        gateway.verify(getRequestedFor(urlPathEqualTo("/api/v1/parcels/p-9")).withHeader("Authorization", equalTo("Bearer " + TOKEN)));
    }

    @Test
    void myParcelDetailsOfSomeoneElsesParcelIsRefusedWithoutLookingItUp() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).willReturn(okJson("{\"content\":[]}")));

        assertThatThrownBy(() -> tools.myParcelDetails("SD-BBBB-2222", chatContext(new ToolCallTracker())))
                .hasMessageContaining("not one of this user's recent parcels");
        gateway.verify(0, getRequestedFor(urlPathEqualTo("/api/v1/parcels/SD-BBBB-2222")));
    }

    @Test
    void myOrdersListsMerchantOrdersWithoutRecipientDetails() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/merchants/me/orders")).withQueryParam("size", equalTo("2"))
                .withHeader("Authorization", equalTo("Bearer " + TOKEN))
                .willReturn(okJson("""
                        {"content":[{"trackingNo":"SD-MMMM-0001","status":"OUT_FOR_DELIVERY","feeAmount":650.00,
                          "feeCurrency":"LKR","recipientName":"Nimal Perera","recipientPhone":"0771234567",
                          "dropoffAddress":"5 Station Road","createdAt":"2026-11-14T06:21:00Z"},
                         {"trackingNo":"SD-MMMM-2222","status":"FAILED","feeAmount":400,"feeCurrency":"LKR",
                          "failureReason":"Shop closed","createdAt":"2026-11-13T06:21:00Z",
                          "updatedAt":"2026-11-13T12:00:00Z"}]}""")));

        List<MerchantOrderSummary> orders = tools.myOrders(2, chatContext(new ToolCallTracker()));

        assertThat(orders.getFirst()).isEqualTo(new MerchantOrderSummary("SD-MMMM-0001", "Out for delivery",
                "A courier is bringing the parcel to the recipient today.", null,
                new java.math.BigDecimal("650.00"), "LKR", "14 Nov 2026, 11:51 am", null));
        assertThat(orders.get(1).failureReason()).isEqualTo("Shop closed");
        assertThat(orders.get(1).status()).isEqualTo("Delivery failed");
        assertThat(orders.toString()).doesNotContain("Nimal").doesNotContain("0771234567").doesNotContain("Station");
    }

    @Test
    void myOrdersForAccountThatIsNotAMerchantSaysSo() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/merchants/me/orders"))
                .willReturn(com.github.tomakehurst.wiremock.client.WireMock.aResponse().withStatus(404)));

        assertThatThrownBy(() -> tools.myOrders(null, chatContext(new ToolCallTracker())))
                .hasMessage(SwiftDropTools.NOT_A_MERCHANT);
    }

    @Test
    void myParcelsNeedsSignedInUser() {
        assertThatThrownBy(() -> tools.myParcels(null, null, new ToolContext(Map.of())))
                .hasMessage(ToolCaller.NOT_SIGNED_IN);
    }

    @Test
    void myParcelsAsCallerWithoutAccessGetsShortMessage() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).willReturn(aResponse().withStatus(403)));

        assertThatThrownBy(() -> tools.myParcels(null, null, chatContext(new ToolCallTracker())))
                .hasMessage("The user does not have access to that information.");
    }

    @Test
    void mcpCallUsesAuthorizationHeaderFromTransportContext() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).willReturn(okJson("[]")));
        McpTransportContext transport = McpTransportContext.create(
                Map.of(ToolContextKeys.MCP_AUTHORIZATION, "Bearer mcp-jwt"));

        tools.myParcels(null, null, new ToolContext(Map.of(ToolContextKeys.MCP_EXCHANGE, transport)));

        gateway.verify(getRequestedFor(urlPathEqualTo("/api/v1/parcels"))
                .withHeader("Authorization", equalTo("Bearer mcp-jwt")));
    }

    @Test
    void sixthToolCallInOneRequestIsRefused() {
        gateway.stubFor(get(urlPathEqualTo("/api/v1/parcels")).willReturn(okJson("[]")));
        ToolCallTracker tracker = new ToolCallTracker();
        ToolContext context = chatContext(tracker);
        for (int i = 0; i < ToolCallTracker.DEFAULT_MAX_CALLS; i++) {
            tools.myParcels(null, null, context);
        }

        assertThatThrownBy(() -> tools.myParcels(null, null, context))
                .hasMessage(ToolCallTracker.LIMIT_REACHED);
        assertThat(tracker.toolsUsed()).containsExactly(SwiftDropTools.MY_PARCELS);
    }

    @Test
    void toolFailureIsReturnedToTheModelAsText() {
        ToolCallback callback = callback(SwiftDropTools.TRACK_PARCEL);
        ToolExecutionExceptionProcessor processor = DefaultToolExecutionExceptionProcessor.builder().build();

        Throwable thrown = catchThrowable(
                () -> callback.call("{\"trackingNo\":\"bad\"}", chatContext(new ToolCallTracker())));

        assertThat(thrown).isInstanceOf(ToolExecutionException.class);
        assertThat(processor.process((ToolExecutionException) thrown))
                .contains("SD-7K3Q-9P2M").doesNotContain("Exception");
    }

    @Test
    void toolDefinitionsDescribeArgumentsForTheModel() {
        assertThat(callback(SwiftDropTools.ESTIMATE_FEE).getToolDefinition().inputSchema())
                .contains("pickupZone", "dropoffZone", "weightKg", "size", "speed")
                .doesNotContain("toolContext");
        assertThat(callback(SwiftDropTools.MY_PARCELS).getToolDefinition().inputSchema())
                .contains("OUT_FOR_DELIVERY");
    }

    private static void stubZones() {
        gateway.stubFor(get("/api/v1/pricing/zones").willReturn(okJson("""
                [{"code":"COLOMBO_SOUTH","name":"Colombo South","group":"COLOMBO",
                  "districts":["Colombo 04","Colombo 05","Colombo 06"]},
                 {"code":"KANDY","name":"Kandy","group":"INTER_CITY","districts":[]},
                 {"code":"NUGEGODA_MAHARAGAMA","name":"Nugegoda & Maharagama","group":"SUBURBS",
                  "districts":["Nugegoda","Maharagama"]}]""")));
    }

    private ToolCallback callback(String name) {
        for (ToolCallback callback : ToolCallbacks.from(tools)) {
            if (callback.getToolDefinition().name().equals(name)) {
                return callback;
            }
        }
        throw new AssertionError("No tool " + name);
    }

    private static ToolContext chatContext(ToolCallTracker tracker) {
        Map<String, Object> context = new HashMap<>();
        context.put(ToolContextKeys.BEARER_TOKEN, TOKEN);
        context.put(ToolContextKeys.TRACKER, tracker);
        return new ToolContext(context);
    }
}
