import { render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, describe, expect, it, vi } from "vitest";
import { AdminUsersPage } from "./AdminUsersPage";

const NIMAL = { id: "u-1", fullName: "Nimal Perera", email: "nimal@example.test", roles: ["CUSTOMER"], accountStatus: "ACTIVE" };

function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

afterEach(() => vi.unstubAllGlobals());

describe("AdminUsersPage", () => {
  it("makes a customer a courier", async () => {
    const fetchMock = vi.fn((_url: string, init?: RequestInit) =>
      Promise.resolve(init?.method === "PATCH"
        ? json(200, { ...NIMAL, roles: ["COURIER", "CUSTOMER"] })
        : json(200, { content: [NIMAL], page: { totalPages: 1, totalElements: 1 } })));
    vi.stubGlobal("fetch", fetchMock);
    render(<AdminUsersPage adminToken="admin-token" />);

    await userEvent.click(await screen.findByRole("button", { name: "Edit Nimal Perera" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "Courier" }));
    await userEvent.click(screen.getByRole("button", { name: "Save" }));

    expect(await screen.findByRole("status")).toHaveTextContent("Nimal Perera is now Courier, Customer (active).");
    const patch = fetchMock.mock.calls.find(([, init]) => init?.method === "PATCH");
    expect(String(patch?.[0])).toContain("/v1/admin/users/u-1");
    expect(JSON.parse(String(patch?.[1]?.body))).toEqual({ roles: ["CUSTOMER", "COURIER"], accountStatus: "ACTIVE" });
  });

  it("does not save an account without any role", async () => {
    const fetchMock = vi.fn<(url: string, init?: RequestInit) => Promise<Response>>(() => Promise.resolve(json(200, { content: [NIMAL], totalPages: 1 })));
    vi.stubGlobal("fetch", fetchMock);
    render(<AdminUsersPage adminToken="admin-token" />);

    await userEvent.click(await screen.findByRole("button", { name: "Edit Nimal Perera" }));
    await userEvent.click(screen.getByRole("checkbox", { name: "Customer" }));
    await userEvent.click(screen.getByRole("button", { name: "Save" }));

    expect(screen.getByRole("alert")).toHaveTextContent("Give the account at least one role.");
    expect(fetchMock.mock.calls.some(([, init]) => init?.method === "PATCH")).toBe(false);
  });

  it("shows why the list could not load", async () => {
    vi.stubGlobal("fetch", vi.fn(() => Promise.resolve(json(403, { detail: "Access denied" }))));
    render(<AdminUsersPage adminToken="not-admin" />);
    await waitFor(() => expect(screen.getByRole("alert")).toHaveTextContent("Access denied"));
    expect(within(screen.getByRole("table")).queryByRole("button", { name: /Edit/ })).not.toBeInTheDocument();
  });
});
