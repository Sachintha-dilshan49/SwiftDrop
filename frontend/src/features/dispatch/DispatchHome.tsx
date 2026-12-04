import { useState } from "react";
import { CourierWorkloadTab } from "./CourierWorkloadTab";
import { FinishedDeliveriesTab } from "./FinishedDeliveriesTab";
import { ReportsTab } from "./ReportsTab";
import { UnassignedParcelsTab } from "./UnassignedParcelsTab";
import "./Dispatch.css";

type Tab = "unassigned" | "workload" | "finished" | "reports";

const TABS: { id: Tab; label: string }[] = [
  { id: "unassigned", label: "Unassigned" },
  { id: "workload", label: "Couriers & workload" },
  { id: "finished", label: "Finished & failed" },
  { id: "reports", label: "Reports" },
];

type DispatchHomeProps = {
  /** The signed-in dispatcher's access token. */
  token: string;
};

/** The dispatcher's screens: parcels waiting for a courier, courier workload, finished and failed deliveries, reports. */
export function DispatchHome({ token }: DispatchHomeProps) {
  const [tab, setTab] = useState<Tab>("unassigned");

  return (
    <div className="dispatch">
      <div className="dispatch-tabs" role="tablist" aria-label="Dispatch">
        {TABS.map((item) => (
          <button
            key={item.id}
            type="button"
            role="tab"
            id={`dispatch-tab-${item.id}`}
            aria-selected={tab === item.id}
            aria-controls={`dispatch-panel-${item.id}`}
            className="dispatch-tab"
            onClick={() => setTab(item.id)}
          >
            {item.label}
          </button>
        ))}
      </div>

      <div role="tabpanel" id={`dispatch-panel-${tab}`} aria-labelledby={`dispatch-tab-${tab}`}>
        {tab === "unassigned" && <UnassignedParcelsTab token={token} />}
        {tab === "workload" && <CourierWorkloadTab token={token} />}
        {tab === "finished" && <FinishedDeliveriesTab token={token} />}
        {tab === "reports" && <ReportsTab token={token} />}
      </div>
    </div>
  );
}
