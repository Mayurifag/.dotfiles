# Performance

- Production or release builds for my computers, any language -> `performance/builds.md`.
- Before heavy builds, extraction, transfers or checks, compare available methods, capacity and bottlenecks. Explain
  significant speed, time or cost tradeoffs first. Choose the fastest safe method. When practical, work on fast local
  storage and copy only deliverables to slower removable media.
- Limit preloading to likely next actions that preserve responsiveness. Measure hit rate and cost when practical.
- Web UI: minimize rendered nodes without sacrificing behavior, semantics, accessibility or maintainability. Avoid
  wrapper-only elements. Compare rendered node counts before and after material DOM changes.

## Measurement

- For investigations, advice, optimizations or changes with plausible resource costs, measure a representative
  baseline before coding when practical. Record workload, environment, metric and sample count. Bound repeated
  optimization attempts by time or cost.
- Ask before potentially disruptive or high-impact profiling. Capture secrets, prompts or personal data only if necessary and
  approved. Keep traces local, sanitize reports and remove task-created artifacts.
- Profile or trace the actual workload when practical, even for advice. Start with existing tools and low-overhead
  sampling. Use timings, metrics and logs to narrow causes. Separate CPU, allocation/GC, I/O, locks/waits, network,
  rendering and external services as relevant. For prompts, separate client, tool, network and provider time if possible.
- If profiling is unavailable, check other environments and try an isolated tool per `installation.md` when appropriate.
  If still blocked, use direct measurements. Report attempts, blockers and unverified hypotheses.
- Repeat the workload and profile when practical, or compare the feature on and off under identical conditions.
  Remeasure the baseline if the method or correctness criteria change.
- Base advice on measurements. Verify each hot spot's effect on the target metric before calling overhead waste.
  Report before/after values, deltas, units, noise and remaining bottlenecks. If comparison is impossible, give the
  available measurements and the reason.
