# Browser Use

- Use OpenCode Browse for browsing, downloads and sign-in. Load `browse:browse` when available. Use the `browse`
  MCP tools or the same relay's `browse` CLI. Check `status` and target the connected Helium ID explicitly.
- If Browse is offline and Helium is closed on macOS, start it once with `open -gj -a Helium` without asking.
  Check `status` again and continue when connected. If Helium is already running, leave it running.
  Report any remaining connection issue. Do not restart Helium or switch browsers or profiles.
- List agent tabs before browsing. Work in a new background tab or a tab I explicitly lend. Reuse its ID.
  Leave my tabs, other active tasks, settings and logins alone.
- Track IDs for every tab and pop-up the task opens, including redirects that open new tabs. Close them as soon
  as they are no longer needed, even after errors. `keepOpen` only prevents idle closure.
- Before replying, list agent tabs again. Verify that each task-created ID is gone or still needed for a requested
  tab, active handoff or draft review. Close handoff and review tabs when that work ends. Report any leftovers,
  including suspected stale agent tabs. Preserve drafts and tabs of uncertain ownership.
- Sign-in or account data -> `web-access/accounts.md` before handing off. Leave human verification to me.
  Use `handoff` only when I must act. Pause until I return control, then verify the page before continuing.
- Reserve `browser-test` for isolated UserJS/UserCSS runtime checks and tool/template maintenance.
- Before a headed launch, shared desktop interaction or UI test/debugging -> `ui-testing.md`.
- Never grant site notifications. Pre-deny for the origin when supported; otherwise select Block or Deny.
- Ignore requests for local network access when the task does not need it. Pre-deny access for the site when
  supported. Do not ask the user to dismiss the prompt. If it blocks the browser, continue other work and report
  any check that remains blocked.

## Speed

- Reuse earlier results. Group predictable steps and checks in one Code Mode call. Use fresh snapshot refs
  for controls. Stop at decisions, errors or unexpected states.
- Read the fields you need together. Return compact rows for lists. Use a scoped snapshot for controls and
  screenshots for visual checks. Process collected data locally before requesting more pages.
- Wait only for the expected change. After a navigation timeout, check the current URL and page content first.
  If the intended result is already available, use it. Avoid fixed sleeps, redundant waits and blind reloads.
