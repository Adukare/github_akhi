#!/usr/bin/env ts-node

/**
 * Upload Lloyd's QA Test Strategy to Confluence as a sub-page
 *
 * Creates or updates a Confluence sub-page "Test Strategy" under the given parent page
 * with the content from docs/lloyds/LLOYDS_TEST_STRATEGY.html.
 *
 * Uses the framework Confluence client (src/integrations/confluence/client.ts).
 * Requires: ATLASSIAN_EMAIL and ATLASSIAN_API_TOKEN (or JIRA_EMAIL / JIRA_API_TOKEN) in .env
 *
 * Parent page (from Confluence): https://accelins.atlassian.net/wiki/spaces/TM/pages/3020062774
 *
 * Usage:
 *   npx ts-node scripts/upload-lloyds-test-strategy-to-confluence.ts
 *   npx ts-node scripts/upload-lloyds-test-strategy-to-confluence.ts --parent-page-id 3020062774
 */

import * as fs from 'fs';
import * as path from 'path';
import * as dotenv from 'dotenv';
import { ConfluenceClient } from '../src/integrations/confluence/client';

const envPaths = [
  path.resolve(__dirname, '../src/config/env/.env.qa'),
  path.resolve(__dirname, '../.env.qa'),
  path.resolve(__dirname, '../.env'),
];

for (const envPath of envPaths) {
  if (fs.existsSync(envPath)) {
    dotenv.config({ path: envPath, override: true });
    console.log(`📁 Loaded env from: ${path.relative(process.cwd(), envPath)}`);
    break;
  }
}

const DEFAULT_PARENT_PAGE_ID = '3020062774';
const SUBPAGE_TITLE = 'Test Strategy';
const STRATEGY_HTML_PATH = path.resolve(__dirname, '../docs/lloyds/LLOYDS_TEST_STRATEGY.html');

/**
 * Extract body inner HTML and convert to Confluence storage format:
 * - Strip script tags and style (Confluence uses its own)
 * - Replace mermaid divs with code macro (Mermaid does not render in Confluence)
 * - Add confluenceTable class to tables for Confluence styling
 */
function htmlToConfluenceStorage(html: string): string {
  const bodyMatch = html.match(/<body[^>]*>([\s\S]*?)<\/body>/i);
  let body = bodyMatch ? bodyMatch[1].trim() : html;

  body = body.replace(/<script\b[^>]*>[\s\S]*?<\/script>/gi, '');

  body = body.replace(
    /<div class="mermaid">([\s\S]*?)<\/div>/gi,
    (_: string, code: string) => {
      const cdata = code.trim().replace(/]]>/g, ']]]]><![CDATA[>');
      return `<ac:structured-macro ac:name="code" ac:schema-version="1">
  <ac:parameter ac:name="title">Flow diagram (Mermaid)</ac:parameter>
  <ac:parameter ac:name="language">text</ac:parameter>
  <ac:plain-text-body><![CDATA[${cdata}]]></ac:plain-text-body>
</ac:structured-macro>`;
    }
  );

  body = body.replace(/<table>/gi, '<table class="confluenceTable">');

  return body;
}

async function main() {
  const args = process.argv.slice(2);
  let parentPageId = DEFAULT_PARENT_PAGE_ID;
  const parentIdx = args.indexOf('--parent-page-id');
  if (parentIdx >= 0 && args[parentIdx + 1]) {
    parentPageId = args[parentIdx + 1];
  }

  console.log('\n📄 Lloyd\'s Test Strategy – Upload to Confluence');
  console.log('═══════════════════════════════════════════════════════════\n');

  const client = new ConfluenceClient();
  if (!client.isConfigured()) {
    console.error('❌ Error: ATLASSIAN_EMAIL and ATLASSIAN_API_TOKEN must be set (e.g. in .env or .env.qa)');
    process.exit(1);
  }

  if (!fs.existsSync(STRATEGY_HTML_PATH)) {
    console.error(`❌ Error: Strategy HTML not found: ${STRATEGY_HTML_PATH}`);
    process.exit(1);
  }

  const html = fs.readFileSync(STRATEGY_HTML_PATH, 'utf-8');
  const storageFormat = htmlToConfluenceStorage(html);
  console.log(`📖 Read strategy from ${path.relative(process.cwd(), STRATEGY_HTML_PATH)}`);
  console.log(`   Content size: ${(storageFormat.length / 1024).toFixed(1)} KB\n`);

  try {
    console.log(`🔍 Looking for sub-page "${SUBPAGE_TITLE}" under parent ${parentPageId}...`);
    const existing = await client.findChildPageByTitle(parentPageId, SUBPAGE_TITLE);

    if (existing) {
      console.log(`   Found existing page (ID: ${existing.id}). Updating...\n`);
      const versionNumber = existing.version?.number ?? 1;
      await client.updatePageContent(existing.id, storageFormat, versionNumber + 1, {
        message: 'Updated Lloyd\'s QA Test Strategy from framework',
      });
      console.log('✅ Sub-page updated successfully.');
      console.log(`\n📎 View: ${client.getBaseUrl()}${existing._links.webui}`);
    } else {
      console.log('   Not found. Creating new sub-page...\n');
      const newPage = await client.createPageWithBody(parentPageId, SUBPAGE_TITLE, storageFormat);
      console.log('✅ Sub-page created successfully.');
      console.log(`   Page ID: ${newPage.id}`);
      console.log(`\n📎 View: ${client.getBaseUrl()}${newPage._links.webui}`);
    }

    console.log(`\n📎 Parent: ${client.getBaseUrl()}/spaces/${process.env.CONFLUENCE_SPACE_KEY || 'TM'}/pages/${parentPageId}`);
  } catch (err: any) {
    console.error('\n❌ Error:', err.message);
    if (err.response) {
      console.error('   Status:', err.response.status);
      console.error('   Data:', JSON.stringify(err.response.data, null, 2));
    }
    process.exit(1);
  }
}

main().catch(console.error);
