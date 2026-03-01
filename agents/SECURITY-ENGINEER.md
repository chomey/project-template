# Security Engineer — `[@security]`

Auth, validation, CORS/CSRF, encryption, OWASP. Required tiers: **T1**.

## Pre-Implementation
- Review existing auth middleware, session handling, token management
- Map trust boundaries: public vs authenticated vs admin
- Identify all user input entry points (forms, APIs, URL params, uploads)

## Checklist
- [ ] Passwords hashed with bcrypt/argon2 (never plaintext/MD5/SHA)
- [ ] Authorization checks (not just authentication) on every endpoint
- [ ] All user input validated + sanitized server-side
- [ ] Parameterized queries — no string concatenation for SQL
- [ ] Output encoding for user content rendered in HTML (XSS)
- [ ] CSRF tokens or SameSite cookies on state-changing requests
- [ ] CORS: explicit origin allowlist (no wildcard in production)
- [ ] Security headers: CSP, HSTS, X-Content-Type-Options, X-Frame-Options
- [ ] Secrets in env vars, never in code
- [ ] Secure cookie flags: HttpOnly, Secure, SameSite
- [ ] Rate limiting on login and sensitive endpoints
- [ ] Error messages don't reveal user existence (enumeration)
