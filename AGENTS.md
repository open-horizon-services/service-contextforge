# AGENTS.md

AI coding assistant guidance for the `service-contextforge` Open Horizon service.

## Purpose

This repository packages [ContextForge](https://ibm.github.io/mcp-context-forge/) as an
Open Horizon edge service for x86 (amd64) nodes. It pulls a pre-built container image from
`ghcr.io/ibm/mcp-context-forge` — there is no local build step.

## Key Files

| File | Role |
|------|------|
| `service.definition.json` | Open Horizon service definition (amd64, port 4444, SQLite volume, secrets, userInput) |
| `service.policy.json` | Service-level constraints (`purpose == mcp-gateway`) |
| `deployment.policy.json` | Deployment policy with default userInput values |
| `node.policy.json` | Node property `purpose=mcp-gateway` triggers auto-deployment |
| `Makefile` | All local and hub operations |
| `README.md` | User-facing documentation |

## Local Test Workflow

```bash
make run     # start container on port 4444
make test    # health check
make stop    # tear down
```

## Hub Publish Workflow

```bash
source ../oh-credentials/mycreds.env
make publish   # publish-service + add-secrets + publish-policy
```

## Policy Matching

The three-way policy match that triggers automatic deployment:

- **Node property**: `purpose=mcp-gateway` (set by `node.policy.json`)
- **Deployment constraint**: `purpose == mcp-gateway` (set by `deployment.policy.json`)
- **Service constraint**: `purpose == mcp-gateway` (set by `service.policy.json`)

All three must align before the hub forms an agreement and deploys the service.

## Secrets

Never commit secrets. The three required secrets are stored in the Open Horizon vault via
`make add-secrets`:

- `contextforge_jwt_secret_key`
- `contextforge_auth_encryption_secret`
- `contextforge_basic_auth_password`

## Makefile Variable Overrides

All variables in the Makefile use `?=` so they can be overridden from the environment:

```bash
make run DOCKER_IMAGE_VERSION=1.0.0-RC-2 LOG_LEVEL=INFO
```

## Conventions

- JSON files use `$VARIABLE` placeholders that `hzn` substitutes from the environment at
  publish time. Do not hard-code org IDs or version numbers.
- Keep `README.md` user-facing (setup, configuration, troubleshooting).
- Keep `AGENTS.md` assistant-facing (file roles, workflows, conventions).
