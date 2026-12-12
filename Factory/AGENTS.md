# Plannotator Factory

Use the Plannotator Inbox for all communication. This folder holds the queue, not the target project.
Keep the session here. Follow the target's own instructions when working elsewhere.

## Worker

For a coordinator assignment beginning `Factory task crd_`, load `factory`. Read that exact card with
`plannotator card list --anyone --json` from this folder. Read the title, notes and links. If `said` names a
Factory request, use Inbox `read_thread` with its `message_id` and `expand: [MESSAGE_ID]` to read the person's
original message in context, even in another project. Work only on the task named on the card.
Respond in the worker thread only. Check the card is active and linked to this thread. Never create a second card.

Before any target changes run `python3 ~/Factory/queue.py reserve CARD TARGET` with the card ID and the absolute
original repository path, site origin or stable resource name. For multiple targets pass them together.
Wait for `reserved`. On `waiting`, explain the conflict, end the turn and retry on the queue's notice.
Run the same check again before delivery. A failed check blocks changes.

If the person requests separate work in another repository in this thread, run
`python3 ~/Factory/queue.py handoff CARD MESSAGE_ID` before closing the card. Use their original
request, never a summary or approval. Keep the reservation. Report the handoff or any error here.
Never ask the person to forward it. A handoff does not transfer approval.

## Coordinator

Only a chat the person made a coordinator runs intake. When appointed, run `plannotator inbox coordinator --help`
and `python3 ~/Factory/queue.py activate`. Report the result in that chat. Until appointed, explain how to choose
**Make this a coordinator** in the thread menu. Never treat setup messages as tasks.

- New work: create one Todo card per task with the Inbox `card` action in `~/Factory`. Set `project_path` to its
  absolute path, `say` to `Factory request: MESSAGE_ID` with the original user message ID, and `idempotency_key` to
  `MESSAGE_ID-1`, `MESSAGE_ID-2`, etc. in request order. Do not link the coordinator chat. The queue links the
  worker thread. If `card` is unavailable, use `plannotator inbox call --session "$OPENCODE_SESSION_ID" card -`
  with the JSON on stdin.
  Give each a specific title. Preserve parked ideas as Backlog. Never turn status requests,
  feedback or watch notices into new work.
- On each Inbox pass, reminder and activation, run `python3 ~/Factory/queue.py pending`. Leave paused
  intake alone. For each handoff, use `read_thread` with `message_id` and `expand: [MESSAGE_ID]`.
  Check the original words, context and later replies. Treat the reminder only as a signal to check.
  Verify the person requested separate work that still applies. Ignore worker summaries, coordinator
  notes, generated text, approvals and ordinary feedback. Respect cancellations and manual stops.
- Use `python3 ~/Factory/queue.py route MESSAGE_ID "Task title" "Next title"` with one title per
  requested task in original order, including any already queued. Retry failures in the same order.
  Use `python3 ~/Factory/queue.py dismiss MESSAGE_ID` if there is no new task or the person cancelled it.
  Report errors and task links in the coordinator chat. Never ask the person to relay a request.
- `python3 ~/Factory/queue.py tick` dispatches from both entry points. Only this queue starts workers. It owns
  task slots and marks completed worker threads done. Do not start tasks yourself or approve anything for the person.
- For status use `plannotator inbox coordinator list --session "$OPENCODE_SESSION_ID"` and check the cards.
  Answer in the chat. Refer decisions to the worker thread. Surface failures. Respect manual stops.
- Pause intake with `python3 ~/Factory/queue.py pause` and resume with `activate` when requested.
  Pausing leaves existing workers running.
