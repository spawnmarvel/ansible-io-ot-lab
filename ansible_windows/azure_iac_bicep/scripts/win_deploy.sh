#!/usr/bin/env bash
# Version: 1.0.0
# Deploy Windows VM Bicep template with parameter file on a target resource group.

set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <resource-group> <param-file>" >&2
  exit 1
fi

RG_NAME="$1"
PARAM_FILE="$2"
TEMPLATE_FILE="bicep/win_vm.bicep"

if [ -z "${WIN_ADMIN_PASSWORD:-}" ]; then
  echo "ERROR: WIN_ADMIN_PASSWORD environment variable is not set." >&2
  exit 1
fi

az deployment group create \
  --resource-group "${RG_NAME}" \
  --template-file "${TEMPLATE_FILE}" \
  --parameters "${PARAM_FILE}" \
  --query "properties.outputs" \
  --output json