# CLAUDE.md — Project Instructions

## Project Overview
<!-- Filled by setup wizard -->
This project is {{PROJECT_NAME}}: {{PROJECT_DESCRIPTION}}.
See `PRD.md` for full product requirements.

## Tech Stack
- Language: {{LANGUAGE}}
- Framework: {{FRAMEWORK}}
- Package Manager: {{PACKAGE_MANAGER}}

## Key Commands
- Build: `{{BUILD_COMMAND}}`
- Test: `{{TEST_COMMAND}}`
- Lint: `{{LINT_COMMAND}}`
- Run: `{{RUN_COMMAND}}`

## Coding Conventions
- {{CONVENTION_1}}
- {{CONVENTION_2}}
- {{CONVENTION_3}}

## Workflow

**Plan → Build → Review.** Planning agents write tasks; Ralph builds them; Code Reviewer audits.

| Phase | How | Who |
|-------|-----|-----|
| Plan | `"Read agents/PRODUCT-DESIGNER.md and follow its instructions"` | Product Designer + Software Architect |
| Build | `./ralph.zsh [N]` or `"Read PROMPT.md and follow its instructions"` | Ralph (loads specialized agent per task tag) |
| Review | `"Read agents/CODE-REVIEWER.md and review the recent changes"` | Code Reviewer |

### Agent Tags
Every task MUST have one: `[@frontend]` `[@backend]` `[@database]` `[@devops]` `[@qa]` `[@security]` `[@fullstack]`

Agent files live in `agents/`. Ralph loads the matching file per task.

### Task Format
```
- [ ] Task N: Title — Description [@agent-tag]
- [ ] Task N: Title (needs: 1, 3) — Description [@agent-tag]
```

`(needs: N, M)` declares dependencies. A task is **ready** when it has no `needs:` or all its dependencies are `- [x]`. Ready tasks with no shared files can run in parallel.

### Rules
- Prefer tasks for all meaningful work. Inline changes only for small fixes in interactive sessions.
- Tasks are immutable once completed (`- [x]`).
- Planning agents should declare `(needs:)` to enable parallel execution.
- Order: external deps → scaffolding → UI shell → core screens → backend → polish.

## External Dependencies

### Forbidden Commands (user must run manually)
`docker`, `docker-compose`, `docker compose`

### Services
<!-- Uncomment and configure per project:
- name: PostgreSQL
  check: pg_isready -h localhost -p 5432
  start: docker compose up -d db
  required_by: [6, 7, 8]
-->

## Testing
- **Unit tests are part of implementation**, not a separate step. Write them alongside the code.
- **Run all unit tests every task** — fast, catches regressions immediately.
- **Integration tests run periodically** — after milestone tasks, every 5th task, or `[E2E]` tagged tasks.
- **Integration tests must be isolated** — each test owns its data, no shared state, parallelizable.
- **Pre-existing failures**: `git stash`, fix, commit as `ralph: fix pre-existing test failure`, `git stash pop`.

## Screenshots
- Opt-in via `CAPTURE_SCREENSHOTS=1` — no-op by default
- Save to `screenshots/`, embed in PROGRESS.md
- Git LFS required for images (`.gitattributes` must track `*.png *.jpg *.gif *.webp *.svg`)

## Notes
<!-- Project-specific notes added during setup -->
