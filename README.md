# Infisical CLI Secrets

> Clean, no-leak Infisical CLI workflows for agents, dev services, CI, and Pawrrtal.

## What It Does

This skill teaches an agent how to use the Infisical CLI as a secret boundary: authenticate with user login or machine identity, inject secrets into child processes with `infisical run`, verify behavior without printing values, and decide when a secret belongs in an application-owned encrypted workspace store instead of gateway env.

It is grounded in current Infisical CLI docs, a live local CLI smoke, and Pawrrtal's existing secret architecture.

## Structure

```text
.
├── SKILL.md
├── README.md
├── LICENSE
├── CHANGELOG.md
├── cookbook/
│   ├── auth.md
│   ├── pawrrtal.md
│   ├── recon.md
│   ├── run.md
│   └── sync.md
├── references/
│   └── research-notes.md
└── scripts/
    ├── auth-smoke.sh
    └── run-smoke.sh
```

## Commands

| Command | Purpose |
| --- | --- |
| `/infisical-cli-secrets recon` | Inspect a repo and classify its secret planes. |
| `/infisical-cli-secrets auth` | Authenticate safely and verify without leaking tokens. |
| `/infisical-cli-secrets run` | Wrap a process with Infisical secret injection. |
| `/infisical-cli-secrets sync` | Add/update/audit secret keys without printing values. |
| `/infisical-cli-secrets pawrrtal` | Apply the pattern to Pawrrtal gateway and workspace secrets. |

## Installation

From the published repo:

```bash
npx skills add OctavianTocan/infisical-cli-secrets
```

From a local checkout:

```bash
npx skills add /path/to/infisical-cli-secrets --list
```

Manual copy for Codex-style agents:

```bash
mkdir -p ~/.agents/skills
cp -R /path/to/infisical-cli-secrets ~/.agents/skills/
```

## Usage

```text
/infisical-cli-secrets recon this repo and tell me the clean secret flow
/infisical-cli-secrets auth with the machine identity env file
/infisical-cli-secrets run just dev through Infisical
/infisical-cli-secrets pawrrtal wire local dev secrets cleanly
```

## License

MIT
