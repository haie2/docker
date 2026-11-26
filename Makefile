-include .cloudflared.env
export

CONFIG ?= hai

# Docker compose wrapper (reads COMPOSE_FILE / COMPOSE_PROJECT_NAME from .env)
DC       ?= docker compose
# Services started by `make up` (override: make up SERVICES="nginx php-fpm")
SERVICES ?= nginx php-fpm mariadb redis mongo workspace
# Target service for logs / sh / restart ... (override: make logs S=nginx)
S        ?= nginx
# Command for `make exec` (override: make exec S=workspace CMD="php -v")
CMD      ?= bash

.DEFAULT_GOAL := help

.PHONY: help tunnel up down start stop restart build rebuild ps logs sh root exec \
        workspace nginx-test nginx-reload nginx-restart mysql redis-cli config pull prune

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make \033[36m<target>\033[0m [S=service] [SERVICES=\"a b\"]\n\n"} \
		/^[a-zA-Z0-9_-]+:.*##/ { printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

tunnel: ## Run Cloudflare tunnel (needs CLOUDFLARED_TUNNEL_TOKEN in .cloudflared.env)
	@test -n "$(CLOUDFLARED_TUNNEL_TOKEN)" || (echo "Missing CLOUDFLARED_TUNNEL_TOKEN in .cloudflared.env" && exit 1)
	cloudflared tunnel run --token $(CLOUDFLARED_TUNNEL_TOKEN)

## ---- Lifecycle ------------------------------------------------------------
up: ## Start $(SERVICES) in background
	$(DC) up -d $(SERVICES)

down: ## Stop and remove containers + network (volumes/data are kept)
	$(DC) down

start: ## Start existing stopped containers
	$(DC) start $(SERVICES)

stop: ## Stop containers without removing them
	$(DC) stop

restart: ## Restart service S (default nginx)
	$(DC) restart $(S)

build: ## Build image(s) for S, or all services if S is not given on CLI
	$(DC) build $(if $(filter command line,$(origin S)),$(S),)

rebuild: ## Rebuild S without cache and recreate it
	$(DC) build --no-cache $(S)
	$(DC) up -d --force-recreate $(S)

pull: ## Pull latest images
	$(DC) pull

## ---- Inspect / debug ------------------------------------------------------
ps: ## List containers
	$(DC) ps

logs: ## Follow logs of service S (last 100 lines)
	$(DC) logs -f --tail=100 $(S)

config: ## Validate and print the resolved compose config
	$(DC) config

## ---- Shell access ---------------------------------------------------------
sh: ## Shell into service S (sh, works on alpine images)
	$(DC) exec $(S) sh

workspace: ## Bash into workspace container
	$(DC) exec workspace bash

root: ## Bash into workspace container as root
	$(DC) exec -u root workspace bash

exec: ## Run CMD in service S (make exec S=workspace CMD="php -v")
	$(DC) exec $(S) $(CMD)

## ---- Nginx ----------------------------------------------------------------
nginx-test: ## Test nginx config
	$(DC) exec nginx nginx -t

nginx-reload: nginx-test ## Test then reload nginx (no downtime)
	$(DC) exec nginx nginx -s reload

nginx-restart: ## Recreate nginx container (needed after changing volumes)
	$(DC) up -d --force-recreate nginx

## ---- Databases ------------------------------------------------------------
mysql: ## MariaDB client as root
	$(DC) exec mariadb sh -c 'mysql -uroot -p"$$MYSQL_ROOT_PASSWORD"'

redis-cli: ## Redis CLI
	$(DC) exec redis redis-cli

## ---- Cleanup --------------------------------------------------------------
prune: ## Remove dangling images/containers (asks for confirmation)
	docker system prune
