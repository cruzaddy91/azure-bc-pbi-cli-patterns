# Authentication Setup

These scripts authenticate as an Azure AD service principal using the OAuth 2.0 client-credentials flow. No interactive logins, no secrets in code, and the same identity works against Azure Resource Manager, Business Central, and Power BI.

This guide is opinionated and minimal. Adapt to your tenant's policies.

## 1. Create a service principal

You need an Azure tenant. From the Azure CLI on a machine with permission to create app registrations:

```bash
az ad sp create-for-rbac \
  --name "azure-bc-pbi-cli-patterns" \
  --role Reader \
  --scopes "/subscriptions/<your-subscription-id>"
```

Record the `appId` (client id), `password` (client secret), and `tenant` from the output. Put them into a local `.env` (never committed):

```env
AZ_TENANT_ID=...
AZ_CLIENT_ID=...
AZ_CLIENT_SECRET=...
AZ_SUBSCRIPTION_ID=...
```

## 2. Grant Business Central API access

In the Azure Portal, on the app registration:

1. **API permissions, Add a permission, Dynamics 365 Business Central, Application permissions** and grant `app_access`.
2. **Grant admin consent for the tenant.** Without this the BC scripts return 401.

In Business Central itself:

1. Sign in as an admin.
2. Search **Microsoft Entra Applications**.
3. Add a new entry whose Client Id matches `AZ_CLIENT_ID`. Assign the permission set you intend the SP to operate with (commonly `D365 BUS FULL ACCESS` for read/write demos, less for read-only).

Fill the BC vars:

```env
BC_TENANT_ID=...
BC_ENVIRONMENT=Production
BC_COMPANY_ID=...
```

`BC_COMPANY_ID` is the GUID, not the display name. List companies first to find it: `./scripts/business_central/list_companies.sh`.

## 3. Grant Power BI API access

In the Power BI admin portal:

1. **Tenant settings, Developer settings, Allow service principals to use Power BI APIs.** Enable for a security group that includes the SP.
2. Add the SP to the workspace(s) you want it to read or refresh, with at least the `Member` role for read or `Admin` for refresh.

Fill the PBI vars:

```env
PBI_WORKSPACE_ID=...
PBI_DATASET_ID=...
```

## 4. Validate

```bash
./scripts/auth/get_token.sh https://api.businesscentral.dynamics.com
./scripts/business_central/list_companies.sh
./scripts/power_bi/list_workspaces.sh
```

If any of these return 401, the most common causes are:

- Admin consent was not granted in step 2 or step 3.
- The SP is not added to the BC user list or the PBI workspace.
- `BC_TENANT_ID` is the BC tenant, which is the same as `AZ_TENANT_ID` in most setups but not always; use the BC admin center value if in doubt.
