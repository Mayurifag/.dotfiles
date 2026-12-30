# Dependencies and Workarounds

- Before adding a dependency, verify its exact registry name and confirm that its publisher and source match the
  intended project.
- Update lockfiles/checksums with project tools, target changes, avoid unrelated churn, and preserve supported runtime/
  language compatibility across code, dependencies, and tooling.
- Declare project tool versions once in the owning manifest when practical; reuse the pin in CI and Docker. Prefer tools
  bundled with base images. Install extra tools only where a build, test, or runtime workflow needs them.

## Upgrade research

- Check current official changelogs for newly shipped features that could improve the project's actual workflows.
  Include relevant runtimes, tools and hosted platforms such as GitHub Actions, even when no version pin changed.
  Search by task or bottleneck so the search can find features you do not already know by name.
- Verify availability for the project's versions, plan and environment. Check known issues. Before adopting an
  optional feature, propose a small reversible trial and ask for approval. Cite the release, name the affected
  task, compare benefits and risks with the current approach, and say how to measure success. Label estimates
  and previews. Report what you checked even if nothing warrants a trial.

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
