---
name: git-commit
description: Conventional commits, atomic changes, meaningful messages.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: git
---

## Rules

### Mandatory (NON-NEGOTIABLE)
- Commit after every logical change. Do not wait to be asked.
- `git add -A && git commit -m "type(scope): description"`. Never finish with uncommitted changes.
- No unrelated changes in one commit.

### Format: `<type>(<scope>): <subject>`
Types: `feat` `fix` `docs` `style` `refactor` `test` `chore` `ci` `perf` `build`

### Subject
- ≤72 chars, imperative mood ("add" not "added"), no trailing period.

### Body
- Blank line after subject. Wrap at 72. Explain **why**, not what. Reference issues.

### Breaking Changes
- Append `!`: `feat(api)!: remove v1 endpoints` or `BREAKING CHANGE:` footer with migration path.

### Atomic
- One logical change per commit. Split unrelated fixes/features into sequential commits that each pass CI.

### Security
- Never commit secrets, API keys, tokens, passwords, `.env`, private keys, build artifacts, `node_modules`.
- `git diff --cached` before committing.

### Collaboration
- `Co-authored-by: Name <email@example.com>` for pair work. GPG/SSH sign when available.
