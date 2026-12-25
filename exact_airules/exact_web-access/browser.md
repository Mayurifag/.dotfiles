# Browser Use

- Follow the harness policy, applicable skill and explicit workflow. If choice is open, use `agent-browser` with a
  named session for signed-out work and downloads. Use `ego-browser` for sign-in, human interaction or challenges
  blocking automation. Let the user handle required challenges. Use a task Space, keep prompts enabled and never use
  `--auto` in `ego-browser`.
- Telegram media fallback -> `agent-browser`. Reserve `browser-test` for UserJS/UserCSS runtime checks or tool/template
  maintenance. Never use it for general browsing or as a fallback.
- Before a headed launch, shared desktop interaction or UI test/debugging -> `ui-testing.md`.
- Default to an isolated signed-out session. Sign-in or account data -> `web-access/accounts.md`.
- Never grant site notifications. Pre-deny for the origin when supported; otherwise select Block or Deny.
- Ignore requests for local network access when the task does not need it. Pre-deny access for the site when
  supported. Do not ask the user to dismiss the prompt. If it blocks the browser, continue other work and report
  any check that remains blocked.
- Close task tabs promptly (`agent-browser tab close`). Even on failure, close task-opened sessions and processes
  and verify shutdown. Leave pre-existing sessions and tabs open unless asked otherwise.
