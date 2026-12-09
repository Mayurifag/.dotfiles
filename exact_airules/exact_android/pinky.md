# Pinky

- Pinky's CLI is `pinkyctl`. Its companion improves accessibility and text input.
  Let the user approve USB debugging, installation, and accessibility.
- On macOS, check that `UsageStats` is `false` in `~/Library/Application Support/Pinky/settings.json` before launch.
  Read only that key. Preserve the other settings, including credentials, safety policy, and blocked apps.
- Do not register persistent Pinky MCP. Open it on demand, check `pinkyctl devices`, and use `pinkyctl task run` with
  `-read-only`, `-apps`, and `-device` as needed. CLI tasks require a configured Ask Pinky model.
- Respect Pinky's approvals. Stop only task-started Pinky, scrcpy, and ADB processes; use `adb kill-server` only when
  this task started it and no pre-existing tool uses it.
