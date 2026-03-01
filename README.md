# Project Template

A Claude Code project template for building web services, apps, games, and more. Enforces a **plan → build → review** workflow with specialized AI agents.

## Quick Start

```bash
# 1. Clone/copy this template
git clone <this-repo> my-project && cd my-project

# 2. Run the setup wizard (configures tech stack, generates tasks)
./setup.zsh

# 3. Build — Ralph executes tasks one at a time
./ralph.zsh 10        # Run next 10 tasks
./ralph.zsh 5 --yes   # Skip confirmation
./ralph.zsh --model sonnet  # Use a specific model
```

## How It Works

```
You describe what to build
        ↓
Product Designer + Software Architect → TASKS.md
        ↓
Ralph Loop (ralph.zsh) → implements one task per iteration
        ↓
Code Reviewer → audits completed work
```

### Planning (no code)
```bash
claude "Read agents/PRODUCT-DESIGNER.md and follow its instructions"
claude "Read agents/SOFTWARE-ARCHITECT.md and follow its instructions"
```

### Building
```bash
./ralph.zsh           # Automated loop
# or interactively:
claude "Read PROMPT.md and follow its instructions"
```

### Reviewing
```bash
claude "Read agents/CODE-REVIEWER.md and review the recent changes"
```

## Files

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Project config (tech stack, commands, conventions) |
| `PRD.md` | Product requirements |
| `TASKS.md` | Task list (planned → in progress → done) |
| `PROGRESS.md` | Completion log with test results |
| `PROMPT.md` | Ralph's iteration instructions |
| `ralph.zsh` | Automated loop driver |
| `setup.zsh` | Interactive setup wizard |
| `agents/` | Specialized agent instructions |

## Agent Tags

Every task gets tagged with a specialist: `[@frontend]` `[@backend]` `[@database]` `[@devops]` `[@qa]` `[@security]` `[@fullstack]`

## Observability

Ralph logs structured JSONL to `.ralph-log.jsonl`:
```json
{"iter":1,"exit":0,"elapsed":45,"completed":1,"total":20,"ts":"2026-02-28T10:00:00Z"}
```
