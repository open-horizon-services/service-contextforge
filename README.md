# Open Horizon Service: ContextForge

This Open Horizon edge service provides ContextForge functionality - an AI-powered context management and forge system for edge computing environments.

## Overview

ContextForge is designed to run on Open Horizon edge nodes, providing intelligent context management capabilities at the edge. This service enables distributed AI workloads to maintain and share context across edge deployments.

## Prerequisites

Before using this service, ensure you have:

1. **Open Horizon Management Hub**: Either install your own hub or have access to an existing one
   - [Install Open Horizon Management Hub](https://open-horizon.github.io/quick-start)
   - Or apply for a [temporary account](https://wiki.lfedge.org/display/LE/Open+Horizon+Management+Hub+Developer+Instance)

2. **Edge Node**: An x86/ARM device with the Open Horizon agent (`anax`) installed
   - Verify installation: `hzn version`
   - Check agent status: `hzn node list`

3. **Docker Hub Account**: For publishing container images
   - Create account at [hub.docker.com](https://hub.docker.com)
   - Login locally: `docker login`

4. **Development Tools**:
   - `git`, `make`, `jq`, `curl`
   - Install via your package manager (apt, yum, brew, etc.)

## Quick Start

### 1. Configure the Service

Edit the **Makefile** and update these variables:

```makefile
DOCKER_HUB_ID ?= your-dockerhub-id
export SERVICE_NAME ?= service-contextforge
export SERVICE_VERSION ?= 1.0.0
```

Or set them as environment variables:

```bash
export DOCKER_HUB_ID=my-dockerhub-id
export SERVICE_NAME=service-contextforge
export SERVICE_VERSION=1.0.0
```

### 2. Build and Test Locally

Build the container:
```bash
make build
```

Run it locally:
```bash
make run
```

Test the service:
```bash
make test
```

Stop the container:
```bash
make stop
```

### 3. Publish to Open Horizon

Create a signing key pair (one-time setup):
```bash
hzn key create yourcompany youremail@example.com
```

Push your container to Docker Hub:
```bash
make push
```

Publish the service and policies to the Exchange:
```bash
make publish
```

### 4. Deploy to Edge Nodes

Register your edge node with the deployment policy:
```bash
make agent-run
```

Watch for agreement formation:
```bash
watch hzn agreement list
```

When done, unregister the node:
```bash
make agent-stop
```

## Service Configuration

### Service Definition (service.json)

The service is configured with:
- **URL**: `service-contextforge`
- **Version**: `1.0.0` (semantic versioning)
- **Architecture**: Supports multiple architectures (amd64, arm64, etc.)
- **Deployment**: Single container deployment

### Deployment Policy (deployment.policy.json)

Defines where and how the service should be deployed:
- **Constraints**: Node requirements for running ContextForge
- **Service Versions**: Compatible service versions

### Service Policy (service.policy.json)

Defines service-level policies:
- **Properties**: Service capabilities and characteristics
- **Constraints**: Requirements for nodes running this service

### Node Policy (node.policy.json)

Example policy for edge nodes:
- **Properties**: Node characteristics (purpose, location, etc.)
- **Constraints**: Service requirements

## Makefile Targets

### Development Targets
- `make build` - Build the Docker container
- `make dev` - Open a shell in the container for development
- `make run` - Run the container locally
- `make test` - Test the running service
- `make stop` - Stop the running container
- `make clean` - Remove the container and image

### Publishing Targets
- `make push` - Push container to Docker Hub
- `make publish` - Publish service, service policy, and deployment policy
- `make publish-service` - Publish only the service definition
- `make publish-service-policy` - Publish only the service policy
- `make publish-deployment-policy` - Publish only the deployment policy

### Deployment Targets
- `make agent-run` - Register node with policy-based deployment
- `make agent-stop` - Unregister the node
- `make deploy-check` - Check deployment compatibility

### Utility Targets
- `make check` - Display the service definition with variables expanded
- `make log` - View event and service logs
- `make distclean` - Deep clean (remove all containers and images)

## Debugging

If you encounter issues:

1. **Check service logs**: `make log`
2. **Verify service definition**: `make check`
3. **Test deployment compatibility**: `make deploy-check`
4. **Check agent status**: `hzn node list`
5. **View agreements**: `hzn agreement list`
6. **Check event logs**: `hzn eventlog list`

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

For questions or support, contact the maintainers via the [Open Horizon Matrix chat](https://chat.lfx.linuxfoundation.org/#/room/#open-horizon-examples:chat.lfx.linuxfoundation.org).

## Additional Resources

- [Open Horizon Documentation](https://open-horizon.github.io/)
- [Open Horizon Examples](https://github.com/open-horizon/examples)
- [Open Horizon Services](https://github.com/open-horizon-services)

## License

[Add your license information here]

## Authors

- Open Horizon Community

---

**Need help?** Open an issue in this repository or ask in the Open Horizon community channels.
