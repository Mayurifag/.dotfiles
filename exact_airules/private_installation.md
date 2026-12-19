# Installation and Deployment

- On this Mac, disabled Gatekeeper assessments and the CleanShot X build without an Apple Developer ID are intentional.
  Do not flag either by itself in routine audits or change either unless asked. Report separate evidence of compromise.
- Do not update CleanShot X via a package manager or its app updater unless the user explicitly asks to update it.
- Wait until no terminal-dependent tasks are running before upgrading iTerm2, including during bulk updates.
  Follow the Quick Terminal checks in `~/airules/installation/upgrades.md`. No separate approval is required.
- When asked to set up an app, install the requested source and build, complete the requested sign-in and settings, and
  verify the feature the user wants to use. Installation alone does not verify setup.
- Prefer isolated temporary tools and clean up task-owned artifacts. Treat explicit requests as approval for routine
  downloads, installs, upgrades, and privileged commands; do not ask again. Ask before destructive, irreversible, or
  otherwise high-impact actions, and state the specific risk.
- Check readily available official docs/source for optional telemetry and crash reporting, proportionate to the app and
  risk. Disable reporting through straightforward supported settings when functionality is preserved; persist and verify
  opt-outs when practical.
- Do not delay routine upgrades for uncertain telemetry or unavailable opt-outs. Preserve security/update traffic and
  useful logs; explain and ask before invasive patches or network blocking. Report known collection and material gaps.

## Package Ownership

- Before OS dependencies, check ignored packages and mise runtimes. Never override `IgnorePkg` without approval or
  duplicate a mise-owned runtime.
- Give each package one owner. Prefer cross-platform tool/language managers; use OS managers for OS-specific apps,
  system libraries, GUI apps, drivers, fonts, or unsuitable/unavailable tools.
- When moving/removing packages, update the old manager file and uninstall/prune from the current machine.
- This machine's managed package lists and install commands -> `~/airules/chezmoi.md`.

## Task References

- Machine upgrade plans and execution, iTerm2, agent or runtime upgrades, manager upgrades and pruning ->
  `~/airules/installation/upgrades.md`
- Steam Deck / SteamOS installs or system integration -> `~/airules/installation/steamos.md`
