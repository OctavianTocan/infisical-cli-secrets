# Auth

## Context

Use this when an agent needs an Infisical CLI session, a machine identity token, or a safe proof that auth works.

## Input

- `INFISICAL_DOMAIN` or `--domain` for self-hosted/EU/non-default instances.
- For machine identity: `INFISICAL_CLIENT_ID`, `INFISICAL_CLIENT_SECRET`, and usually `INFISICAL_PROJECT_ID`.
- Optional `INFISICAL_MACHINE_ENV_FILE` containing those values.

## Steps

### 1. Choose Auth Mode

Use browser or interactive login for a human workstation. Use machine identity for headless agents, VPS services, CI, and automation.

For self-hosted instances, always set the domain explicitly. The official CLI docs state that non-US Cloud and self-hosted instances require `--domain` on commands or `INFISICAL_API_URL`/domain configuration.

### 2. Load Machine Credentials Without Printing Them

If the user has a machine env file:

```bash
set -a
. "$INFISICAL_MACHINE_ENV_FILE"
set +a
```

If a host has a local Infisical service directory, it may also keep a protected machine identity env file there. Set `INFISICAL_MACHINE_ENV_FILE` to that path and load it with the generic command above instead of hardcoding the path in reusable instructions.

Never echo `INFISICAL_CLIENT_SECRET` or `INFISICAL_TOKEN`.

### 3. Create an Ephemeral Token

For machine identity:

```bash
export INFISICAL_TOKEN="$(
  infisical login \
    --method=universal-auth \
    --client-id="$INFISICAL_CLIENT_ID" \
    --client-secret="$INFISICAL_CLIENT_SECRET" \
    --domain="$INFISICAL_DOMAIN" \
    --silent \
    --plain
)"
```

For user login:

```bash
infisical login --domain="$INFISICAL_DOMAIN"
```

### 4. Verify Status With Redaction

Prefer the bundled script:

```bash
scripts/auth-smoke.sh "$INFISICAL_MACHINE_ENV_FILE"
```

Or run manually:

```bash
infisical login status --json --domain="$INFISICAL_DOMAIN" \
  | sed -E 's/"token":"[^"]+"/"token":"[REDACTED]"/g'
```

The expected proof is `status: authenticated`, `principalType: machine-identity` or user identity metadata, and `verification.state: verified`.

### 5. Handle Failures

- DNS/network errors: stop and report network/tailnet reachability. Do not retry with public exposure.
- `401`/auth rejected: re-check identity access and domain, then re-login once.
- Missing project access: do not create a wider token; ask for project-scoped access.

## Done

Tell the user:

- Auth mode used.
- Domain used.
- Principal type/name and verification state.
- Token expiry if status reports it.
- That no secret values were printed.
