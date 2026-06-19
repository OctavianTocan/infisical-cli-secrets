# Run

## Context

Use this when a command needs secrets as environment variables. This is the preferred clean path because secrets are injected into the child process instead of written to a repo `.env`.

## Input

- Command to run.
- `INFISICAL_PROJECT_ID`.
- `INFISICAL_ENV` environment slug.
- `INFISICAL_DOMAIN` for self-hosted or non-default Infisical.
- Auth already completed, or machine credentials available.

## Steps

### 1. Confirm the Command Boundary

Wrap the smallest process that needs secrets:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env="${INFISICAL_ENV:-dev}" --domain="$INFISICAL_DOMAIN" -- <command>
```

Examples:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- just dev
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- bash scripts/setup-dev-env.sh
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=staging --domain="$INFISICAL_DOMAIN" -- just paw project up
```

Use `--project-config-dir` only when the repo has `.infisical.json` in a different directory. Use explicit `--projectId` for machine identity.

### 2. Keep Output Safe

Do not run `printenv`, `env`, or app debug commands that dump all environment variables. If you need to prove injection, test for presence only:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- \
  bash -lc 'test -n "${REQUIRED_KEY:-}" && echo REQUIRED_KEY_PRESENT'
```

### 3. Use Watch Only for Development

`--watch` restarts the command when secrets change. Use it for local dev only:

```bash
infisical run --watch --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- just dev
```

Do not use `--watch` in production unless the service is designed for automatic restarts.

### 4. Smoke Test

Prefer the bundled no-leak smoke:

```bash
scripts/run-smoke.sh "$INFISICAL_MACHINE_ENV_FILE" "${INFISICAL_ENV:-dev}"
```

It logs in, runs a child process, and prints only `INFISICAL_RUN_OK`.

## Done

Tell the user:

- The wrapped command.
- Project/env/domain used.
- Whether the command started or the safe smoke passed.
- Any runtime logs relevant to startup, excluding secret values.
