# FORMATTERS

.PHONY: precommit-format-all precommit-format


# Run all pre-commit hooks (ruff, mypy, bandit, pydoclint, checkmake, gitleaks, ...).
precommit-format-all:
	uv run pre-commit run --all-files --show-diff-on-failure


# Specific Hook pre-commit to execute (ex: make pre-commit-hook HOOK=pre-push)
precommit-format: isset-HOOK
	uv run pre-commit run $(HOOK) --all-files --show-diff-on-failure
