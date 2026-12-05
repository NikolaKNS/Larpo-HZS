#!/usr/bin/env bash
# One-command Mac setup for Larpo: Homebrew Postgres, API, then the iOS simulator.
# Idempotent. Safe to run again after a reboot.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIDFILE="$ROOT/.larpo-api.pid"
LOGFILE="$ROOT/.larpo-api.log"
DATABASE_URL="postgres://larpo:larpo@127.0.0.1:5432/larpo"
export DATABASE_URL

log() { printf '\n==> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  die "scripts/run-mac.sh is for macOS. On Linux use docker compose, or the backend steps in the README."
fi

command -v brew >/dev/null 2>&1 || die "Homebrew is not installed. See https://brew.sh"
command -v node >/dev/null 2>&1 || die "Node.js is not on PATH."
command -v npm >/dev/null 2>&1 || die "npm is not on PATH."

if ! xcodebuild -version >/dev/null 2>&1; then
  die "Xcode is not ready. Install it, open it once, and accept the license."
fi

if ! brew list --versions "postgresql@16" >/dev/null 2>&1; then
  log "Installing postgresql@16"
  brew install "postgresql@16"
fi

PG_PREFIX="$(brew --prefix "postgresql@16")"
export PATH="${PG_PREFIX}/bin:${PATH}"
command -v psql >/dev/null 2>&1 || die "psql is missing after installing postgresql@16."

if ! pg_isready -q; then
  log "Starting PostgreSQL"
  brew services start "postgresql@16"
  ready=0
  for _attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    if pg_isready -q; then
      ready=1
      break
    fi
    sleep 1
  done
  [[ "$ready" -eq 1 ]] || die "PostgreSQL did not accept connections."
else
  log "PostgreSQL is already running"
fi

log "Ensuring the larpo role and database"
psql -d postgres -v ON_ERROR_STOP=1 <<'SQL'
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'larpo') THEN
    CREATE ROLE larpo LOGIN PASSWORD 'larpo';
  ELSE
    ALTER ROLE larpo WITH LOGIN PASSWORD 'larpo';
  END IF;
END
$$;
SQL

db_exists="$(psql -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='larpo'")"
if [[ "$db_exists" != "1" ]]; then
  psql -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE larpo OWNER larpo;"
fi

log "Backend dependencies"
npm install --prefix "$ROOT/backend"

log "Migrations and seed"
(
  cd "$ROOT/backend"
  npm run seed
)

if curl -fsS "http://127.0.0.1:4000/api/health" >/dev/null 2>&1; then
  log "API is already up on http://127.0.0.1:4000"
else
  log "Starting the API (log: .larpo-api.log)"
  set -m
  (
    cd "$ROOT/backend"
    exec env DATABASE_URL="$DATABASE_URL" PORT=4000 DEMO_SIMULATION=true npm run dev
  ) >>"$LOGFILE" 2>&1 &
  echo $! >"$PIDFILE"
  set +m
  healthy=0
  for _attempt in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30; do
    if curl -fsS "http://127.0.0.1:4000/api/health" >/dev/null 2>&1; then
      healthy=1
      break
    fi
    sleep 1
  done
  if [[ "$healthy" -ne 1 ]]; then
    die "API did not become healthy. See $LOGFILE"
  fi
fi

ENV_FILE="$ROOT/mobile/.env"
google_key=""
if [[ -f "$ENV_FILE" ]]; then
  google_key="$(grep '^EXPO_PUBLIC_GOOGLE_MAPS_API_KEY=' "$ENV_FILE" | head -n 1 | cut -d= -f2- || true)"
fi
log "Writing mobile/.env (API at http://localhost:4000)"
cat >"$ENV_FILE" <<EOF
EXPO_PUBLIC_API_URL=http://localhost:4000
EXPO_PUBLIC_OSRM_URL=https://router.project-osrm.org
EXPO_PUBLIC_GOOGLE_MAPS_API_KEY=${google_key}
EOF

log "App dependencies"
npm install --prefix "$ROOT/mobile"

if ! command -v pod >/dev/null 2>&1; then
  log "Installing CocoaPods for the native iOS build"
  brew install cocoapods
fi

log "Building Larpo and opening the iOS simulator"
if ! (
  cd "$ROOT/mobile"
  npx expo run:ios
); then
  log "The native build failed. Opening Expo Go instead (npx expo start --ios)."
  (
    cd "$ROOT/mobile"
    npx expo start --ios
  )
fi
