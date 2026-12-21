# IAM Project

A small Identity and Access Management lab using Microsoft Entra ID and Azure RBAC.

## Design

Roles are assigned to groups, not to individual users. Both roles are scoped to one resource group, `iam-lab-rg`.

| Test user | Group | Azure role | Allows |
| --- | --- | --- | --- |
| testuser1 | iam-lab-readers | Reader | View resources |
| testuser2 | iam-lab-contributors | Contributor | Manage resources, but not grant access |

## Setup

You need an Azure subscription and permission to create users, groups and role assignments.

In [Azure Cloud Shell](https://shell.azure.com) (Bash), upload `setup.sh` and run:

```bash
bash setup.sh
```

The script is meant to be run once.

## Verify

```bash
az ad group member list --group iam-lab-readers --query "[].displayName" -o tsv
az ad group member list --group iam-lab-contributors --query "[].displayName" -o tsv
az role assignment list --resource-group iam-lab-rg --query "[].{who:principalName, role:roleDefinitionName}" -o table
```

## Clean up

```bash
DOMAIN=$(az rest --method get --url https://graph.microsoft.com/v1.0/domains --query "value[?isDefault].id" -o tsv)
RG_ID=$(az group show -n iam-lab-rg --query id -o tsv)
for g in iam-lab-readers iam-lab-contributors; do
  az role assignment delete --assignee "$(az ad group show -g $g --query id -o tsv)" --scope "$RG_ID"
  az ad group delete -g $g
done
az ad user delete --id "testuser1@$DOMAIN"
az ad user delete --id "testuser2@$DOMAIN"
az group delete -n iam-lab-rg --yes
```

## Security

Do not commit passwords, keys, tokens or real user details.
