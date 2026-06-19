# Recon

## Context

Use this when a repo or service needs secrets through Infisical but the current env model is unknown. The goal is to classify where secrets belong before changing anything.

## Input

- Repo path or service path.
- Optional target environment: local dev, CI, staging, production, or self-hosted VPS.
- Optional command the user wants to run.

## Steps

### 1. Read the Existing Secret Contract

Inspect only metadata and examples first:

```bash
rg -n "env|secret|API_KEY|TOKEN|AUTH|DATABASE_URL" README.md docs scripts justfile package.json pyproject.toml 2>/dev/null
rg --files -g '.env.example' -g '*.env.example' -g '.env*.example' -g 'docker-compose*.yml'
```

Do not read real `.env` files or credential stores. If examples are incomplete, inspect typed config modules, service launchers, and deployment docs.

### 2. Classify the Secret Plane

Use this decision table:

| Secret type | Clean Infisical pattern |
| --- | --- |
| Dev server/provider key | `infisical run -- <dev command>` |
| One-shot script key | `infisical run -- <script command>` |
| Systemd/service runtime key | Unit or launcher runs through `infisical run`, or a root-only env file is generated from Infisical if the service cannot wrap. |
| CI secret | CI native secret store should hold Infisical machine credentials or a scoped token, then run `infisical run`. |
| User/workspace-owned application credential | Use the app's encrypted workspace/user secret API, not gateway env injection. |
| Public frontend config | Do not store as a secret unless it truly is confidential. |

### 3. Identify Required Keys Without Values

Build a key inventory from examples and config code. Report names, target env, and whether each key is gateway-level or workspace/user-level. Never include values.

### 4. Check CLI and Domain State

Run:

```bash
infisical --version
infisical run --help
infisical login --help
```

For self-hosted Infisical, verify the domain source without printing credentials:

```bash
printf 'INFISICAL_DOMAIN=%s\n' "${INFISICAL_DOMAIN:-unset}"
printf 'INFISICAL_API_URL=%s\n' "${INFISICAL_API_URL:-unset}"
```

### 5. Recommend the Integration Shape

Produce a short recommendation with:

- Secret plane classification.
- Exact command wrapper to use.
- Env slug and project ID source.
- What must stay out of files/logs.
- Verification command that does not reveal values.

## Done

Tell the user:

- Which secret plane(s) exist.
- Which Infisical command pattern you will use.
- Any unknowns that must be resolved before changing runtime behavior.
