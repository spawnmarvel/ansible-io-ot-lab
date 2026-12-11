#!/usr/bin/env bash
# Version: 1.0.0
# Description: Ensures target Resource Group exists and deploys Windows VM via Bicep.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOCATION="swedencentral"

export SUB_ID
SUB_ID=$(az account show --query "id" --output tsv)

if [ -z "${WIN_ADMIN_PASSWORD:-}" ]; then
    read -rsp "Enter Windows admin password: " WIN_ADMIN_PASSWORD
    echo ""
    export WIN_ADMIN_PASSWORD
fi

TARGETS=(
    "Rg-swc-aveva-01:win01.bicepparam"
)

for ENTRY in "${TARGETS[@]}"; do
    RG_NAME="${ENTRY%%:*}"
    PARAM_FILE="${ENTRY##*:}"

    echo "Creating Resource Group: $RG_NAME"
    az group create \
        --subscription "$SUB_ID" \
        --name "$RG_NAME" \
        --location "$LOCATION" \
        --output none

    echo "Deploying $PARAM_FILE into $RG_NAME..."
    az deployment group create \
        --subscription "$SUB_ID" \
        --resource-group "$RG_NAME" \
        --template-file "$BASE_DIR/bicep/win_vm.bicep" \
        --parameters "$BASE_DIR/params/$PARAM_FILE" \
        --output table
done

echo "All Windows VM deployments completed."