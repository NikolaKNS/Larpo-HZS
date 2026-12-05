#!/usr/bin/env bash
# Stop the Larpo API started by scripts/run-mac.sh.
# Postgres keeps running. Pass --postgres to stop the Homebrew service too.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PIDFILE="$ROOT/.larpo-api.pid"

if [[ -f "$PIDFILE" ]]; then
  pid="$(cat "$PIDFILE")"
  if [[ -n "$pid" ]]; then
    kill -- "-${pid}" 2>/dev/null || kill "$pid" 2>/dev/null || true
  fi
  rm -f "$PIDFILE"
  printf 'Stopped the Larpo API.\n'
else
  printf 'The Larpo API pid file is not present.\n'
fi

if [[ "${1:-}" == "--postgres" ]]; then
  command -v brew >/dev/null 2>&1 || {
    printf 'error: Homebrew is not installed, so PostgreSQL was not stopped.\n' >&2
    exit 1
  }
  brew services stop "postgresql@16"
  printf 'Stopped postgresql@16.\n'
fi
