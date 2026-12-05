package lk.swiftdrop.ai.tools;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import lk.swiftdrop.ai.tools.client.GatewayClient;
import lk.swiftdrop.ai.tools.dto.FeeEstimate;
import lk.swiftdrop.ai.tools.dto.MerchantOrderSummary;
import lk.swiftdrop.ai.tools.dto.ParcelDetails;
import lk.swiftdrop.ai.tools.dto.ParcelSummary;
import lk.swiftdrop.ai.tools.dto.TrackingResult;
import lk.swiftdrop.common.event.ParcelStatus;
import org.springframework.ai.chat.model.ToolContext;
import org.springframework.ai.tool.annotation.Tool;
import org.springframework.ai.tool.annotation.ToolParam;
import org.springframework.stereotype.Component;
import tools.jackson.databind.JsonNode;

/**
 * Read-only tools over SwiftDrop's public API, used by the chat and exposed over MCP.
 *
 * <p>Each tool validates its arguments (the model can send anything), calls the gateway as the
 * caller and copies only the fields the model needs, so personal data in the service responses
 * (recipient name, phone, address, courier notes) never reaches the LLM.
 */
@Component
public class SwiftDropTools {

    public static final String TRACK_PARCEL = "track_parcel";
    public static final String ESTIMATE_FEE = "estimate_fee";
    public static final String MY_PARCELS = "my_parcels";
    public static final String MY_ORDERS = "my_orders";
    public static final String MY_PARCEL_DETAILS = "my_parcel_details";

    static final Pattern TRACKING_NO = Pattern.compile("^SD-[2-9A-HJ-NP-Z]{4}-[2-9A-HJ-NP-Z]{4}$");
    static final int MAX_ZONE_LENGTH = 64;
    static final List<String> SIZES = List.of("SMALL", "MEDIUM", "LARGE", "EXTRA_LARGE");
    static final List<String> SPEEDS = List.of("EXPRESS", "STANDARD", "NEXT_DAY");
    static final String DEFAULT_SPEED = "STANDARD";
    static final BigDecimal MAX_WEIGHT_KG = BigDecimal.valueOf(40);
    static final int MAX_PARCELS = 10;
    /** How many of the caller's newest parcels my_parcel_details looks through. */
    static final int OWN_PARCELS_SEARCHED = 100;
    static final String NOT_A_MERCHANT = "This account is not an approved SwiftDrop merchant, so it has no store orders.";
    static final String UNEXPECTED_RESPONSE = "SwiftDrop returned an unexpected answer. Try again later.";

    private final GatewayClient gateway;

    public SwiftDropTools(GatewayClient gateway) {
        this.gateway = gateway;
    }

    @Tool(name = TRACK_PARCEL, description = """
            Get the current status and status history of a SwiftDrop parcel by its tracking number. \
            Use it when the user asks where a parcel is or what its status means.""")
    public TrackingResult trackParcel(
            @ToolParam(description = "Tracking number in the format SD-XXXX-XXXX, e.g. SD-7K3Q-9P2M") String trackingNo,
            ToolContext toolContext) {
        String token = ToolCaller.begin(toolContext, TRACK_PARCEL);
        String normalized = trackingNo == null ? "" : trackingNo.trim().toUpperCase(Locale.ROOT);
        if (!TRACKING_NO.matcher(normalized).matches()) {
            throw new ToolFailureException("A tracking number looks like SD-7K3Q-9P2M. Ask the user to check it.");
        }
        JsonNode body = gateway.get(uri -> uri.path("/api/v1/track/{trackingNo}").build(normalized), token);

        List<TrackingResult.HistoryEntry> history = new ArrayList<>();
        String lastUpdatedAt = text(body, "createdAt");
        for (JsonNode entry : body.path("history").values()) {
            history.add(new TrackingResult.HistoryEntry(FriendlyText.statusLabel(text(entry, "status")),
                    FriendlyText.time(text(entry, "occurredAt"))));
            // parcel-service returns history oldest first and has no separate last-updated field
            lastUpdatedAt = text(entry, "occurredAt");
        }
        String status = text(body, "status");
        return new TrackingResult(normalized, FriendlyText.statusLabel(status), FriendlyText.statusMeaning(status),
                FriendlyText.time(lastUpdatedAt), history);
    }

    @Tool(name = ESTIMATE_FEE, description = """
            Estimate the delivery fee in LKR for a parcel between two SwiftDrop zones. \
            Ask the user for a missing zone, weight or size instead of guessing. \
            The result shows the delivery speed used. The booking step gives the final fee.""")
    public FeeEstimate estimateFee(
            @ToolParam(description = "Pickup zone or area, e.g. Colombo South or Nugegoda") String pickupZone,
            @ToolParam(description = "Drop-off zone or area, e.g. Kandy") String dropoffZone,
            @ToolParam(description = "Parcel weight in kilograms, greater than 0 and at most 40") BigDecimal weightKg,
            @ToolParam(description = "Parcel size: SMALL, MEDIUM, LARGE or EXTRA_LARGE") String size,
            @ToolParam(required = false, description = "Delivery speed: EXPRESS, STANDARD or NEXT_DAY (default STANDARD)")
            String speed,
            ToolContext toolContext) {
        String token = ToolCaller.begin(toolContext, ESTIMATE_FEE);
        String pickup = zoneInput(pickupZone, "pickup");
        String dropoff = zoneInput(dropoffZone, "drop-off");
        // pricing-service accepts at most 2 decimals
        BigDecimal weight = weightKg == null || weightKg.scale() <= 2 ? weightKg : weightKg.setScale(2, RoundingMode.HALF_UP);
        if (weight == null || weight.signum() <= 0 || weight.compareTo(MAX_WEIGHT_KG) > 0) {
            throw new ToolFailureException("The weight must be more than 0 kg and at most 40 kg.");
        }
        String normalizedSize = enumInput(size);
        if (!SIZES.contains(normalizedSize)) {
            throw new ToolFailureException("The size must be SMALL, MEDIUM, LARGE or EXTRA_LARGE.");
        }
        String normalizedSpeed = speed == null || speed.isBlank() ? DEFAULT_SPEED : enumInput(speed);
        if (!SPEEDS.contains(normalizedSpeed)) {
            throw new ToolFailureException("The delivery speed must be EXPRESS, STANDARD or NEXT_DAY.");
        }

        JsonNode zones = gateway.get(uri -> uri.path("/api/v1/pricing/zones").build(), token);
        Zone from = findZone(zones, pickup);
        Zone to = findZone(zones, dropoff);
        JsonNode body = gateway.get(uri -> uri.path("/api/v1/pricing/estimate")
                .queryParam("pickupZone", from.code())
                .queryParam("dropoffZone", to.code())
                .queryParam("weightKg", weight.toPlainString())
                .queryParam("size", normalizedSize)
                .queryParam("speed", normalizedSpeed)
                .build(), token);
        JsonNode total = body.path("total");
        if (!total.isNumber()) {
            throw new ToolFailureException(UNEXPECTED_RESPONSE);
        }
        String currency = body.path("currency").asString("LKR");
        return new FeeEstimate(from.name(), to.name(), weight, FriendlyText.words(normalizedSize),
                FriendlyText.words(normalizedSpeed), total.asDecimal(),
                currency);
    }

    @Tool(name = MY_PARCELS, description = """
            List the parcels the signed-in user booked as a customer, most recent first: tracking number, status, \
            booking date, last update, size, weight and fee. Use it for "my latest parcel", "my recent parcels" or \
            "my failed delivery" (with status FAILED). For a merchant's store orders use my_orders instead.""")
    public List<ParcelSummary> myParcels(
            @ToolParam(required = false, description = "Only parcels with this status") ParcelStatus status,
            @ToolParam(required = false, description = "How many parcels to return, 1 to 10 (default 5)") Integer limit,
            ToolContext toolContext) {
        String token = ToolCaller.beginSignedIn(toolContext, MY_PARCELS);
        int size = limit == null ? 5 : Math.clamp(limit, 1, MAX_PARCELS);
        JsonNode body = gateway.get(uri -> {
            uri.path("/api/v1/parcels").queryParam("size", size);
            if (status != null) {
                uri.queryParam("status", status.name());
            }
            return uri.build();
        }, token);

        JsonNode items = body.isArray() ? body : body.path("content");
        List<ParcelSummary> parcels = new ArrayList<>();
        for (JsonNode item : items.values()) {
            if (parcels.size() == size) {
                break;
            }
            parcels.add(new ParcelSummary(text(item, "trackingNo"), FriendlyText.statusLabel(text(item, "status")),
                    FriendlyText.time(text(item, "createdAt")), FriendlyText.time(text(item, "updatedAt")),
                    FriendlyText.words(text(item, "size")), decimal(item.path("weightKg")),
                    money(item.path("feeAmount")), item.path("feeCurrency").asString("LKR")));
        }
        return parcels;
    }

    @Tool(name = MY_PARCEL_DETAILS, description = """
            Full details of one of the signed-in user's own parcels by tracking number: status and what it means, \
            the courier's reason if the delivery failed, size, weight, fee and every status change with its time. \
            Use it when the user asks about one of their parcels in detail, e.g. why their latest delivery failed. \
            Get the tracking number from my_parcels first if the user did not give one.""")
    public ParcelDetails myParcelDetails(
            @ToolParam(description = "Tracking number in the format SD-XXXX-XXXX") String trackingNo,
            ToolContext toolContext) {
        String token = ToolCaller.beginSignedIn(toolContext, MY_PARCEL_DETAILS);
        String normalized = trackingNo == null ? "" : trackingNo.trim().toUpperCase(Locale.ROOT);
        if (!TRACKING_NO.matcher(normalized).matches()) {
            throw new ToolFailureException("A tracking number looks like SD-7K3Q-9P2M. Ask the user to check it.");
        }
        // parcel-service lists only the caller's own parcels, so finding it here is also the ownership check
        JsonNode list = gateway.get(uri -> uri.path("/api/v1/parcels").queryParam("size", OWN_PARCELS_SEARCHED).build(),
                token);
        String id = null;
        for (JsonNode item : (list.isArray() ? list : list.path("content")).values()) {
            if (normalized.equals(text(item, "trackingNo"))) {
                id = text(item, "id");
                break;
            }
        }
        if (id == null) {
            throw new ToolFailureException("That parcel is not one of this user's recent parcels. For any parcel, "
                    + "track_parcel shows its status.");
        }
        String parcelId = id;
        JsonNode body = gateway.get(uri -> uri.path("/api/v1/parcels/{id}").build(parcelId), token);

        List<TrackingResult.HistoryEntry> history = new ArrayList<>();
        for (JsonNode entry : body.path("history").values()) {
            history.add(new TrackingResult.HistoryEntry(FriendlyText.statusLabel(text(entry, "status")),
                    FriendlyText.time(text(entry, "createdAt", "occurredAt"))));
        }
        String status = text(body, "status");
        return new ParcelDetails(normalized, FriendlyText.statusLabel(status), FriendlyText.statusMeaning(status),
                text(body, "failureReason"), FriendlyText.time(text(body, "createdAt")),
                FriendlyText.time(text(body, "updatedAt")), FriendlyText.words(text(body, "size")),
                decimal(body.path("weightKg")), money(body.path("feeAmount")), body.path("feeCurrency").asString("LKR"),
                history);
    }

    private static BigDecimal decimal(JsonNode node) {
        return node.isNumber() ? node.asDecimal() : null;
    }

    private static BigDecimal money(JsonNode node) {
        return node.isNumber() ? node.asDecimal().setScale(2, RoundingMode.HALF_UP) : null;
    }

    @Tool(name = MY_ORDERS, description = """
            List the signed-in merchant's most recent store orders (created through the Merchant API), most recent \
            first: tracking number, status and its meaning, the courier's reason if the delivery failed, fee, \
            creation date and last update. Use it when a merchant asks about "my latest parcel", "my orders" or \
            "a failed delivery". For an order's full status history call track_parcel with its tracking number. \
            Only approved merchants have orders.""")
    public List<MerchantOrderSummary> myOrders(
            @ToolParam(required = false, description = "How many orders to return, 1 to 10 (default 5)") Integer limit,
            ToolContext toolContext) {
        String token = ToolCaller.beginSignedIn(toolContext, MY_ORDERS);
        int size = limit == null ? 5 : Math.clamp(limit, 1, MAX_PARCELS);
        JsonNode body;
        try {
            body = gateway.get(uri -> uri.path("/api/v1/merchants/me/orders").queryParam("size", size).build(), token);
        } catch (ToolFailureException ex) {
            if (GatewayClient.NOT_FOUND.equals(ex.getMessage()) || GatewayClient.NO_ACCESS.equals(ex.getMessage())) {
                throw new ToolFailureException(NOT_A_MERCHANT);
            }
            throw ex;
        }
        JsonNode items = body.isArray() ? body : body.path("content");
        List<MerchantOrderSummary> orders = new ArrayList<>();
        for (JsonNode item : items.values()) {
            if (orders.size() == size) {
                break;
            }
            JsonNode fee = item.path("feeAmount");
            String status = text(item, "status");
            orders.add(new MerchantOrderSummary(text(item, "trackingNo"),
                    FriendlyText.statusLabel(status),
                    FriendlyText.statusMeaning(status),
                    text(item, "failureReason"),
                    money(fee),
                    item.path("feeCurrency").asString("LKR"),
                    FriendlyText.time(text(item, "createdAt")),
                    FriendlyText.time(text(item, "updatedAt"))));
        }
        return orders;
    }

    private static String zoneInput(String value, String which) {
        String trimmed = value == null ? "" : value.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_ZONE_LENGTH) {
            throw new ToolFailureException("Ask the user for the " + which + " zone, e.g. Colombo South.");
        }
        return trimmed;
    }

    private static String enumInput(String value) {
        return value == null ? "" : value.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
    }

    /** Matches what the user said against zone codes and names first, then the districts inside each zone. */
    private static Zone findZone(JsonNode zones, String input) {
        String wanted = comparable(input);
        List<String> names = new ArrayList<>();
        for (JsonNode zone : zones.values()) {
            names.add(zone.path("name").asString(""));
            if (wanted.equals(comparable(zone.path("code").asString("")))
                    || wanted.equals(comparable(zone.path("name").asString("")))) {
                return new Zone(zone.path("code").asString(), zone.path("name").asString());
            }
        }
        for (JsonNode zone : zones.values()) {
            for (JsonNode district : zone.path("districts").values()) {
                if (wanted.equals(comparable(district.asString("")))) {
                    return new Zone(zone.path("code").asString(), zone.path("name").asString());
                }
            }
        }
        throw new ToolFailureException("SwiftDrop has no zone called " + input + ". The zones are: "
                + String.join(", ", names) + ".");
    }

    /** Ignores case, punctuation and leading zeros, so "colombo 4" matches "Colombo 04". */
    private static String comparable(String value) {
        return value.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", " ").trim().replaceAll("\\b0+(\\d)", "$1");
    }

    private record Zone(String code, String name) {
    }

    /** First non-empty text value among {@code names}, or {@code null}. */
    private static String text(JsonNode node, String... names) {
        for (String name : names) {
            JsonNode value = node.path(name);
            if (value.isValueNode() && !value.isNull()) {
                return value.asString();
            }
        }
        return null;
    }
}
