# Machine Upgrades

Apply these checks to plans too. A plan alone does not authorize installs or scheduled work. During execution, finish
routine work unattended. Isolate blocked steps, continue independent work and ask only when required.

## Before Changes

- Check installed versions, owners, pins, local edits, running services and recovery options. For full upgrades, include
  OS and developer tools, apps, extensions, managers, runtimes and global packages. Check actual versions even when
  manifests say `latest`. Update authoritative pins and checksums to compatible stable releases.
- Full upgrades (“update everything”) include all configured OpenCode server and TUI plugins, even when the
  OpenCode CLI is excluded. Choose stable releases compatible with the running OpenCode version. Check release
  notes from the installed version through the target. Apply updates and required migrations, preserve settings and data,
  and verify that each updated plugin loads and works per `~/airules/opencode.md`.
- On macOS, skip BetterSnapTool and all Mac App Store apps in routine upgrade checks, updates, and reports. Do not
  install `mas` or enable Spotlight for upgrades.
- Trace the running agent, clients, children, terminals, updater and recovery commands to real executables. Check service
  launchers and fresh shells separately. Include shims, interpreters, npm prefixes, shared libraries and network access.
  Protect everything needed to keep working and recover, including mise itself and the updater's Python.
- Check bulk commands for implicit upgrades, pruning and restarts. Exclude protected dependencies from early batches.
  Preserve working versions, settings and local overrides.
- Only `c` may update OpenCode, at launch, with no other clients and a newer exact version in
  `~/.config/mise/config.toml`. Change the target in chezmoi. Leave the active `config.local.toml` pin to `c`.
  Exclude OpenCode from bulk upgrades and pruning. Never schedule an update or run `c` to force one.

## iTerm2 Quick Terminal

- Check all iTerm2 sessions, including hidden tabs, split panes and background jobs. Wait for terminal-dependent
  tasks to finish, then recheck immediately before the upgrade. Defer iTerm2 alone if tasks remain or are uncertain.
  Idle shells and OpenCode clients connected to an independent server do not block the upgrade, even when the server
  is working. Check standalone clients and their local jobs separately.
- Save every Quick Terminal tab, including hidden windows, tab order, panes, profiles, working directories, selection,
  visibility and focus. Record which OpenCode session belongs to each pane. Keep recovery data private.
- Verify automatic recovery before quitting or replacing iTerm2. A saved layout alone cannot reconnect clients.
  Preserve the independent OpenCode server. If recovery is uncertain, defer the upgrade.
- After upgrading, automatically restore the saved layout and reconnect each client to its original session.
  Respect any focus change the user made. Verify every tab, pane and session without replaying commands or prompts.
  Remove recovery data only after verification succeeds.

## Switch Safely

- Stage replacements side by side where possible. For Node, record globals per prefix. Install required globals from
  the manifest into the new prefix and test them there, including Codex. Check mise-managed npm tools such as OpenCode
  separately. Verify actual paths so tests cannot silently use the old installation.
- Switch one dependency at a time. Never replace the only working manager, launcher or recovery tool from inside its
  own dependency chain. Test the rollback path first. Keep the old setup usable until verification passes.
- If the switch can interrupt the agent, hand it to an independent user job outside the affected process tree and
  runtime paths. This excludes OpenCode updates. Prefer existing updaters. Use launchd on macOS, systemd user units
  on Linux or Task Scheduler on Windows as applicable.
- Test the handoff as the intended user before relying on it. The job must finish without the agent: use exact targets,
  bounded retries, rollback, cleanup and a durable nonsecret result. On interruption, recheck state before resuming.
- Prevent concurrent updates. Recheck versions, sessions, jobs, terminals, processes and file locks just before switching.
  If busy or uncertain, retry within bounds, then leave the working setup intact. Never force-close work.
- Verify fresh shell and service paths, versions, a real tool operation and service health. For OpenCode, check the
  running server version and client connection. On failure, restore and verify the prior working state before continuing.

## Finish Cleanup

- Before pruning, recheck references including project pins, virtualenv interpreter paths, Rustup overrides, global
  packages, services and active processes. A prune preview alone is insufficient. Check for locked files on Windows
  and processes still using old files on Unix.
- Remove verified unused versions, duplicate installs, stale shims and installer caches through their owners. Remove
  task-created pins, staging files, backups and one-off jobs when no longer needed. Preserve user pins and data.
- Repeat inventory and health checks after cleanup. Verify the result and one-off job removal. Scheduled or deferred
  work is not complete. Report what changed, what remains, why and the next safe retry condition.
