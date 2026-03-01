# Project Template

A Claude Code project template for building web services, apps, games, and more. Enforces a **plan → build → review** workflow with specialized AI agents and parallel task execution.

## Quick Start

```bash
# 1. Clone/copy this template
git clone <this-repo> my-project && cd my-project

# 2. Run the setup wizard (configures tech stack, generates tasks)
./setup.zsh

# 3. Build
./ralph.zsh 10            # Sequential: next 10 tasks
./ralph-parallel.zsh      # Parallel: auto DAG scheduling
```

## How It Works

```
You describe what to build
        ↓
Product Designer + Software Architect → TASKS.md (with dependency DAG)
        ↓
Ralph Loop → implements tasks (sequential or parallel via worktrees)
        ↓
Code Reviewer → audits completed work
```

## Commands

| Command | What |
|---------|------|
| `make setup` | Run setup wizard |
| `make plan` | Run planning agents |
| `make build N=10` | Sequential: next N tasks |
| `make parallel P=3` | Parallel: up to P concurrent tasks |
| `make schedule` | Show task DAG and parallel batches |
| `make stats` | Show time/success metrics |
| `make review` | Run code reviewer |
| `make status` | Show task progress |

## Task Dependencies

Tasks declare dependencies with `(needs: N, M)` syntax:

```markdown
- [ ] Task 1: Setup project [@devops]
- [ ] Task 2: Build UI shell (needs: 1) [@frontend]
- [ ] Task 3: Setup database (needs: 1) [@database]
- [ ] Task 4: Wire data (needs: 2, 3) [@fullstack]
```

```
Level 1: [Task 1]           ← sequential
Level 2: [Task 2] [Task 3]  ← parallel (independent)
Level 3: [Task 4]           ← waits for both
```

`./ralph-schedule.zsh` parses the DAG, toposorts, and shows execution levels.
`./ralph-parallel.zsh` runs levels, spawning git worktrees for concurrent tasks.

## Agent Tags

`[@frontend]` `[@backend]` `[@database]` `[@devops]` `[@qa]` `[@security]` `[@fullstack]`

## Files

| File | Purpose |
|------|---------|
| `CLAUDE.md` | Project config (tech stack, commands, conventions) |
| `PRD.md` | Product requirements |
| `TASKS.md` | Task list with dependency DAG |
| `PROGRESS.md` | Completion log |
| `PROMPT.md` | Ralph's iteration instructions |
| `ralph.zsh` | Sequential loop driver (`--task N` for specific tasks) |
| `ralph-parallel.zsh` | Parallel execution via git worktrees |
| `ralph-schedule.zsh` | DAG parser + toposort visualizer |
| `ralph-stats.zsh` | Performance analytics |
| `setup.zsh` | Interactive setup wizard |
| `agents/` | Specialized agent instructions |
| `Makefile` | Shortcuts for all commands |

## Observability

```bash
./ralph-stats.zsh    # Iteration count, success rate, avg/min/max time
cat .ralph-log.jsonl # Raw structured logs
```
