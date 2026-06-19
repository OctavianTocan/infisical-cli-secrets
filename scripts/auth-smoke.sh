#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage: scripts/auth-smoke.sh [machine-env-file]

Loads optional machine identity env, logs into Infisical with universal auth,
and prints redacted login status JSON. Required env vars:
  INFISICAL_DOMAIN
  INFISICAL_CLIENT_ID
  INFISICAL_CLIENT_SECRET
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

env_file="${1:-${INFISICAL_MACHINE_ENV_FILE:-}}"
if [[ -n "${env_file}" ]]; then
  if [[ ! -f "${env_file}" ]]; then
    printf 'machine env file not found: %s\n' "${env_file}" >&2
    exit 1
  fi
  set -a
  # shellcheck disable=SC1090
  . "${env_file}"
  set +a
fi

: "${INFISICAL_DOMAIN:?INFISICAL_DOMAIN is required}"
: "${INFISICAL_CLIENT_ID:?INFISICAL_CLIENT_ID is required}"
: "${INFISICAL_CLIENT_SECRET:?INFISICAL_CLIENT_SECRET is required}"

export INFISICAL_TOKEN="$(
  infisical login \
    --method=universal-auth \
    --client-id="${INFISICAL_CLIENT_ID}" \
    --client-secret="${INFISICAL_CLIENT_SECRET}" \
    --domain="${INFISICAL_DOMAIN}" \
    --silent \
    --plain
)"

infisical login status --json --domain="${INFISICAL_DOMAIN}" \
  | sed -E 's/"token":"[^"]+"/"token":"[REDACTED]"/g'
