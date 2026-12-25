# Plannotator Delivery

- Use `get_guide_brief` for the current format. Send `submit_guide` with the correct project, the exact reviewed
  patch, and `review: true` for a verdict. Anchor explanations to changed code. Use the message for risks or
  decisions that do not fit the guide. Keep the full diff available without repeating it in prose.
- Record the base and reviewed commit or Git tree IDs in the thread for the next round. For uncommitted changes,
  snapshot only the intended edits, including relevant new files, with a temporary index. Preserve the real index.
  Disable text conversion with `--no-textconv` and external diff tools with `--no-ext-diff`. Check for secrets before
  sharing. Recheck the snapshot against the intended changes before sending. Approval covers only that snapshot.
- Put screenshots in the message body beside the relevant text. Keep the originals available for the review and
  verify the displayed image links, not just stored copies. Return the thread link in chat.
