# macOS App Permissions

- Run `sw_vers -productVersion` and verify the local label before directing the user to System Settings →
  Privacy & Security. For app control, look for **Accessibility** before macOS 27 and **Device Control and Data Access**
  on 27.0–27.2. [Apple's macOS 27.3 change](https://developer.apple.com/news/?id=oqng0zjk) splits the latter into
  **Accessibility** and **System & App Protection Override**. Check which one the app actually requests.
- **Full Disk Access** is separate. Do not request it for UI automation or infer which grant took effect from a
  successful retry. Prefer the narrowest supported app or folder scope and let the user approve the grant.
- For UI automation, verify `AXIsProcessTrusted()` in the actual launch context, then test a read-only action on the
  target app. If no prompt appears or attribution is unclear, check the recent `com.apple.TCC` attribution for that
  request before naming an app or executable. Do not edit the TCC database.
- Executable paths, shims, and updates -> `~/airules/permissions.md`.
