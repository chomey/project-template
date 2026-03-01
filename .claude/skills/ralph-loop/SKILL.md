---
name: ralph-loop
description: "Run the Ralph implementation loop interactively within a Claude session."
user-invocable: true
---

# Ralph Loop (Interactive)

Run the Ralph implementation loop inside this Claude session instead of via `ralph.zsh`.

## Usage
The user invokes `/ralph-loop` or asks to "run ralph" interactively.

## Behavior
1. Read PROMPT.md
2. Execute its instructions (one task per invocation of this skill)
3. After completing the task, report what was done and ask if the user wants to continue to the next task

This is equivalent to `./ralph.zsh 1` but runs inside the current conversation with full context.
