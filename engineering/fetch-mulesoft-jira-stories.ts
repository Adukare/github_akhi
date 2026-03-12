#!/usr/bin/env ts-node
/**
 * Fetch MuleSoft integration Jira user stories and related ENG work items
 * using the framework's Jira client. Writes issue details to engineering/jira/
 * for use in test strategy and feature file creation.
 *
 * Includes: MuleSoft integration epics (ENG-86, ENG-50, ENG-47), ENG-9, and
 * related board items (ENG-1, ENG-44, ENG-45, ENG-52, ENG-82, ENG-85, ENG-100, ENG-111, ENG-145, ENG-22).
 */

import * as fs from 'fs';
import * as path from 'path';
import * as dotenv from 'dotenv';

// Load environment before importing config-dependent modules
function loadEnvironment(): void {
  const env = process.env.ENV || 'qa';
  const envPaths = [
    path.resolve(process.cwd(), `src/config/env/.env.${env}`),
    path.resolve(process.cwd(), `.env.${env}`),
    path.resolve(process.cwd(), '.env'),
  ];
  for (const envPath of envPaths) {
    if (fs.existsSync(envPath)) {
      dotenv.config({ path: envPath });
      console.log(`Loaded env from: ${envPath}\n`);
      return;
    }
  }
  console.warn('No .env file found; ensure JIRA_* are set.\n');
}

loadEnvironment();

import { jiraClient } from '../src/integrations/jira/client';
import type { JiraIssue } from '../src/integrations/jira/client';

const ENGINEERING_DIR = path.resolve(process.cwd(), 'engineering');
const JIRA_OUTPUT_DIR = path.join(ENGINEERING_DIR, 'jira');

const MULESOFT_ISSUE_KEYS = [
  'ENG-1',   // Lloyds Syndicate - ODS & TDS Changes
  'ENG-9',   // NAICS - Underwriting vs. Reference differences
  'ENG-22',  // Coeo recommended Index Changes
  'ENG-44',  // Ensure Lloyds Written data does NOT flow downstream into ODS/TDS
  'ENG-45',  // Build new TAGETIK loader table for Lloyds Written data
  'ENG-47',  // Lloyds - MuleSoft Integration - D365 F&O
  'ENG-50',  // Lloyds - MuleSoft Integration - Tagetik IAE Actuals & Exceptions
  'ENG-52',  // Build new ResQ underwriting table for Lloyds feed via ADP
  'ENG-55',  // Lloyd's sub-story (fetch for summary)
  'ENG-56',  // Lloyd's sub-story (fetch for summary)
  'ENG-57',  // Lloyd's sub-story (fetch for summary)
  'ENG-82',  // ODS Lloyds Bdx Replica Process to allow deletes with invalid dates
  'ENG-85',  // Prepare Dev03 for Captive Claims testing
  'ENG-86',  // Lloyds - MuleSoft Integration - ResQ
  'ENG-87',  // Investigating Mulesoft Integration Tools / Access Requirements to ODS (Spike)
  'ENG-88',  // Lloyd's sub-story (fetch for summary)
  'ENG-89',  // Lloyd's sub-story (fetch for summary)
  'ENG-90',  // Lloyd's sub-story (fetch for summary)
  'ENG-91',  // Lloyd's sub-story (fetch for summary)
  'ENG-94',  // Lloyd's sub-story (fetch for summary)
  'ENG-100', // Exclude Lloyds data from ADP
  'ENG-111', // Lloyds Claims - ODS & TDS Changes - Phase 1
  'ENG-145', // ODS Pipelines | Source RepositoryID from ADP
  'ENG-166', // Lloyd's related (add summary after fetch)
];

function ensureDir(dir: string): void {
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
}

function descriptionToString(description: unknown): string {
  if (description == null) return '';
  if (typeof description === 'string') return description;
  if (typeof description === 'object' && 'content' in (description as any)) {
    const adf = description as { content?: Array<{ content?: Array<{ text?: string }> }> };
    const texts: string[] = [];
    (adf.content || []).forEach((block: any) => {
      (block.content || []).forEach((c: any) => {
        if (c.text) texts.push(c.text);
      });
    });
    return texts.join(' ');
  }
  return JSON.stringify(description);
}

async function fetchAndSaveIssue(issueKey: string): Promise<JiraIssue | null> {
  try {
    const issue = await jiraClient.getIssueWithFullDetails(issueKey);
    const summary = issue.fields.summary || '';
    const description = descriptionToString(issue.fields.description);

    ensureDir(JIRA_OUTPUT_DIR);

    const payload = {
      key: issue.key,
      summary: issue.fields.summary,
      description,
      issuetype: issue.fields.issuetype?.name,
      status: issue.fields.status?.name,
      priority: issue.fields.priority?.name,
      labels: issue.fields.labels || [],
      raw: issue,
    };

    const jsonPath = path.join(JIRA_OUTPUT_DIR, `${issueKey}.json`);
    fs.writeFileSync(jsonPath, JSON.stringify(payload, null, 2), 'utf-8');
    console.log(`  Saved: ${jsonPath}`);

    return issue;
  } catch (err: any) {
    console.error(`  Failed ${issueKey}: ${err.message}`);
    if (err.response?.status) {
      console.error(`  Status: ${err.response.status}`);
    }
    return null;
  }
}

async function main(): Promise<void> {
  console.log('');
  console.log('╔═══════════════════════════════════════════════════════════════╗');
  console.log('║   Fetch MuleSoft integration user stories from Jira (ENG-*)   ║');
  console.log('╚═══════════════════════════════════════════════════════════════╝');
  console.log('');
  console.log(`Issues: ${MULESOFT_ISSUE_KEYS.join(', ')}`);
  console.log(`Output: ${JIRA_OUTPUT_DIR}`);
  console.log('');

  const results: Array<{ key: string; summary: string; ok: boolean }> = [];

  for (const key of MULESOFT_ISSUE_KEYS) {
    console.log(`Fetching ${key}...`);
    const issue = await fetchAndSaveIssue(key);
    results.push({
      key,
      summary: issue?.fields?.summary ?? '(fetch failed)',
      ok: !!issue,
    });
  }

  const summaryPath = path.join(JIRA_OUTPUT_DIR, 'summary.md');
  const summaryMd = [
    '# MuleSoft integration – Jira user stories (fetched)',
    '',
    '| Key | Summary | Status |',
    '|-----|---------|--------|',
    ...results.map((r) => `| ${r.key} | ${r.summary} | ${r.ok ? 'OK' : 'Failed'} |`),
    '',
    `Fetched: ${new Date().toISOString()}`,
  ].join('\n');
  fs.writeFileSync(summaryPath, summaryMd, 'utf-8');
  console.log(`\nSummary: ${summaryPath}`);

  const failed = results.filter((r) => !r.ok);
  if (failed.length > 0) {
    console.log(`\nFailed: ${failed.map((r) => r.key).join(', ')}`);
    process.exit(1);
  }
  console.log('\nDone.\n');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
