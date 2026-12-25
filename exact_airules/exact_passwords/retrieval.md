# Credential Retrieval

- Use `kpxc-cli`, not upstream `keepassxc-cli`. Check `kpxc-cli status`; KeePassXC must run with Browser Integration. If
  locked, notify the user and run `kpxc-cli unlock`; let them complete any biometric/password prompt in KeePassXC, never
  request or handle the master password. If still unassociated, use `kpxc-cli setup`; let them approve prompts.
- Look up full URLs, not titles. Before copying or using a credential, check the match count with
  `kpxc-cli show <URL> -j` through a local filter that prints only the count and needed nonsecret metadata. Parse its
  successive JSON objects; even without `-p`, custom `string_fields` may contain secrets. If zero or multiple entries
  match, ask for a uniquely matching URL or direct authentication; `clip` silently picks the first match.
- For a unique match, prefer `kpxc-cli clip <URL> password` and paste into the requested app without exposing the
  clipboard to agent context; use `username`/`totp` only as needed. Clipboard history/sync may retain secrets; avoid
  unsafe clipboards and promptly clear the copied value without overwriting newer clipboard content.
- For CLI/API use, stream `kpxc-cli show <URL> -j` through a local filter to the requested service via stdin or a secure
  API, without logging or writing plaintext to disk. Add `-p` only when needed: it exposes password and TOTP in addition
  to custom fields. Recheck for exactly one match; printing secrets to agent context requires a direct-access need and
  explicit user authorization.
