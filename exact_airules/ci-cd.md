# CI/CD

## Required checks

- Preserve required checks, lint rules, type strictness, test coverage and release gates. Never mask failures with
  retries, longer timeouts, skipped tests, `|| true` or `continue-on-error`. Diagnose intermittent failures.
- Show a local command to reproduce each failure and the file and line when available. When grouping independent
  checks, report each failure and fail the job if any check fails.
- Before replacing a tool, run both on the same revision. Compare file and test lists, diagnostics and
  suppressions. Explain differences and verify that the replacement catches known failures.
- Run the full suite on PRs unless a separate required check runs it before merge. With a merge queue, verify that
  required checks run on the queued revision (`merge_group` on GitHub Actions).
- For diff-based selection, fetch enough history to find the merge base. Run the full suite if the diff or dependency
  graph is incomplete or shared inputs change (lockfiles, build config, schemas, migrations, workflows).
  Verify that filtered PRs still get required results. In an isolated checkout, introduce a regression in a shared
  dependency and confirm that a dependent test runs and fails.
- When sharding, isolate state, databases and ports. Balance by measured duration, include new files and compare
  the combined list of executed tests with full discovery. Check for omissions and unintended duplicates.

## CI optimization

- Follow `~/airules/performance.md`. Use project budgets first. For PR feedback, aim for p50 under 30 s and p95
  under 60 s from trigger to required results, including queue time. Never publish or deploy just to benchmark.
- For a CI speed audit, sample up to 150 recent comparable PR runs (`gh` on GitHub). Count and exclude cancelled,
  unfinished and rerun attempts. Separate passing and failing runs. Report sample sizes and flag unreliable percentiles.
  If history is unavailable, time the same commands locally three times when practical. Label local results separately.
- Trace the critical path. Where data permits, report p50 and p95 per job for queue wait, checkout and setup, cache
  restore and save, build, tests and uploads. Prioritize delays by time saved per run and weekly frequency.
- Check for duplicate triggers (`push` and `pull_request`), repeated setup and checks repeated inside builds.
  Cancel superseded checks only for the same branch or PR. Never cancel an active publish or deployment.
- Run independent checks in parallel when the time saved justifies extra setup and runner use. Group short checks
  when setup dominates. Profile slow steps and tune worker counts before adding shards.
- Verify that a cold build passes. Keep caches only if reuse saves more than restore and save cost at the observed
  hit rate. Key by platform, toolchain and relevant inputs. Prefer writes from the trusted default branch and
  read-only access for PRs. Never cache secrets.
- Build once when practical. Promote the tested artifact by digest from a trusted build after checks pass for that
  revision. Keep untrusted PR artifacts and caches out of privileged jobs.
- Verify one change at a time. Compare before/after p50 and p95 wall time and total runner minutes on comparable runs.
  For runner changes, estimate 30-day cost from actual usage and billing increments. Separate estimates from measurements.

## Adversarial verification

- For each CI optimization, identify how it could hide a failure, omit work or make results intermittent. Test the
  relevant cases in isolation. For example, inject a known failure and verify that the required check fails for the
  expected reason. Vary test order or worker count when parallelism changes.
- For cache or artifact changes, use disposable inputs to verify that stale data cannot mask a regression and
  untrusted data cannot reach privileged jobs. Never write test data to shared caches.
- Fix or revert optimizations that fail these checks. Report what you tested and which risks remain unverified.

## GitHub Actions

- During upgrades and speed audits, check the GitHub Actions changelog per `~/airules/general-coding/dependencies.md`.
  Compare native `parallel:` groups or `background: true` with an explicit `wait` against separate jobs for
  independent steps. Check shared files, ports, CPU and memory, output dependencies and failure propagation.
- Whenever creating, changing, upgrading, or reviewing workflows, assess each affected job against
  [github-actions-hacks](https://github.com/lockyer-labs/github-actions-hacks). Check the runner and actual workload:
  `git` before large checkouts, `apt` for host package installs, `nodiscard` for bulk deletion, `sysctl` for large
  writes or cache extraction, and `docker` for expensive recursive ownership or permission changes.
- Test matching tweaks only on disposable GitHub-hosted Ubuntu runners and within scope. Verify released code and
  inputs with `gh`, review privileged changes, and pin individual actions to a full commit SHA. Avoid the bundle.
  Keep a tweak only if comparable runs show a repeatable net gain including setup. Report promising untested options.
- Docker tuning restarts the daemon. Never use it with `services:` or running containers. Consider a Docker RAM disk
  only with measured memory headroom for layers and the workload. Host APT settings do not affect Dockerfile builds.
- When updating GitHub Actions outside the `upgrade-repo` skill, use `npx actions-up --style preserve` and prefer
  current stable releases. Review major-version and runner changes and skipped branch refs; run the relevant project
  checks.

## CI results

- After a requested push, wait for CI on the pushed commit. Inspect failures, fix change-related ones, commit/push,
  and reverify; then mark related repository GitHub failure notifications done.
- Rerun a failed job only for a confirmed transient infrastructure failure. Report the cause, rerun result and any
  unrelated failures or blockers.
- Report CI passed only after completion; say if checks are pending, unavailable, failing, or absent.
- If CI warns that a GitHub Action or its runtime is deprecated, update the affected action and recheck once. When a
  push was requested, commit/push the fix and wait for CI; report warnings without a safe update or that persist.
