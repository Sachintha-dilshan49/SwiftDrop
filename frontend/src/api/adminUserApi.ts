// Admin user management through the gateway (auth-service /api/v1/admin/users, ADMIN only).

const API_BASE = import.meta.env.VITE_API_BASE_URL ?? "/api";

export const ROLES = ["CUSTOMER", "MERCHANT", "COURIER", "DISPATCHER", "ADMIN"] as const;
export type RoleName = (typeof ROLES)[number];
export const ACCOUNT_STATUSES = ["ACTIVE", "SUSPENDED", "DISABLED"] as const;
export type AccountStatus = (typeof ACCOUNT_STATUSES)[number];

export interface AdminUser {
  id: string;
  fullName: string;
  email: string;
  roles: RoleName[];
  accountStatus: AccountStatus;
}

/** One page of users; Spring may put the paging numbers at the top level or under "page". */
export interface UserPage {
  content: AdminUser[];
  totalPages?: number;
  totalElements?: number;
  page?: { totalPages?: number; totalElements?: number };
}

export function totalPages(page: UserPage): number {
  return page.page?.totalPages ?? page.totalPages ?? 1;
}

export class AdminUserApiError extends Error {
  constructor(readonly status: number, message: string) {
    super(message);
    this.name = "AdminUserApiError";
  }
}

async function failure(response: Response): Promise<AdminUserApiError> {
  const body = (await response.json().catch(() => null)) as { detail?: string } | null;
  const fallback = response.status === 403 ? "Only admins can manage users." : "Could not load the users. Please try again.";
  return new AdminUserApiError(response.status, body?.detail ?? fallback);
}

export const adminUserApi = {
  async list(token: string, page: number, size = 20): Promise<UserPage> {
    const query = new URLSearchParams({ page: String(page), size: String(size), sort: "fullName,asc" });
    const response = await fetch(`${API_BASE}/v1/admin/users?${query}`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    if (!response.ok) throw await failure(response);
    return (await response.json()) as UserPage;
  },

  async update(token: string, id: string, change: { roles: RoleName[]; accountStatus: AccountStatus }): Promise<AdminUser> {
    const response = await fetch(`${API_BASE}/v1/admin/users/${encodeURIComponent(id)}`, {
      method: "PATCH",
      headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
      body: JSON.stringify(change),
    });
    if (!response.ok) throw await failure(response);
    return (await response.json()) as AdminUser;
  },
};
