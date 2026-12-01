# TickTick

- Use the official CLI for TickTick. Open the TickTick website only if the user asks. If `ticktick` is not on `PATH`, run
  `npx --yes --package=@ticktick/ticktick-cli@0.1.16 ticktick`. Do not install it globally just to manage tasks.
- Use the existing CLI login. Do not read or print `~/.config/ticktick-cli/config.json`; it contains credentials. If you
  run `auth status`, filter its output to omit the token preview.
- List open tasks with `task filter --status 0 --json`. Use `task search` with a keyword. An empty keyword-free search or
  an empty `project list` does not show that there are no tasks. If the CLI still blocks the task, report the blocker.
- Before adding a task, search open tasks with `task search <keywords> --status 0 --json`. Update the existing task if
  it covers the same work. Create a task only if none matches. Check the command's `--help` for date options.
- When creating a task, if the user does not specify a due date, set it to today as an all-day date in the task's
  TickTick time zone. Verify the saved task and date with `task get`.
