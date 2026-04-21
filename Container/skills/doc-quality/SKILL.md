---
name: doc-quality
description: Documentation quality enforcement. No AI slop, no filler prose. Fragments, tables, code examples.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: documentation
---

## Banned Phrases (AI Slop)

- "I'll now...", "Let me...", "I've implemented...", "Here's what I did..."
- "Great!", "Sure!", "Certainly!", "Absolutely!"
- "In order to", "It's important to note", "It should be noted"
- "Leverage", "utilize", "facilitate", "seamless", "robust", "comprehensive"

## Style

- Fragments over sentences. Bullets over paragraphs.
- Code over explanation. If code says it, skip the prose.
- No em dashes or en dashes. Commas, periods, colons.
- No preamble. No pleasantries. Start with content.
- Tables for structured data. Not paragraphs listing things.

## Naming

- No catch-all: `utils`, `helpers`, `misc`, `common`, `shared`
- Name by purpose: `parseConfig`, `validateInput`, `formatCurrency`
- Files same rule: `auth-middleware.ts` not `helpers.ts`

## READMEs

- Brief. Scannable. Table-driven.
- Structure: purpose (1 line), install, usage (code), config (table)
- No "Welcome to..." openers. Badge spam: 3 max.

## Comments

- **Why**, never **what**. No `// increment counter` on `counter++`.
- Remove TODO/FIXME before merge, or link to issue.
