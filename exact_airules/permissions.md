# Trust and Permission Grants

- For tools and agents I trust, prefer persistent trust and non-interactive operation over repeated approvals. Keep
  grants within the intended scope and preserve required approvals and safeguards.

- Before recommending a permission grant for a tool or app, check the executable path for versioned directories and
  resolve symlinks. Check whether the permission system matches the launcher, the resolved executable, or the app
  identity.
- Prefer a stable, tool-specific launcher, shim, or app identity if the permission system supports it. Verify the
  grant in the actual launch context. Do not grant elevated execution through a launcher that users without the
  privilege can modify. If the grant must target a versioned executable, warn that an update can invalidate it.
