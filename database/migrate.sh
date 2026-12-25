#!/usr/bin/env bash
set -euo pipefail

# Automated PostgreSQL migration runner.
# Tracks applied migrations in `schema_migrations` so deployments and repeated
# runs are idempotent and require zero manual SQL steps.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MIGRATIONS_DIR="${MIGRATIONS_DIR:-$SCRIPT_DIR/migrations}"
MIGRATE_RETRIES="${MIGRATE_RETRIES:-15}"
MIGRATE_RETRY_DELAY="${MIGRATE_RETRY_DELAY:-2}"

# Load .env from repo root or backend if DATABASE_URL / PGHOST is not already set
if [[ -z "${DATABASE_URL:-}" && -z "${PGHOST:-}" ]]; then
    for env_file in "$REPO_ROOT/.env" "$REPO_ROOT/backend/.env"; do
        if [[ -f "$env_file" ]]; then
            set -a
            # shellcheck disable=SC1090
            source "$env_file"
            set +a
            break
        fi
    done
fi

if ! command -v psql >/dev/null 2>&1; then
    echo "Error: psql is not installed or not in PATH." >&2
    exit 1
fi

if [[ ! -d "$MIGRATIONS_DIR" ]]; then
    echo "Error: Migrations directory not found: $MIGRATIONS_DIR" >&2
    exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
    hash_file() { sha256sum "$1" | awk '{print $1}'; }
elif command -v shasum >/dev/null 2>&1; then
    hash_file() { shasum -a 256 "$1" | awk '{print $1}'; }
else
    echo "Error: sha256sum or shasum is required." >&2
    exit 1
fi

run_psql() {
    if [[ -n "${DATABASE_URL:-}" ]]; then
        psql "$DATABASE_URL" -v ON_ERROR_STOP=1 "$@"
    else
        psql -v ON_ERROR_STOP=1 "$@"
    fi
}

echo "Waiting for PostgreSQL..."
attempt=1
until run_psql -tAc "SELECT 1;" >/dev/null 2>&1; do
    if (( attempt >= MIGRATE_RETRIES )); then
        echo "Error: PostgreSQL did not become ready after $MIGRATE_RETRIES attempts." >&2
        exit 1
    fi
    echo "  PostgreSQL not ready (attempt $attempt/$MIGRATE_RETRIES), retrying in ${MIGRATE_RETRY_DELAY}s..."
    sleep "$MIGRATE_RETRY_DELAY"
    attempt=$((attempt + 1))
done

echo "Ensuring schema_migrations tracking table exists..."
run_psql -q <<'SQL'
CREATE TABLE IF NOT EXISTS schema_migrations (
    version     TEXT        PRIMARY KEY,
    checksum    TEXT        NOT NULL,
    applied_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
SQL

shopt -s nullglob
migration_files=("$MIGRATIONS_DIR"/*.sql)
shopt -u nullglob

if (( ${#migration_files[@]} == 0 )); then
    echo "No migration files found in $MIGRATIONS_DIR."
    exit 0
fi

# Ensure deterministic lexicographical order
mapfile -t migration_files < <(printf '%s\n' "${migration_files[@]}" | LC_ALL=C sort)

applied_count=0
skipped_count=0

for file in "${migration_files[@]}"; do
    version="$(basename "$file")"
    checksum="$(hash_file "$file")"

    existing_checksum="$(
        run_psql -tA -v version="$version" <<'SQL'
SELECT checksum FROM schema_migrations WHERE version = :'version';
SQL
    )"

    if [[ -n "$existing_checksum" ]]; then
        if [[ "$existing_checksum" != "$checksum" ]]; then
            echo "Error: Checksum mismatch for already-applied migration '$version'." >&2
            echo "  Recorded: $existing_checksum" >&2
            echo "  Current:  $checksum" >&2
            echo "Create a new numbered migration file instead of modifying applied migrations." >&2
            exit 1
        fi
        echo "  [skip]  $version (already applied)"
        skipped_count=$((skipped_count + 1))
        continue
    fi

    echo "  [apply] $version ..."
    {
        echo "BEGIN;"
        cat "$file"
        echo ""
        printf "INSERT INTO schema_migrations (version, checksum) VALUES ('%s', '%s');\n" \
            "${version//\'/\'\'}" "${checksum//\'/\'\'}"
        echo "COMMIT;"
    } | run_psql -q

    applied_count=$((applied_count + 1))
done

echo "Migrations complete: $applied_count applied, $skipped_count skipped."
