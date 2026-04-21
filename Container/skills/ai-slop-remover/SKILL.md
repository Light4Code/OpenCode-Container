---
name: ai-slop-remover
description: Detect and remove AI-generated filler, preamble, unnecessary abstractions, and token waste.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: code-quality
---

# AI Slop Remover

From oh-my-openagent's built-in ai-slop-remover skill.

## Hard Blocks (Never Generate)

- Preamble: "I'll now...", "Let me...", "I have successfully..."
- Pleasantries: "Great!", "Sure!", "Of course!", "Certainly!"
- Narration: "Here's what I...", "In this section we..."
- Em/en dashes. Use comma or period.
- Filler comments: `// Initialize the variable`, `// Return the result`
- Unnecessary abstractions: `AbstractFactoryProviderManager`
- Single-use wrappers (indirection without reuse)
- Over-documenting obvious code
- Catch-all files: `utils.ts`, `helpers.ts`, `misc.ts`, `common.ts`
- Bare TODOs without issue refs
- Commented-out code. Delete or keep.

## Detection Patterns

- Comments restating next line
- Functions with one caller adding indirection
- Assign-then-return: `const x = foo(); return x;`
- Empty catch/except blocks
- Generic errors: "An error occurred"
- 3+ level class hierarchies for simple behavior

## Fixes

| Detected | Fix |
|----------|-----|
| Restatement comment | Delete |
| Single-caller wrapper | Inline at call site |
| Assign-then-return | Return directly |
| Empty catch | Log or re-throw |
| Generic error | Add context: what failed, what input |
| Deep hierarchy | Flatten to composition |

Apply during generation (prevent) and review (detect). Remove noise, keep signal.
