# Dependencies and Workarounds

- Before adding a dependency, verify its exact registry name and confirm that its publisher and source match the
  intended project.
- Update lockfiles/checksums with project tools, target changes, avoid unrelated churn, and preserve supported runtime/
  language compatibility across code, dependencies, and tooling.
- Declare project tool versions once in the owning manifest when practical; reuse the pin in CI and Docker. Prefer tools
  bundled with base images. Install extra tools only where a build, test, or runtime workflow needs them.

## Workarounds

- Use the repository's workaround ADR (default: root `WORKAROUNDS-ADR.md`) only for temporary measures with a specific
  change that would make them obsolete and a check that proves it. Include the location, reason, affected versions, and
  any known upstream issue. Apply the same test to rule or check suppressions.
- Document standing policies, platform safeguards, and other measures without a concrete removal trigger next to the
  code or in the relevant maintenance docs, not in the workaround ADR.
- Before finishing a dependency upgrade, check each bulk-update exclusion and record temporary ones in the workaround
  ADR with a removal test.
- On every project dependency update, including tooling and transitive updates, check every active recorded workaround
  against current versions and supported environments, even if unrelated to the updated dependency. Remove those
  confirmed unnecessary, verify affected behavior and checks, and remove or mark their records resolved. Keep and report
  any whose applicability cannot be verified; update retained records when findings change.
