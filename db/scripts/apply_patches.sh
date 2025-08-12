#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# apply_patches.sh
# Apply schema and patch SQL files in order.
# Keeps a log of applied files to allow simple rollback of the last change.
# Usage: ./apply_patches.sh [--dry-run]
# Dependencies: bash, mysql client
# -----------------------------------------------------------------------------
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCHEMA_DIR="${ROOT_DIR}/schema"
PATCHES_DIR="${ROOT_DIR}/patches"
ROLLBACK_DIR="${PATCHES_DIR}/rollback"
LOG_DIR="${ROOT_DIR}/.migrate"
LOG_FILE="${LOG_DIR}/applied_migrations.log"

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

mkdir -p "${LOG_DIR}"

# Load environment
# Expected vars: MYSQL_USER, MYSQL_DB
# Optional: MYSQL_HOST (default: localhost), MYSQL_PORT (default: 3306), MYSQL_PWD
if [[ -f "${ROOT_DIR}/.env" ]]; then
  # shellcheck disable=SC1090
  source "${ROOT_DIR}/.env"
fi

MYSQL_HOST="${MYSQL_HOST:-localhost}"
MYSQL_PORT="${MYSQL_PORT:-3306}"

if [[ -z "${MYSQL_USER:-}" || -z "${MYSQL_DB:-}" ]]; then
  echo "ERROR: Please set MYSQL_USER and MYSQL_DB (via .env or environment)"
  exit 1
fi

# Build mysql command (MYSQL_PWD can be set in environment or ~/.my.cnf can be used)
MYSQL_CMD=( mysql
  --host="${MYSQL_HOST}"
  --port="${MYSQL_PORT}"
  --user="${MYSQL_USER}"
  --database="${MYSQL_DB}"
  --default-character-set=utf8mb4
  --comments
)

# Gather files in deterministic order
mapfile -t FILES < <(find "${SCHEMA_DIR}" -maxdepth 1 -type f -name '*.sql' -print;                      find "${PATCHES_DIR}" -maxdepth 1 -type f -name '*.sql' -print | sort)

if (( ${#FILES[@]} == 0 )); then
  echo "Nothing to apply."
  exit 0
fi

apply_one() {
  local f="$1"
  if grep -Fxq "$f" "${LOG_FILE}" 2>/dev/null; then
    echo "SKIP (already applied): ${f#${ROOT_DIR}/}"
    return 0
  fi
  echo "APPLY: ${f#${ROOT_DIR}/}"
  if (( DRY_RUN )); then
    echo "  (dry-run) would execute with mysql"
  else
    "${MYSQL_CMD[@]}" < "$f"
    echo "$f" >> "${LOG_FILE}"
  fi
}

for f in "${FILES[@]}"; do
  apply_one "$f"
done

echo "Done. Log at ${LOG_FILE}"
