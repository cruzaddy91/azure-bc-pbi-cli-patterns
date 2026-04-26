#!/usr/bin/env bash
# get_token.sh — fetch an Azure AD access token for a given resource.
#
# Usage:
#   get_token.sh <resource-uri>
#
# Examples:
#   get_token.sh https://api.businesscentral.dynamics.com
#   get_token.sh https://analysis.windows.net/powerbi/api
#
# Reads tenant + service principal credentials from env (.env loaded automatically).
# In MOCK_MODE=1, prints a stub token without calling Azure AD.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <resource-uri>" >&2
  exit 1
fi

RESOURCE="$1"

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  echo "mock-token-for-$(echo "$RESOURCE" | sed 's|https://||;s|/.*||')"
  exit 0
fi

require_var AZ_TENANT_ID AZ_CLIENT_ID AZ_CLIENT_SECRET

curl --fail --silent --show-error \
  -X POST "https://login.microsoftonline.com/${AZ_TENANT_ID}/oauth2/v2.0/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  --data-urlencode "client_id=${AZ_CLIENT_ID}" \
  --data-urlencode "client_secret=${AZ_CLIENT_SECRET}" \
  --data-urlencode "scope=${RESOURCE}/.default" \
  --data-urlencode "grant_type=client_credentials" \
  | jq -r '.access_token'
