# OpenTodo

- Before writing a repository TODO to OpenTodo, check the repository's README. If it has a TODO section and the
  destination is ambiguous, confirm where the item belongs.
- When work relates to an existing OpenTodo task, read it before acting. Before finishing, add the concise information
  needed to do the task: verified findings, direct source links, decisions, prerequisites, and next steps. Do not leave
  useful task details only in chat or another note. Omit routine progress, full transcripts, duplicates, and unrelated
  material. Include sensitive details only when they are necessary and suitable for the private task.
- Use `ot` instead of the website unless the user asks for the UI or the CLI cannot do the work. Run `ot skill --json`
  and follow it. Always pass `--json`, read before writing, verify the saved task, and report changed task IDs.
- Before returning output from `ot list --json`, select only the fields needed for the task. Omit descriptions and notes
  unless necessary.
- Update a matching task. Do not create, complete, or delete a task unless the user requests it or the requested work
  clearly requires it.
