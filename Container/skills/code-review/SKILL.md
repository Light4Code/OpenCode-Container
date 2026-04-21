---
name: code-review
description: Single-pass 5-perspective code review. Goal, QA, security, quality, context. Blockers must be fixed before merge.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: review
---

## Pre-review Gate

- [ ] Build passes
- [ ] Tests pass
- [ ] No lint errors
- [ ] No debug code (`console.log`, `dbg!`, `print()`)

Any fail? Stop. Fix first.

## 5 Perspectives (Single Pass)

### 1. Goal
- Built what was asked? Requirements met? Edge cases?
- Scope creep? Unrelated changes?

### 2. QA
- Runs? Evidence (output, curl, screenshots)?
- Tests pass? New tests for new behavior?
- Error paths tested? Works on target env?

### 3. Security
- No hardcoded secrets, tokens, API keys
- Input validated server-side. SQL parameterized.
- Auth on every endpoint. Deps pinned, no known CVEs.
- File paths sanitized (no `../` traversal)

### 4. Quality
- Dead code removed. No copy-paste duplication.
- Names describe intent (`fetchUserOrders` not `getData`)
- No AI slop. Functions do one thing. Files under 300 lines.
- No `any` types, no `eslint-disable` without justification

### 5. Context
- Existing patterns followed? Related code updated?
- Breaking changes documented? Missed files?

## Severity

| Level | Meaning | Action |
|-------|---------|--------|
| **blocker** | Broken, insecure, data loss | Must fix |
| **major** | Wrong behavior, missing tests | Should fix |
| **minor** | Suboptimal but works | Fix if easy |
| **nit** | Preference, naming tweak | Author's call |

## Output Format

```
### blocker
- [file:line] Issue. Fix.
### major
- [file:line] Issue. Why.
### minor / nit
- [file:line] Issue.
### Verdict: APPROVE | REQUEST_CHANGES | NEEDS_DISCUSSION
```

Only sections with findings. Empty sections omitted.
