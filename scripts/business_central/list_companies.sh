#!/usr/bin/env bash
# list_companies.sh — list companies in a Business Central environment via REST.
#
# Demonstrates the OData v4 endpoint shape:
#   https://api.businesscentral.dynamics.com/v2.0/{tenant}/{env}/api/v2.0/companies
#
# In MOCK_MODE=1, returns a recorded response.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/business_central/list_companies.json"
  exit 0
fi

require_var BC_TENANT_ID BC_ENVIRONMENT

TOKEN=$("$REPO_ROOT/scripts/auth/get_token.sh" "https://api.businesscentral.dynamics.com")

mock_or_live "business_central/list_companies.json" \
  "https://api.businesscentral.dynamics.com/v2.0/${BC_TENANT_ID}/${BC_ENVIRONMENT}/api/v2.0/companies" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Accept: application/json"
