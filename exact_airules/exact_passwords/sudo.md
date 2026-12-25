# Privileged Operations

- For privileged Linux/macOS commands, use the OpenCode `sudo` tool when available. Shared KeePassXC entry:
  `System credentials/Sudo`, URL `https://sudo.invalid/`. If unavailable, unlock or approve access in KeePassXC
  or ask the user to populate the entry. Never ask for the password.
- Without the tool, follow `passwords/retrieval.md`. Verify exactly one match and stream the password directly to
  `sudo -S` without showing or storing it.
- Keep tools such as Homebrew unprivileged. Separate privileged steps or use a supported, secret-safe noninteractive
  method. If neither is possible, stop before a password prompt.
