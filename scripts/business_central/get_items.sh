#!/usr/bin/env bash
# get_items.sh — pull items from a BC company via REST, paged.
#
# Demonstrates:
#   - $top / $skip pagination
#   - $select to constrain payload
#   - Authorization with bearer token

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/business_central/get_items.json"
  exit 0
fi

require_var BC_TENANT_ID BC_ENVIRONMENT BC_COMPANY_ID

TOKEN=$("$REPO_ROOT/scripts/auth/get_token.sh" "https://api.businesscentral.dynamics.com")

URL="https://api.businesscentral.dynamics.com/v2.0/${BC_TENANT_ID}/${BC_ENVIRONMENT}/api/v2.0/companies(${BC_COMPANY_ID})/items"
URL+='?$top=100&$select=id,number,displayName,unitPrice,inventory'

curl --fail --silent --show-error \
  "$URL" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Accept: application/json"
