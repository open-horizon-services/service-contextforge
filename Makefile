##############################################################################
# service-contextforge — Open Horizon service for ContextForge MCP Gateway
##############################################################################

DOCKER_IMAGE_BASE   ?= ghcr.io/ibm/mcp-context-forge
DOCKER_IMAGE_VERSION ?= latest
SERVICE_NAME        ?= contextforge
SERVICE_VERSION     ?= 1.0.0
ARCH                ?= amd64
DOCKER_VOLUME_NAME  ?= contextforge-data

# Runtime configuration
BASIC_AUTH_USER           ?= admin
BASIC_AUTH_PASSWORD       ?= changeme
JWT_SECRET_KEY            ?= change-me-in-production
AUTH_ENCRYPTION_SECRET    ?= change-me-in-production
LOG_LEVEL                 ?= WARNING
MCPGATEWAY_UI_ENABLED     ?= true
MCPGATEWAY_ADMIN_API_ENABLED ?= true
HTTP_SERVER               ?= gunicorn
CSRF_ENABLED              ?= true

PORT ?= 4444

.PHONY: all run stop test clean check log browse \
        publish-service publish-policy publish \
        publish-only publish-deployment-policy \
        add-secrets remove-secrets \
        agent-run agent-stop deploy-check

all: run

##############################################################################
# Local development
##############################################################################

init:
	docker volume create $(DOCKER_VOLUME_NAME)

run: init
	docker run -d \
	  --name $(SERVICE_NAME) \
	  --restart unless-stopped \
	  -p $(PORT):$(PORT) \
	  -v $(DOCKER_VOLUME_NAME):/data \
	  -e BASIC_AUTH_USER=$(BASIC_AUTH_USER) \
	  -e BASIC_AUTH_PASSWORD=$(BASIC_AUTH_PASSWORD) \
	  -e JWT_SECRET_KEY=$(JWT_SECRET_KEY) \
	  -e AUTH_ENCRYPTION_SECRET=$(AUTH_ENCRYPTION_SECRET) \
	  -e DATABASE_URL=sqlite:////data/mcp.db \
	  -e HOST=0.0.0.0 \
	  -e PORT=$(PORT) \
	  -e LOG_LEVEL=$(LOG_LEVEL) \
	  -e AUTH_REQUIRED=true \
	  -e MCPGATEWAY_UI_ENABLED=$(MCPGATEWAY_UI_ENABLED) \
	  -e MCPGATEWAY_ADMIN_API_ENABLED=$(MCPGATEWAY_ADMIN_API_ENABLED) \
	  -e HTTP_SERVER=$(HTTP_SERVER) \
	  -e CSRF_ENABLED=$(CSRF_ENABLED) \
	  $(DOCKER_IMAGE_BASE):$(DOCKER_IMAGE_VERSION)
	@echo "ContextForge running at http://localhost:$(PORT)"

stop:
	-docker rm -f $(SERVICE_NAME)

clean: stop
	-docker volume rm $(DOCKER_VOLUME_NAME)
	-docker rmi $(DOCKER_IMAGE_BASE):$(DOCKER_IMAGE_VERSION) 2>/dev/null || true

test:
	@echo "Checking ContextForge health at http://localhost:$(PORT)/health ..."
	@curl -sf http://localhost:$(PORT)/health && echo "  OK" || (echo "  FAILED" && exit 1)

browse:
	@if [ "$$(uname -s)" = "Darwin" ]; then \
	  open http://localhost:$(PORT); \
	else \
	  xdg-open http://localhost:$(PORT) 2>/dev/null || echo "Visit http://localhost:$(PORT)"; \
	fi

##############################################################################
# Secrets management
##############################################################################

add-secrets:
	@echo "Adding secrets to Open Horizon vault..."
	hzn secretsmanager secret add --secretKey=secret -d "$(JWT_SECRET_KEY)" \
	  -o $(HZN_ORG_ID) $(SERVICE_NAME)_jwt_secret_key
	hzn secretsmanager secret add --secretKey=secret -d "$(AUTH_ENCRYPTION_SECRET)" \
	  -o $(HZN_ORG_ID) $(SERVICE_NAME)_auth_encryption_secret
	hzn secretsmanager secret add --secretKey=secret -d "$(BASIC_AUTH_PASSWORD)" \
	  -o $(HZN_ORG_ID) $(SERVICE_NAME)_basic_auth_password
	@echo "Secrets registered."

remove-secrets:
	-hzn secretsmanager secret remove -o $(HZN_ORG_ID) $(SERVICE_NAME)_jwt_secret_key
	-hzn secretsmanager secret remove -o $(HZN_ORG_ID) $(SERVICE_NAME)_auth_encryption_secret
	-hzn secretsmanager secret remove -o $(HZN_ORG_ID) $(SERVICE_NAME)_basic_auth_password

##############################################################################
# Open Horizon — publish & deploy
##############################################################################

check:
	@echo "=== Environment ==="
	@echo "  DOCKER_IMAGE_BASE:          $(DOCKER_IMAGE_BASE)"
	@echo "  DOCKER_IMAGE_VERSION:       $(DOCKER_IMAGE_VERSION)"
	@echo "  SERVICE_NAME:               $(SERVICE_NAME)"
	@echo "  SERVICE_VERSION:            $(SERVICE_VERSION)"
	@echo "  ARCH:                       $(ARCH)"
	@echo "  DOCKER_VOLUME_NAME:         $(DOCKER_VOLUME_NAME)"
	@echo "  PORT:                       $(PORT)"
	@echo "  BASIC_AUTH_USER:            $(BASIC_AUTH_USER)"
	@echo "  LOG_LEVEL:                  $(LOG_LEVEL)"
	@echo "  MCPGATEWAY_UI_ENABLED:      $(MCPGATEWAY_UI_ENABLED)"
	@echo "  MCPGATEWAY_ADMIN_API_ENABLED: $(MCPGATEWAY_ADMIN_API_ENABLED)"
	@echo "  HTTP_SERVER:                $(HTTP_SERVER)"
	@echo "  HZN_ORG_ID:                 $(HZN_ORG_ID)"
	@echo "  HZN_EXCHANGE_URL:           $(HZN_EXCHANGE_URL)"
	@echo ""
	@echo "=== service.definition.json (substituted) ==="
	@cat service.definition.json \
	  | sed 's/\$$SERVICE_NAME/$(SERVICE_NAME)/g' \
	  | sed 's/\$$SERVICE_VERSION/$(SERVICE_VERSION)/g' \
	  | sed 's/\$$ARCH/$(ARCH)/g' \
	  | sed 's/\$$HZN_ORG_ID/$(HZN_ORG_ID)/g' \
	  | sed 's|\$$DOCKER_IMAGE_BASE|$(DOCKER_IMAGE_BASE)|g' \
	  | sed 's/\$$DOCKER_IMAGE_VERSION/$(DOCKER_IMAGE_VERSION)/g' \
	  | sed 's/\$$DOCKER_VOLUME_NAME/$(DOCKER_VOLUME_NAME)/g'

publish-service:
	docker pull $(DOCKER_IMAGE_BASE):$(DOCKER_IMAGE_VERSION)
	@ARCH=$(ARCH) \
	 SERVICE_NAME=$(SERVICE_NAME) \
	 SERVICE_VERSION=$(SERVICE_VERSION) \
	 DOCKER_IMAGE_BASE=$(DOCKER_IMAGE_BASE) \
	 DOCKER_IMAGE_VERSION=$(DOCKER_IMAGE_VERSION) \
	 DOCKER_VOLUME_NAME=$(DOCKER_VOLUME_NAME) \
	 hzn exchange service publish -f service.definition.json -I

publish-policy:
	@SERVICE_NAME=$(SERVICE_NAME) \
	 SERVICE_VERSION=$(SERVICE_VERSION) \
	 BASIC_AUTH_USER=$(BASIC_AUTH_USER) \
	 LOG_LEVEL=$(LOG_LEVEL) \
	 MCPGATEWAY_UI_ENABLED=$(MCPGATEWAY_UI_ENABLED) \
	 MCPGATEWAY_ADMIN_API_ENABLED=$(MCPGATEWAY_ADMIN_API_ENABLED) \
	 HTTP_SERVER=$(HTTP_SERVER) \
	 CSRF_ENABLED=$(CSRF_ENABLED) \
	 hzn exchange deployment addpolicy -f deployment.policy.json \
	   $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)

publish: publish-service add-secrets publish-policy
	@echo "ContextForge service and policies published."

# Aliases expected by the Open Horizon examples exchangePublish.sh script,
# used by the "bring your own blessed samples" publishing workflow.
# https://github.com/open-horizon/examples/blob/master/tools/exchangePublish.sh
publish-only: publish-service

publish-deployment-policy: publish-policy

agent-run:
	hzn register --policy node.policy.json

agent-stop:
	hzn unregister -f

deploy-check:
	hzn deploycheck all -b $(HZN_ORG_ID)/policy-$(SERVICE_NAME)_$(SERVICE_VERSION)

log:
	@echo "=== Event log ==="
	hzn eventlog list
	@echo ""
	@echo "=== Service log ==="
	hzn service log -f $(SERVICE_NAME)
