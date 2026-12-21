#!/usr/bin/env bash
# Run in Azure Cloud Shell: bash setup.sh
set -euo pipefail

RG=iam-lab-rg
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
RG_ID=$(az group create -n "$RG" -l eastus --query id -o tsv)

for entry in "testuser1:iam-lab-readers:Reader" "testuser2:iam-lab-contributors:Contributor"; do
  IFS=: read -r user group role <<< "$entry"

  # Random password, never printed or saved. Reset it in the portal if you need to sign in.
  user_id=$(az ad user create --display-name "$user" --user-principal-name "$user@$DOMAIN" \
    --password "$(openssl rand -base64 18)aA1!" --force-change-password-next-sign-in true \
    --query id -o tsv)

  group_id=$(az ad group create --display-name "$group" --mail-nickname "$group" --query id -o tsv)
  az ad group member add --group "$group_id" --member-id "$user_id"

  # New groups can take a moment to replicate
  sleep 30
  az role assignment create --assignee-object-id "$group_id" --assignee-principal-type Group \
    --role "$role" --scope "$RG_ID" -o none
  echo "$user -> $group -> $role on $RG"
done
