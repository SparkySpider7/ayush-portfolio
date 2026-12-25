# Database Migrations

This directory contains versioned PostgreSQL migrations and an automated runner so schema creation and initial seeding happen with zero manual SQL work locally or during deployment.

## Structure

- `migrations/001_initial_schema.sql` — Creates all 10 portfolio + admin tables, triggers, and indexes.
- `migrations/002_seed_portfolio.sql` — Idempotently seeds starter content matching the portfolio design (does **not** hardcode an admin password).
- `rollbacks/001_initial_schema.down.sql` — Drops all tables if you ever need a clean reset.
- `migrate.sh` — Tracks applied files and SHA-256 checksums in `schema_migrations`, waits for PostgreSQL readiness, and applies only new migrations inside atomic transactions.

## Running Automatically

### Option A: Using `migrate.sh` (Deploy Command / CI / Local)

Set `DATABASE_URL` (or standard `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD`, `PGDATABASE` variables, or place them in `.env`), then run:

```bash
./database/migrate.sh
```

In cloud platforms (Render, Railway, Fly.io, Docker entrypoint), set `./database/migrate.sh` as your **Pre-Deploy / Release command** or run it right before starting the backend server:

```bash
./database/migrate.sh && <your-backend-start-command>
```

### Option B: Docker PostgreSQL Auto-Init (Local Dev)

If you run PostgreSQL via Docker Compose for fresh local setup, mounting `./database/migrations` into `/docker-entrypoint-initdb.d` runs all `*.sql` files automatically on first database creation:

```yaml
services:
  postgres:
    image: postgres:17-alpine
    environment:
      POSTGRES_DB: cyber_portfolio
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: changeme
    volumes:
      - pg_data:/var/lib/postgresql/data
      - ./database/migrations:/docker-entrypoint-initdb.d:ro
```

> Note: When adding future migrations (e.g. `003_add_resume_url.sql`), always create a new numbered file instead of editing an already-applied migration.
