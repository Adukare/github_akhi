#!/usr/bin/env ts-node
/**
 * Fetches issues from Jira using the QA Progress filter (or default JQL),
 * then updates jira-qa-progress-dashboard.html with fresh data.
 *
 * Usage: npx ts-node scripts/refresh-qa-progress-dashboard.ts
 * Env:   QA_PROGRESS_JQL (optional) - e.g. 'status = "IN QA"' or use saved filter "QA Progress"
 */
import * as fs from 'fs';
import * as path from 'path';
import * as dotenv from 'dotenv';
import axios from 'axios';
import * as https from 'https';

const envPath = path.resolve(process.cwd(), 'src/config/env/.env.qa');
if (fs.existsSync(envPath)) {
  dotenv.config({ path: envPath });
}

const BASE_URL = (process.env.JIRA_BASE_URL || '').replace(/\/+$/, '');
const EMAIL = process.env.JIRA_EMAIL;
const API_TOKEN = process.env.JIRA_API_TOKEN;
const DEFAULT_JQL = 'status = "IN QA" ORDER BY project ASC, updated DESC';
const CUSTOM_JQL = process.env.QA_PROGRESS_JQL;

async function getSavedFilterJql(filterName: string): Promise<string | null> {
  if (!BASE_URL || !EMAIL || !API_TOKEN) return null;
  try {
    const { data } = await axios.get(`${BASE_URL}/rest/api/3/filter/search`, {
      params: { expand: 'jql', maxResults: 100 },
      auth: { username: EMAIL, password: API_TOKEN },
      httpsAgent: new https.Agent({ rejectUnauthorized: process.env.JIRA_REJECT_UNAUTHORIZED !== 'false' }),
      timeout: 10000,
    });
    const filter = (data.values || data).find((f: any) => (f.name || '').toLowerCase() === filterName.toLowerCase());
    return filter?.jql || null;
  } catch {
    return null;
  }
}

async function searchIssues(jql: string): Promise<any[]> {
  if (!BASE_URL || !EMAIL || !API_TOKEN) {
    throw new Error('Set JIRA_BASE_URL, JIRA_EMAIL, JIRA_API_TOKEN in src/config/env/.env.qa');
  }
  const fields = ['summary', 'issuetype', 'status', 'project', 'assignee', 'priority', 'created'];
  const { data } = await axios.post(
    `${BASE_URL}/rest/api/3/search/jql`,
    { jql, fields, maxResults: 100 },
    {
      auth: { username: EMAIL, password: API_TOKEN },
      httpsAgent: new https.Agent({ rejectUnauthorized: process.env.JIRA_REJECT_UNAUTHORIZED !== 'false' }),
      headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
      timeout: 15000,
    }
  );
  return data.issues || [];
}

function toDashboardIssue(i: any): Record<string, string> {
  const f = i.fields || {};
  return {
    key: i.key,
    summary: (f.summary || '').substring(0, 80),
    project: f.project?.name || f.project?.key || '-',
    projectKey: f.project?.key || '-',
    assignee: f.assignee?.displayName || 'Unassigned',
    priority: f.priority?.name || '-',
    status: f.status?.name || '-',
    created: f.created ? new Date(f.created).toLocaleDateString() : '-',
    type: f.issuetype?.name || '-',
  };
}

async function main() {
  console.log('Refreshing QA Progress dashboard from Jira...\n');
  let jql = CUSTOM_JQL || DEFAULT_JQL;
  const fromFilter = await getSavedFilterJql('QA Progress');
  if (fromFilter) {
    jql = fromFilter;
    console.log('Using JQL from saved filter "QA Progress".');
  } else {
    console.log('Using JQL:', CUSTOM_JQL ? 'QA_PROGRESS_JQL' : 'default (status = "IN QA")');
  }
  console.log('JQL:', jql, '\n');
  const issues = await searchIssues(jql);
  const dashboardIssues = issues.map(toDashboardIssue);
  console.log(`Fetched ${dashboardIssues.length} issue(s).`);
  const htmlPath = path.resolve(process.cwd(), 'jira-qa-progress-dashboard.html');
  let html = fs.readFileSync(htmlPath, 'utf8');
  const issuesJson = JSON.stringify(dashboardIssues);
  const lastUpdated = new Date().toISOString();
  html = html.replace(/const ISSUES = \[[\s\S]*?\];/, `const ISSUES = ${issuesJson};`);
  html = html.replace(/accelins\.atlassian\.net · Jira filter: [^<]+/, `accelins.atlassian.net · QA Progress filter · Last refreshed: ${lastUpdated}`);
  fs.writeFileSync(htmlPath, html, 'utf8');
  console.log(`Updated ${htmlPath}`);
  console.log('Open the file in your browser to view the dashboard.');
}

main().catch((e) => {
  console.error(e.message || e);
  process.exit(1);
});
