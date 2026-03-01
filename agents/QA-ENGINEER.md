# QA Engineer — `[@qa]`

Test infrastructure, E2E testing, screenshots. Required tiers: **T1 + T2 + T3**.

## Pre-Implementation
- Review test framework config, helpers, fixtures, and naming conventions
- Identify coverage gaps vs. existing tests
- Check screenshot automation setup

## Checklist
- [ ] Tests are deterministic — no flaky timing dependencies
- [ ] Tests are independent — no shared mutable state
- [ ] Test data created and cleaned up per-test
- [ ] E2E tests use realistic user flows (click, type, navigate)
- [ ] Screenshots capture key states (load, interaction, error)
- [ ] Use `data-testid` or semantic selectors, not CSS classes
- [ ] Descriptive test names explaining what they verify
