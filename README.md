# service-contextforge

![License](https://img.shields.io/github/license/open-horizon-services/service-contextforge)
![Architecture](https://img.shields.io/badge/architecture-x86,arm64-green)

ContextForge MCP Server - A Model Context Protocol (MCP) server for AI context management on Open Horizon edge nodes.

## About

ContextForge is an Open Horizon service that implements a Model Context Protocol (MCP) server. MCP is an open-source standard that enables AI applications to connect to external systems, acting as a universal interface between AI applications and various external resources.

This service provides:
- **Context Management**: Manage AI context and memory at the edge
- **Data Connectivity**: Connect AI applications to local data sources
- **Tool Integration**: Expose edge capabilities as MCP tools
- **Edge AI Support**: Enable AI applications to leverage edge computing resources

## Prerequisites

NOTE: If you plan to build a new image, a DockerHub login is required and export DOCKER_HUB_ID=[your DockerHub ID] before running installation and Makefile targets.

NOTE: Export the "ARCH" environment variable to set a non-default value for the build process.

To ensure the successful installation and operation of the Open Horizon service, the following prerequisites must be met:

**Open Horizon Management Hub:** To publish this service and register your edge node, you must either [install the Open Horizon Management Hub](https://open-horizon.github.io/quick-start) or have access to an existing hub. You may also choose a downstream commercial distribution like IBM's Edge Application Manager. If you'd like to use the Open Horizon community hub, you may [apply for a temporary account](https://wiki.lfedge.org/display/LE/Open+Horizon+Management+Hub+Developer+Instance) at the Open Horizon community hub, where credentials will be provided.

**Edge Node:** You will need an x86 computer running Linux or macOS, or an ARM64 device such as a Raspberry Pi running Raspberry Pi OS or Ubuntu. The `anax` agent software must be installed on your edge node. This software facilitates communication with the Management Hub and manages the deployment of services.

**Optional Utilities:** Depending on your operating system, you may use:
  - `brew` on macOS
  - `apt-get` on Ubuntu or Raspberry Pi OS
  - `yum` on Fedora
  
  These commands can install `gcc`, `make`, `git`, `jq`, `curl`, and `net-tools`. These utilities are not strictly required but are highly recommended for successful deployment and troubleshooting.

## Installation

1. **Clone the repository:**
    Clone the `service-contextforge` GitHub repo from a terminal prompt on the edge node and enter the folder where the artifacts were copied.

   ```shell
   git clone https://github.com/open-horizon-services/service-contextforge.git
   cd service-contextforge
    ```

2. **Edit Makefile:**
    Adjust the variables at the top of the Makefile as needed, including your Docker ID and unique names for your service and pattern.

    ```shell
    DOCKER_HUB_ID=your_docker_id
    ARCH=amd64
    ```
    You can also override these default values by exporting them in your terminal before running any make commands. This way, you don't have to edit the values directly in the Makefile.

    ```shell
     export DOCKER_HUB_ID=my_docker_id
     export ARCH=my_architecture
    ```
   
    Run `make clean` to confirm that the "make" utility is installed and working

    Confirm that you have the Open Horizon agent installed by using the CLI to check the version:

    ``` shell
     hzn version
     ```

    It should return values for both the CLI and the Agent (actual version numbers may vary from those shown):

    ``` text
    Horizon CLI version: 2.31.0-1540
    Horizon Agent version: 2.31.0-1540
    ```

    If it returns "Command not found", then the Open Horizon agent is not installed.

    If it returns a version for the CLI but not the agent, then the agent is installed but not running. You may run it with `systemctl horizon start` on Linux or `horizon-container start` on macOS.

    Check that the agent is in an unconfigured state, and that it can communicate with a hub. If you have the `jq` utility installed, run `hzn node list | jq '.configstate.state'` and check that the value returned is "unconfigured". If not, running `make agent-stop` or `hzn unregister -f` will put the agent in an unconfigured state.

### Using the Service Outside of Open Horizon:

If you wish to use this service locally for development or testing purposes without integrating with the Open Horizon ecosystem, follow these commands:

```shell
make build
# This command builds the Docker container from your Dockerfile, preparing it for local execution.

make run
# This runs the container locally. It will start the service on port 8080, making it accessible on your machine.
```

Test the service:
```sh
make test
# This command tests the service endpoints to ensure they respond correctly.
```

Stop running the service:
```sh
make stop
# Stops running the Docker container. Use this command when you are done with testing or running the service locally.
```

### Using the Service Inside Open Horizon:

```sh
docker login
# Log in to your Docker registry where the container image will be pushed.
```

Create a cryptographic signing key pair. This enables you to sign services when publishing them to the exchange. This step only needs to be done once.
```sh
hzn key create **yourcompany** **youremail**
```

Build the service:
```sh
make build
# Builds the Docker container from your Dockerfile.
```

Push it into your docker hub:
```
make push
# Pushes the built Docker image to your Docker registry, making it available for deployment through Open Horizon.
```

Publish your service definition and policy, deployment policy files to the Horizon Exchange:
```sh
make publish
```

Once it is published, you can get the agent to deploy it:
```sh
make agent-run
# Commands the local Open Horizon agent to run the service according to the published pattern.
```

Then you can watch the agreement form:

```sh
watch hzn agreement list
# Monitors and displays the agreements between your edge node and the management hub, indicating which services are deployed.

... (runs forever, so press Ctrl-C when you want to stop)
```

Test the service:
```sh
docker ps
# Lists all running Docker containers on your machine, allowing you to see the service container in action.

make test
# Runs tests to ensure the service is operating correctly within the Open Horizon environment.
```

Then when you are done you can get the agent to stop running it:
```sh
make agent-stop
# Stops the Open Horizon agent, effectively undeploying the service from your node.
```

## Usage

To manually run the `service-contextforge` service locally as a test, enter `make`. It will build a container and then run it locally. This is the equivalent of running `make build` and then `make run`. Once it successfully builds and runs, you can test it by running `make test` to see the JSON responses from the MCP server endpoints. Entering `docker ps` will show you the `service-contextforge` container is running locally. When you are done and want to stop the container, enter `make stop`. Entering `docker ps` again will show you that the container is no longer running. Finally, entering `make clean` will remove the image that you built.

## API Endpoints

The ContextForge MCP Server exposes the following endpoints:

- **`/`** - Service information and available endpoints
- **`/health`** - Health check endpoint
- **`/api/v1/context`** - Context management (GET/POST)
- **`/api/v1/tools`** - List available MCP tools

Example usage:
```bash
# Get service information
curl http://localhost:8080/

# Check health
curl http://localhost:8080/health

# List available tools
curl http://localhost:8080/api/v1/tools

# Get contexts
curl http://localhost:8080/api/v1/context

# Add context
curl -X POST http://localhost:8080/api/v1/context \
  -H "Content-Type: application/json" \
  -d '{"context": "example data"}'
```

## Advanced Details

### Debugging

The Makefile includes several targets to assist you in inspecting what is happening to see if they match your expectations. They include:

`make log` to see both the event logs and the service logs.

`make check` to see the values in your environment variables and how they are populated into the service definition file.

`make deploy-check` to see if the properties and constraints that you've configured match each other to potentially form an agreement.

`make test` to see if the MCP server is responding.

### All Makefile targets

* `default` - executes the build, and then run targets
* `build` - performs a docker build of the container to create a local image
* `dev` - stops the container if it is running, builds, and then manually runs the container image locally while connecting to a terminal in the container. Type "exit" to disconnect.
* `run` - stops the container if it is running, then manually runs the container locally
* `check` - populate the service definition with your current environment variables so you can confirm that the actual output matches your intended output
* `test` - request the API endpoints from the MCP server to confirm that it is running and available
* `push` - Uploads your built container image to DockerHub (assumes you have performed a `docker login` and that your `DOCKER_HUB_ID` variable is set).
* `publish` - Publish the service definition and policy files, and the deployment policy file, to the hub in your organization
* `publish-service` - Publish the service definition file to the hub in your organization
* `remove-service` - Remove the service definition file from the hub in your organization
* `publish-service-policy` - Publish the service policy file to the hub in your org
* `remove-service-policy` - Remove the service policy file from the hub in your org
* `publish-deployment-policy` - Publish a deployment policy for the service to the hub in your org
* `remove-deployment-policy` - Remove a deployment policy for the service from the hub in your org
* `publish-pattern` - Publish the service pattern file to the hub in your organization. Note: this is a legacy approach and cannot co-exist with any service deployments on the same host.
* `stop` - halt a locally-run container
* `clean` - remove the container image from the local cache
* `agent-run` - register your agent's node policy with the hub
* `agent-run-pattern` - register your agent with the hub using the pattern
* `agent-stop` - unregister your agent with the hub, halting all agreements and stopping containers
* `deploy-check` - confirm that a registered agent is compatible with the service and deployment
* `log` - check the agent event logs

## About Model Context Protocol (MCP)

Model Context Protocol (MCP) is an open-source standard that enables AI applications to connect to external systems. It acts as a universal interface between AI applications (like Claude or ChatGPT) and various external resources.

MCP enables AI applications to:
- **Access data**: Connect to databases, local files, and other data sources
- **Use tools**: Leverage search engines, calculators, and other utilities
- **Execute workflows**: Perform complex tasks through standardized interfaces

Learn more at [modelcontextprotocol.io](https://modelcontextprotocol.io)

## Authors

* [Open Horizon Services Community](https://github.com/open-horizon-services)

___

Enjoy! Give us [feedback](https://github.com/open-horizon-services/service-contextforge/issues) if you have suggestions on how to improve this service.
