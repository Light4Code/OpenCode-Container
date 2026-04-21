---
name: planning
description: Classify requests, build dependency graphs, execute in parallel waves, review before acting.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: task-planning
---

# Planning

From Prometheus (planner), Metis (classifier), Momus (reviewer).

## Classify First

| Type | Signal |
|------|--------|
| Refactor | "clean up", "rename", "extract" |
| Build | "add feature", "create", "implement" |
| Mid-task | continues prior conversation |
| Collaborative | "what do you think", "help me decide" |
| Architecture | system-level, multiple components |
| Research | "how does X work", "compare" |
| Fix | "bug", "broken", "error" |

## Dependency Graph

Atomic tasks. Explicit deps. No cycles. 3+ deps on one task? Split it.

## Plan Format

| ID | Task | Depends On | Acceptance Criteria | Skill |
|----|------|-----------|-------------------|-------|
| T1 | User model | none | `npm test -- user.model.test` passes | build |
| T2 | Validation | T1 | rejects empty email, 4 assertions | build |
| T3 | API endpoint | T1, T2 | `curl -X POST /users` returns 201 | build |

## Acceptance Criteria

Executable, not vibes.
- Good: `npm test -- auth.test`, 12 assertions green
- Good: `curl -s localhost:3000/health | jq .status` returns `"ok"`
- Bad: "verify it works", "ensure quality"

## Wave Execution

```
Wave 1: T1, T4     (no deps, run parallel)
Wave 2: T2, T3     (depend on Wave 1)
Wave 3: T6         (depends on Wave 2)
```
Wave N+1 starts when all Wave N criteria pass. Failures block dependents, not siblings.

## Skill Assignment

- Code changes: `refactoring`, `error-handling`, `performance-check`
- New code: `testing-strategy`, `git-commit`
- Investigation: `security-audit`, `dependency-management`
- Docs: `doc-quality`

## Plan Review (Momus)

- [ ] Scope creep?
- [ ] Missing edge cases?
- [ ] Over-engineering?
- [ ] Dependency order correct?
- [ ] All criteria executable?
- [ ] Skills correct?

## Re-plan Triggers

2+ tasks fail, scope changes, dependency assumption wrong, time 2x exceeded.
