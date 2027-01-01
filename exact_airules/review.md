# Reviews and Audits

Verify findings. Fix confirmed issues in scope unless the user requests a read-only review.

## Select the Scope

- Read the full in-scope diff: commits ahead of base, pending edits and untracked files. Trace callers, callees,
  tests and config.
- Unless scope is limited, inventory each repo, including hidden and untracked files. Read all project-owned code,
  tests, scripts, templates, migrations, config, build, CI and deployment files, even unchanged ones. Trace flows
  across modules and dependencies. Review in risk order. Track batches against the inventory. Searches, diffs and
  passing tests cannot prove coverage. Report unread files and reasons per repo.
- Ownership and verification -> `general-coding.md`. Confirm main maintainership through the user, project records
  or sustained upstream reviews and releases. Write access alone is insufficient. If unsure, use external rules.
- Preserve unrelated work, security, accessibility and compatibility. Ask before removing supported behavior,
  changing public contracts or expanding scope.
- Assess design, correctness, deletion and performance separately where relevant. Test review -> `general-coding/tests.md`.
  Visual design -> `design.md`.

## Requested Guides and Reports

- When asked to show changes for review, use Plannotator `submit_guide` unless another format is specified.
  A request to review code yourself does not qualify. Keep discussion and status in chat. Act on feedback immediately,
  verify fixes and report in chat. Archive finished reviews silently.
- First or full guide -> `review/guided.md`
- Follow-up or feedback fixes -> `review/followup.md`
- Preparing a Plannotator snapshot or sending a guide -> `review/delivery.md`
- Debt reports: follow repo markers such as `shortcut:` or legacy tags. Give location, limitation and revisit trigger.
  Never invent owners or thresholds.

## Design and Simplification

- Would we add this today? Compare doing nothing, reuse and the simplest adequate design. Try removing whole layers
  first. Keep branches, dependencies, options, tests and artifacts only for current needs, supported behavior,
  measured benefits or verified boundaries.
- For my projects or where I am main maintainer, assess the flow as a new design. Trace a typical change from caller
  to decision. Fix scattered rules, hidden effects, unclear flow and needless coupling even if tests pass. Give each
  rule and mutable value one owner. Derive values when practical.
- In those projects, refactor coupled code even for a large diff. Split independent responsibilities. Merge parts
  that change together. Verify no supported external consumers before simplifying private interfaces and callers.
  Never keep adapters just to reduce the diff.
- Weigh each abstraction against what callers must learn, configure, synchronize and test. Prefer direct code and
  defaults to leaky or speculative layers. Compare sibling flows. Unify coupled variants with shared invariants.
  Allow small duplication to keep unrelated behavior independent.
- For unexplained workarounds or recurring fixes, check history and revalidate the constraint. Fix shared causes.
  Separate necessary boundary checks from compensation. Show how the fix makes changes or verification easier.
- Before removing dead paths, wrappers, duplicate state or validation, speculative options and obsolete fallbacks,
  check callers, tests, config, fixtures, generated integrations and dynamic references. Complete removals across code,
  tests, docs, config, dependencies and deployment.
- Compare new and retained custom code with the best maintained alternative: behavior, code removed, dependencies
  and upkeep. For substantial work, check built-ins and open source first. Exclude proprietary freeware, trials and
  equally complex wrappers. Verify limits. Measure gains when practical, label estimates and explain unmeasured gains.
  Keep custom code only for verified benefits worth its upkeep. If none fits, list options checked. For upstream gaps,
  link an issue or say whether to file one. Ask before posting.
- Challenge disproportionate upkeep. Flag costly, little-used features, scripts and integrations. Cite evidence or
  note unknown usage. Explain who would lose what and which code or recurring work would disappear.
- During cleanup, test all in-scope lint suppressions, disabled rules and exclusions. Remove or narrow them, rerun
  lint and verify affected rules and files ran. Fix causes. Justify any minimal exception with a verified need.
  Remove redundant tests and tests of mocks alone, internals or impossible states. Keep synthetic tests only for
  reachable workflows or distinct supported invariants.

## Resource Costs

- Check startup, typical use, peak load, repeated use and return to idle. Minimize idle RAM, CPU, wakeups, polling,
  timers, imports, initialization and retained memory. For services, use several days of trends if available. Report
  short-test limits. Distinguish leaks from allocator retention and reclaimable filesystem cache.
- Prefer streaming and bounded concurrency. Check unused prefetches, redundant allocations, copies, computation,
  requests and downloads. Check duplicate state, processes and low-value dependencies per account, user, worker and instance.
- Bound caches, queues, logs, temporary files and history. Verify automatic cleanup and release of connections,
  descriptors, threads and tasks in normal use, cancellation, failure and shutdown.
- Consider disk caches only for measured RAM savings worth the latency, space and writes. Minimize latency and writes,
  limit size and verify regular automatic eviction of stale or unused entries. Preserve privacy and correctness.
- Compare meaningful changes under equivalent conditions per `performance.md`. Report savings and tradeoffs.
  Preserve functionality, reliability and responsiveness. Avoid speculative complexity for negligible gains.

## Evidence

- Give existing tests little weight. A passing suite never verifies a review finding or fix by itself. Tests can
  repeat the implementation's mistakes. Derive expected behavior independently from user requirements and callers.
  Check what the assertions would miss. Reproduce the failure and inspect the resulting state after the fix.
  When direct verification is unsafe or impractical, trace the code and report what remains unverified.
- Prioritize correctness, security, data loss, races, failure handling and risky gaps. Try to disprove bugs by tracing
  guards, callers, runtime config and tests. Reproduce with realistic entry points and state or prove a reachable
  trigger under supported behavior. Otherwise report only material gaps. A review can have no findings.
- Include malformed or adversarial inputs that can cross a trust boundary. Bypassing validation, calling private
  internals or relying on impossible or unsupported states cannot establish a bug.
- Exercise high-risk paths through real entry points. Verify resulting state after failure and recovery, including
  interrupted writes, retries and cleanup where relevant. Resolve material uncertainty with targeted experiments.
  Measure plausible bottlenecks on representative workloads per `performance.md`. Prefer eliminating work.
- Security findings: trace entry point, trust boundary, prerequisites and impact. Use authorized harmless reproductions
  and negative controls when practical. Label unverified impact. For novelty, check accessible prior findings and public
  advisories. Report search gaps.

## Finish

- Reassess the full flow independently of the diff. Check how fixes interact. Remove or justify complexity moved
  to callers, tests, config or operations.
- After a nontrivial rewrite, identify the likeliest missed regression. Exercise the real entry point when practical.
  Add a test only for distinct behavior. Rerun relevant checks after edits. Revisit requirements, entry points and
  conclusions after material fixes or changed assumptions or coverage.
- Finish requested coverage. Limit optimization experiments per `performance.md`, not reviews by time or pass count.
  Stop checks that cannot affect a decision. Report what you tested, measured or could not cover.
- If avoidable work remains, name the behavior, measurement or scope boundary preventing removal. For changes needing
  approval, explain what disappears and what changes for callers. Never invent a removal candidate.
- Lead with changes and observed behavior. Report suite results separately. For read-only or blocked work, rank
  findings by severity and preserve numbering in follow-ups. Give `path:line`, trigger or maintenance cost, impact,
  evidence and simplest adequate fix. State required decisions and recommend a default when practical. Skip cosmetic nits.
