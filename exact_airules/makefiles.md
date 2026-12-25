# Makefiles

- Before builds, tests, lint, installs or generation, look for a Makefile. Read it and all includes if present.
  Prefer equivalent `make` targets. Consider short targets for repeated operations that lack one.
- Run argument-forwarding targets separately. If an argument matches another target, run the underlying command.
  Check actual callers before reporting a collision as a bug.
- Changing or reviewing recipes, targets or argument handling -> `makefiles/recipes.md`.
