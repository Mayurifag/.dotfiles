# Package maintenance

Use `make node-packages` to install the global npm packages in `install/npmfile` and remove unlisted packages from the
active Node installation.
Mise pruning skips Node, Python, and Rust. Before removing an old runtime, check project pins, running processes, and
references mise can miss: global npm packages, virtual environment paths, and Rustup overrides.

## Retire the old Developer Cleanup job

On an existing machine, pull the changes with `chezmoi update --apply=false` so you can retire the old job before
applying. If the job is still registered, let any active run finish before removing it:

- macOS: Run `launchctl bootout "gui/$(id -u)/local.dev-cleanup"` before `chezmoi apply`.
- Linux: Run `systemctl --user disable --now dev-cleanup.timer` before `chezmoi apply`. Run
  `systemctl --user daemon-reload` after applying to discard the removed unit definitions.
- Windows: Delete **Developer Cleanup** in Task Scheduler. `chezmoi apply` removes the script, not the task.
