---
name: dependency-management
description: Supply chain hygiene from Librarian patterns. Pin, audit, prune, track.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: maintenance
---

# Dependency Management

## Before Adding

- Check maintenance status: last release, open issues, bus factor.
- Check license compatibility with project. No GPL in MIT libs.
- Check security advisories: `npm audit`, `cargo audit`, `pip audit`.
- Prefer small focused packages over large frameworks.
- Evaluate transitive deps: `npm ls`, `cargo tree`, `pipdeptree`. Know what you pull in.

## Versioning

- Pin exact versions in lockfiles. Always.
- Lockfile committed to repo. No exceptions.
- `package-lock.json`, `Cargo.lock`, `poetry.lock`, `go.sum` — all tracked.

## Update Strategy

- Automated: minor/patch via Dependabot or Renovate.
- Manual review: major version bumps. Read changelogs, check breaking changes.
- Batch security patches. Don't defer.

## Pruning

Remove unused deps aggressively:

```bash
# JavaScript
npx depcheck
npm prune

# Rust
cargo machete

# Python
pip-autoremove
```

## Security & Supply Chain

- Run `npm audit`, `cargo audit`, `pip audit`, `snyk test` in CI.
- Generate SBOM: CycloneDX or SPDX format for supply chain tracking.
- Verify checksums. Use `npm ci` (not `npm install`) in CI.
- No vendoring unless required for air-gapped builds.

## Anti-Patterns

- `"*"` or `"latest"` as version constraint — reproducibility killer.
- Adding dep for trivial utility (left-pad syndrome). Write it inline.
- Ignoring audit warnings — technical debt compounds.
- Multiple packages solving same problem in one project — pick one.
- Committing `node_modules` — use lockfile + `npm ci` instead.
