# Pawrrtal

## Context

Use this when applying Infisical CLI secrets to Pawrrtal. Pawrrtal has gateway/runtime secrets and per-workspace encrypted secrets; do not collapse them into one `.env`.

## Input

- Pawrrtal repo path, supplied as `PAWRRTAL_REPO` or discovered from the current checkout.
- Target environment: local dev, service, CI, or user workspace.
- Infisical project/env/domain.

## Steps

### 1. Respect Pawrrtal's Two Secret Planes

Pawrrtal gateway settings live in backend config and can be injected at process start. Workspace/user provider keys live in encrypted per-workspace `.env` files and are managed through the workspace env API/CLI.

Gateway examples:

- `AUTH_SECRET`
- `WORKSPACE_ENCRYPTION_KEY`
- `DATABASE_URL`
- `CORS_ORIGINS`
- shared fallback provider keys such as `GEMINI_API_KEY`, `OPENAI_API_KEY`, `EXA_API_KEY`

Workspace examples:

- `GEMINI_API_KEY`
- `OPENAI_API_KEY`
- `OPENAI_CODEX_OAUTH_TOKEN`
- `NOTION_API_KEY`
- `GITHUB_TOKEN`
- plugin-declared workspace env keys

When a key is user/workspace-owned, use:

```bash
just paw workspace env set KEY=value --workspace <workspace-id>
```

or the Settings UI/API. Do not bypass it by injecting a gateway env var unless the desired behavior is a global fallback.

### 2. Run Local Dev With Infisical

From the Pawrrtal repo:

```bash
cd "$PAWRRTAL_REPO"
infisical run \
  --projectId="$INFISICAL_PROJECT_ID" \
  --env="${INFISICAL_ENV:-dev}" \
  --domain="$INFISICAL_DOMAIN" \
  -- just dev
```

For Telegram polling:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- just dev-telegram
```

Before claiming startup works, use Pawrrtal's own gates inside the wrapper:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- just env-check
```

### 3. Avoid Rewriting `backend/.env` When Process Injection Works

Pawrrtal's `scripts/paw` loads `backend/.env` when present. If you use Infisical injection, prefer one of:

- Leave `backend/.env` as minimal non-secret local defaults.
- Move secret values into Infisical and run `just dev`/`scripts/paw` through `infisical run`.
- For a service launcher, wrap the service command with `infisical run` or generate a root-only env file from Infisical only when systemd cannot wrap the command cleanly.

### 4. Service Target Caveat

Pawrrtal currently has a Bitwarden Secrets Manager service path (`paw services ...`) that expects `BWS_ACCESS_TOKEN` via a root-owned env file. Do not silently replace that with Infisical. If migrating, make it an explicit service-target change and verify:

```bash
just paw services install <target> --dry-run
just paw services status <target>
```

### 5. Verify Without Leaking Values

Use presence checks and Pawrrtal health checks:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- \
  bash -lc 'test -n "${AUTH_SECRET:-}" && test -n "${WORKSPACE_ENCRYPTION_KEY:-}" && echo PAWRRTAL_GATEWAY_KEYS_PRESENT'
```

Then use repo-native checks:

```bash
infisical run --projectId="$INFISICAL_PROJECT_ID" --env=dev --domain="$INFISICAL_DOMAIN" -- just env-check
```

## Done

Tell the user:

- Which keys are gateway/runtime and which are workspace/user.
- The exact `infisical run` command used.
- Pawrrtal verification result.
- Any existing Bitwarden service-path interaction that remains unchanged.
