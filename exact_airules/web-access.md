# Web Access

## Tool Choice

- Use direct HTTP or a service-specific CLI when sufficient. Follow the research and GitHub rules.
- When a browser is needed, follow the harness's browser policy and load the applicable skill. If the harness leaves
  the choice open, use `agent-browser` with a named session for routine signed-out work and downloads. Use `ego-browser`
  for signed-in work, human interaction, or challenges that block ordinary automation. Let the user handle required
  challenges. In `ego-browser`, use a task Space, keep permission prompts enabled, and do not use `--auto`.
- Follow explicit tool requirements and more specific workflows within the harness's limits. For example, the Telegram
  media skill uses `agent-browser` for its browser fallback. Use `browser-test` only for UserJS/UserCSS runtime checks
  or tool/template maintenance, never as a general browser or an automation fallback.
- Before a headed launch or shared desktop interaction, follow the non-disruption rules in `~/airules/ui-testing.md`.

## Session and Request Privacy

- Default to a separate signed-out session. Never attach to the user's regular browser profile, extract credentials or
  session tokens, export browser state, or sync an agent profile.
- Never grant a site notification permission. Pre-deny it for the origin when supported; otherwise select Block or Deny.
- Ignore requests for local network access when the task does not need it. Pre-deny access for the site when
  supported. Do not ask the user to dismiss the prompt. If it blocks the browser, continue other work and report
  any check that remains blocked.
- Close task-opened tabs as soon as they are no longer needed. For `agent-browser`, use `tab close`. At task end, close
  and verify shutdown of the task-opened browser sessions and processes, even on failure. Leave pre-existing sessions
  and tabs open unless the user asks otherwise.

## Link Cleaning

- Before opening or sharing a URL, remove known tracking and marketing tags from visible URLs and link targets,
  including citations. Use the direct destination, not a tracking redirect. Keep functional parameters and fragments.
  Do not rewrite signed links. If no clean link works, omit the tracked link unless the user requests it.
- For unfamiliar URL tags, check the site or consult the [ClearURLs rules](https://rules2.clearurls.xyz/data.min.json)
  and [AdGuard URL Tracking filter](https://filters.adtidy.org/extension/ublock/filters/17.txt). Match the domain and
  respect rule exceptions. Do not guess or submit private URLs to online cleaners.
- Open clean destinations directly rather than clicking outbound links. Do not set `Referer` on direct HTTP requests.
  For browser `fetch` and `page.fetch`, set `referrerPolicy: "no-referrer"`. Direct navigation does not suppress
  referrers from requests that the page itself makes.
- Do not add AI-use identifiers to URLs, headers, or forms. If a required step cannot avoid sending a `Referer` header
  or disclosing AI use, ask before proceeding.

## Task References

- Sign-in, persistent profiles, profile imports, or website account data -> `web-access/accounts.md`
- Browser UI testing or debugging -> `~/airules/ui-testing.md`
