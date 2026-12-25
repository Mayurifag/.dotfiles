# Markdown

- Preserve the existing voice. Keep each block's fence character, even when formatting. For new blocks, match nearby
  fences or default to `~~~`.
- For setup, give reliable copy-ready commands or configs and say where to apply them. Use prose for prerequisites,
  manual steps, tradeoffs and verification gaps. Do not restate settings.
- Create or edit a README only on explicit request. Otherwise flag important errors. Focus on purpose, audience and
  usage. Omit internals, change logs and task summaries unless requested.
- After edits, run project CI, including markdownlint if present. Fix failures.

## Agent Instructions

- Follow `writing.md`. Use generic location placeholders in repo instructions. Keep shared rules portable. Name the
  platform when a rule is specific to it. Verify tools, paths and versions on the current machine.
- Write testable actions. Prefer `trigger -> file` bullets. Avoid repeating the index. Minimize tokens without
  losing clarity or meaning. Keep tables, examples and formatting only when useful.
- Check for overlap and conflicts. Try typical tasks and boundary cases when practical. Report unverified behavior.
