import { useEffect } from "react";
import { AuthApp } from "../auth/AuthApp";
import { PublicTrackingPage } from "../features/tracking/PublicTrackingPage";
import { resolveRoute } from "./routes";
import { pageTitle } from "./pageTitle";
import { usePath } from "./router";

/** Top of the app: the public tracking page needs no login; AuthApp handles every other path. */
export function AppRoutes() {
  const path = usePath();
  const route = resolveRoute(path, null);
  useEffect(() => {
    document.title = pageTitle(path);
  }, [path]);
  return route.kind === "tracking" ? <PublicTrackingPage initialTrackingNo={route.trackingNo} /> : <AuthApp />;
}
