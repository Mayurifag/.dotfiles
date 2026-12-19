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

## Plannotator Delivery

- Use `get_guide_brief` for the current format. Send `submit_guide` with the correct project, the exact reviewed
  patch, and `review: true` for a verdict. Anchor explanations to changed code. Use the message for risks or
  decisions that do not fit the guide. Keep the full diff available without repeating it in prose.
- Record the base and reviewed commit or Git tree IDs in the thread for the next round. For uncommitted changes,
  snapshot only the intended edits, including relevant new files, with a temporary index. Preserve the real index.
  Disable text conversion with `--no-textconv` and external diff tools with `--no-ext-diff`. Check for secrets before
  sharing. Recheck the snapshot against the intended changes before sending. Approval covers only that snapshot.
- Put screenshots in the message body beside the relevant text. Keep the originals available for the review and
  verify the displayed image links, not just stored copies. Return the thread link in chat.
