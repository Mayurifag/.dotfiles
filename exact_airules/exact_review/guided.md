# Guided Code Review

Help me decide whether to accept the change. Start with what I asked for, what behaves differently, and where I
should look first. State what you verified and any gap that could change the decision.

## What to Explain

Use the questions below to examine the change before writing the guide. Keep only material answers. Group related
answers by behavior, highest impact first. A small fix can take one short section.

- **Cause:** Trace one real failure before and after the fix. Which step changed? Did the fix remove the cause or
  contain the symptom? Check other paths that share the cause. Point to regression evidence or name the uncertainty.
- **Decisions:** Separate my requirements from choices the agent made. What default, assumption, or tradeoff would
  surprise me? Give the alternative and its cost. Distinguish documented reasons from inference.
- **Impact:** Who else relies on this behavior? Give the concrete trigger, likelihood, and consequence for affected
  callers, projects, or deployments. Explain what happens to existing data, older clients, and rollback.
- **UI:** Give the starting state, steps, and expected result. Show comparable before and after screenshots where
  useful. If you cannot capture them safely, say what remains unverified and how to see it.
- **Simplification:** Which choice accounts for the most avoidable work? Show one simpler option, what it removes,
  and what I would give up. Say if it depends on relaxing a requirement.
- **Scope:** Flag changes beyond the request. Separate necessary supporting work from unrelated edits, including work
  from other sessions. If a rule forced a worse outcome, name the rule and effect. Do not silently change the rule.

End with any decision only I can make and your recommendation. Do not invent concerns or ask me to check routine details.

Preparing a Plannotator snapshot or sending a requested guide -> `review/delivery.md`.
