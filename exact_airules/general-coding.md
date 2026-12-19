# General Coding

## Task References

- Dependencies, tooling, tool versions, lockfiles, update exclusions, workarounds, or rule/check suppressions ->
  `general-coding/dependencies.md`
- Planning and running checks for code or configuration changes -> `general-coding/verification.md`

## Scope

- Read affected code and trace callers, tests, fixtures, config, and exports before editing.
- Before migration estimates/user actions, check integration links, accessible authorized deployed config, and built-in
  migration features. Mark unverified claims uncertain.
- Assess data loss, disclosure, and compatibility. Resolve behavior-changing assumptions from requirements/code; explain
  and ask before consequential ambiguous choices or broad changes.
- Checklist explicit constraints: names, behavior, placement, file scope, exclusions. Verify each before finishing.
- For larger work, identify dependencies; finish and verify end-to-end slices when practical. Record incidental findings
  without expanding scope.
- Concurrent tasks -> separate branches/worktrees; isolate shared resources too. If dependent or unsafe to isolate, work
  sequentially. Reverify after integration.
- Another session may be editing the same checkout. Check branch, HEAD, staged, unstaged, and untracked changes at
  the start. Recheck affected files before writing and before reporting results. Preserve unfamiliar edits, including
  new changes in files you touched. If work overlaps, isolate it or pause only the conflicting part.

## Changes

- Local development servers -> prefer an unused, uncommon high port per project. Keep standard ports and common dev
  defaults (e.g., 80, 443, 3000, 5173, 8000, 8080) free for ad hoc tests unless explicitly requested or required.
  For automated tests that do not need a fixed port, let the OS assign one (port 0).
- Unless the user or project specifies otherwise, assume current stable browsers and software. Use modern APIs,
  tools, and optimizations when they simplify the work or improve performance. Do not target Internet Explorer or
  add legacy fallbacks unless required.
- Do not vendor third-party code/assets/binaries/dependency trees unless explicitly requested. Use package managers or
  pinned upstream fetches; store declarations and project-owned overrides, not downloaded payloads.
- Vendor-specific assets (e.g. Apple emoji) -> prefer native assets, a CDN, a package, or a pinned fetch over repository
  copies. For any rare exception, compare alternatives and tradeoffs, explain why a copy is proposed, verify
  redistribution rights, and ask the user to explicitly approve adding the specific files to the repository, even if
  requested.
- Use the smallest clear implementation: direct control flow and idiomatic code. Reduce concepts/special
  cases before lines; never sacrifice correctness or readability.
- Give variables, functions, types, modules, files, and other code elements names that state their purpose without
  ambiguity.
- Never create a project folder named `utils` or use another vague catch-all name such as `helpers` or `misc`. Name
  folders for the feature, domain, or responsibility they contain.
- Do not use comments in source code, scripts, or templates, except rustdoc required by the [Rust rules](rust.md).
  This ban includes other doc comments and tool directives written as comments.
- Keep behavior consistent across supported OSes and prefer shared code. Use OS-specific code or exclusions only for an
  explicit requirement or a verified platform constraint; explain why. Do not skip an OS merely because a cleanup target
  is usually absent there if removal already handles missing targets.
- For “my projects”, check project instructions, remotes, upstream metadata and authorship history. A local checkout,
  write access or ownership of a fork alone does not establish main authorship. Evaluate the upstream separately.
- User-owned -> optimize design within scope, not diff size. Make breaking changes only when the task requires them.
  Before discarding existing user data or making it unreadable, explain the impact and get approval. Do not add
  compatibility shims, migration layers, or legacy fallbacks unless requested.
- External -> smallest correct, maintainable, reviewable change following project conventions/compatibility. Include
  necessary tests/docs; avoid unrelated refactoring, formatting, dependencies, and speculation. Ask before scope
  expansion or unrequested breaking changes.
- Add abstractions/wrappers/layers/options/files only to clarify required implementation and maintenance, not just
  remove repetition. Keep small duplication rather than flags, callbacks, or unrelated coupling; follow mandatory
  conventions.
- Before adding another place to store information or define behavior, identify what already owns it. Reuse that source
  if it meets the requirement. If you need a second source, explain why and define how to keep them in sync.
- Default to the minimal in-scope approach. For external changes touching more than about five files, notify the user
  before editing. If a broader approach is worth considering, explain the tradeoffs and get approval before taking it.
- “Perfect,” “long-term,” “generic,” or “must never break anything” do not authorize extra platforms/tiers/modes/config.
  Implement the stated need; future ideas -> one-line notes.
- Use named choices/domain types against plausible confusion. Validate invariants once at the trusted boundary; prevent
  mutation bypasses and keep passive data simple.
- Add state machines, caches, race handling, retries, timeouts, or other guards only when a requirement, observed
  failure, or verified contract or constraint shows a need. Identify where the handling belongs and use the simplest
  fix. Synthetic tests and hypothetical dependencies alone do not justify guards or tests. Always handle untrusted
  input, credential disclosure, and data-loss paths.
- When told something is over-designed, remove unnecessary complexity. If simplifying would drop required behavior,
  explain the tradeoff and ask before dropping it.
- Preserve interfaces unless changes are required; fix shared causes and never hide errors.
- Use idiomatic failure handling with useful context/preserved causes; expose no secrets in errors, logs, or debug
  output.
- Use deterministic scoped resource cleanup; expose cleanup failures when callers need them.
- Required observable order -> guaranteed API or explicit sort, never unspecified iteration.
- Supported-input overflow/precision risks -> suitable types/checks and explicit lossy conversions.
- Keep locks short; avoid unknown callbacks/suspension while locked unless necessary. Keep blocking work off event loops
  when responsiveness matters.
- Use fitting standard interfaces/protocols; honor equality, ordering, and hashing contracts.
- Ports -> preserve observable behavior, failures, and order unless asked otherwise. Use existing tests; report
  deliberate differences.
- Config keys, flags, and defaults -> trace affected loaders, examples, CI, deployment, tests, and docs. Update in-scope
  references and report any required operator migration or docs change left out of scope.
- Once a migration has shipped or run in a persistent or shared environment, fix forward with a new migration. For
  schema changes, verify fresh setup and upgrade from representative prior data on a disposable database when practical.

## Reporting

- If the final reply is short, briefly explain what you did to get the result. Name the relevant code or configuration
  changes, and omit routine steps.
