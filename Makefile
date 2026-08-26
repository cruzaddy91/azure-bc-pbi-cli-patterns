.PHONY: demo demo-live test lint help

help:
	@echo "Targets:"
	@echo "  make demo      Run every example script in MOCK_MODE=1 (no tenant required)"
	@echo "  make demo-live Run every example script against your real tenant (.env required)"
	@echo "  make test      Run the smoke test suite"
	@echo "  make lint      shellcheck every script in scripts/ and lib/"

demo:
	MOCK_MODE=1 ./scripts/auth/get_token.sh https://api.businesscentral.dynamics.com
	MOCK_MODE=1 ./scripts/azure/list_resources.sh
	MOCK_MODE=1 ./scripts/azure/list_synapse_pools.sh
	MOCK_MODE=1 ./scripts/business_central/list_companies.sh
	MOCK_MODE=1 ./scripts/business_central/get_items.sh
	MOCK_MODE=1 ./scripts/power_bi/list_workspaces.sh
	MOCK_MODE=1 ./scripts/power_bi/list_datasets.sh
	MOCK_MODE=1 ./scripts/power_bi/refresh_dataset.sh

demo-live:
	./scripts/auth/get_token.sh https://api.businesscentral.dynamics.com
	./scripts/azure/list_resources.sh
	./scripts/business_central/list_companies.sh
	./scripts/power_bi/list_workspaces.sh

test:
	bash tests/test_smoke.sh

lint:
	@command -v shellcheck >/dev/null || { echo "shellcheck not installed"; exit 1; }
	# -x follows sourced files; without it every script that sources
	# lib/common.sh raises SC1091, which is shellcheck saying it did not look
	# rather than that anything is wrong.
	#
	# --source-path=SCRIPTDIR is what makes -x actually resolve. The scripts use
	# `source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"`, so the path
	# is relative to the SCRIPT, not to the working directory. Without this flag
	# shellcheck resolves ./../../lib/common.sh from the repo root, which points
	# two levels above the repo and does not exist.
	shellcheck -x --source-path=SCRIPTDIR scripts/auth/*.sh scripts/azure/*.sh scripts/business_central/*.sh scripts/power_bi/*.sh lib/*.sh
