# IAM Project

Identity and Access Management notes for Microsoft Entra ID.

## User inventory (anonymised)

| User | Account |
| --- | --- |
| user01 | user01@example.com |

## List users

Run in Azure Cloud Shell:

```bash
az ad user list --query "[].{name:displayName, upn:userPrincipalName, type:userType}" -o table
```

The output contains personal data. Anonymise it before committing.

## Security

Do not commit passwords, keys, tokens or real user details.
