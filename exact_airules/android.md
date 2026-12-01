# Android

- For code-only work, use the repository's Gradle, SDK, and language setup; control a phone only when needed.
- This Apple Silicon Mac has Homebrew-managed `adb`, scrcpy, and Pinky. Check live versions. The agent-oriented official
  `android` CLI was not installed when last confirmed.
- Before a device action, run `adb devices -l`. If multiple devices appear, pass the intended serial to every tool;
  never use an implicit target.

## Tool Choice

- Use Pinky for model-driven operation. Prefer accessibility elements; use vision only for inaccessible or
  custom-rendered UI.
- Use scrcpy for mirroring, manual control, and debugging. ADB mode has no semantic tree or `FLAG_SECURE` bypass;
  `scrcpy --otg` gives HID input without USB debugging, video, or audio.
- Use raw ADB for setup, diagnostics, apps, intents, files, and deterministic actions. Prefer Android APIs and selectors
  over coordinates. Never execute arbitrary model-generated shell commands or bypass Pinky's policy.
- An ESP32 is unnecessary. Use external HID only without USB debugging and with a separate screen source. Evaluate the
  official `android` CLI or another gateway only for an unmet need; avoid concurrent UiAutomation owners.

## Pinky

- Pinky is at `/Applications/Pinky.app`; its CLI is `pinkyctl`. Its companion improves accessibility and text input.
  Let the user approve USB debugging, installation, and accessibility.
- Do not register persistent Pinky MCP. Open it on demand, check `pinkyctl devices`, and use `pinkyctl task run` with
  `-read-only`, `-apps`, and `-device` as needed. CLI tasks require a configured Ask Pinky model.
- Before launch, verify that `~/Library/Application Support/Pinky/settings.json` has `"UsageStats": false`. Preserve
  other settings; do not change providers, credentials, safety policy, or blocked apps. Treat phone data as private.
- Respect Pinky's approvals. Stop only task-started Pinky, scrcpy, and ADB processes; use `adb kill-server` only when
  this task started it and no pre-existing tool uses it.

## OnePlus 15 and Secure Capture

- The target is a bootloader-unlocked OnePlus 15 intended for rooted stock ColorOS 17 on Android 17. For ROM, root,
  recovery, LSPosed, or `FLAG_SECURE` work, read
  `/Volumes/sdcard/Personal/Obsidian Vault/Software (+ games)/Oneplus 15.md` and verify the live state.
- Root modules can bypass many screenshot restrictions, but not DRM, hardware-protected buffers, or Pinky's policy.
  Verify Android, ColorOS, LSPosed API, capture-path compatibility, and module scope before installation.
