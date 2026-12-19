# UserJS and UserCSS

## Versioning

- For each affected published script or style, bump its metadata patch version once per change set, not per edit.
  Compare the pending work against its base and do not bump a version already changed for that work.
- If a userscript bundles the changed CSS, bump both the script and the style.
- Versions belong only in style/script metadata, not `package.json`, lockfiles, or other files; exception: Vite Monkey
  may generate `dist` from `package.json` version.
- No bumps for unrelated changes, e.g. docs only.

## README

- When adding or changing README install/update URLs, use GitHub `/raw/refs/heads/<published-branch>/<path>`, not cached
  `raw.githubusercontent.com` (delays update detection). Determine the branch and path from the project's publishing
  workflow or source branch; do not assume `dist`.
- README screenshots: web-optimized `.webp` in the repo.

## Browser Testing

- Runtime verification -> `~/airules/ui-testing.md`.
