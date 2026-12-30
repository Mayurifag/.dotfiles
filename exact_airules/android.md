# Android

- For code-only work, use the repository's Gradle, SDK, and language setup; control a phone only when needed.
- Check which Android tools are available and verify their versions before use.
- Before a device action, run `adb devices -l`. If multiple devices appear, pass the intended serial to every tool;
  never use an implicit target.
- For changes needed after a clean flash, update the post-flash checklist as part of the task. Record each app's
  actual source. Keep Google Play and ObtainX restores batchable; keep the installer and source lists in the dotfiles
  repository rather than installing them on the Mac. Document manual steps separately from verified results.

## Tool Choice

- Use Pinky for model-driven operation. Prefer accessibility elements; use vision only for inaccessible or
  custom-rendered UI.
- Use scrcpy for mirroring, manual control, and debugging. ADB mode has no semantic tree or `FLAG_SECURE` bypass;
  `scrcpy --otg` gives HID input without USB debugging, video, or audio.
- Use raw ADB for setup, diagnostics, apps, intents, files, and deterministic actions. Prefer Android APIs and selectors
  over coordinates. Never execute arbitrary model-generated shell commands or bypass Pinky's policy.
- An ESP32 is unnecessary. Use external HID only without USB debugging and with a separate screen source. Evaluate the
  official Android CLI (`android`) or another gateway only for an unmet need; avoid concurrent UiAutomation owners.

## Task References

- Choose Android apps from the iPhone inventory -> `ios/installed-apps.md`
- Set up a clean OnePlus 15 or record a change for the next flash -> `android/provision.md`
- OnePlus 15 root and Google Wallet requirements -> `android/root.md`
- Pinky setup and operation -> `android/pinky.md`
