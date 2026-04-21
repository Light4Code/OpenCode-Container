---
name: code-quality
description: Code quality checks for Python, TypeScript/JS, Go, Rust, Shell, Dockerfile, and GitHub Actions. Produce structured output for agent consumption.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: quality
---

## Language Coverage

| Language | Primary tool | Secondary |
|----------|-------------|-----------|
| Python | `ruff` (linting + formatting) | `mypy` (types), `radon` (complexity) |
| TypeScript/JS | `biome` (linting + formatting) | `tsc --noEmit` (type checking) |
| Go | `golangci-lint` | — |
| Rust | `cargo clippy` | `cargo fmt --check` |
| Bash/sh | `shellcheck` | — |
| Dockerfile | `hadolint` | — |
| GitHub Actions | `actionlint` | — |
| All languages | `semgrep` (quality + best-practices rules) | — |

---

## Python

```bash
# Linting — 900+ rules (replaces flake8, pylint, isort, pydocstyle)
ruff check --output-format=json .

# Auto-fix safe issues
ruff check --fix .

# Formatting check (exit non-zero if unformatted)
ruff format --check .

# Type checking — strict mode recommended for new projects
mypy --show-error-codes --pretty .
mypy --show-error-codes --ignore-missing-imports .   # lenient for existing projects

# Cyclomatic complexity (json output, flag functions above threshold)
radon cc -s -j .                    # per-function complexity
radon cc -n C -s -j .               # only grade C (medium) and worse

# Maintainability index
radon mi -s .                       # per-file maintainability index

# Combined quick check
ruff check --output-format=json . && mypy --show-error-codes .
```

## TypeScript / JavaScript

```bash
# Linting + formatting in one pass (JSON output)
biome check --reporter=json .

# Fix auto-fixable issues
biome check --write .

# Formatting check only
biome format --write=false .

# Type checking (uses project's tsconfig.json if present)
tsc --noEmit

# Type check with explicit tsconfig
tsc --noEmit --project tsconfig.json

# Combined
biome check --reporter=json . && tsc --noEmit
```

## Go

```bash
# Run all default linters (vet, staticcheck, errcheck, unused, etc.)
golangci-lint run ./...

# JSON output for agent consumption
golangci-lint run --out-format=json ./...

# Run only specific linters
golangci-lint run --enable=staticcheck,govet,errcheck ./...

# Show enabled linters
golangci-lint linters
```

## Rust

```bash
# Lint (must be in a Cargo project)
cargo clippy --all-targets --all-features -- -D warnings

# JSON output (machine-readable)
cargo clippy --message-format=json --all-targets --all-features 2>&1

# Formatting check
cargo fmt --check

# Combined quality check
cargo clippy --all-targets --all-features -- -D warnings && cargo fmt --check
```

## Shell / Bash

```bash
# Lint a single script
shellcheck script.sh

# JSON output
shellcheck --format=json script.sh

# Lint all shell scripts in the project
find . -name "*.sh" -not -path "*/node_modules/*" -exec shellcheck {} +

# With JSON output to file
shellcheck --format=json $(find . -name "*.sh" -not -path "*/node_modules/*") 2>&1
```

## Dockerfile

```bash
# Lint a single Dockerfile
hadolint Dockerfile

# JSON output
hadolint --format json Dockerfile

# Lint all Dockerfiles
find . -name "Dockerfile*" -not -path "*/node_modules/*" \
  | xargs -I{} hadolint --format json {}

# Ignore specific rules
hadolint --ignore DL3008 --ignore DL3013 Dockerfile
```

## GitHub Actions

```bash
# Lint all workflow files
actionlint

# JSON output
actionlint -format '{{json .}}'

# Lint a specific file
actionlint .github/workflows/ci.yml

# With shellcheck integration (validates run: blocks)
actionlint -shellcheck shellcheck
```

## All Languages — Semgrep Quality Rules

```bash
# General code quality anti-patterns (language-agnostic)
semgrep scan --config=p/code-quality .

# Language-specific best practices
semgrep scan --config=p/python .
semgrep scan --config=p/javascript .

# All quality rulesets in one pass
semgrep scan --config=p/code-quality --config=p/best-practices --config=p/python --config=p/javascript .

# JSON output for agent consumption
semgrep scan --config=p/code-quality --json .
```

## Quick Full-Project Scan

Run all applicable tools for a project in sequence:

```bash
# Python projects
ruff check --output-format=json . && mypy --show-error-codes . && radon cc -n C -j .

# TypeScript/JS projects
biome check --reporter=json . && tsc --noEmit

# Go projects
golangci-lint run --out-format=json ./...

# Rust projects
cargo clippy --message-format=json --all-targets --all-features 2>&1 && cargo fmt --check

# Infrastructure (all projects)
find . -name "Dockerfile*" | xargs -I{} hadolint --format json {}
shellcheck $(find . -name "*.sh" 2>/dev/null) 2>/dev/null || true
actionlint -format '{{json .}}' 2>/dev/null || true

# Semgrep quality sweep (all projects)
semgrep scan --config=p/code-quality --json .
```

## Agent Notes

- Prefer `--output-format=json` / `--reporter=json` / `--format json` for all tools so findings
  are structured and easy to parse.
- Exit codes: most tools exit non-zero if issues are found. Use `|| true` if you want the scan
  to continue even with findings.
- **ruff** replaces flake8, pylint, isort, pyupgrade, and pydocstyle — prefer it over those.
- **biome** replaces ESLint + Prettier for JS/TS — prefer it for new projects.
- **golangci-lint** is the canonical Go linter; run it once rather than individual linters.
- **cargo clippy** warnings treated as errors (`-D warnings`) is the recommended standard.
