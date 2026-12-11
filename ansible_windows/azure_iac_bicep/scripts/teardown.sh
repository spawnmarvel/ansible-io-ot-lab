#!/usr/bin/env bash
# Version: 1.0.0
# Description: Deletes a target Azure Resource Group after confirmation.

set -euo pipefail

DEFAULT_RG="Rg-swc-aveva-01"
RG_NAME="${1:-$DEFAULT_RG}"

export SUB_ID
SUB_ID=$(az account show --query "id" --output tsv)

echo "Subscription : $SUB_ID"
echo "Target RG    : $RG_NAME"
echo "WARNING: This will permanently delete Resource Group '$RG_NAME' and all resources inside it."
read -rp "Type '$RG_NAME' to confirm deletion: " CONFIRM

if [ "$CONFIRM" != "$RG_NAME" ]; then
    echo "Confirmation did not match. Deletion cancelled."
    exit 1
fi

echo "Deleting Resource Group: $RG_NAME ..."
az group delete \
    --subscription "$SUB_ID" \
    --name "$RG_NAME" \
    --yes

echo "Resource Group '$RG_NAME' deleted."