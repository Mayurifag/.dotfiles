# Makefile Recipes

- Preserve existing `make target [args...]` syntax, `ARGS = $(filter-out $@,$(MAKECMDGOALS))`, and the `%:` no-op rule.
  Ask before changing how Make handles goals or arguments.
- Keep Makefiles simple. Use short, direct recipes. Do not print usage at startup. If needed, add one short usage comment.
  Avoid command dispatch, target lists for validation, and nested goal checks. Check inputs in the recipe or its script.
- Move multi-step shell logic with loops, retries, or cleanup traps into a script. Verify that invalid input fails
  before any side effects.
- Prefer splitting large root Makefiles into related `./makefiles/*.mk` includes.
