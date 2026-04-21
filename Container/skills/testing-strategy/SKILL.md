---
name: testing-strategy
description: TDD-driven testing strategy. Executable acceptance criteria, behavior coverage, mock at boundaries only.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: testing
---

## TDD Cycle

```
Red → Green → Refactor
```

1. **Red.** Write failing test. Confirm it fails for right reason.
2. **Green.** Minimal code to pass. No gold-plating.
3. **Refactor.** Clean up, tests still green.

## Test Types

| Type | Scope | Speed | Real deps? | When |
|------|-------|-------|------------|------|
| Unit | Single function/class | < 50ms | No | Every change |
| Integration | Module boundaries | < 5s | Yes | Before commit |
| E2E | Full stack | < 30s | Yes | Before merge |

## Acceptance Criteria

Must be executable. Not prose.

Bad: "Verify login works correctly"
Good:
```bash
curl -s -w "%{http_code}" -X POST localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"secret"}' | grep -q 200
```

## Naming

Pattern: `method_scenario_expected`

```
test_createUser_duplicateEmail_returnsConflict
test_parseConfig_missingRequired_throwsValidationError
```

No `test1`, `testIt`, `testStuff`.

## Coverage

- **Behavior coverage**, not line coverage.
- Cover: happy path, error paths, edge cases, boundaries.
- Skip: generated code, trivial getters, framework boilerplate.

## Mocking

Mock at **boundaries only**:

| Mock | Don't mock |
|------|-----------|
| HTTP clients, DB, filesystem, external APIs, clock | Internal functions, pure logic, your own modules |

## Test Data

- Factories over fixtures. Minimal required data.
- No production data. No real emails, names, SSNs.
- Each test owns its data. No shared mutable state.

## CI

- Tests pass before commit. No "I'll fix tests later."
- Flaky test? Quarantine. Fix or delete within 1 sprint.
- Timeouts: unit 5s, integration 30s, e2e 60s.
