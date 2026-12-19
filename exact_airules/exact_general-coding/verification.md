# Verification

## Plan and Check

- Choose requirement-based checks before implementation. Verify changed user-facing scenarios through the real interface
  when safe and practical. A source read verifies source state, not runtime behavior. Unit checks alone do not prove
  end-to-end behavior.
- Prefer standard tools and acceptable stale results over custom synchronization when safe. Before declaring verification
  unavailable, check existing WSL, container, or remote environments. Temporary tools -> `~/airules/installation.md`.
- Bugs -> reproduce first when practical. Separate observations from hypotheses and use discriminating experiments for
  uncertain causes. Recheck the original scenario when possible. Prefer existing regression tests.
- Intermittent failures -> record conditions and sample counts. Compare before and after rates when practical. A few
  passes are not proof of a fix. Refactors -> check observable contracts before and after when practical.
- Check relevant supported configurations when practical; optional features may be mutually exclusive. Review for missed
  requirements, unintended edits, and plausible regressions. Confirm findings with evidence.
- Run standard repository checks. Inspect the runner's summary before reporting a pass.
- Fix the cause of each lint finding. Do not add ignores, exclude files, weaken rules, or use inline suppressions
  to make checks pass. If a rule conflicts with a verified requirement, show the conflict and ask before adding
  the smallest necessary exception. In reviews, check new suppressions even when CI passes.
- When changing a lint runner that transforms source, verify that a failing input returns a nonzero exit and reports
  the original filename and line number.
- When a browser module’s exports change, verify that an existing tab loads the update on an ordinary reload with the
  previous dependency cached.
- Add a check only if it can expose a distinct, plausible failure or change a decision. Stop when required checks and
  proportionate risk-based verification are complete. Report what the checks cover, failures, relevant skips, and
  material gaps with reasons.
- Material performance risks or nontrivial optimizations -> `~/airules/performance.md`. Prefer simpler code when
  performance is sufficient, unless repository rules or requirements prioritize further gains.

## Tests

- Derive expectations from required observable behavior, established contracts, or concrete regressions, not from the
  implementation under test. Identify the realistic defect each new test can catch. Skip duplicate protection,
  implementation-only checks, and impossible states.
- For a bug fix, when practical, confirm the regression test fails for the intended reason before the fix and passes
  afterward. Otherwise check that a plausible incorrect implementation fails it, or report the gap.
- Extend existing tests first. Use the smallest meaningful setup. For an untested project, use direct verification
  unless the user asks for permanent tests, fixtures, mocks, or frameworks.
- Use the lowest-cost interface that exposes the failure. Test interaction defects through integration or end-to-end
  checks. Mock external boundaries only when needed, and do not mock away the behavior under test.
- Do not add tests to meet count, line, or coverage targets. Do not weaken assertions, change expectations, or bypass
  behavior merely to pass. Explain changes to expectations that a requirement justifies.
