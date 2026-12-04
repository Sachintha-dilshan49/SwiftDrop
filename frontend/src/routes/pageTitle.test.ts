import { describe, expect, it } from "vitest";
import { pageTitle } from "./pageTitle";

describe("pageTitle", () => {
  it("names each page instead of always saying Sign in", () => {
    expect(pageTitle("/")).toBe("Sign in · SwiftDrop");
    expect(pageTitle("/track/SD-268W-7UF3")).toBe("Track a parcel · SwiftDrop");
    expect(pageTitle("/customer")).toBe("Customer portal · SwiftDrop");
    expect(pageTitle("/merchant/register")).toBe("Register your business · SwiftDrop");
    expect(pageTitle("/dispatch")).toBe("Dispatch portal · SwiftDrop");
    expect(pageTitle("/nowhere")).toBe("SwiftDrop");
  });
});
