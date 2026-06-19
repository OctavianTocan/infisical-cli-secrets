# Sync

## Context

Use this when adding, updating, importing, or auditing Infisical secrets. This path changes secret state, so it is slower and more deliberate than `run`.

## Input

- Secret key names.
- Target project ID, environment slug, and path.
- Values supplied by the user through a secure mechanism, local protected file, or existing environment variables.

## Steps

### 1. Separate Key Inventory From Values

First inventory key names without values:

```bash
rg -n "^[A-Z0-9_]+=" .env.example backend/.env.example frontend/.env.example 2>/dev/null
```

Report key names and target environment. Do not show real values.

### 2. Set Secrets Without Echoing Values

If a value is already in the shell:

```bash
infisical secrets set "KEY_NAME=$KEY_NAME" \
  --projectId="$INFISICAL_PROJECT_ID" \
  --env="$INFISICAL_ENV" \
  --path="/" \
  --domain="$INFISICAL_DOMAIN" \
  --silent
```

If importing from a protected file:

```bash
chmod 600 /path/to/local.env
infisical secrets set --file=/path/to/local.env \
  --projectId="$INFISICAL_PROJECT_ID" \
  --env="$INFISICAL_ENV" \
  --path="/" \
  --domain="$INFISICAL_DOMAIN" \
  --silent
```

Only import from files the user has explicitly approved. Never commit the file.

### 3. Verify Presence, Not Value

Avoid `--plain` for verification because it prints values. Prefer a child process presence check:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env="$INFISICAL_ENV" --domain="$INFISICAL_DOMAIN" -- \
  bash -lc 'test -n "${KEY_NAME:-}" && echo KEY_NAME_PRESENT'
```

For many keys, print only names whose variables are non-empty:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env="$INFISICAL_ENV" --domain="$INFISICAL_DOMAIN" -- \
  bash -lc 'for k in KEY_A KEY_B KEY_C; do test -n "${!k:-}" && printf "%s_PRESENT\n" "$k"; done'
```

### 4. Delete Carefully

Deletion is destructive. Confirm the key, project, env, and path first. If the installed CLI delete command fails or is known broken, use the Infisical UI or documented API path instead of repeated CLI retries.

### 5. Update Examples Separately

Update `.env.example` or docs with key names and comments only. Never include live values.

## Done

Tell the user:

- Keys created/updated by name.
- Project/env/path.
- Verification method used.
- Any keys intentionally left unset.
