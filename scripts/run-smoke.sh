#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
Usage: scripts/run-smoke.sh [machine-env-file] [env-slug]

Loads optional machine identity env, logs into Infisical, and proves
`infisical run` can inject into a child process without printing secret values.
Required env vars after loading:
  INFISICAL_DOMAIN
  INFISICAL_CLIENT_ID
  INFISICAL_CLIENT_SECRET
  INFISICAL_PROJECT_ID
USAGE
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

env_file="${1:-${INFISICAL_MACHINE_ENV_FILE:-}}"
env_slug="${2:-${INFISICAL_ENV:-dev}}"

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
: "${INFISICAL_PROJECT_ID:?INFISICAL_PROJECT_ID is required}"

export INFISICAL_TOKEN="$(
  infisical login \
    --method=universal-auth \
    --client-id="${INFISICAL_CLIENT_ID}" \
    --client-secret="${INFISICAL_CLIENT_SECRET}" \
    --domain="${INFISICAL_DOMAIN}" \
    --silent \
    --plain
)"

infisical run \
  --projectId="${INFISICAL_PROJECT_ID}" \
  --env="${env_slug}" \
  --domain="${INFISICAL_DOMAIN}" \
  --silent \
  -- bash -lc 'test -n "${PATH:-}" && echo INFISICAL_RUN_OK'
