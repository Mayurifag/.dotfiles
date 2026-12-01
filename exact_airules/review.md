# Reviews and Audits

When the user says “review,” “clean the slop,” or asks for equivalent work, use these defaults. An explicit read-only
request overrides the edit default.

- Determine scope first:
  - Unstaged/staged changes or commits ahead of base (not in main/master) -> review the diff and related callers,
    callees, tests, and config.
  - Clean tree, no commits ahead of base -> review the relevant codebase: entry points, high-risk flows,
    packages/modules.
- Use an aggressive deletion-first standard. Treat each owned line, layer, branch, dependency, compatibility shim,
  option, test, and artifact in scope as a removal candidate. Do not keep code because it works, has tests, is familiar,
  or makes the diff smaller. Keep it only when a current requirement, supported behavior, measured benefit, or verified
  boundary justifies its maintenance cost. Complete each removal across callers, tests, docs, config, dependencies, and
  deployment artifacts. Do not leave dead aliases, toggles, migration code, or comments.
- Read every line in scope. For each affected flow, sketch the simplest implementation that meets current requirements.
  Clean the slop before polishing: remove dead paths, pass-through wrappers, duplicate state or validation, speculative
  options, obsolete fallbacks, and tests that duplicate protection or only pin removed internals. Prefer removing a
  whole layer to shortening its implementation. Aim to reduce the lines of code we own and maintain, not to squeeze
  the same logic into fewer lines. Include directly coupled pre-existing code when the same simplification needs it.
  Preserve supported behavior, security, accessibility, and compatibility. Ask before changing public contracts or
  widening scope.
- Search nearby and analogous code for structural similarity, not only exact text. Compare sibling modules, repeated
  flows, alternative implementations, and duplicated domain concepts. Use these comparisons to challenge boundaries
  and ownership: adopt the simplest existing design or simplify variants together when this removes duplicate
  ownership or unnecessary layers. Prefer one clear owner and fewer layers to a new generic abstraction. Share code
  only when the cases have the same responsibility and invariants; do not abstract superficial similarity or
  speculative reuse. Include directly coupled consolidation in scope. Ask before a broader architectural rewrite, and
  state what code or layers it would remove.
- Check built-in features and existing tools first. For substantial custom code, look for free and open-source
  applications, command-line tools, scripts, and libraries that could replace it. Recommend verified fits and say what
  code they would remove, what behavior would change, and what maintenance or dependencies they would add. Do not
  count paid trials, proprietary freeware, or a wrapper that keeps the same complexity as equivalent replacements.
- Flag rarely used features, scripts, or integrations that cost a lot to maintain as removal candidates. Cite evidence
  for usage and upkeep; if usage is unknown, say so. Explain who would lose what and what code or recurring work would
  disappear. Ask before removing supported behavior.
- Within the affected flow, change private interfaces and update all affected callers together when that removes more
  complexity. Do not keep an adapter or alias solely to minimize the diff. Verify that the interface has no supported
  external consumers before removing it.
- Recheck coding, design, and verification rules. Prioritize correctness, security, data loss, races, failure handling,
  and risky untested behavior. Treat each potential defect as unconfirmed until evidence establishes it. Before
  reporting or fixing it, try to falsify it by tracing supported entry points, callers, guards, runtime config, and
  tests. Count it as a finding only when it is reproduced through a normal or production-equivalent entry point with
  realistic data and state, or proven from reachable code and specified or supported behavior. The trigger must be
  possible in a supported real-world workflow. This includes malformed or adversarial input that can cross an actual
  trust boundary, but excludes impossible state created by bypassing that boundary.
- Treat repository tests as evidence only when they represent such a real-world trigger. A test or mock that calls
  private internals, bypasses production validation or boundaries, creates impossible state, or relies on unsupported
  behavior does not establish a finding. Do not add a contrived test solely to make a hypothetical scenario fail. If
  neither reproduction nor proof is available, omit the candidate from findings; report it only as a material
  verification gap when the uncertainty itself has impact. A review with no confirmed findings is successful.
- During cleanup, remove tests that only verify mocks, private internals, impossible state, or behavior already protected
  elsewhere. Keep synthetic tests only when they model a reachable real-world workflow or protect a distinct supported
  invariant.
- Require concrete evidence of maintenance cost for cleanup findings and representative measurements for performance
  findings. Trace workarounds, duplicated state, and special cases to their root cause; distinguish necessary boundary
  handling from avoidable compensation. Before removing unused code, check callers, tests, config, fixtures, generated
  integrations, and dynamic references.
- A review request authorizes safe, in-scope fixes. Fix confirmed defects and rule violations, remove unnecessary
  complexity, and apply verified improvements. Fix the root cause instead of adding another workaround. Preserve
  unrelated work; ask before consequential changes that need approval or work outside the requested scope.
- Cover correctness, deletion-first cleanup, and performance once within the defined scope. Trace affected paths for
  avoidable work such as repeated I/O, extra passes, needless allocations, and contention. Measure plausible, material
  bottlenecks on representative workloads per `performance.md`; fix only those supported by evidence. After edits,
  rerun relevant checks and inspect the resulting diff and directly affected paths for regressions. Repeat analysis only
  when this verification produces new concrete evidence. Stop when confirmed in-scope findings are fixed and checks
  pass, or when a blocker prevents further progress. Do not continue searching to manufacture more findings. Report
  what you measured and any material gaps.
- After a nontrivial rewrite, identify the most plausible regression that existing checks would miss. Exercise it
  through the real entry point when practical. Keep a new test only if it protects distinct behavior.
- If evidence reveals a larger remaining layer or source of avoidable work in the affected flow, state the supported
  behavior, measurement, or scope boundary that prevents its removal. If the best cleanup needs approval, say what
  would disappear and what would change for callers. Do not invent a removal candidate to complete the review.
- Novelty claims -> check accessible prior findings and relevant public advisories; report search gaps.
- Security findings -> trace entry point, trust boundary, prerequisites, and impact. Use authorized, harmless
  reproductions and negative controls when practical; label unverified impact.
- Report after the review. Lead with what changed and what passed. Do not report a fixable in-scope finding instead of
  fixing it. For read-only reviews or blocked work, rank unresolved findings by severity and keep numbers stable in
  follow-ups. Give `path:line`, trigger, impact, evidence, and the smallest adequate fix. Name material coverage gaps or
  required decisions, recommend a default when practical, and skip cosmetic nits. Do not present an unverified
  plausible scenario as a finding.

## Repository Audits

- Map entry points, dependencies, build/deploy config, and tests. Inspect complete high-risk flows (auth, untrusted
  input, money, writes, jobs, shared state). Name unread areas when full coverage is impractical.

## Debt Reports

- On request, find deferrals using repo conventions (`shortcut:`, legacy markers). Report location, limitation, revisit
  trigger. Never invent owners or thresholds.
