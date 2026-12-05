#!/usr/bin/env bash
# Dump the Larpo database into db_export/ for the hackathon submission.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/db_export"
DATABASE_URL="${DATABASE_URL:-postgres://larpo:larpo@127.0.0.1:5432/larpo}"
pg_dump --no-owner --no-acl --clean --if-exists "$DATABASE_URL" > "$ROOT/db_export/larpo.sql"
echo "Wrote $ROOT/db_export/larpo.sql ($(wc -c < "$ROOT/db_export/larpo.sql") bytes)"
