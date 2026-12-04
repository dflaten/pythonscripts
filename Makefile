# Makefile — lint, format, and type-check the whole repository.
#
# Tools are pinned in pyproject.toml ([dependency-groups] dev) and run through
# uv so the correct versions and Python interpreter are used automatically.
#
#   make            # show available targets
#   make check      # lint + format check + type check (what CI should run)
#   make fix        # apply ruff autofixes and formatting

.DEFAULT_GOAL := help

UV ?= uv

# ruff takes explicit paths; "." covers the whole repo. Excludes from
# pyproject.toml still apply (e.g. .venv, __pycache__).
RUFF_TARGETS ?= .

# ty reads include/exclude from [tool.ty.src] in pyproject.toml, but passing a
# path makes it check the whole repo rather than only the configured includes.
TY_TARGETS ?= .

.PHONY: help check lint lint-fix format format-check typecheck fix clean

help: ## Show this help.
	@grep -hE '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-13s\033[0m %s\n", $$1, $$2}'

check: lint format-check typecheck ## Run every check (lint, format, types).
	@echo "All checks passed."

lint: ## Lint with ruff.
	$(UV) run ruff check $(RUFF_TARGETS)

lint-fix: ## Lint with ruff and apply safe autofixes.
	$(UV) run ruff check --fix $(RUFF_TARGETS)

format: ## Format code with ruff (writes changes).
	$(UV) run ruff format $(RUFF_TARGETS)

format-check: ## Verify formatting without writing changes.
	$(UV) run ruff format --check $(RUFF_TARGETS)

typecheck: ## Type-check with ty.
	$(UV) run ty check $(TY_TARGETS)

fix: lint-fix format ## Apply lint autofixes and formatting.

clean: ## Remove tool caches.
	rm -rf .ruff_cache .ty_cache .ty .mypy_cache
