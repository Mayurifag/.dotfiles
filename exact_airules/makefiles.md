# Makefiles

- Before build/test/lint/install/generation commands, read the Makefile and included files (e.g. `./makefiles/*.mk`).
- Prefer equivalent make targets to raw commands; consider short targets for missing repeated operations in Make-based
  repos.
- Preserve existing `make target [args...]` syntax, `ARGS = $(filter-out $@,$(MAKECMDGOALS))`, and the `%:` no-op rule.
  Ask before changing how Make handles goals or arguments.
- Run targets that forward arguments separately. If an argument names another target, use the underlying command.
  Check actual callers before treating a collision as a bug.
- Keep Makefiles simple. Use short, direct recipes. Do not print usage at startup. If needed, add one short usage comment.
  Avoid command dispatch, target lists for validation, and nested goal checks. Check inputs in the recipe or its script.
- Move multi-step shell logic with loops, retries, or cleanup traps into a script. Verify that invalid input fails
  before any side effects.
- Prefer splitting large root Makefiles into related `./makefiles/*.mk` includes.
