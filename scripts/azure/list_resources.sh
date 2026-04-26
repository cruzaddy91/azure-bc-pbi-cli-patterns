#!/usr/bin/env bash
# list_resources.sh — list resources in the configured subscription using the Azure CLI.
#
# Demonstrates the CLI path (vs raw REST). Requires az login as the service principal.
# In MOCK_MODE=1, returns a recorded response from mocks/.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/azure/list_resources.json"
  exit 0
fi

require_var AZ_TENANT_ID AZ_CLIENT_ID AZ_CLIENT_SECRET AZ_SUBSCRIPTION_ID

az login --service-principal \
  --username "$AZ_CLIENT_ID" \
  --password "$AZ_CLIENT_SECRET" \
  --tenant "$AZ_TENANT_ID" \
  --output none

az account set --subscription "$AZ_SUBSCRIPTION_ID"

az resource list \
  --query "[].{name:name, type:type, location:location, group:resourceGroup}" \
  --output json
