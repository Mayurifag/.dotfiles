# Reviews and Audits

When the user asks for a review, audit, cleanup, or equivalent work, verify and fix confirmed issues within scope.
An explicit read-only request overrides the edit default.

## Guided Review

- When I ask to see code changes for my review, use Plannotator Inbox unless I specify another format.
  First round or requested full review -> `review/guided.md`.
- Follow-up to a reviewed change, including fixes from a review thread -> `review/followup.md`.
- A request to review the code yourself does not by itself request an Inbox review.

## Scope

- Review all project-owned code in each requested repository unless the user limits the review to a change, feature,
  or other scope. Use risk to set the order of review, not to skip code.
- Read the full in-scope diff, including pending work, commits ahead of base, and untracked files. Trace affected
  callers, callees, tests, and config.
- Check ownership per `~/airules/general-coding.md`. Confirm main maintainer status from the user, project records,
  or sustained upstream review and release history. Write access alone is insufficient. Use external-contribution
  limits for other or uncertain projects.
- Preserve unrelated work, supported behavior, security, accessibility, and compatibility. Ask before dropping
  requested behavior, changing public contracts, or widening scope.
- Review design, correctness, deletion, and performance separately where relevant.

## Maintainer Review

For my projects and repositories where I am the main maintainer:

- Start with the need. Would we add this today? Compare doing nothing, reusing existing behavior, and the simplest
  design that meets the requirement. Challenge features whose upkeep outweighs their benefit.
- Judge the whole affected flow as if proposed today. Trace a typical change from the caller to the code that owns
  the decision. Fix scattered rules, hidden side effects, unclear control flow, and needless coupling even when
  tests pass. Give each rule and each piece of mutable state one clear owner. Derive values when practical.
- Weigh the work an abstraction saves callers against what they must learn, configure, synchronize, and test.
  Remove layers that expose their own internals or make common operations harder to use correctly. Prefer direct
  code and sensible defaults to frameworks, options, or extension points for hypothetical needs.
- When a workaround has no clear purpose or fixes recur, check relevant Git history for the original constraint.
  Verify it still applies. Fix the shared cause instead of adding another exception.
- Replace flawed implementations and refactor directly coupled existing code without asking solely because the
  diff is large. Split files by independent responsibility. Merge fragments that must be understood and changed
  together. Optimize for ease of reasoning and change, not file count or line limits.
- Simplify private interfaces and update callers together. Verify there are no supported external consumers first.
  Do not keep adapters or aliases to minimize the diff.

## Simplification

- Try deletion first. Sketch the simplest implementation for each affected flow. Challenge every layer, branch,
  dependency, option, test, and artifact. Keep it only when a current requirement, supported behavior, measured
  benefit, or verified boundary justifies its cost. Prefer removing a whole layer to shortening its implementation.
- Remove dead paths, pass-through wrappers, duplicate state or validation, speculative options, and obsolete
  fallbacks. Check callers, tests, config, fixtures, generated integrations, and dynamic references before deletion.
  Complete removals across code, tests, docs, config, dependencies, and deployment artifacts.
- During cleanup, test new and existing lint suppressions in scope, including inline directives, disabled rules, and
  file exclusions. Remove or narrow them and rerun lint. Verify that lint checks the affected rules and files. Fix
  valid findings at the source. Keep only the smallest exception needed for a verified requirement and explain why.
- Compare sibling modules and analogous flows for duplicate concepts and competing implementations. Consolidate
  directly coupled variants when they share responsibility and invariants. Keep small duplication when sharing
  would couple unrelated behavior.
- For custom solutions you add or keep, compare the best maintained alternative on behavior, code removed,
  dependencies, and upkeep. For substantial code, check built-ins and open-source alternatives first. Do not count
  proprietary freeware, trials, or wrappers that keep the same complexity. Verify limitations and measure gains when
  practical; label estimates and explain gains you cannot quantify. Keep custom code only when its verified benefit
  justifies owning it. If no option fits, say what you checked. For verified upstream gaps, link a related issue or say
  whether to file one; ask before posting.
- Flag rarely used features, scripts, or integrations that cost a lot to maintain as removal candidates. Cite evidence
  for usage and upkeep; if usage is unknown, say so. Explain who would lose what and what code or recurring work would
  disappear. Ask before removing supported behavior.

## Resource Efficiency

- Minimize idle RAM, CPU use, background activity, and unnecessary wakeups. Check for needless polling and timers.
- Check startup, typical use, peak load, repeated workloads, and return to idle. Look for unnecessary imports,
  initialization, and memory retained after one-time work.
- For long-running services, check resource trends over several days when data is available. If only short tests
  are practical, report that limit. Distinguish leaks from allocator retention and reclaimable filesystem cache.
- Prefer streaming and bounded concurrency. Avoid redundant allocations, copies, computation, requests, and
  downloads. Check whether prefetched data gets used.
- Keep caches, queues, logs, temporary files, and retained history bounded. Verify automatic cleanup of obsolete
  data and release of connections, file descriptors, threads, and tasks during normal use, cancellation, failure,
  and shutdown.
- Consider disk caches when measured RAM savings justify the latency, disk space, and write overhead. Keep latency
  low, set a modest size limit, and verify automatic, regular eviction of stale or unused entries. Preserve privacy
  and cache correctness. Avoid redundant writes.
- Check resource costs per account, user, worker, and instance. Look for duplicated state, unnecessary background
  processes, and heavy dependencies that provide little benefit.
- Measure meaningful changes before and after under equivalent conditions per `performance.md`. Report savings and
  tradeoffs. Preserve functionality, reliability, and responsiveness. Avoid speculative optimization and complexity
  with negligible measured benefit.

## Evidence and Verification

- Follow `~/airules/general-coding/verification.md` for checks and `~/airules/design.md` for visual design. Prioritize
  correctness, security, data loss, races, failure handling, and risky untested behavior.
- Before fixing or reporting a suspected bug, try to disprove it. Trace callers, guards, runtime config, and tests.
  Reproduce it through a normal or production-equivalent entry point with realistic data and state, or prove it
  from reachable code and supported behavior. Without either, report only material verification gaps.
- Require a real trigger. Include malformed or adversarial input that can cross a trust boundary. Tests that bypass
  validation, call private internals, or rely on impossible state or unsupported behavior cannot establish a bug.
  Do not invent a failing case. A review with no confirmed findings is successful.
- During cleanup, remove tests that only verify mocks, private internals, impossible state, or behavior already protected
  elsewhere. Keep synthetic tests only when they model a reachable real-world workflow or protect a distinct supported
  invariant.
- For design and cleanup findings, show what is harder to change or verify and how the fix reduces that cost.
  Trace special cases to their root cause. Distinguish necessary boundary handling from avoidable compensation.
- Exercise high-risk paths through real entry points. Check failure and recovery, including interrupted writes,
  retries, and cleanup where relevant. Verify the resulting state, not just the error.
- Use targeted experiments to resolve material uncertainty. Measure plausible bottlenecks on representative
  workloads per `performance.md`. Fix proven problems. Prefer eliminating work to making it faster.
- Novelty claims -> check accessible prior findings and relevant public advisories; report search gaps.
- Security findings -> trace entry point, trust boundary, prerequisites, and impact. Use authorized, harmless
  reproductions and negative controls when practical; label unverified impact.

## Final Review

- Review the resulting flow independently of the diff. Challenge your own fixes as strictly as the original code.
  Check whether the changes work together. If a fix only moved complexity into callers, tests, config, or operations,
  simplify it again or justify the tradeoff.
- After a nontrivial rewrite, identify the most plausible regression that existing checks would miss. Exercise it
  through the real entry point when practical. Keep a new test only if it protects distinct behavior.
- Rerun relevant checks after edits. After material fixes or if assumptions or coverage change, revisit the original
  requirements, entry points, and earlier conclusions. Do not repeat checks that cannot add evidence. Bound optimization
  experiments per `performance.md`, not the review by time or pass count.
- Finish the requested coverage before stopping. Stop testing when further checks are unlikely to change a decision.
  If blocked, continue independent work. Report what you exercised, measured, and could not verify.
- If evidence reveals a larger remaining layer or source of avoidable work in the affected flow, state the supported
  behavior, measurement, or scope boundary that prevents its removal. If the best cleanup needs approval, say what
  would disappear and what would change for callers. Do not invent a removal candidate to complete the review.
- Lead with what changed and what passed. For read-only reviews or blocked work, rank findings by severity and keep
  numbers stable in follow-ups. Give `path:line`, trigger or maintenance cost, impact, evidence, and the simplest
  adequate fix. Name required decisions, recommend a default when practical, and skip cosmetic nits.

## Repository Reviews and Audits

- Inventory tracked and untracked project files, including hidden files. Read and review every project-owned source
  file, test, script, template, migration, configuration, build, CI, and deployment file, including unchanged files.
- Trace complete flows across modules and dependencies. For large repositories, work in batches and track coverage
  against the inventory. A diff, search, or passing test suite does not establish full coverage.
- Account for each repository separately. Name any unread code and the reason. Report a partial review as partial.

## Debt Reports

- On request, find deferrals using repo conventions (`shortcut:`, legacy markers). Report location, limitation, revisit
  trigger. Never invent owners or thresholds.
