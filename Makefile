# Podman targets. `make up`: static web export on http://localhost:9207. `make dev`: Expo web dev
# server with the source mounted (live reload) on the same port. Both need the
# vendor/pos-ui-shared submodule; `make submodules` fetches it.
COMPOSE ?= podman compose
INFRA_DIR ?= $(firstword $(wildcard ../../indyzai.infra ../indyzai.infra) ../../indyzai.infra)
-include $(INFRA_DIR)/.env
export PUBLIC_HOST HOST_BIND
NAME := pos-printer-web
PORT := $(or $(POS_PRINTER_WEB_PORT),9207)
.PHONY: submodules up dev down logs ps
submodules:
	git -c url."git@github.com:".insteadOf="https://github.com/" submodule update --init --recursive
up: submodules
	-@podman stop -i $(NAME)-dev >/dev/null 2>&1
	$(COMPOSE) up -d --build --force-recreate web
	@echo "$(NAME) on http://$(or $(PUBLIC_HOST),localhost):$(PORT)"
dev: submodules
	-@podman stop -i $(NAME) >/dev/null 2>&1
	$(COMPOSE) --profile dev up -d --force-recreate dev
	@echo "$(NAME) dev server on http://$(or $(PUBLIC_HOST),localhost):$(PORT) (first start installs packages; make logs)"
down:
	$(COMPOSE) --profile dev down
logs:
	podman logs --tail 100 -f $$(podman ps --format '{{.Names}}' --filter name='^$(NAME)(-dev)?$$' | head -1)
ps:
	podman ps -a --filter name='^$(NAME)(-dev)?$$' --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
