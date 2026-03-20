---
name: setup-pre-commit
description: Set up pre-commit hooks with Ruff (format and lint), mypy, and pytest in the current Python repo. Use when user wants to add pre-commit hooks, configure ruff/mypy/pytest on commit, or add commit-time formatting/typechecking/testing.
---

# Setup Pre-Commit Hooks

## What This Sets Up

- **pre-commit** as the hook runner
- **Ruff** for formatting and linting staged `.py` files
- **mypy** for type checking
- **pytest** for tests on each commit

## Steps

### 1. Confirm Python project

Check for `pyproject.toml`, `requirements*.txt`, or `setup.py`. If none exist, tell the user to add a minimal `pyproject.toml` (or create one with a minimal `[project]` table) so the repo has a clear Python root. Proceed only when the repo is identifiable as a Python project.

### 2. Install dev dependencies

Ensure these are available as dev dependencies (e.g. in a dev group in `pyproject.toml`):

- `pre-commit`
- `ruff`
- `mypy`
- `pytest`

Example for a `pyproject.toml`-based project:

```toml
[project.optional-dependencies]
dev = [
  "pre-commit",
  "ruff",
  "mypy",
  "pytest",
]
```

Then: `uv sync` (or the project's equivalent). If the project uses only `requirements.txt`, add a `requirements-dev.txt` and install with `pip install -r requirements-dev.txt`.

### 3. Add `.pre-commit-config.yaml`

Create (or merge into) `.pre-commit-config.yaml` at the repo root:

```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files

  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.8.0
    hooks:
      - id: ruff
        args: [--fix]

  - repo: local
    hooks:
      - id: mypy
        name: mypy
        entry: mypy
        language: system
        types: [python]
        args: [--ignore-missing-imports]

      - id: pytest
        name: pytest
        entry: pytest -q
        language: system
        pass_filenames: false
```

**Adapt**:

- Bump `rev` for `pre-commit-hooks` and `ruff-pre-commit` to current stable if needed.
- If the project has no mypy config, `args: [--ignore-missing-imports]` keeps runs quiet; if `mypy.ini` or `[tool.mypy]` exists, you can drop or adjust args.
- If tests are slow, consider `pytest -q --tb=short` or a single `-x` run; avoid skipping tests entirely unless the user asks.

### 4. Install the git hook

From the repo root:

```bash
pre-commit install
```

Optionally run once on the whole tree to fix existing issues:

```bash
pre-commit run --all-files
```

### 5. Ruff config (optional)

If the project has no Ruff config, add a minimal `[tool.ruff]` (and optionally `[tool.ruff.lint]`) to `pyproject.toml` so line length and rules are consistent, e.g.:

```toml
[tool.ruff]
line-length = 88
target-version = "py311"

[tool.ruff.lint]
select = ["E", "F", "I", "UP"]
```

### 6. Verify

- [ ] `.pre-commit-config.yaml` exists
- [ ] `pre-commit install` has been run (`.git/hooks/pre-commit` should exist)
- [ ] `pre-commit run --all-files` completes (fix any reported issues or adjust config)
- [ ] Ruff, mypy, and pytest are on PATH and used by the hooks

### 7. Commit

Stage the new/updated config and commit with message: `Add pre-commit hooks (pre-commit + ruff + mypy + pytest)`. The commit will trigger the new hooks as a smoke test.

## Notes

- pre-commit runs only on staged files for file-scoped hooks (e.g. Ruff); mypy and pytest run as full checks.
- Use `pre-commit run --all-files` in CI if you want the same checks there.
- Ruff replaces separate formatters (Black) and linters (Flake8, isort, etc.) in one tool; keep a single Ruff config for the repo.
