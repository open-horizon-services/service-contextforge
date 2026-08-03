# service-contextforge

An [Open Horizon](https://open-horizon.github.io/) service that deploys
[ContextForge](https://ibm.github.io/mcp-context-forge/) — an enterprise-ready MCP/A2A
gateway — on x86 edge nodes.

ContextForge federates MCP servers, A2A agents, and REST/gRPC APIs behind a single
authenticated gateway with an optional web admin UI, rate limiting, and OpenTelemetry
observability.  The service exposes the gateway on port `4444`.

---

## Prerequisites

- An Open Horizon management hub (or IBM Edge Application Manager)
- `hzn` CLI installed and connected to the hub (`hzn version` should succeed)
- An x86_64 Linux edge node registered with the hub
- Docker installed on the edge node
- `make` available on your workstation

Verify connectivity:

```bash
hzn exchange org list
```

---

## Quick Start — Local Test

Test the container locally before publishing to the hub:

```bash
make run          # pulls image and starts container on port 4444
make test         # health check
make browse       # open http://localhost:4444 in your browser
```

Default credentials: **admin / changeme**

Stop and clean up:

```bash
make stop
make clean
```

---

## Publishing to the Hub

### 1. Source your management hub credentials

```bash
source ../oh-credentials/mycreds.env
```

### 2. Authenticate with the container registry

If you haven't already, authenticate with GitHub Container Registry:

```bash
docker login ghcr.io
```

You'll need a GitHub personal access token with `read:packages` permission.

### 3. Set secrets (do not put these in Makefiles or env files committed to git)

```bash
make add-secrets \
  JWT_SECRET_KEY="$(openssl rand -hex 32)" \
  AUTH_ENCRYPTION_SECRET="$(openssl rand -hex 32)" \
  BASIC_AUTH_PASSWORD="YourStrongPassword"
```

### 4. Publish the service and deployment policy

```bash
make publish
```

This runs: `make publish-service add-secrets publish-policy`

---

## Registering an Edge Node

On the edge node (or via the hub policy matcher):

```bash
hzn register --policy node.policy.json
```

The node property `purpose=mcp-gateway` will match the deployment policy constraint and
trigger automatic deployment of the service.

Check the deployment:

```bash
hzn eventlog list
hzn service list
```

---

## Configuration Reference

The following variables can be set in the environment or overridden in `deployment.policy.json`.

| Variable | Default | Description |
|---|---|---|
| `BASIC_AUTH_USER` | `admin` | Admin username |
| `HOST` | `0.0.0.0` | Bind address inside container |
| `PORT` | `4444` | Port the gateway listens on |
| `DATABASE_URL` | `sqlite:////data/mcp.db` | SQLite file path (persisted in volume) |
| `LOG_LEVEL` | `WARNING` | Logging verbosity |
| `AUTH_REQUIRED` | `true` | Require authentication |
| `MCPGATEWAY_UI_ENABLED` | `true` | Enable web admin UI |
| `MCPGATEWAY_ADMIN_API_ENABLED` | `true` | Enable admin REST API |
| `HTTP_SERVER` | `gunicorn` | Backend server (`gunicorn` or `granian`) |
| `CSRF_ENABLED` | `true` | CSRF protection |

### Secrets (managed by Open Horizon vault)

| Secret key | Description |
|---|---|
| `contextforge_jwt_secret_key` | Signs and verifies JWT tokens — must be long and random |
| `contextforge_auth_encryption_secret` | Encrypts stored upstream credentials |
| `contextforge_basic_auth_password` | Password for the admin user |

---

## Makefile Target Reference

| Target | Description |
|---|---|
| `make run` | Start container locally for testing |
| `make stop` | Stop and remove local container |
| `make clean` | Stop container, remove image and volume |
| `make test` | Health check against `http://localhost:4444/health` |
| `make browse` | Open `http://localhost:4444` in browser |
| `make check` | Show all resolved configuration values |
| `make add-secrets` | Register secrets with Open Horizon vault |
| `make remove-secrets` | Remove secrets from vault |
| `make publish-service` | Publish service definition to the exchange |
| `make publish-policy` | Publish deployment policy to the exchange |
| `make publish` | Full publish: service + secrets + policy |
| `make publish-only` | Alias for `publish-service`, for the `exchangePublish.sh` "bring your own blessed samples" workflow |
| `make publish-deployment-policy` | Alias for `publish-policy`, for the `exchangePublish.sh` "bring your own blessed samples" workflow |
| `make agent-run` | Register this node with node.policy.json |
| `make agent-stop` | Unregister this node |
| `make deploy-check` | Validate deployment policy against node policy |
| `make log` | Show event log and service log |

---

## Troubleshooting

**Verify hzn version:**

```bash
hzn version
```

**Check that the agent is running:**

```bash
hzn node list
```

**Service not starting after registration:**

```bash
hzn eventlog list
hzn service log -f contextforge
```

**Validate policies match before registering:**

```bash
make deploy-check
```

**Check health manually:**

```bash
curl http://localhost:4444/health
```

---

## Architecture

```
Edge Node (x86)
│
├─ Docker volume: contextforge-data → /data (SQLite mcp.db)
│
└─ Container: ghcr.io/ibm/mcp-context-forge
   ├─ Port 4444 exposed to host
   ├─ Secrets injected by Open Horizon agent (JWT, encryption, password)
   └─ userInput vars set by deployment policy
```

The container image is pulled from `ghcr.io/ibm/mcp-context-forge` — no local build step
is needed. Secrets are stored in the Open Horizon vault (backed by OpenBao on the management
hub) and are injected into the container at runtime by the agent.
