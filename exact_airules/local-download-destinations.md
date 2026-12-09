# Local Download Destinations

- A request to download to a named personal archive uses the registry at `~/.config/download-archives.json`, regardless
  of the current directory. Each machine has its own registry. Keep it out of Git and shared rules.
- The registry is a JSON array. Each entry has `aliases` (a list of names), `path` (an absolute directory path), and an
  optional `mount_point` (an absolute path). Match the name in the request to an alias, ignoring case.
- If the registry is missing or the alias has no unique match, ask for the destination. Verify the archive exists, and
  if a mount point is set, verify that it is mounted and the archive is on it. Do not create a replacement archive or
  save to the current directory if these checks fail.
- Read the archive's `AGENTS.md` if present for its layout, tools, resume steps, and verification checks. Run tools with
  absolute paths or from the archive as instructed. Do not open the media or delete existing files without approval.
