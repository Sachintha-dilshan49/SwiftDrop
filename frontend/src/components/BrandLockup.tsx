/** The SwiftDrop mark and name, as on the sign-in page. */
export function BrandLockup() {
  return (
    <div className="brand-lockup">
      <span className="brand-mark" aria-hidden="true"><BrandIcon /></span>
      <span>SwiftDrop</span>
    </div>
  );
}

function BrandIcon() {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M4 12h12m-5-5 5 5-5 5" />
      <path d="M12 3.5a8.5 8.5 0 1 0 8.5 8.5" />
    </svg>
  );
}
