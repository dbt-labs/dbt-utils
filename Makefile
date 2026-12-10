.DEFAULT_GOAL:=help

# `test` and `dev` need `target=<adapter>` (e.g. `make dev target=postgres`)
define require_target
	@if [ -z "$(target)" ]; then \
		echo "ERROR: 'target' is required, e.g. 'make $(1) target=postgres'."; \
		echo "       Valid targets: postgres, redshift, snowflake, bigquery (see dev-requirements.txt)."; \
		exit 1; \
	fi
endef

.PHONY: test
test: ## Run the integration tests (requires target=<adapter>).
	$(call require_target,test)
	@\
	tox -e dbt_integration_$(target)

.PHONY: dev
dev: ## Installs dbt-* packages in develop mode along with development dependencies (requires target=<adapter>).
	$(call require_target,dev)
	@\
    echo "Install dbt-$(target)..."; \
    pip install --upgrade pip setuptools; \
	pip install --pre "dbt-$(target)" -r dev-requirements.txt;

.PHONY: setup-db
setup-db: ## Setup Postgres database with docker-compose for system testing.
	@\
	docker-compose up --detach postgres

.PHONY: help
help: ## Show this help message.
	@echo 'usage: make [target]'
	@echo
	@echo 'targets:'
	@grep -E '^[8+a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
