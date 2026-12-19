# browser-test

- Follow non-disruptive testing in `~/airules/ui-testing.md` and browser tool choice in `~/airules/web-access.md`.
- Identify the URL and local build/watch process; check dev servers with short timeouts before launch.

## Chrome

- Use system Chrome through `browser-test` headlessly. Never change focus or use manual debugging ports.
  Show results with screenshots. If the user wants a live view or an extension needs visible interaction,
  get approval first. Never switch to a visible session automatically.
- From the target repo, `browser-test --open <url>` reuses the running session or refreshes the clean template
  and starts a disposable `.opencode/browser-mcp-profile/` with loopback access. `--launch <url>` always resets it.
- Never test in the template or personal Chrome. Store no passwords, personal cookies or project state.
  Template issues or approved handoff -> `~/.local/share/browser-test/GENERATE.md`.

## Commands

- Combine actions with `--open <url>` or `--page` (only web tab). Multiple tabs or workers -> `--pages`, then `--target <exact-id>`.
- `--stylus-install <file.user.css> --wait '<selector>' --css '<selector>,<selector>'` -> install/update and check colors.
- `--navigate <url>` or `--reload` waits for DOM readiness. `--wait` handles dynamic content.
  `--eval '<expression>'` awaits promises and fails on exceptions. `--screenshot <path>` saves a PNG.
- `--inspect <seconds>` captures console, errors and failed requests. Add `--reload` for startup. CDP can replay logs.
- Prefer `browser-test --tampermonkey-install <url>` and `browser-test --tampermonkey-delete <exact name>` over manager
  pages. If the install result's `reloadedPages` omits the target, reload it before verification.
- `browser-test --help` -> options and env vars.

## Verification

- Verify loaded script/extension version before debugging; script/style status needs only names/versions.
- Test changed behavior; recheck stable setup only on setup failure.
- Prefer console/network/DOM/storage/app-state evidence to sleeps; wait only for an observed async delay.
- Login -> `~/airules/passwords.md`; use repo credentials when available.
- `browser-test` automatically accepts observed JavaScript dialogs, including confirmations; avoid destructive actions
  on live accounts unless explicitly authorized.
- Missing Chrome permissions -> follow the recovery steps in `~/.local/share/browser-test/GENERATE.md`. Ask the user
  for the specific change in the clean template. After they close Chrome, resume with `--open` from the project
  to recheck and copy the template. Restore test installs and finish the original checks.
- CAPTCHA -> ask the user to resolve it in-browser, then confirm before continuing.
- Stale/disconnected CDP -> close and launch one fresh session, not repeated identical failing calls.
- Run `browser-test --close` when finished.
