.PHONY: ci markdownlint shellcheck jsonlint ruff pwshlint
ci: markdownlint shellcheck jsonlint ruff
ifneq ($(filter Windows_NT,$(OS))$(GITHUB_ACTIONS),)
ci: pwshlint
endif

markdownlint:
	markdownlint-cli2

shellcheck jsonlint ruff pwshlint:
	@python3 makefiles/lint.py $@
