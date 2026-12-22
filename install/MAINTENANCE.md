# Package maintenance

Use `make node-packages` to install the global npm packages in `install/npmfile` and remove unlisted packages from the
active Node installation.
Mise pruning skips Node, Python, Rust, and OpenCode. Before removing an old runtime, check project pins, running processes, and
references mise can miss: global npm packages, virtual environment paths, and Rustup overrides.

Mise owns the Cargo tools listed in its config. Package sync leaves direct `cargo install` packages alone.
Change the OpenCode target in `dot_config/mise/config.toml.tmpl`. The `c` launcher switches versions when idle.
Keep unrelated local mise settings separate from its generated `config.local.toml` pin. A custom pin stays manual.

## Standalone tools

The files in `.chezmoiexternals/` pin GitHub release assets by version and SHA-256. After CI passes on the
release commit, run the matching command in the tool's repository:

~~~sh
git -c tar.umask=0022 archive --format=tar.gz -o browser-test.tar.gz HEAD bin browser-mcp-template
git -c tar.umask=0022 archive --format=tar.gz -o opencode-plugins.tar.gz HEAD plugins tui-plugins
git -c tar.umask=0022 archive --format=tar.gz -o ubersicht-widgets.tar.gz HEAD widgets
~~~

For `sdcard-sleep-guard`, publish `sdcard-sleep-guard.c` directly. Attach each asset to a new GitHub release.
Update its URL and digest in the matching template. Check `chezmoi diff` before applying.

On machines with an existing browser-test template, close its Chrome session and move
`$(chezmoi source-path)/browser-mcp-template/profile` to `~/.local/share/browser-test/profile`
if the destination is absent. For a new template, follow `~/.local/share/browser-test/GENERATE.md` after applying.

## Retire the old Developer Cleanup job

On an existing machine, pull the changes with `chezmoi update --apply=false` so you can retire the old job before
applying. If the job is still registered, let any active run finish before removing it:

- macOS: Run `launchctl bootout "gui/$(id -u)/local.dev-cleanup"` before `chezmoi apply`.
- Linux: Run `systemctl --user disable --now dev-cleanup.timer` before `chezmoi apply`. Run
  `systemctl --user daemon-reload` after applying to discard the removed unit definitions.
- Windows: Delete **Developer Cleanup** in Task Scheduler. `chezmoi apply` removes the script, not the task.
