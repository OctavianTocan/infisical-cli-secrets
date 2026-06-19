# Research Notes

## Official Infisical CLI Docs Checked

- Install overview: `https://infisical.com/docs/cli/overview`
- `infisical login`: `https://infisical.com/docs/cli/commands/login`
- `infisical run`: `https://infisical.com/docs/cli/commands/run`
- `infisical secrets`: `https://infisical.com/docs/cli/commands/secrets`

## Current Findings

- The CLI retrieves, modifies, exports, and injects secrets into processes.
- Linux package repositories moved to `artifacts-cli.infisical.com`; old Cloudsmith repositories stop serving on 2026-09-16.
- `infisical run` injects secrets into a child process with `infisical run [options] -- <command>`.
- Machine identity auth should capture a token with `infisical login --method=universal-auth --client-id=... --client-secret=... --silent --plain`.
- `--projectId` is required when fetching secrets with machine identity auth.
- Self-hosted and non-US Cloud instances require `--domain` on commands or `INFISICAL_API_URL`/domain configuration.
- `--watch` is intended for development reloads, not production auto-restarts by default.
- `infisical secrets get --plain` and `infisical secrets --plain` print secret values and should not be used for routine verification.

## Local Runtime Findings Checked 2026-06-19

- CLI binary was available on PATH.
- CLI version observed: `0.43.96`.
- Self-hosted runbook exists in the local Infisical service directory.
- Self-hosted app was private-network-only.
- Machine identity env file convention: protected local env file with mode `0600`, referenced through `INFISICAL_MACHINE_ENV_FILE`.
- Auth smoke succeeded with `principalType=machine-identity`, `authMethod=universal-auth`, and verified state.
- `infisical run` smoke succeeded and printed `INFISICAL_RUN_OK` without printing secret values.

## Pawrrtal Findings Checked 2026-06-19

- Repo: local Pawrrtal checkout referenced through `PAWRRTAL_REPO`.
- `just dev` runs `bun run dev.ts`; `just env-check` and `just smoke-dev` are the repo-native startup gates.
- `scripts/paw` loads `backend/.env` through `python -m dotenv` when present.
- `backend/app/infrastructure/keys.py` defines encrypted per-workspace env files and workspace-to-gateway fallback.
- `paw workspace env get|set|unset` manages workspace env through the API.
- Service install paths currently integrate with Bitwarden Secrets Manager; migration to Infisical should be explicit.
