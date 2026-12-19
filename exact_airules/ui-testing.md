# UI Testing and Non-disruption

- When changing a dialog, verify that it has an accessible name and that keyboard focus enters on open, stays inside
  while modal, and returns to the trigger on close.
- When testing extensions I make, pin their toolbar buttons in the isolated test profile before using them. Use the
  pinned button for toolbar tests.

## Non-disruptive Interaction

- Prefer headless, non-activating, or isolated sessions for all browser and desktop work.
- Before each action that could take focus, save the active app, window, and tab where applicable. In the same
  command, use `finally` or equivalent cleanup to restore and verify focus immediately after that action, even on
  error. Never wait for another command or the end of a batch. If the user changes focus, respect their new choice.
- If a tool cannot do this or could take focus after the command returns, use a background method or skip the action.
- Avoid covering the active window, stealing system focus, moving the real pointer, sending system-wide keyboard or
  mouse input, switching desktops, changing the shared clipboard, or producing visible or audible notifications. Do not
  assume a minimized or off-screen window is isolated.
- Ask before opening a headed window unless the user already requested it.
- If a necessary test is likely to interrupt the user, explain the expected impact and ask before proceeding. If
  approval is unavailable or denied, report the verification gap.

## Task References

- Browser choice, sessions, and request privacy -> `~/airules/web-access.md`
- UserJS/UserCSS runtime testing/debugging or browser-test tool/template maintenance ->
  `~/airules/ui-testing/browser-test.md` before using the tool.
