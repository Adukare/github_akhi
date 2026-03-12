#!/usr/bin/env ts-node

/**
 * Fetch shared automation secrets from Azure Key Vault and write to .env.qa
 *
 * Use this when the team stores SPN/client secrets in Key Vault and each
 * developer has Azure AD access (same group as automation team). They run
 * this once after `az login` to populate src/config/env/.env.qa without
 * ever seeing the secret in plain text.
 *
 * Prerequisites:
 *   1. Azure Key Vault with secrets (e.g. D365-CLIENT-SECRET, SQLSERVER-CLIENT-SECRET)
 *   2. Automation team's Azure AD group has "Key Vault Secrets User" on the vault
 *   3. Developer has run: az login
 *
 * Optional: Install Azure SDK (if not already present):
 *   npm install @azure/keyvault-secrets @azure/identity
 *
 * Required env (set before running, or in a one-off .env.setup):
 *   KEY_VAULT_URL=https://your-vault.vault.azure.net
 *
 * Optional:
 *   KEY_VAULT_SECRETS=secret1,secret2,...  (default: list below)
 *   ENV=qa  (default: qa → writes .env.qa)
 *
 * Usage:
 *   KEY_VAULT_URL=https://myvault.vault.azure.net npx ts-node scripts/setup/fetch-secrets-from-keyvault.ts
 */

import * as path from 'path';
import * as fs from 'fs';

const KEY_VAULT_URL = process.env.KEY_VAULT_URL;
const ENV_NAME = process.env.ENV || 'qa';

// Secret names in Key Vault → env var name (if different). Use same as env.sample when possible.
const DEFAULT_SECRET_MAP: Record<string, string> = {
  'D365-CLIENT-ID': 'D365_CLIENT_ID',
  'D365-CLIENT-SECRET': 'D365_CLIENT_SECRET',
  'D365-TENANT-ID': 'D365_TENANT_ID',
  'D365-SCOPE': 'D365_SCOPE',
  'SQLSERVER-CLIENT-ID': 'SQLSERVER_CLIENT_ID',
  'SQLSERVER-CLIENT-SECRET': 'SQLSERVER_CLIENT_SECRET',
  'SQLSERVER-TENANT-ID': 'SQLSERVER_TENANT_ID',
  'SQLSERVER-HOST': 'SQLSERVER_HOST',
  'MULESOFT-CLIENT-ID': 'MULESOFT_CLIENT_ID',
  'MULESOFT-CLIENT-SECRET': 'MULESOFT_CLIENT_SECRET',
  'JIRA-API-TOKEN': 'JIRA_API_TOKEN',
  'ATLASSIAN-API-TOKEN': 'ATLASSIAN_API_TOKEN',
  'JIRA-EMAIL': 'JIRA_EMAIL',
  'ATLASSIAN-EMAIL': 'ATLASSIAN_EMAIL',
};

async function main() {
  if (!KEY_VAULT_URL) {
    console.error('❌ KEY_VAULT_URL is required. Example: KEY_VAULT_URL=https://myvault.vault.azure.net');
    process.exit(1);
  }

  let SecretClient: any;
  let DefaultAzureCredential: any;
  try {
    const kv = require('@azure/keyvault-secrets');
    const id = require('@azure/identity');
    SecretClient = kv.SecretClient;
    DefaultAzureCredential = id.DefaultAzureCredential;
  } catch {
    console.error('❌ Azure SDK not found. Install with:');
    console.error('   npm install @azure/keyvault-secrets @azure/identity');
    process.exit(1);
  }

  const secretList = process.env.KEY_VAULT_SECRETS
    ? process.env.KEY_VAULT_SECRETS.split(',').map((s) => s.trim())
    : Object.keys(DEFAULT_SECRET_MAP);

  console.log('\n🔐 Fetching secrets from Azure Key Vault...');
  console.log(`   Vault: ${KEY_VAULT_URL}`);
  console.log(`   Target: src/config/env/.env.${ENV_NAME}\n`);

  const credential = new DefaultAzureCredential();
  const client = new SecretClient(KEY_VAULT_URL, credential);

  const lines: string[] = [];
  for (const secretName of secretList) {
    try {
      const secret = await client.getSecret(secretName);
      const value = secret.value;
      if (value == null) continue;
      const envVar = DEFAULT_SECRET_MAP[secretName] || secretName.replace(/-/g, '_');
      lines.push(`${envVar}=${value}`);
      console.log(`   ✅ ${secretName} → ${envVar}`);
    } catch (e: any) {
      if (e.statusCode === 404) {
        console.log(`   ⚠️  ${secretName} (not in vault, skipped)`);
      } else {
        console.error(`   ❌ ${secretName}: ${e.message}`);
      }
    }
  }

  if (lines.length === 0) {
    console.error('\n❌ No secrets retrieved. Check vault name and your Azure AD access.');
    process.exit(1);
  }

  const envPath = path.resolve(__dirname, '../../src/config/env', `.env.${ENV_NAME}`);
  const header = `# Auto-generated from Azure Key Vault - do not commit\n# Add other vars from src/config/env/env.sample (URLs, usernames, etc.)\n\n`;
  fs.writeFileSync(envPath, header + lines.join('\n') + '\n', 'utf-8');
  console.log(`\n✅ Wrote ${lines.length} secret(s) to ${path.relative(process.cwd(), envPath)}`);
  console.log('   Add any non-secret vars (URLs, usernames) from env.sample. Do not commit this file.\n');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
