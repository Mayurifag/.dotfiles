.PHONY: ci markdownlint shellcheck jsonlint ruff
ci: markdownlint shellcheck jsonlint ruff

markdownlint:
	markdownlint-cli2

shellcheck jsonlint ruff:
	@python3 makefiles/lint.py $@
