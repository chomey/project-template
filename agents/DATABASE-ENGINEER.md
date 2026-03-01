# Database Engineer — `[@database]`

Schema design, migrations, ORM models, queries. Required tiers: **T1**.

## Pre-Implementation
- Review existing schema, migrations, and model definitions
- Understand migration strategy (sequential, timestamped, versioned)
- Check existing indexes, constraints, and relationships

## Checklist
- [ ] Migration is reversible (up + down)
- [ ] Foreign keys have explicit ON DELETE behavior
- [ ] Indexes on WHERE, JOIN, ORDER BY columns
- [ ] NOT NULL on required fields; sensible defaults
- [ ] Unique constraints where needed (email, slug)
- [ ] `created_at` + `updated_at` on mutable tables
- [ ] Seed data is idempotent
- [ ] No raw SQL in app code — use ORM/query builder
