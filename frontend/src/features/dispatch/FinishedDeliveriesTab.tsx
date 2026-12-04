import { useEffect, useState } from "react";
import { DispatchApiError, FinishedDelivery, dispatchApi } from "../../api/dispatchApi";

const TIME = new Intl.DateTimeFormat("en-GB", {
  timeZone: "Asia/Colombo", day: "numeric", month: "short", hour: "numeric", minute: "2-digit", hour12: true,
});

/** Delivered and failed parcels: why a delivery failed, and the proof photo of a delivered one. */
export function FinishedDeliveriesTab({ token }: { token: string }) {
  const [failedOnly, setFailedOnly] = useState(true);
  const [days, setDays] = useState(7);
  const [rows, setRows] = useState<FinishedDelivery[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [photo, setPhoto] = useState<{ id: string; url: string } | null>(null);
  const [photoError, setPhotoError] = useState<string | null>(null);

  useEffect(() => {
    let current = true;
    setRows(null);
    setError(null);
    dispatchApi.getFinishedDeliveries(token, days, failedOnly)
      .then((result) => current && setRows(result))
      .catch((err: unknown) => current && setError(err instanceof Error ? err.message : "Could not load the deliveries."));
    return () => {
      current = false;
    };
  }, [token, days, failedOnly]);

  useEffect(() => () => {
    if (photo) URL.revokeObjectURL(photo.url);
  }, [photo]);

  async function openPhoto(id: string) {
    setPhotoError(null);
    try {
      const blob = await dispatchApi.getProofPhoto(id, token);
      setPhoto({ id, url: URL.createObjectURL(blob) });
    } catch (err) {
      setPhotoError(err instanceof DispatchApiError ? err.message : "Could not open the proof photo.");
    }
  }

  return (
    <section className="dispatch-card" aria-labelledby="finished-title">
      <div className="dispatch-card-heading">
        <h2 id="finished-title">{failedOnly ? "Failed deliveries" : "Finished deliveries"}</h2>
        <div className="dispatch-finished-controls">
          <label>
            <input type="checkbox" checked={failedOnly} onChange={(e) => setFailedOnly(e.target.checked)} /> Failed only
          </label>
          <label>
            Period{" "}
            <select value={days} onChange={(e) => setDays(Number(e.target.value))}>
              <option value={1}>Today</option>
              <option value={7}>Last 7 days</option>
              <option value={30}>Last 30 days</option>
            </select>
          </label>
        </div>
      </div>

      {error && <p className="alert" role="alert">{error}</p>}
      {photoError && <p className="alert" role="alert">{photoError}</p>}
      {!rows && !error && <p className="dispatch-note">Loading…</p>}
      {rows && rows.length === 0 && (
        <p className="dispatch-note">{failedOnly ? "No failed deliveries in this period." : "No finished deliveries in this period."}</p>
      )}

      {rows && rows.length > 0 && (
        <div className="dispatch-table-wrap">
          <table className="dispatch-table">
            <thead>
              <tr><th>Parcel</th><th>Courier</th><th>Outcome</th><th>When</th><th>Reason or proof</th></tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.assignmentId}>
                  <td>
                    {row.trackingNo
                      ? <a href={`/track/${encodeURIComponent(row.trackingNo)}`}><code>{row.trackingNo}</code></a>
                      : "—"}
                    {row.dropoffAddress && <div className="dispatch-note">{row.dropoffAddress}</div>}
                  </td>
                  <td>{row.courierName ?? "—"}</td>
                  <td>{row.outcome === "FAILED" ? <span className="dispatch-failed">Delivery failed</span> : "Delivered"}</td>
                  <td>{TIME.format(new Date(row.finishedAt))}</td>
                  <td>
                    {row.outcome === "FAILED" && (row.failureReason ?? <span className="dispatch-note">No reason recorded</span>)}
                    {row.proofPhoto && (
                      <button type="button" className="button button-outline" onClick={() => void openPhoto(row.assignmentId)}>
                        View proof photo
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {photo && (
        <div className="dispatch-photo" role="dialog" aria-label="Proof photo">
          <img src={photo.url} alt="Proof of delivery" />
          <button type="button" className="button button-outline" onClick={() => setPhoto(null)}>Close</button>
        </div>
      )}
    </section>
  );
}
