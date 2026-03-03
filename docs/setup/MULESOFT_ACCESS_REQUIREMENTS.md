# MuleSoft API Access Requirements – Setup for Log Verification

This document describes how to set up MuleSoft Anypoint Platform API access so that the automation framework can connect via API to verify application status and retrieve logs. It is intended for **Anypoint Platform admins** who create and share credentials, and for **QA/automation** who configure the environment.

---

## Use Case

We need API access to:

- Verify application status (Running/Stopped)
- Retrieve application logs
- Search for errors in logs
- Trace requests by correlation ID
- Verify event capture in logs

This is used in automated test scenarios (e.g. `src/features/api/MuleSoft/MuleSoft-Log-Verification.feature`, `MuleSoft-TEST-Environment-Logs.feature`) to ensure MuleSoft applications are functioning correctly after deployments or data changes.

---

## Steps for Admin (Anypoint Platform)

### 1. Create a Connected App

1. Log into Anypoint Platform:
   - **US region:** https://anypoint.mulesoft.com  
   - **EU region:** https://eu1.anypoint.mulesoft.com (use this if your organization is in EU; our QA/SIT config uses EU)
2. Navigate to **Access Management** → **Connected Apps**
3. Click **Create Connected App**
4. Fill in the details (name, description, etc.). Ensure the app has **read-only** access suitable for viewing applications and logs (no write permissions required).
5. Click **Create**
6. **Important:** Copy the **Client ID** and **Client Secret** immediately. The secret is only shown once.
7. Share the credentials securely with the QA/automation team (e.g. via secure channel or password manager).

### 2. Provide Organization and Environment IDs (for log APIs)

For the framework to call the **log retrieval API** (CloudHub 2.0 Application Manager API), we also need:

- **Organization ID** – The Anypoint organization (business group) ID
- **Environment ID** – The environment where the applications run (e.g. QA, TEST, SIT)

**Where to find them in Anypoint:**

- **Organization ID:** In Anypoint Platform, go to **Account** (or your org name) → **Organization** / **Settings**. The Organization ID is often shown in the URL or in the organization details (GUID format).
- **Environment ID:** Go to **Runtime Manager** (or **CloudHub**) → select the correct environment (e.g. QA, TEST). The Environment ID is typically in the environment settings or in the API path when you use the platform (GUID format).

Share these two IDs together with the Client ID and Client Secret so that the team can configure log access.

---

## Configuration (QA / Automation)

### Environment variables

Store the following in your environment-specific `.env` file (e.g. `src/config/env/.env.qa`). **Do not commit `.env` files**; they are in `.gitignore`.

| Variable | Required | Description |
|----------|----------|-------------|
| `MULESOFT_CLIENT_ID` | **Yes** | Client ID from the Connected App (step 6 above) |
| `MULESOFT_CLIENT_SECRET` | **Yes** | Client Secret from the Connected App (step 6 above) |
| `MULESOFT_BASE_URL` | Optional | Anypoint Platform base URL. Default in code: `https://anypoint.mulesoft.com`. For **EU** use: `https://eu1.anypoint.mulesoft.com` |
| `MULESOFT_API_BASE_URL` | Optional | Application Manager API base. Default: `{baseUrl}/amc/application-manager/api/v2`. Override only if your endpoint differs. |
| `MULESOFT_ORGANIZATION_ID` | **Yes for logs** | Organization ID (from step 2 above). Required for deployment/log APIs. |
| `MULESOFT_ENVIRONMENT_ID` | **Yes for logs** | Environment ID (e.g. QA, TEST). Required for deployment/log APIs. |

**Example (EU, QA):**

```bash
# MuleSoft Anypoint Platform (EU)
MULESOFT_BASE_URL=https://eu1.anypoint.mulesoft.com
MULESOFT_CLIENT_ID=your_connected_app_client_id
MULESOFT_CLIENT_SECRET=your_connected_app_client_secret
MULESOFT_ORGANIZATION_ID=your_organization_id_guid
MULESOFT_ENVIRONMENT_ID=your_environment_id_guid
```

Alternatively, `baseUrl` and `apiBaseUrl` can be set in the environment JSON config (e.g. `src/config/env/qa.json`) and only the credentials and IDs overridden via env vars.

### Verifying the connection

From the repo root, run:

```bash
npx ts-node scripts/test-mulesoft-auth.ts
```

Or with a specific env:

```bash
ENV=qa npx ts-node scripts/test-mulesoft-auth.ts
```

This script checks that `MULESOFT_CLIENT_ID` and `MULESOFT_CLIENT_SECRET` are set and that OAuth2 client-credentials authentication succeeds. If it passes, the framework can authenticate for API calls. Log retrieval will also require `MULESOFT_ORGANIZATION_ID` and `MULESOFT_ENVIRONMENT_ID` to be set.

---

## Security Notes

- Credentials are stored in **environment variables** (`.env` files), **not in code**.
- `.env` files are in **`.gitignore`** and are **not committed** to the repository.
- This follows the same security pattern used for Salesforce and Dynamics integrations in this framework.
- The Connected App should be granted only **read-only** access (applications and logs). No write or deploy permissions are required for the use case above.

---

## Related Documentation

- [MuleSoft Integration – QA Knowledge](../qa/MULESOFT_INTEGRATION_QA_KNOWLEDGE.html) – Integration testing (Salesforce ↔ Dynamics via MuleSoft), troubleshooting, and step definitions.
- **Feature files (log verification):** `src/features/api/MuleSoft/MuleSoft-Log-Verification.feature`, `MuleSoft-TEST-Environment-Logs.feature`, `MuleSoft-Authentication-Test.feature`.
- **API client:** `src/api-clients/mulesoft/MuleSoftAPIClient.ts` – methods such as `getDeploymentLogs(deploymentId, options)`.
- **Auth utility:** `src/utils/mulesoft-auth.ts` – OAuth2 client credentials flow.

---

*Last updated: 2026-02-23*
