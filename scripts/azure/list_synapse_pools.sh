#!/usr/bin/env bash
# list_synapse_pools.sh — list Synapse workspaces and their dedicated SQL pools.
#
# Pure Azure CLI. Useful as a starting point for inventory scripts.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/azure/list_synapse_pools.json"
  exit 0
fi

require_var AZ_SUBSCRIPTION_ID

az account set --subscription "$AZ_SUBSCRIPTION_ID"

az synapse workspace list \
  --query "[].{workspace:name, group:resourceGroup, location:location}" \
  --output json

echo "---"

WORKSPACES=$(az synapse workspace list --query "[].name" --output tsv)
for ws in $WORKSPACES; do
  GROUP=$(az synapse workspace show --name "$ws" --query "resourceGroup" --output tsv)
  echo "Pools in workspace '$ws':"
  az synapse sql pool list \
    --workspace-name "$ws" \
    --resource-group "$GROUP" \
    --query "[].{pool:name, status:status, sku:sku.name}" \
    --output json
done
