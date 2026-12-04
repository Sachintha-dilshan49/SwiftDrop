import { useCallback, useEffect, useState } from "react";
import {
  ACCOUNT_STATUSES, AccountStatus, AdminUser, ROLES, RoleName, UserPage, adminUserApi, totalPages,
} from "../../api/adminUserApi";
import "./AdminUsersPage.css";

const ROLE_LABELS: Record<RoleName, string> = {
  CUSTOMER: "Customer", MERCHANT: "Merchant", COURIER: "Courier", DISPATCHER: "Dispatcher", ADMIN: "Admin",
};
const STATUS_LABELS: Record<AccountStatus, string> = { ACTIVE: "Active", SUSPENDED: "Suspended", DISABLED: "Disabled" };

/**
 * Users and roles for admins: make someone a courier or dispatcher, or suspend an account. Disabling or changing
 * roles signs the person out everywhere (auth-service revokes their refresh tokens).
 */
export function AdminUsersPage({ adminToken }: { adminToken: string }) {
  const [page, setPage] = useState(0);
  const [result, setResult] = useState<UserPage | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [search, setSearch] = useState("");
  const [editing, setEditing] = useState<{ id: string; roles: RoleName[]; status: AccountStatus } | null>(null);
  const [saving, setSaving] = useState(false);

  const load = useCallback(async () => {
    setError(null);
    try {
      setResult(await adminUserApi.list(adminToken, page));
    } catch (err) {
      setResult(null);
      setError(err instanceof Error ? err.message : "Could not load the users.");
    }
  }, [adminToken, page]);

  useEffect(() => {
    void load();
  }, [load]);

  async function save(user: AdminUser) {
    if (!editing) return;
    if (editing.roles.length === 0) {
      setError("Give the account at least one role.");
      return;
    }
    setSaving(true);
    setError(null);
    try {
      const updated = await adminUserApi.update(adminToken, user.id, { roles: editing.roles, accountStatus: editing.status });
      setNotice(`${updated.fullName} is now ${updated.roles.map((r) => ROLE_LABELS[r]).join(", ")} (${STATUS_LABELS[updated.accountStatus].toLowerCase()}).`);
      setEditing(null);
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not save the change.");
    } finally {
      setSaving(false);
    }
  }

  const query = search.trim().toLowerCase();
  const users = (result?.content ?? []).filter(
    (u) => !query || u.fullName.toLowerCase().includes(query) || u.email.toLowerCase().includes(query),
  );
  const pages = result ? totalPages(result) : 1;

  return (
    <section className="admin-users" aria-labelledby="admin-users-title">
      <div className="admin-users-head">
        <div>
          <h2 id="admin-users-title">Users and roles</h2>
          <p className="admin-users-lead">Make someone a courier or dispatcher, or suspend an account. Changes sign the person out everywhere.</p>
        </div>
        <input
          type="search"
          aria-label="Search users on this page"
          placeholder="Search name or email…"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
      </div>

      {notice && <div className="alert alert-info" role="status">{notice}</div>}
      {error && <div className="alert" role="alert">{error}</div>}

      <div className="admin-users-table-wrap">
        <table className="admin-users-table">
          <thead>
            <tr><th>Name</th><th>Email</th><th>Roles</th><th>Status</th><th><span className="visually-hidden">Actions</span></th></tr>
          </thead>
          <tbody>
            {!result && !error && <tr><td colSpan={5}>Loading users…</td></tr>}
            {result && users.length === 0 && <tr><td colSpan={5}>No users match.</td></tr>}
            {users.map((user) => {
              const open = editing?.id === user.id;
              return (
                <tr key={user.id}>
                  <td><strong>{user.fullName}</strong></td>
                  <td>{user.email}</td>
                  <td>
                    {open ? (
                      <fieldset className="admin-users-roles">
                        <legend className="visually-hidden">Roles of {user.fullName}</legend>
                        {ROLES.map((role) => (
                          <label key={role}>
                            <input
                              type="checkbox"
                              checked={editing.roles.includes(role)}
                              onChange={(e) => setEditing({
                                ...editing,
                                roles: e.target.checked ? [...editing.roles, role] : editing.roles.filter((r) => r !== role),
                              })}
                            />
                            {ROLE_LABELS[role]}
                          </label>
                        ))}
                      </fieldset>
                    ) : (
                      user.roles.map((role) => <span key={role} className="admin-users-pill">{ROLE_LABELS[role]}</span>)
                    )}
                  </td>
                  <td>
                    {open ? (
                      <select
                        aria-label={`Status of ${user.fullName}`}
                        value={editing.status}
                        onChange={(e) => setEditing({ ...editing, status: e.target.value as AccountStatus })}
                      >
                        {ACCOUNT_STATUSES.map((s) => <option key={s} value={s}>{STATUS_LABELS[s]}</option>)}
                      </select>
                    ) : (
                      <span className={`admin-users-status is-${user.accountStatus.toLowerCase()}`}>{STATUS_LABELS[user.accountStatus]}</span>
                    )}
                  </td>
                  <td className="admin-users-actions">
                    {open ? (
                      <>
                        <button type="button" className="button button-outline" onClick={() => setEditing(null)} disabled={saving}>Cancel</button>
                        <button type="button" className="button button-primary" onClick={() => void save(user)} disabled={saving}>
                          {saving ? "Saving…" : "Save"}
                        </button>
                      </>
                    ) : (
                      <button
                        type="button"
                        className="button button-outline"
                        aria-label={`Edit ${user.fullName}`}
                        onClick={() => { setNotice(null); setEditing({ id: user.id, roles: [...user.roles], status: user.accountStatus }); }}
                      >
                        Edit
                      </button>
                    )}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      <div className="admin-users-paging">
        <button type="button" className="button button-outline" disabled={page === 0} onClick={() => setPage(page - 1)}>Previous</button>
        <span>Page {page + 1} of {Math.max(pages, 1)}</span>
        <button type="button" className="button button-outline" disabled={page + 1 >= pages} onClick={() => setPage(page + 1)}>Next</button>
      </div>
    </section>
  );
}
