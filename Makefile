# SPDX-FileCopyrightText: 2026 United Security Providers AG, Switzerland
#
# SPDX-License-Identifier: GPL-3.0-only

# usage: make <target> [SCENARIO=usp-core-waap-...]
SCENARIO ?=
SCENARIOS := $(shell jq -r '.items[].path' structure.json)
SHELL_SCRIPTS := $(shell find shared tools local -name '*.sh') local/kc local/runner/kcrc

.PHONY: help list tools sync sync-check lint unit up shell logs down test test-all

help: ## show this help
	@awk 'BEGIN {FS = ":.*## "; printf "usage: make <target> [SCENARIO=<dir>]\n"} \
		/^##@/ {printf "\n\033[1m%s\033[0m\n", substr($$0, 5)} \
		/^[a-z-]+:.*## / {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Scenarios
list: ## list scenarios (see structure.json)
	@printf '%s\n' $(SCENARIOS)

##@ Development
sync: ## copy shared/ code into scenario assets
	tools/sync-shared.sh

sync-check: ## verify scenario assets are in sync with shared/
	tools/sync-shared.sh --check

unit: ## run test harness unit tests
	cd local/test && python3 -B -m unittest -v test_run_scenario

lint: sync-check unit ## sync-check + unit + shellcheck
	shellcheck $(SHELL_SCRIPTS)

##@ Local kind cluster (SCENARIO=<dir> required for up|shell|logs|down|test)
tools: ## download pinned kind to local/.bin (if kind is not installed)
	local/kc tools

up: ## create cluster + runner and start the scenario
shell: ## open the scenario terminal
logs: ## show background script logs
down: ## delete cluster and runner
test: ## up, replay the user journey, down (KEEP=1 keeps the cluster)
up shell logs down test:
	@test -n "$(SCENARIO)" || { echo "SCENARIO=<dir> required, one of:"; printf '  %s\n' $(SCENARIOS); exit 2; }
	local/kc $@ $(SCENARIO)

test-all: ## test all scenarios (sequentially, no SCENARIO needed)
	@rc=0; for s in $(SCENARIOS); do local/kc test $$s || rc=1; done; exit $$rc
