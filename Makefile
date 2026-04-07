.PHONY: up down reset logs status open-kibana open-jupyter pull-model ps help

COMPOSE := docker-compose

# Default target
help:
	@echo ""
	@echo "  Elastic Agent Builder — Local Training Stack"
	@echo "  ============================================="
	@echo ""
	@echo "  make up           Start all services (first run pulls images + model)"
	@echo "  make down         Stop all services (keeps data volumes)"
	@echo "  make reset        Stop and DELETE all data (clean slate)"
	@echo "  make logs         Stream all service logs"
	@echo "  make logs-es      Stream Elasticsearch logs only"
	@echo "  make logs-kibana  Stream Kibana logs only"
	@echo "  make logs-ollama  Stream Ollama logs only"
	@echo "  make status       Show service health status"
	@echo "  make ps           Show running containers"
	@echo "  make open-kibana  Open Kibana in browser"
	@echo "  make open-jupyter Open Jupyter Lab in browser"
	@echo "  make pull-model   Re-pull the Ollama model (useful after model change)"
	@echo "  make es-health    Check Elasticsearch cluster health"
	@echo "  make shell-es     Open a shell in the Elasticsearch container"
	@echo "  make shell-kb     Open a shell in the Kibana container"
	@echo ""

up:
	@echo "==> Starting Elastic Agent Builder stack..."
	@echo "    This may take 3-5 minutes on first run (image + model download)"
	$(COMPOSE) up -d --build
	@echo ""
	@echo "==> Services starting. Run 'make status' to check health."
	@echo "    Kibana:  http://localhost:$$(grep KIBANA_PORT .env | cut -d= -f2 || echo 5601)"
	@echo "    Jupyter: http://localhost:$$(grep JUPYTER_PORT .env | cut -d= -f2 || echo 8888)"
	@echo ""

down:
	$(COMPOSE) down

reset:
	@echo "==> WARNING: This will delete ALL data (Elasticsearch indices, Ollama models)"
	@read -p "    Are you sure? [y/N] " confirm && [ "$$confirm" = "y" ]
	$(COMPOSE) down -v --remove-orphans
	@echo "==> Stack reset. Run 'make up' to start fresh."

logs:
	$(COMPOSE) logs -f

logs-es:
	$(COMPOSE) logs -f elasticsearch

logs-kibana:
	$(COMPOSE) logs -f kibana

logs-ollama:
	$(COMPOSE) logs -f ollama

status:
	@echo ""
	@echo "Service Health:"
	@echo "---------------"
	@$(COMPOSE) ps
	@echo ""
	@echo "Elasticsearch cluster health:"
	@curl -sf -u "elastic:$$(grep ^ELASTIC_PASSWORD .env | cut -d= -f2)" \
	  http://localhost:$$(grep ^ES_PORT .env | cut -d= -f2 || echo 9200)/_cluster/health 2>/dev/null \
	  | python3 -m json.tool 2>/dev/null || echo "  (not yet available)"
	@echo ""

ps:
	$(COMPOSE) ps

open-kibana:
	xdg-open "http://localhost:$$(grep ^KIBANA_PORT .env | cut -d= -f2 || echo 5601)" 2>/dev/null || \
	echo "Open http://localhost:$$(grep ^KIBANA_PORT .env | cut -d= -f2 || echo 5601) in your browser"

open-jupyter:
	xdg-open "http://localhost:$$(grep ^JUPYTER_PORT .env | cut -d= -f2 || echo 8888)" 2>/dev/null || \
	echo "Open http://localhost:$$(grep ^JUPYTER_PORT .env | cut -d= -f2 || echo 8888) in your browser"

pull-model:
	$(COMPOSE) run --rm ollama-init

es-health:
	curl -sf -u "elastic:$$(grep ^ELASTIC_PASSWORD .env | cut -d= -f2)" \
	  http://localhost:$$(grep ^ES_PORT .env | cut -d= -f2 || echo 9200)/_cluster/health \
	  | python3 -m json.tool

shell-es:
	$(COMPOSE) exec elasticsearch bash

shell-kb:
	$(COMPOSE) exec kibana bash
