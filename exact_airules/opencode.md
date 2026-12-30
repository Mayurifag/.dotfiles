# OpenCode

- On macOS, when I ask for a new OpenCode session, open it in a new iTerm tab by default. Attach to the session
  you created with `opencode --session <id> <directory>`. Follow `ui-testing.md` to preserve focus. Verify the tab
  shows the requested session and project. If the tab fails, report the session ID and reuse it on retry.
- Use V2 `provider/model#variant` for agent reasoning profiles, not direct provider request fields.
- Use the existing `build` agent and a skill for specialized workflows; add visible primary agents only when explicitly
  requested.
- OpenCode V2 reloads watched config automatically; verify effective behavior and use `/reload` if needed. Suggest a
  restart only for a diagnosed lifecycle issue or changes to unwatched dependencies; avoid interrupting active work. If
  manual checks remain, include a concise continuation prompt.
- Verify config discovery, plugin factory execution, and hook execution separately.
- Treat `permissions` as the tool-access boundary. Add narrow `ask`/`deny` rules for consequential actions and preserve
  required workflows with specific exceptions; test effective permissions after changes. Prompts are guidance, not
  enforcement, and `--auto` approves requests that are not explicitly denied.
- Secret-safe inspection of inventories, rendered config, auth, and service files -> `~/airules/passwords.md`.
- Upgrading OpenCode, its launcher or runtime, or cleaning old installs -> `~/airules/installation/upgrades.md`
