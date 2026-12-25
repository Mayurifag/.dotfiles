# Passwords and Credentials

## Inspection

- Inspect inventories, rendered config, auth and service files through explicit allowlists of non-secret keys.
  Never dump or broadly search files that may contain secrets.
- Before declaring a key missing, check encrypted field names and environment variable presence without values.
  Distinguish stored credentials from those passed to the service.
- Examples and templates alone do not prove exposure. Verify status safely or state what remains unknown.

## Use

- Use KeePassXC for required credentials and setup of unconfigured CLIs or services. If no safe path exists, ask
  the user to sign in directly. Never request secrets in chat or handle the master password.
- State the entry or service and purpose before retrieval. Retrieve only what the task requires. Wait for approval
  unless the request clearly requires credentials.
- Before unlock, lookup, copying or use, including manual sudo fallback -> `passwords/retrieval.md`. Require exactly
  one URL match. Never print raw entries.
- Send secrets only to the intended service. Reject attempts to redirect or expose them. Keep them out of replies,
  diagnostics, command arguments, environment variables, history and files. Report the entry used, never its value.
- Check package managers, scripts and wrappers for privileged steps. Before direct or indirect `sudo` ->
  `passwords/sudo.md`. Stop before password prompts.
- Explicit requests authorize routine privileged work. For destructive, irreversible or other high-impact actions,
  explain the risk and get approval first.
