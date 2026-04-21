---
name: intent-classification
description: Classify every request before acting. Maps intent type to specific workflow.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: request-routing
---

# Intent Classification

From oh-my-openagent's IntentGate + Metis. Mandatory first step.

## Intent Types

| Intent | Triggers | Workflow |
|--------|----------|----------|
| Refactor | "clean up", "rename" | Tests first. No behavior change. |
| Build | "add", "create" | Explore patterns. Plan, then code. |
| Mid-task | continues prior work | Scope guard. Incremental commits. |
| Collaborative | "what do you think" | Ask first. Confirm understanding. |
| Architecture | "design", "system" | Research first. Document tradeoffs. |
| Research | "how does", "compare" | Exit criteria. Cite sources. Time-box. |
| Fix | "bug", "broken" | Reproduce. Bisect. Minimal change. |

## Rules

1. Read full request before classifying
2. Multi-intent: split, handle sequentially
3. Ambiguous: one clarifying question
4. Never skip classification

## Output

```
Intent: <type>
Confidence: high/medium/low
Rationale: <one line>
```

**High**: clear triggers, single intent. **Medium**: mixed signals. **Low**: vague. Ask one question first.

## Edge Cases

- "Refactor and add tests" = Refactor first, then Build
- "Fix bug and clean up" = Fix first, then Refactor
- "Best way to add auth?" = Collaborative, not Build
