# UI Testing and Browser Access

- When changing a dialog, verify that it has an accessible name and that keyboard focus enters on open, stays inside
  while modal, and returns to the trigger on close.

## Non-disruptive Testing

- For browser and desktop UI testing or debugging, prefer headless, non-activating, or isolated sessions when they
  provide valid test coverage.
- Avoid covering the active window, stealing system focus, moving the real pointer, sending system-wide keyboard or
  mouse input, switching desktops, changing the shared clipboard, or producing visible or audible notifications. Do not
  assume a minimized or off-screen window is isolated.
- Never grant a website permission to send notifications. Pre-deny the permission for the destination origin when the
  browser supports it; otherwise select Block or Deny without asking the user.
- If a necessary test is likely to interrupt the user, explain the expected impact and ask before proceeding. If
  approval is unavailable or denied, report the verification gap.

## Tool Choice

- Use direct HTTP (`curl`/fetch) or a service-specific CLI when sufficient; follow the research and GitHub rules.
- When a browser is needed for browsing, downloads, other extension tests, or general website/app tests/debugging, use
  `agent-browser` with a named session; close it when finished. No browser MCP is registered.
- Use `browser-test` only for UserJS/UserCSS runtime testing/debugging or maintenance of the tool/template; never for
  general browsing, downloads, other extension or app tests/debugging, or as an `agent-browser` fallback.
- Close task-opened tabs as soon as they are no longer needed, not just at session cleanup; leave pre-existing tabs open
  unless asked otherwise. For `agent-browser`, use `tab close`.
- At the end of each job that used a browser, close every browser session and process that the task opened, even if the
  job failed. Verify that none remain. Leave pre-existing browser sessions and processes open.

## Request Privacy

- For unfamiliar URL tags, check the site or consult the [ClearURLs rules](https://rules2.clearurls.xyz/data.min.json)
  and [AdGuard URL Tracking filter](https://filters.adtidy.org/extension/ublock/filters/17.txt). Match the domain and
  respect rule exceptions. Do not guess or submit private URLs to online cleaners.
- Open clean destination URLs directly instead of clicking outbound links. Use `agent-browser open` or `page.goto(url)`
  without a `referer` option. For direct HTTP requests, do not set `Referer`. For browser `fetch` and `page.fetch`, set
  `referrerPolicy: "no-referrer"`.
- Do not add AI-use identifiers to URLs, headers, or forms. If a required step cannot avoid sending a `Referer` header
  or disclosing AI use, ask before proceeding.
- Direct navigation does not suppress referrers from requests that the page itself makes. Do not claim otherwise.

## Signed-in Browsing

- Default to a separate signed-out session. Use the local signed-in Chrome profile
  `~/.agent-browser/profiles/personal-maps` only when the task needs account access. Open it with
  `agent-browser --session personal-maps --profile <absolute-profile-path>`.
- When a task requires sign-in, sign in for the user. Follow `~/airules/passwords.md` for credentials and TOTP. Use
  repository credentials when available.
  Ask the user to complete only a step that requires their presence or has no safe credential path.
- Ask before opening a headed window unless the user already requested it. Never attach to the user's regular browser
  profile, extract credentials or session tokens from browser profiles, export browser state, or sync an agent profile.
- Use the shared profile for one task at a time. Close task tabs and the browser when done; keep the profile on disk so
  logins can persist. Using the profile does not authorize account changes beyond the user's request.

## Website Account Data

- For requested work on the user's signed-in website data, use `ego-browser` with the designated ego(lite) profile when
  available. Use a task Space. Keep OpenCode permission prompts enabled; do not use `--auto`. Close task tabs when done.
- On explicit request, use ego(lite)'s built-in importer for the named source browser. Let the user approve Keychain
  access. If the source is not listed, sign in through ego(lite) instead of copying browser files.
- Verify the site and account before editing. Change only the data named in the request. Ask before deleting data,
  publishing, sending messages, sharing private data, changing access or security settings, or making purchases.
- When saving places in 2GIS, use the `<city> — планы` list for the place's city; do not use `Избранное`.

## Task References

- UserJS/UserCSS runtime testing/debugging or browser-test tool/template maintenance ->
  `~/airules/ui-testing/browser-test.md` before using the tool.
