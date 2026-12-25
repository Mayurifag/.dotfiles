# General Coding

## Before Editing

- Check branch, HEAD, index, unstaged and untracked work first. Recheck affected files before writing and reporting.
  Preserve unfamiliar edits, including concurrent changes to your files. Isolate conflicts or pause only affected work.
- Use separate branches/worktrees and resources for concurrent tasks. Run dependent or inseparable work sequentially.
  Verify after integration.
- Trace affected code, callers, exports, tests, fixtures and config. List requirements (names, behavior, placement,
  scope, exclusions). Plan checks now and verify each requirement before finishing.
- Check compatibility, disclosure and data loss. Resolve assumptions from requirements and code. Explain and ask before
  broad changes or consequential ambiguous choices. For large tasks, map dependencies and verify end-to-end slices
  when practical. Record incidental findings without expanding scope.
- Test design, edits or review -> `general-coding/tests.md`
- Evaluating or changing dependencies, tooling, pins, lockfiles, exclusions, workarounds or suppressions
  (not just running tools) -> `general-coding/dependencies.md`
- Adding third-party code, binaries or assets, including vendor-specific material -> `general-coding/vendor.md`

## Ownership and Scope

- For “my projects”, verify main authorship from instructions, remotes, upstream metadata and history. Check upstream
  separately. A checkout, write access or fork ownership is insufficient.
- User-owned: optimize design within scope over diff size. Break compatibility only when required. Explain the impact
  and get approval before discarding user data or making it unreadable. No shims, migration layers or legacy fallbacks
  unless requested.
- External: make the smallest correct, maintainable, reviewable change. Follow project conventions and compatibility.
  Include needed tests/docs. Avoid unrelated refactors, formatting, dependencies and speculation. Notify before editing
  more than about five files. Explain tradeoffs and get approval before broadening scope or unrequested breaking changes.
- Default to the minimal scope. “Perfect,” “long-term,” “generic” and “must never break anything” do not authorize extra
  platforms, tiers, modes or settings. Limit future ideas to one line.

## Implementation

- Write direct, idiomatic code. Simplify concepts before shortening code. Name elements by purpose. Never create
  catch-all folders such as `utils`, `helpers` or `misc`.
- No comments in code, scripts or templates, including doc comments and tool directives, except rustdoc required by
  the [Rust rules](rust.md).
- Keep each fact or behavior in one place. Justify any second source and explain how to keep it in sync. Add layers,
  files or options only for clarity. Prefer small duplication to flags, callbacks or coupling unrelated code.
  When asked to simplify, remove excess complexity. Explain and ask before dropping required behavior.
- Use named choices or domain types where confusion is plausible. Validate once at the trust boundary, prevent mutation
  bypasses and keep passive data simple. Always handle untrusted input, disclosure and data loss.
- Add guards, retries, timeouts, caches, race handling or state machines only for a requirement, observed failure or
  verified constraint. Fix the cause at its owner. Synthetic tests and hypothetical dependencies alone do not justify
  guards or tests.
- Preserve interfaces unless changes are required. Keep error context and causes. Never hide errors or expose secrets
  in errors, logs or debug output. Release resources deterministically and report cleanup failures callers need.
- Guarantee observable order by API or sorting. Handle supported overflow and precision risks with suitable types or
  checks. Make lossy conversions explicit. Use standard protocols and honor equality, ordering and hashing contracts.
- Keep locks short. Avoid suspension or unknown callbacks under lock unless necessary. Keep blocking work off responsive
  event loops.

## When Applicable

- Target current stable software and browsers by default. Prefer modern APIs and tools when simpler or faster.
  Support IE or legacy fallbacks only when required.
- Local servers: prefer an unused, uncommon high port per project. Reserve standard and common dev ports unless
  requested or required. In tests, use port 0 when possible.
- Share code and behavior across supported OSes. Justify platform exceptions with a requirement or verified limit.
  If cleanup handles missing targets, run it even where targets are usually absent.
- When porting software, preserve behavior, errors and order unless asked otherwise. Use existing tests and report
  deliberate differences.
- Config keys, flags or defaults: trace loaders, examples, CI, deployment, tests and docs. Update in-scope references
  and report remaining operator or docs changes.
- Before estimating migrations or giving instructions, check integration links, authorized deployed config and built-in
  migration tools. State uncertainties. Once a migration ships or runs in a persistent or shared environment, correct
  it with a new migration. Test fresh schemas and representative upgrades on a disposable database when practical.

## Verification

- Exercise changed user flows through the real interface when safe and practical. Source reads and unit checks
  cannot prove end-to-end behavior.
- Prefer standard tools and safe, acceptably stale results to custom synchronization. Check existing WSL, container or
  remote options before declaring checks unavailable. Temporary installs -> `installation.md`.
- Reproduce bugs first and recheck the original scenario when practical. Prefer existing regression tests. Separate
  observations from hypotheses and test competing causes. For intermittent failures, record conditions and sample
  counts. Compare rates when practical. A few passes prove little.
- For refactors, compare observable contracts before and after when practical. Check relevant supported configurations;
  some options conflict. Check for missed requirements, unintended edits and plausible regressions. Verify findings.
- Run standard repository checks. Inspect the summary before reporting a pass. Fix lint causes. Never bypass checks
  with ignores, exclusions, weaker rules or inline suppressions. For a verified requirement conflict, show it and ask
  before adding a minimal exception. Review new suppressions even when CI passes.
- If a lint runner transforms source, verify changes with failing input. Require a nonzero exit and the original
  filename and line. After browser module export changes, test a normal reload in an existing tab with the old
  dependency cached.
- Material performance risk or nontrivial optimization -> `performance.md`. Prefer simplicity when speed suffices
  unless requirements or repo rules prioritize further gains.
- Add checks only for distinct plausible failures or decisions. Stop after required and proportionate risk-based checks.
  Report coverage, failures, relevant skips and material gaps with reasons.
