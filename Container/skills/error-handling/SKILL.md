---
name: error-handling
description: Robust error handling patterns across Rust, TypeScript, Go, Python
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: implementation
---

# Error Handling

## Rules

- No empty catch blocks. Ever.
- No swallowing errors silently. Log or propagate.
- Typed errors over generic exceptions. `AppError::NotFound` not `throw new Error()`.
- Wrap errors with *why*, not just *what*: `"failed to load user config: file not found"`.
- Fail-secure: on error, deny access, close connection, revoke token.
- User-facing errors: clear message, no stack traces, no internal state.

## Structured Logging

Every error log includes context:

- request ID
- user/principal
- operation name
- error chain (root cause)

```ts
logger.error({ requestId, userId, op: "createOrder", err }, "order creation failed");
```

## Language Patterns

**Rust** — `Result<T, E>` / `Option<T>`, `thiserror` for typed variants, `anyhow` for context.
**TypeScript/JS** — `try/catch` with typed error classes. Never `catch (e) {}`.
**Go** — `fmt.Errorf("load config: %w", err)`. Check every returned error.
**Python** — Custom exception hierarchy. `raise AppError(...) from original`.

## Resilience

- Retry transient failures with exponential backoff + jitter.
- Circuit breaker for downstream calls. Prevent cascade failures.
- Set timeouts on every external call. No indefinite waits.

## Anti-Patterns

- `catch (e) { /* TODO */ }` — silent failure, guaranteed production bug.
- Logging error then re-throwing unchanged — duplicate noise.
- Exposing stack traces in HTTP responses — information leak.
- Retrying non-idempotent operations — data corruption risk.
