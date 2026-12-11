.PHONY: install run test lint format clean help

PY := .venv/bin/python
PIP := .venv/bin/pip

install: ## Install runtime and development dependencies
	test -d .venv || python3.12 -m venv .venv
	$(PIP) install --quiet -r requirements.txt -r requirements-dev.txt

run: ## Start the development server
	.venv/bin/flask --app app run --debug

test: ## Run the test suite
	$(PY) -m pytest -q

lint: ## Check code quality
	.venv/bin/ruff check app tests && .venv/bin/black --check app tests

format: ## Format source code
	.venv/bin/black app tests && .venv/bin/ruff check --fix app tests

clean: ## Remove temporary files
	rm -rf .venv .pytest_cache .ruff_cache
	find . -type d -name __pycache__ -exec rm -rf {} +

help: ## Display available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

