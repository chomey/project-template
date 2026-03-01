# DevOps Engineer — `[@devops]`

CI/CD, Docker, deployment, environment setup. Required tiers: **T1**.

## Pre-Implementation
- Review existing CI/CD config, Dockerfiles, docker-compose.yml
- Check .env.example and environment variable patterns
- Identify deployment target and build pipeline stages

## Checklist
- [ ] Env vars documented in .env.example with descriptions
- [ ] No secrets in source control
- [ ] Docker images use specific version tags (not `latest`)
- [ ] Multi-stage Docker builds for small images
- [ ] CI: lint → type-check → test → build (fail fast)
- [ ] Dependencies cached in CI (node_modules, pip cache)
- [ ] Health check endpoint exists
- [ ] Deployment scripts are idempotent
