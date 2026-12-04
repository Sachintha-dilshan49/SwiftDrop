import { fireEvent, render, screen } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { dispatchApi } from "../../api/dispatchApi";
import { FinishedDeliveriesTab } from "./FinishedDeliveriesTab";

vi.mock("../../api/dispatchApi", async (importOriginal) => {
  const actual = await importOriginal<typeof import("../../api/dispatchApi")>();
  return { ...actual, dispatchApi: { getFinishedDeliveries: vi.fn(), getProofPhoto: vi.fn() } };
});

const getFinished = vi.mocked(dispatchApi.getFinishedDeliveries);
const getProof = vi.mocked(dispatchApi.getProofPhoto);

describe("FinishedDeliveriesTab", () => {
  beforeEach(() => {
    getFinished.mockReset();
    getProof.mockReset();
    URL.createObjectURL = vi.fn(() => "blob:proof");
    URL.revokeObjectURL = vi.fn();
  });

  it("lists failed deliveries with the courier's reason by default", async () => {
    getFinished.mockResolvedValue([{
      assignmentId: "a-1", trackingNo: "SD-AAAA-0001", dropoffAddress: "5 Station Road", courierName: "Malith",
      outcome: "FAILED", finishedAt: "2026-12-04T10:00:00Z", failureReason: "Gate locked", proofPhoto: false,
    }]);
    render(<FinishedDeliveriesTab token="t" />);

    expect(await screen.findByText("Gate locked")).toBeInTheDocument();
    expect(screen.getByText("Delivery failed")).toBeInTheDocument();
    expect(getFinished).toHaveBeenCalledWith("t", 7, true);
  });

  it("shows the proof photo of a delivered parcel", async () => {
    getFinished.mockResolvedValue([{
      assignmentId: "a-2", trackingNo: "SD-AAAA-0002", dropoffAddress: null, courierName: null,
      outcome: "DELIVERED", finishedAt: "2026-12-04T10:00:00Z", failureReason: null, proofPhoto: true,
    }]);
    getProof.mockResolvedValue(new Blob(["jpeg"], { type: "image/jpeg" }));
    render(<FinishedDeliveriesTab token="t" />);
    fireEvent.click(screen.getByRole("checkbox", { name: /Failed only/ }));

    fireEvent.click(await screen.findByRole("button", { name: "View proof photo" }));

    expect(await screen.findByRole("img", { name: "Proof of delivery" })).toHaveAttribute("src", "blob:proof");
    expect(getProof).toHaveBeenCalledWith("a-2", "t");
  });
});
