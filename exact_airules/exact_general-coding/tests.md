# Tests

- Before testing installation, deployment or cleanup scripts, isolate every side-effecting command and fail closed
  if an unmocked command can reach the host.
- Derive expectations from observable requirements, established contracts or concrete regressions, not implementation.
  Identify the realistic defect each new test catches. Skip duplicate protection, private details and impossible states.
- For fixes, show that the test fails for the right reason before the fix and passes afterward when practical.
  Otherwise check that a plausible wrong implementation fails it or report the gap.
- Extend existing tests first. Keep setup minimal. For untested projects, verify directly unless the user asks for
  permanent tests, fixtures, mocks or frameworks.
- Choose the cheapest interface that exposes the failure. Test interactions through integration or end-to-end checks.
  Mock external boundaries only when needed. Preserve the behavior under test.
- Never add tests to meet count, line or coverage targets. Do not weaken assertions, change expectations or bypass
  behavior merely to pass. Explain requirement-driven changes to expectations.
