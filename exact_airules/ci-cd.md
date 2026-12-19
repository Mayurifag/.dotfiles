# CI/CD

## Pipeline efficiency

- Find which jobs delay feedback or deployment. Use recent runs to separate queue, setup, execution, and upload time.
  For optimizations, compare elapsed time and total runner minutes per `~/airules/performance.md`. Never publish or
  deploy just to benchmark.
- Remove duplicate runs and repeated setup first. Cancel superseded checks only for the same branch or PR. Preserve
  required checks, test coverage, release gates, and in-progress publishes and deployments.
- Run independent jobs in parallel when the time saved justifies extra setup and runner use. Keep short checks together
  when setup dominates. Use path filters only if they cover shared inputs and required checks still report a result.
- Cache only when reuse saves more than restore and save cost. Check hits and misses. Key caches by compatible inputs
  such as platform, toolchain, and lockfile. A cold cache must work. Keep secrets out of caches.
- Build once when practical. Promote the tested artifact by digest from a trusted build after checks pass for that
  revision. Keep untrusted PR artifacts and caches out of privileged jobs.

## GitHub Actions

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
- Retry transient infrastructure failures when possible; report unrelated failures/blockers.
- Report CI passed only after completion; say if checks are pending, unavailable, failing, or absent.
- If CI warns that a GitHub Action or its runtime is deprecated, update the affected action and recheck once. When a
  push was requested, commit/push the fix and wait for CI; report warnings without a safe update or that persist.
