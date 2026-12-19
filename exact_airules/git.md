# Git

- Other sessions may share the checkout. Before staging or committing, recheck the branch, HEAD, index, and working
  tree. Include only authorized changes. Approval covers the reviewed snapshot, not later edits to the same files.
  Preserve unrelated staged changes. Before pushing, verify the destination and every outgoing commit.
- Before commit messages, read `git log -10` and repo guidance; match format, prefixes/scopes, language, and detail.
- Before pushing, check whether the target branch triggers a production deployment or publishes an artifact. Treat the
  push as that action and ask if the request did not clearly authorize that effect.
- After a requested push, follow `~/airules/ci-cd.md` for checks, fixes, and notifications.
