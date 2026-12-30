# macOS App Permissions

- For apps I ask you to set up, handle app-control permissions for me through supported macOS controls. Verify the app
  identity, existing grants and minimum scope first. Ask me only for required authentication, personal confirmation
  or a broader grant than the task needs. SIP is intentionally disabled on my Mac. Leave it unchanged.
- Run `sw_vers -productVersion`. Verify the controls in System Settings → Privacy & Security before giving steps.
  For app control, use **Accessibility** before macOS 27 and **Device Control and Data Access** on 27.0–27.2.
  [On macOS 27.3](https://developer.apple.com/news/?id=oqng0zjk), use **System & App Protection Override** for
  automation utilities, even if they say “Accessibility”. **Accessibility** is for assistive apps.
  Use **+ → Recently Requested** or **Choose App…**. Prefer **Choose Apps** when it covers the task.
- **Full Disk Access** is separate. Do not request it for UI automation or infer which grant took effect from a
  successful retry. Prefer the narrowest supported app or folder scope and let the user approve the grant.
- For UI automation, verify `AXIsProcessTrusted()` in the actual launch context, then test a read-only action on the
  target app. If no prompt appears or attribution is unclear, check the recent `com.apple.TCC` attribution for that
  request before naming an app or executable. Verify the requested behavior after approval. `tccutil` can only reset
  grants. Do not edit the TCC database.
- Executable paths, shims, and updates -> `~/airules/permissions.md`.
