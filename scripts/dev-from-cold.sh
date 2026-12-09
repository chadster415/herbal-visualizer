#!/bin/bash
# Start everything needed for local dev, from a cold machine (e.g. after a reboot):
#   1. Colima (Docker VM) - start it, falling back to the full recovery script
#   2. Supabase (local DB) - start it if it isn't already running
#   3. Next.js dev server
# Run via: pnpm dev-from-cold

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR/.."

docker_ok() {
  docker info >/dev/null 2>&1
}

echo "==> Checking Colima / Docker..."
if docker_ok; then
  echo "    Docker is up."
else
  echo "    Docker not reachable. Trying 'colima start'..."
  if colima start && docker_ok; then
    echo "    Colima started."
  else
    echo "    'colima start' failed. Running full recovery (restart-colima.sh)..."
    bash "$SCRIPT_DIR/restart-colima.sh"
    if ! docker_ok; then
      echo "!!  Docker still not reachable after recovery. Giving up." >&2
      exit 1
    fi
  fi
fi

echo "==> Checking Supabase..."
if supabase status >/dev/null 2>&1; then
  echo "    Supabase is already running."
else
  echo "    Starting Supabase..."
  supabase start
fi

echo "==> Starting Next.js dev server..."
exec ./node_modules/.bin/next dev
