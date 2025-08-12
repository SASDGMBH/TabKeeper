#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# rollback_last.sh
# Roll back the *last* applied patch if a matching rollback script exists.
# It looks for a file named <name>__rollback.sql in patches/rollback.
# Usage: ./rollback_last.sh
# Dependencies: bash, mysql client
# -----------------------------------------------------------------------------
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATCHES_DIR="${ROOT_DIR}/patches"
ROLLBACK_DIR="${PATCHES_DIR}/rollback"
LOG_DIR="${ROOT_DIR}/.migrate"
LOG_FILE="${LOG_DIR}/applied_migrations.log"

if [[ ! -f "${LOG_FILE}" ]] || [[ ! -s "${LOG_FILE}" ]]; then
  echo "No applied migrations found."
  exit 0
fi

# Load environment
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

MYSQL_CMD=( mysql
  --host="${MYSQL_HOST}"
  --port="${MYSQL_PORT}"
  --user="${MYSQL_USER}"
  --database="${MYSQL_DB}"
  --default-character-set=utf8mb4
  --comments
)

# Get last applied file
LAST_FILE="$(tail -n 1 "${LOG_FILE}")"
BASE_NAME="$(basename -- "${LAST_FILE}")"

# Derive rollback filename
ROLLBACK_NAME="${BASE_NAME%.sql}__rollback.sql"
ROLLBACK_FILE="${ROLLBACK_DIR}/${ROLLBACK_NAME}"

if [[ ! -f "${ROLLBACK_FILE}" ]]; then
  echo "No rollback script found for: ${BASE_NAME}"
  echo "Expected: ${ROLLBACK_FILE}"
  exit 1
fi

echo "ROLLBACK: ${ROLLBACK_FILE#${ROOT_DIR}/} (for ${BASE_NAME})"
"${MYSQL_CMD[@]}" < "${ROLLBACK_FILE}"

# Remove last entry from log (only if rollback succeeds)
tmp="${LOG_FILE}.tmp"
head -n -1 "${LOG_FILE}" > "${tmp}" || true
mv "${tmp}" "${LOG_FILE}"

echo "Rollback complete. Updated log at ${LOG_FILE}"
