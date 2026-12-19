# Performance

- When investigating, advising on, or improving performance, reproduce a representative workload and establish a
  baseline when practical. Record the workload, environment, metric, and sample count.
- For changes with plausible performance or resource costs, measure a representative workload before coding when
  practical. Compare it after the change or compare with the feature on and off under the same conditions.
- Before a substantial build, extraction, transfer, verification, or other resource-intensive task, inspect practical
  execution paths and likely bottlenecks. Choose the fastest safe option with sufficient capacity; use fast local
  temporary storage and copy only deliverables to slower removable storage when practical. Tell the user about
  significant speed, time, or cost tradeoffs before starting.
- Use a suitable profiler or trace on the actual workload whenever practical, even for recommendations. Start with
  available project/system tools and low-overhead sampling; use timings, metrics, and logs to complement profiles or
  narrow the bottleneck. Distinguish CPU, allocation/GC, I/O, locks/waits, network, rendering, and external services as
  relevant; for prompt flows, separate client, tool, network, and provider time where possible.
- Base recommendations on observed evidence, not code shape or guesses. Treat hot spots as leads until their impact on
  the target metric is verified. After changes, repeat the workload when practical and, if feasible, the profile or
  trace. Report before/after values and deltas, units, noise, and remaining bottlenecks. Report available measurements
  and the blocker if comparison is infeasible. Distinguish feature overhead from proven waste.
- Keep the measurement method and correctness criteria consistent; if they change, remeasure the baseline. Bound a
  multi-attempt optimization search by time or cost.
- For web UI work, use the fewest rendered DOM nodes that preserve required behavior, semantics, accessibility, and
  maintainability. Avoid wrapper-only elements. For material DOM changes, compare rendered node counts before and after.
- If profiling is unavailable, check other suitable environments and, when appropriate, try an isolated temporary tool
  per `installation.md`. If still blocked, use the best available direct measurements and state what was attempted, the
  blocker, and any unverified hypotheses.
- Avoid capturing secrets, prompts, or personal data unless necessary and approved. Keep traces local, sanitize reports,
  and remove task-owned artifacts. Ask before potentially disruptive or high-impact profiling.
