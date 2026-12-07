#!/usr/bin/env bash
# Creates .env from .env.example with freshly generated secrets, and checks your tools.
# Safe to re-run: an existing .env is never overwritten.
set -euo pipefail
cd "$(dirname "$0")/.."

missing=0
need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "  missing: $1  ($2)" >&2
    missing=1
  fi
}

echo "Checking tools..."
need node "Node.js 22+"
need git "git"
if ! command -v pnpm >/dev/null 2>&1; then
  echo "  pnpm not found: run 'corepack enable' (Node ships corepack) or install pnpm 10" >&2
  missing=1
fi
if ! command -v podman >/dev/null 2>&1 && ! command -v docker >/dev/null 2>&1; then
  echo "  missing: podman (or docker) to run the db / RustFS containers" >&2
  missing=1
fi

if [ -f .env ]; then
  echo ".env already exists - leaving it untouched."
else
  rand() { head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n'; }  # 64 hex chars, URL-safe
  pg="$(rand | cut -c1-40)"
  ak="$(rand | cut -c1-20)"
  sk="$(rand | cut -c1-40)"
  auth="$(rand)"
  sed -e "s|__PG_PASSWORD__|${pg}|g" \
      -e "s|__RUSTFS_ACCESS_KEY__|${ak}|g" \
      -e "s|__RUSTFS_SECRET_KEY__|${sk}|g" \
      -e "s|__AUTH_SECRET__|${auth}|g" \
      .env.example > .env
  chmod 600 .env
  echo "Created .env with generated secrets (git-ignored)."
fi

if [ "$missing" -ne 0 ]; then
  echo "Install the missing tools above, then re-run this script." >&2
  exit 1
fi

cat <<'EOF'

Next steps:
  pnpm install                      # creates pnpm-lock.yaml the first time - commit it
  pnpm stack:up                     # PostgreSQL + RustFS + receipts bucket
  pnpm db:migrate --name init       # creates and applies the first migration - commit it
  pnpm dev                          # http://localhost:3000  (readiness: /api/health/ready)
EOF
