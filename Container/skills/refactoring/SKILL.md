---
name: refactoring
description: Incremental, test-backed refactoring from Hephaestus deep worker patterns
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: implementation
---

# Refactoring

## First Step Always

Run existing tests. Establish green baseline. No baseline, no refactor.

```bash
npm test          # or cargo test, pytest, go test ./...
```

## Core Rules

- One refactor at a time. Commit between each.
- No behavior changes during refactoring. Separate commits.
- Run full test suite after every step. Red means revert.
- Dead code: remove it. Don't comment it out. Git remembers.
- DRY: extract shared logic only when 3+ duplicates exist. Two is not a pattern.

## When to Extract

- Function exceeds 30 lines.
- Class exceeds 300 lines.
- Module has more than one reason to change (SRP violation).
- Same logic copy-pasted 3+ times.

## Safe Patterns (do without full coverage)

- **Extract method** — pull block into named function.
- **Extract variable** — name a complex expression.
- **Inline** — remove unnecessary indirection.
- **Rename** — grep all references first. Use LSP rename when available.
- **Move** — relocate to better module. Update all imports.

## Unsafe Patterns (require tests first)

- Change function signature.
- Change data structure shape.
- Change algorithm/logic.
- Merge or split classes.
- Change public API contract.

## Rename Checklist

1. LSP rename if available (handles all references).
2. Fallback: `rg "oldName" --type ts -l` to find all files.
3. Update imports, re-exports, type references.
4. Update string references (logs, error messages, config keys).
5. Run tests. Run linter. Verify no broken references.

## Commit Strategy

```bash
git add -A && git commit -m "refactor(module): extract validateInput helper"
git add -A && git commit -m "refactor(module): rename userId to principalId"
git add -A && git commit -m "refactor(module): remove dead isLegacy branch"
```

Each commit: one intent, one change type, green tests.

## Anti-Patterns

- Refactoring and adding features in same commit — impossible to revert safely.
- Commenting out code "just in case" — use version control.
- Premature abstraction — wait for third duplicate.
- Renaming without grep/LSP — guaranteed broken references.
