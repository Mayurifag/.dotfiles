# Follow-up Code Review

Use `review/guided.md` for analysis and delivery. Keep the discussion in the original Plannotator thread. Act on
each request as it arrives. Send a new guide only when another review is requested.

## Compare the Right Versions

- Read the previous review, comments, and later corrections. Identify the last reviewed snapshot and its base.
  Compare that snapshot with the new one. Use the full change only to understand context and verify interactions.
- Check for rebases, changed scope, and concurrent edits. Separate changes from the base or other sessions from the
  response to feedback. If you cannot recover a reliable comparison, say why and offer a full review. Never present
  a diff against the current branch tip as the previous round without verifying it.
- Attach only the verified difference for this round. Identify both snapshots and retain the original base for
  future rounds. If nothing changed, say so without sending an empty guide.

## What to Report

Lead with what now works differently and whether the follow-up is a small fix or a redesign. Skip empty sections.

- **Feedback:** Match each requested change to the result, code, and verification. Name partial, unresolved,
  declined, or withdrawn requests explicitly. Preserve prior finding numbers and link to the relevant discussion.
- **Extra changes:** What changed without a request? Explain why it was needed or flag it for separate review.
- **Another look:** Show new risks, lost or weakened test coverage, and earlier decisions the fix invalidates.
  Tell me exactly what deserves another look. Do not repeat unchanged explanations.
