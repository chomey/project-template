---
name: ralph-dependencies
description: "Check external service dependencies before Ralph task execution."
user-invocable: false
---

# Dependency Check Protocol

Before each task, check `## External Dependencies` in CLAUDE.md:

1. Find dependencies where `required_by` includes this task number (or is omitted = all tasks)
2. Run each applicable `check` command
3. If all pass → proceed
4. If any fail → print `ACTION REQUIRED` block, log in PROGRESS.md, stop:

```
══════════════════════════════════════
ACTION REQUIRED — Dependencies missing
══════════════════════════════════════
✗ [name]
  → Run: [start command]

Start dependencies and re-run Ralph.
══════════════════════════════════════
```
