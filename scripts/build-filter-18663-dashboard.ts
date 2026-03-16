#!/usr/bin/env ts-node
/**
 * Fetches Jira filter 18663 (https://accelins.atlassian.net/issues/?filter=18663),
 * gets its JQL, runs the search, and builds a pie-chart-only dashboard.
 *
 * Usage: npx ts-node scripts/build-filter-18663-dashboard.ts
 * Env:   JIRA_BASE_URL, JIRA_EMAIL, JIRA_API_TOKEN in src/config/env/.env.qa
 */
import * as fs from 'fs';
import * as path from 'path';
import * as dotenv from 'dotenv';
import axios from 'axios';
import * as https from 'https';

const FILTER_ID = '18663';
const FILTER_URL = 'https://accelins.atlassian.net/issues/?filter=18663';

const envPath = path.resolve(process.cwd(), 'src/config/env/.env.qa');
if (fs.existsSync(envPath)) {
  dotenv.config({ path: envPath });
}

const BASE_URL = (process.env.JIRA_BASE_URL || '').replace(/\/+$/, '');
const EMAIL = process.env.JIRA_EMAIL;
const API_TOKEN = process.env.JIRA_API_TOKEN;

async function getFilter(filterId: string): Promise<{ name: string; jql: string } | null> {
  if (!BASE_URL || !EMAIL || !API_TOKEN) return null;
  try {
    const { data } = await axios.get(`${BASE_URL}/rest/api/3/filter/${filterId}`, {
      params: { expand: 'jql' },
      auth: { username: EMAIL, password: API_TOKEN },
      httpsAgent: new https.Agent({ rejectUnauthorized: process.env.JIRA_REJECT_UNAUTHORIZED !== 'false' }),
      timeout: 10000,
    });
    return { name: data.name || `Filter ${filterId}`, jql: data.jql || '' };
  } catch (e: any) {
    console.error('Get filter failed:', e.response?.status, e.response?.data || e.message);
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
    { jql, fields, maxResults: 500 },
    {
      auth: { username: EMAIL, password: API_TOKEN },
      httpsAgent: new https.Agent({ rejectUnauthorized: process.env.JIRA_REJECT_UNAUTHORIZED !== 'false' }),
      headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
      timeout: 20000,
    }
  );
  return data.issues || [];
}

function toProjectKey(issue: any): string {
  const p = issue.fields?.project;
  return p?.key || p?.name || '-';
}
function toStatus(issue: any): string {
  const s = issue.fields?.status;
  return s?.name || '-';
}
function toAssignee(issue: any): string {
  const a = issue.fields?.assignee;
  return a?.displayName || 'Unassigned';
}

async function main() {
  console.log(`Fetching Jira filter ${FILTER_ID}...`);
  const filter = await getFilter(FILTER_ID);
  if (!filter || !filter.jql) {
    throw new Error(`Could not load filter ${FILTER_ID} or it has no JQL.`);
  }
  console.log('Filter:', filter.name);
  console.log('JQL:', filter.jql);
  const issues = await searchIssues(filter.jql);
  const byProject: Record<string, number> = {};
  const byStatus: Record<string, number> = {};
  const byAssignee: Record<string, number> = {};
  issues.forEach((i) => {
    byProject[toProjectKey(i)] = (byProject[toProjectKey(i)] || 0) + 1;
    byStatus[toStatus(i)] = (byStatus[toStatus(i)] || 0) + 1;
    byAssignee[toAssignee(i)] = (byAssignee[toAssignee(i)] || 0) + 1;
  });
  const projects = Object.keys(byProject).sort();
  const statuses = Object.keys(byStatus).sort((a, b) => byStatus[b] - byStatus[a]);
  const assignees = Object.keys(byAssignee).sort((a, b) => byAssignee[b] - byAssignee[a]);
  const total = issues.length;
  console.log(`Fetched ${total} issue(s) across ${projects.length} project(s), ${statuses.length} status(es), ${assignees.length} assignee(s).`);

  const byProjectJson = JSON.stringify(byProject);
  const projectsJson = JSON.stringify(projects);
  const byStatusJson = JSON.stringify(byStatus);
  const statusesJson = JSON.stringify(statuses);
  const byAssigneeJson = JSON.stringify(byAssignee);
  const assigneesJson = JSON.stringify(assignees);
  const filterNameEsc = filter.name
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');

  const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Jira Filter ${FILTER_ID} – Dashboard</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    :root {
      --bg: #0f1116;
      --surface: #161b22;
      --border: #30363d;
      --text: #e6edf3;
      --text-muted: #8b949e;
      --accent: #58a6ff;
    }
    * { box-sizing: border-box; }
    body { margin: 0; padding: 1.5rem; font-family: 'DM Sans', system-ui, sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }
    .container { max-width: 1200px; margin: 0 auto; }
    header { margin-bottom: 1.5rem; padding-bottom: 1rem; border-bottom: 1px solid var(--border); }
    h1 { font-size: 1.5rem; font-weight: 700; margin: 0 0 0.25rem; }
    .meta { font-size: 0.875rem; color: var(--text-muted); }
    .meta a { color: var(--accent); text-decoration: none; }
    .meta a:hover { text-decoration: underline; }
    .stats-row { display: flex; gap: 1rem; flex-wrap: wrap; margin-bottom: 1.5rem; }
    .stat { background: var(--surface); border: 1px solid var(--border); border-radius: 10px; padding: 1rem 1.25rem; min-width: 140px; }
    .stat-value { font-size: 1.75rem; font-weight: 700; color: var(--accent); }
    .stat-label { font-size: 0.75rem; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.05em; margin-top: 0.25rem; }
    .charts-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 1.25rem; margin-bottom: 1.5rem; }
    .chart-card { background: var(--surface); border: 1px solid var(--border); border-radius: 12px; padding: 1.25rem; }
    .chart-title { font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); margin-bottom: 0.75rem; }
    .pie-wrap { position: relative; width: 100%; max-width: 280px; height: 280px; margin: 0 auto; }
    .bar-wrap { position: relative; width: 100%; height: 280px; margin: 0 auto; }
    .assignee-table { width: 100%; border-collapse: collapse; font-size: 0.875rem; }
    .assignee-table th { text-align: left; padding: 0.5rem 0.75rem; color: var(--text-muted); font-weight: 500; border-bottom: 1px solid var(--border); }
    .assignee-table td { padding: 0.5rem 0.75rem; border-bottom: 1px solid var(--border); }
    .assignee-table tr:hover { background: rgba(88,166,255,0.06); }
    .assignee-count { font-family: monospace; color: var(--accent); font-weight: 600; }
  </style>
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
</head>
<body>
  <div class="container">
    <header>
      <h1>Filter ${FILTER_ID} – ${filterNameEsc}</h1>
      <p class="meta"><a href="${FILTER_URL}" target="_blank" rel="noopener">Open in Jira</a> · accelins.atlassian.net</p>
    </header>
    <div class="stats-row">
      <div class="stat">
        <div class="stat-value">${total}</div>
        <div class="stat-label">Total work items</div>
      </div>
      <div class="stat">
        <div class="stat-value">${projects.length}</div>
        <div class="stat-label">Projects</div>
      </div>
      <div class="stat">
        <div class="stat-value">${statuses.length}</div>
        <div class="stat-label">Statuses</div>
      </div>
      <div class="stat">
        <div class="stat-value">${assignees.length}</div>
        <div class="stat-label">Assignees</div>
      </div>
    </div>
    <div class="charts-grid">
      <div class="chart-card">
        <div class="chart-title">By project</div>
        <div class="pie-wrap"><canvas id="pieProject"></canvas></div>
      </div>
      <div class="chart-card">
        <div class="chart-title">By status</div>
        <div class="pie-wrap"><canvas id="pieStatus"></canvas></div>
      </div>
      <div class="chart-card">
        <div class="chart-title">By assignee (total work items per user)</div>
        <div class="bar-wrap"><canvas id="barAssignee"></canvas></div>
      </div>
    </div>
    <div class="chart-card">
      <div class="chart-title">Work items assigned to each user</div>
      <table class="assignee-table">
        <thead><tr><th>Assignee</th><th>Count</th></tr></thead>
        <tbody id="assigneeTableBody"></tbody>
      </table>
    </div>
  </div>
  <script>
    const BY_PROJECT = ${byProjectJson};
    const PROJECTS = ${projectsJson};
    const BY_STATUS = ${byStatusJson};
    const STATUSES = ${statusesJson};
    const BY_ASSIGNEE = ${byAssigneeJson};
    const ASSIGNEES = ${assigneesJson};
    const TOTAL = ${total};
    const PIE_COLORS = ['#58a6ff', '#3fb950', '#a371f7', '#db6d28', '#d29922', '#f85149', '#79c0ff', '#56d364'];
    function initCharts() {
      if (typeof Chart === 'undefined') return setTimeout(initCharts, 50);
      const opts = { responsive: true, maintainAspectRatio: true, layout: { padding: 8 }, plugins: { legend: { position: 'bottom', labels: { color: '#e6edf3', padding: 10, font: { size: 11 } } } } };
      new Chart(document.getElementById('pieProject').getContext('2d'), {
        type: 'pie',
        data: {
          labels: PROJECTS,
          datasets: [{ data: PROJECTS.map(p => BY_PROJECT[p]), backgroundColor: PROJECTS.map((_, i) => PIE_COLORS[i % PIE_COLORS.length]), borderColor: '#161b22', borderWidth: 2 }]
        },
        options: { ...opts, aspectRatio: 1 }
      });
      new Chart(document.getElementById('pieStatus').getContext('2d'), {
        type: 'pie',
        data: {
          labels: STATUSES,
          datasets: [{ data: STATUSES.map(s => BY_STATUS[s]), backgroundColor: STATUSES.map((_, i) => PIE_COLORS[i % PIE_COLORS.length]), borderColor: '#161b22', borderWidth: 2 }]
        },
        options: { ...opts, aspectRatio: 1 }
      });
      new Chart(document.getElementById('barAssignee').getContext('2d'), {
        type: 'bar',
        data: {
          labels: ASSIGNEES.map(a => a.length > 18 ? a.slice(0,16) + '…' : a),
          datasets: [{ label: 'Work items', data: ASSIGNEES.map(a => BY_ASSIGNEE[a]), backgroundColor: ASSIGNEES.map((_, i) => PIE_COLORS[i % PIE_COLORS.length]), borderColor: '#161b22', borderWidth: 1 }]
        },
        options: {
          indexAxis: 'y',
          responsive: true,
          maintainAspectRatio: true,
          layout: { padding: 8 },
          plugins: { legend: { display: false }, tooltip: { callbacks: { title: function(items) { const i = items[0].dataIndex; return ASSIGNEES[i]; } } } },
          scales: { x: { beginAtZero: true, ticks: { color: '#8b949e' }, grid: { color: '#30363d' } }, y: { ticks: { color: '#e6edf3', font: { size: 11 } }, grid: { display: false } } }
        }
      });
      document.getElementById('assigneeTableBody').innerHTML = ASSIGNEES.map(a => '<tr><td>' + a + '</td><td class="assignee-count">' + BY_ASSIGNEE[a] + '</td></tr>').join('');
    }
    initCharts();
  </script>
</body>
</html>
`;

  const outPath = path.resolve(process.cwd(), 'jira-filter-18663-dashboard.html');
  fs.writeFileSync(outPath, html, 'utf8');
  console.log(`Written: ${outPath}`);
  return outPath;
}

main()
  .then((outPath) => {
    console.log('Open in browser:', outPath);
  })
  .catch((e) => {
    console.error(e.message || e);
    process.exit(1);
  });
