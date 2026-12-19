# KeePassXC Database Management

- For credential retrieval and unlock, follow `~/airules/passwords.md`. Let the user unlock KeePassXC directly.
- Confirm the database and exact group before acting. Start read-only. For a format review, inspect only the requested
  group and report field names, patterns, and counts. Filter locally before output; do not export the database or
  expose field values, screenshots, clipboard contents, or entry history.
- For an addition, check for duplicates in the target group. Use the existing format unless the user asks for a
  change. Do not copy secret values from a template entry or guess missing values.
- For an edit or move, verify the identity of the entry. Stop if more than one entry fits.
- For cleanup, list the proposed changes without secrets. Get approval for ambiguous matches, bulk changes, or
  permanent deletion. Verify that bulk or destructive changes have an encrypted recovery path before proceeding.
  Prefer the Recycle Bin over permanent deletion.
- Use `kpxc-cli` only for supported operations that keep values out of command arguments and logs. Do not operate
  the native KeePassXC app. If no approved tool supports the operation, stop and explain the gap. Do not request
  secrets in chat.
- After a write, verify the entry is in the correct group and that the expected fields changed, without reporting
  their values.

## Bank cards

Bank card entries or format reviews -> `keepassxc/cards.md`.
