---
name: performance-check
description: Detect performance anti-patterns, memory leaks, optimization opportunities.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: optimization
---

## Rules

1. **N+1 queries** — eager loading, batch queries, DataLoader. Never query inside loops.
2. **Re-renders** — `memo`/`useMemo`/`useCallback` (React), `computed` (Vue), or equivalent.
3. **Memory leaks** — close DB connections, remove event listeners on cleanup, clear timers, add cache eviction.
4. **DB indexes** — verify `WHERE`/`JOIN`/`ORDER BY` columns indexed; use `EXPLAIN`.
5. **Large datasets** — pagination, streaming, cursors, generators. Never load full sets into memory.
6. **Lazy load** heavy modules, components, images not on critical path.
7. **Bundle size** — tree-shake, code-split, replace large imports with lighter alternatives.
8. **Caching** — memoize expensive ops; HTTP/CDN cache headers with TTLs and invalidation.
9. **Concurrency** — `Promise.all`, goroutines, async gather, thread pools for independent tasks.
10. **Profile first** — profilers, flame graphs, APM, benchmarks before optimizing.
11. **Performance budgets** — max response time, bundle size, memory; fail CI when exceeded.
12. **No premature optimization** — but fix O(n²) loops, redundant allocations, blocking calls on sight.
