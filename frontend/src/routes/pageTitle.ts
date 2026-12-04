/** The browser tab title for a path, e.g. "Customer portal · SwiftDrop". */
const TITLES: ReadonlyArray<[RegExp, string]> = [
  [/^\/track(\/|$)/, "Track a parcel"],
  [/^\/forgot-password\/?$/, "Forgot password"],
  [/^\/reset-password\/?$/, "Reset password"],
  [/^\/merchant\/register\/?$/, "Register your business"],
  [/^\/merchant\/pending\/?$/, "Merchant application"],
  [/^\/customer\/?$/, "Customer portal"],
  [/^\/merchant\/?$/, "Merchant portal"],
  [/^\/courier\/?$/, "Courier portal"],
  [/^\/dispatch\/?$/, "Dispatch portal"],
  [/^\/admin\/?$/, "Admin portal"],
  [/^\/auth\/callback\/?$/, "Signing in"],
  [/^\/$/, "Sign in"],
];

export function pageTitle(path: string): string {
  const match = TITLES.find(([pattern]) => pattern.test(path));
  return match ? `${match[1]} · SwiftDrop` : "SwiftDrop";
}
