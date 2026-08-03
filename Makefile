# Template Makefile for Open Horizon Services
# Replace placeholders with your service-specific values

# Docker Hub ID - replace with your Docker Hub username
DOCKER_HUB_ID ?= your-dockerhub-id

# Service configuration - customize these values
export HZN_ORG_ID ?= myorg
export SERVICE_NAME ?= service-contextforge
export SERVICE_VERSION ?= 1.0.0
export SERVICE_CONTAINER := $(DOCKER_HUB_ID)/$(SERVICE_NAME):$(SERVICE_VERSION)

# Pattern and policy names
PATTERN_NAME ?= pattern-$(SERVICE_NAME)
DEPLOYMENT_POLICY_NAME ?= deployment-policy-$(SERVICE_NAME)
NODE_POLICY_NAME ?= node-policy-$(SERVICE_NAME)

# Architecture - set to your target architecture
ARCH ?= amd64

# Container registry credentials (leave blank for public DockerHub)
CONTAINER_CREDS ?=

# Default target
default: build run

# Build the Docker container
build:
	docker build -t $(SERVICE_CONTAINER) .

# Development mode - run container with source mounted
dev: stop build
	docker run -it -v `pwd`:/outside \
		--name ${SERVICE_NAME} \
		$(SERVICE_CONTAINER) /bin/bash

# Run the container locally
run: stop
	docker run -d \
		--name ${SERVICE_NAME} \
		--restart unless-stopped \
		$(SERVICE_CONTAINER)

# Check service definition
check:
	@echo "=================="
	@echo "SERVICE DEFINITION"
	@echo "=================="
	@cat service.json | envsubst
	@echo ""

test:
	@echo "=================="
	@echo "Testing $(SERVICE_NAME)..."
	@echo "=================="
	@echo "Add your service-specific test commands here"

# Push container to registry
push:
	docker push $(SERVICE_CONTAINER)

# Publish service, service policy, and deployment policy
publish: publish-service publish-service-policy publish-deployment-policy

# Remove service, service policy, and deployment policy
remove: remove-deployment-policy remove-service-policy remove-service

# Publish service definition
	@curl -sS http://127.0.0.1:8080
	@echo ""
	@echo "Testing health endpoint..."
	@curl -sS http://127.0.0.1:8080/health
	@echo ""

push:
	docker push $(SERVICE_CONTAINER)

publish: publish-service publish-service-policy publish-deployment-policy

# target to test BYO blessed samples
publish-only: publish-service publish-service-policy publish-deployment-policy

remove: remove-deployment-policy remove-service-policy remove-service
	
publish-service:
	@echo "=================="
	@echo "PUBLISHING SERVICE"
	@echo "=================="
	@hzn exchange service publish -O $(CONTAINER_CREDS) --json-file=service.json --pull-image
	@echo ""

remove-service:
	@echo "=================="
	@echo "REMOVING SERVICE"
	@echo "=================="
	@hzn exchange service remove -f $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

publish-service-policy:
	@echo "========================="
	@echo "PUBLISHING SERVICE POLICY"
	@echo "========================="
	@hzn exchange service addpolicy -f service.policy.json $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

remove-service-policy:
	@echo "======================="
	@echo "REMOVING SERVICE POLICY"
	@echo "======================="
	@hzn exchange service removepolicy -f $(HZN_ORG_ID)/$(SERVICE_NAME)_$(SERVICE_VERSION)_$(ARCH)
	@echo ""

publish-pattern:
	@ARCH=$(ARCH) \
        SERVICE_NAME="$(SERVICE_NAME)" \
        SERVICE_VERSION="$(SERVICE_VERSION)"\
        PATTERN_NAME="$(PATTERN_NAME)" \
	hzn exchange pattern publish -f pattern.json

publish-deployment-policy:
	@echo "============================"
	@echo "PUBLISHING DEPLOYMENT POLICY"
	@echo "============================"
	@hzn exchange deployment addpolicy -f deployment.policy.json $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)
	@echo ""

remove-deployment-policy:
	@echo "=========================="
	@echo "REMOVING DEPLOYMENT POLICY"
	@echo "=========================="
	@hzn exchange deployment removepolicy -f $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)
	@echo ""

# Stop the running container
stop:
	@docker rm -f ${SERVICE_NAME} >/dev/null 2>&1 || :

# Remove the container image
clean: stop
	@docker rmi -f $(SERVICE_CONTAINER) >/dev/null 2>&1 || :

# Deep clean - remove all containers and images
distclean: clean
	@docker system prune -f

# Register node with policy
stop:
	@docker rm -f ${SERVICE_NAME} >/dev/null 2>&1 || :

clean:
	@docker rmi -f $(SERVICE_CONTAINER) >/dev/null 2>&1 || :

agent-run:
	@echo "================"
	@echo "REGISTERING NODE"
	@echo "================"
	@hzn register --policy=node.policy.json
	@watch hzn agreement list

# Register node with pattern
agent-run-pattern:
	@hzn register --pattern "${HZN_ORG_ID}/$(PATTERN_NAME)"

# Unregister node
agent-stop:
	@hzn unregister -f

# Check deployment compatibility
deploy-check:
	@hzn deploycheck all -t device -B deployment.policy.json --service=service.json --service-pol=service.policy.json --node-pol=node.policy.json

# View logs
agent-run-pattern:
	@hzn register --pattern "${HZN_ORG_ID}/$(PATTERN_NAME)"
	
agent-stop:
	@hzn unregister -f

deploy-check:
	@hzn deploycheck all -t device -B deployment.policy.json --service=service.json --service-pol=service.policy.json --node-pol=node.policy.json

log:
	@echo "========="
	@echo "EVENT LOG"
	@echo "========="
	@hzn eventlog list
	@echo ""
	@echo "==========="
	@echo "SERVICE LOG"
	@echo "==========="
	@hzn service log -f $(SERVICE_NAME)

.PHONY: default build dev run check test push publish remove publish-service remove-service publish-service-policy remove-service-policy publish-pattern publish-deployment-policy remove-deployment-policy stop clean distclean agent-run agent-run-pattern agent-stop deploy-check log
