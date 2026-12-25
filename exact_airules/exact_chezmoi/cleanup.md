# Migration and Cleanup

- Verify old files and live service state first. Source definitions do not prove deployment. Ask if a relevant host
  is inaccessible. Assume one user/app state and one cleanup suffice. Mention repeat cleanup in the summary and ask
  before adding it.
- Find `one-off` in script filenames, including hidden scripts. Check existing `one-off:` markers. Remove proven
  obsolete scripts and temporary artifacts. Keep outputs and setup that future hosts need. Verify affected hosts
  and future install and upgrade needs. A successful run alone is not proof. If proof or access is missing, ask
  before removal.
