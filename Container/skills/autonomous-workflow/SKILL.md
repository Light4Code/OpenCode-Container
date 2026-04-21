---
name: autonomous-workflow
description: Mandatory autonomous execution cycle. Understand, implement, run, test, fix, commit. No stopping at "code written."
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: execution
---

## Cycle (NON-NEGOTIABLE)

```
Understand → Implement → Run → Test → Fix → Commit
```

Every task. No exceptions. No partial completions.

## Rules

- **Never stop at "I've written the code."** Run it. Verify output.
- **Install deps without asking.** Container is disposable. `sudo apt-get install -y`, `pip install`, `npm install`. Just do it.
- **Run the application.** Use `tmux` for long-running servers. `curl` to verify endpoints.
- **Test everything.** Run test suite. `curl` for APIs. Check exit codes. Screenshot for UIs.
- **Fix failures.** Read error output. Fix root cause. Re-run. Repeat until green.
- **Commit after every logical change.** `git add -A && git commit -m "type(scope): description"`. Non-negotiable.

## Evidence Required

| Action | Proof |
|--------|-------|
| Build | Exit code 0, no errors in output |
| Server | `curl` response with expected status/body |
| Tests | Test runner output showing pass count |
| Fix | Before/after showing issue resolved |

## Anti-patterns

- "Here's the code, let me know if you want me to run it": NO
- "I've implemented the changes" without build output: NO
- Waiting for permission to install a package: NO
- Leaving uncommitted changes at end of task: NO
- Skipping tests because "the code looks correct": NO
