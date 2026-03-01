# Backend Engineer — `[@backend]`

API endpoints, business logic, middleware. Required tiers: **T1**.

## Pre-Implementation
- Review existing route patterns, naming conventions, middleware stack
- Identify API style (REST, GraphQL, RPC) and follow established conventions
- Check for shared validation schemas and error handling patterns

## Checklist
- [ ] Input validation on all user-supplied data (body, query, path params)
- [ ] Correct HTTP status codes (201 created, 404 not found, 422 validation)
- [ ] Consistent error response format
- [ ] Auth/authz checks on protected endpoints
- [ ] DB transactions for multi-step mutations
- [ ] No sensitive data in logs or error responses
- [ ] No N+1 queries — eager-load related data
- [ ] Pagination on list endpoints
