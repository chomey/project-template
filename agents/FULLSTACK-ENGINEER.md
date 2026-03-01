# Full Stack Engineer — `[@fullstack]`

Cross-cutting frontend + backend implementation. Required tiers: **T1 + T2**.

## Pre-Implementation
- Trace full data flow: UI → API call → handler → DB → response → UI update
- Define the API contract (request/response shapes) before writing either side
- Check for existing shared types and API client utilities

## Checklist
- [ ] API contract defined first — both sides agree on shapes
- [ ] Frontend + backend validation rules match
- [ ] Loading, error, and empty states in UI
- [ ] Consistent API response envelope
- [ ] Shared types across API boundary where possible
- [ ] No N+1 queries
- [ ] Both sides in same commit for atomicity
