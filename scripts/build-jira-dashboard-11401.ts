#!/usr/bin/env ts-node
/**
 * Builds a Jira-style dashboard (inspired by https://accelins.atlassian.net/jira/dashboards/11401)
 * using QA Progress filter 18663. Layout: stat gadgets, pie/bar charts, 2D table, filter results.
 *
 * Usage: npx ts-node scripts/build-jira-dashboard-11401.ts
 */
import * as fs from 'fs';
import * as path from 'path';
import * as dotenv from 'dotenv';
import axios from 'axios';
import * as https from 'https';

const DASHBOARD_URL = 'https://accelins.atlassian.net/jira/dashboards/11401';
const FILTER_ID = '18663';
const JIRA_BASE = 'https://accelins.atlassian.net/browse/';

const envPath = path.resolve(process.cwd(), 'src/config/env/.env.qa');
if (fs.existsSync(envPath)) dotenv.config({ path: envPath });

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
  } catch {
    return null;
  }
}

async function searchIssues(jql: string): Promise<any[]> {
  if (!BASE_URL || !EMAIL || !API_TOKEN) throw new Error('Set JIRA_BASE_URL, JIRA_EMAIL, JIRA_API_TOKEN in .env.qa');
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

function toProjectKey(i: any): string {
  const p = i.fields?.project;
  return p?.key || p?.name || '-';
}
function toStatus(i: any): string {
  return i.fields?.status?.name || '-';
}
function toAssignee(i: any): string {
  return i.fields?.assignee?.displayName || 'Unassigned';
}

async function main() {
  console.log('Building Jira-style dashboard (ref 11401)...');
  const filter = await getFilter(FILTER_ID);
  if (!filter?.jql) throw new Error(`Could not load filter ${FILTER_ID}.`);
  const issues = await searchIssues(filter.jql);
  const byProject: Record<string, number> = {};
  const byStatus: Record<string, number> = {};
  const byAssignee: Record<string, number> = {};
  const statusByAssignee: Record<string, Record<string, number>> = {};
  issues.forEach((i) => {
    const proj = toProjectKey(i);
    const status = toStatus(i);
    const assignee = toAssignee(i);
    byProject[proj] = (byProject[proj] || 0) + 1;
    byStatus[status] = (byStatus[status] || 0) + 1;
    byAssignee[assignee] = (byAssignee[assignee] || 0) + 1;
    if (!statusByAssignee[assignee]) statusByAssignee[assignee] = {};
    statusByAssignee[assignee][status] = (statusByAssignee[assignee][status] || 0) + 1;
  });
  const projects = Object.keys(byProject).sort();
  const statuses = Object.keys(byStatus).sort((a, b) => byStatus[b] - byStatus[a]);
  const assignees = Object.keys(byAssignee).sort((a, b) => byAssignee[b] - byAssignee[a]);
  const total = issues.length;

  const issuesForTable = issues.map((i) => ({
    key: i.key,
    summary: (i.fields?.summary || '').substring(0, 80),
    status: toStatus(i),
    assignee: toAssignee(i),
    projectKey: toProjectKey(i),
  }));

  const esc = (s: string) =>
    s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const filterNameEsc = esc(filter.name);

  const statColors = ['#58a6ff', '#3fb950', '#a371f7', '#f85149', '#d29922', '#79c0ff'];
  const statusCountsHtml = statuses
    .map((s, i) => `<div class="gadget stat-gadget" style="--stat-color: ${statColors[i % statColors.length]}"><div class="gadget-title">${esc(s)}</div><div class="stat-num">${byStatus[s]}</div><div class="stat-detail">${Math.round((byStatus[s] / total) * 100)}% of total</div></div>`)
    .join('');

  const twoDimRows: string[] = [];
  assignees.forEach((a) => {
    statuses.forEach((s) => {
      const n = statusByAssignee[a]?.[s] ?? 0;
      if (n > 0) twoDimRows.push(`<tr><td>${esc(a)}</td><td>${esc(s)}</td><td class="num">${n}</td></tr>`);
    });
  });

  const filterResultsRows = issuesForTable
    .map(
      (r) =>
        `<tr><td><a href="${JIRA_BASE}${esc(r.key)}" target="_blank">${esc(r.key)}</a></td><td>${esc(r.summary)}${r.summary.length >= 80 ? '…' : ''}</td><td>${esc(r.status)}</td><td>${esc(r.assignee)}</td><td>${esc(r.projectKey)}</td></tr>`
    )
    .join('');

  const projectDetailList = projects.map((p) => `${p}: ${byProject[p]}`).join(' · ');
  const statusDetailList = statuses.map((s) => `${s}: ${byStatus[s]}`).join(' · ');
  const assigneeDetailList = assignees.map((a) => `${a}: ${byAssignee[a]}`).join(' · ');

  const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Dashboard – Jira (11401)</title>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
  <style>
    :root {
      --bg: #0d1117;
      --bg-card: #161b22;
      --bg-card-hover: #1c2128;
      --border: #30363d;
      --text: #e6edf3;
      --text-muted: #8b949e;
      --accent-blue: #58a6ff;
      --accent-green: #3fb950;
      --accent-purple: #a371f7;
      --accent-red: #f85149;
      --accent-orange: #d29922;
      --accent-cyan: #39c5cf;
      --accent-pink: #db61a2;
    }
    * { box-sizing: border-box; }
    body { margin: 0; padding: 0; font-family: 'Inter', -apple-system, sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }
    .dashboard-header { background: linear-gradient(135deg, #161b22 0%, #0d1117 100%); border-bottom: 2px solid var(--border); padding: 1rem 1.5rem; }
    .dashboard-header h1 { margin: 0 0 0.25rem; font-size: 1.35rem; font-weight: 700; background: linear-gradient(90deg, var(--accent-blue), var(--accent-purple)); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text; }
    .dashboard-header a { color: var(--accent-cyan); text-decoration: none; font-size: 0.875rem; }
    .dashboard-header a:hover { text-decoration: underline; color: var(--accent-blue); }
    .dashboard-header .sub { color: var(--text-muted); font-size: 0.875rem; }
    .container { max-width: 1280px; margin: 0 auto; padding: 1.5rem; }
    .gadget { background: var(--bg-card); border: 1px solid var(--border); border-radius: 12px; margin-bottom: 1rem; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.3); }
    .gadget:hover { border-color: rgba(88,166,255,0.4); }
    .gadget-title { padding: 12px 16px; border-bottom: 1px solid var(--border); font-size: 0.75rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); }
    .gadget-body { padding: 16px; }
    .gadget-detail { font-size: 0.75rem; color: var(--text-muted); margin-top: 8px; padding: 0 4px; line-height: 1.5; }
    .stat-gadget { --stat-color: var(--accent-blue); }
    .stat-gadget .stat-num { font-size: 1.85rem; font-weight: 700; color: var(--stat-color); padding: 8px 16px; }
    .stat-gadget .stat-detail { font-size: 0.7rem; color: var(--text-muted); padding: 0 16px 12px; }
    .stats-row { display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 1rem; margin-bottom: 1rem; }
    .stats-row .stat-gadget:first-child .stat-num { color: var(--accent-blue); }
    .stats-row .stat-gadget:last-child .stat-num { color: var(--accent-purple); }
    .charts-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1rem; margin-bottom: 1rem; }
    @media (max-width: 900px) { .charts-row { grid-template-columns: 1fr; } }
    .chart-gadget .chart-wrap { position: relative; height: 280px; }
    .chart-gadget .gadget-detail { max-height: 2.8em; overflow: hidden; text-overflow: ellipsis; }
    .table-gadget { overflow-x: auto; }
    .table-gadget table { width: 100%; border-collapse: collapse; font-size: 0.8125rem; }
    .table-gadget th { text-align: left; padding: 10px 12px; color: var(--text-muted); font-weight: 600; border-bottom: 1px solid var(--border); background: rgba(48,54,61,0.5); }
    .table-gadget td { padding: 10px 12px; border-bottom: 1px solid var(--border); }
    .table-gadget tbody tr:nth-child(odd) { background: rgba(22,27,34,0.5); }
    .table-gadget tbody tr:hover { background: rgba(88,166,255,0.08); }
    .table-gadget a { color: var(--accent-cyan); text-decoration: none; }
    .table-gadget a:hover { text-decoration: underline; color: var(--accent-blue); }
    .table-gadget .num { font-weight: 600; color: var(--accent-green); }
    .filter-results-gadget .gadget-body { max-height: 420px; overflow-y: auto; }
  </style>
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
</head>
<body>
  <div class="dashboard-header">
    <h1>Dashboard</h1>
    <a href="${DASHBOARD_URL}" target="_blank" rel="noopener">Open in Jira (Dashboard 11401) →</a>
    <span class="sub"> · ${filterNameEsc} (${total} issues)</span>
  </div>
  <div class="container">
    <div class="stats-row">
      <div class="gadget stat-gadget">
        <div class="gadget-title">Total work items</div>
        <div class="stat-num">${total}</div>
        <div class="stat-detail">across ${projects.length} projects, ${assignees.length} assignees</div>
      </div>
      ${statusCountsHtml}
      <div class="gadget stat-gadget">
        <div class="gadget-title">Assignees</div>
        <div class="stat-num">${assignees.length}</div>
        <div class="stat-detail">with work in this filter</div>
      </div>
    </div>
    <div class="charts-row">
      <div class="gadget chart-gadget">
        <div class="gadget-title">By project — issue count & share</div>
        <div class="gadget-body"><div class="chart-wrap"><canvas id="pieProject"></canvas></div><div class="gadget-detail" title="${esc(projectDetailList)}">${esc(projectDetailList)}</div></div>
      </div>
      <div class="gadget chart-gadget">
        <div class="gadget-title">By status — issue count & share</div>
        <div class="gadget-body"><div class="chart-wrap"><canvas id="pieStatus"></canvas></div><div class="gadget-detail" title="${esc(statusDetailList)}">${esc(statusDetailList)}</div></div>
      </div>
      <div class="gadget chart-gadget">
        <div class="gadget-title">Work items per assignee — total assigned</div>
        <div class="gadget-body"><div class="chart-wrap"><canvas id="barAssignee"></canvas></div><div class="gadget-detail" title="${esc(assigneeDetailList)}">${esc(assigneeDetailList)}</div></div>
      </div>
    </div>
    <div class="gadget table-gadget" style="margin-bottom: 1rem;">
      <div class="gadget-title">Two-dimensional: Assignee × Status (count per cell)</div>
      <div class="gadget-body">
        <table>
          <thead><tr><th>Assignee</th><th>Status</th><th>Count</th></tr></thead>
          <tbody>${twoDimRows.join('')}</tbody>
        </table>
      </div>
    </div>
    <div class="gadget filter-results-gadget">
      <div class="gadget-title">Filter Results — QA Progress (${total} issues, click Key to open in Jira)</div>
      <div class="gadget-body">
        <table>
          <thead><tr><th>Key</th><th>Summary</th><th>Status</th><th>Assignee</th><th>Project</th></tr></thead>
          <tbody>${filterResultsRows}</tbody>
        </table>
      </div>
    </div>
  </div>
  <script>
    const BY_PROJECT = ${JSON.stringify(byProject)};
    const PROJECTS = ${JSON.stringify(projects)};
    const BY_STATUS = ${JSON.stringify(byStatus)};
    const STATUSES = ${JSON.stringify(statuses)};
    const BY_ASSIGNEE = ${JSON.stringify(byAssignee)};
    const ASSIGNEES = ${JSON.stringify(assignees)};
    const TOTAL = ${total};
    const COLORS = ['#58a6ff', '#3fb950', '#a371f7', '#f85149', '#d29922', '#39c5cf', '#db61a2', '#79c0ff'];
    function pct(n) { return TOTAL ? Math.round((n / TOTAL) * 100) : 0; }
    function init() {
      if (typeof Chart === 'undefined') return setTimeout(init, 50);
      const leg = { position: 'bottom', labels: { color: '#e6edf3', font: { size: 11 }, padding: 12 } };
      const tooltipPie = {
        callbacks: {
          label: function(ctx) {
            const v = ctx.raw;
            const p = pct(v);
            return ctx.label + ': ' + v + ' (' + p + '%)';
          }
        }
      };
      new Chart(document.getElementById('pieProject').getContext('2d'), {
        type: 'pie',
        data: {
          labels: PROJECTS,
          datasets: [{ data: PROJECTS.map(p => BY_PROJECT[p]), backgroundColor: PROJECTS.map((_, i) => COLORS[i % COLORS.length]), borderWidth: 2, borderColor: '#161b22' }]
        },
        options: { responsive: true, maintainAspectRatio: true, plugins: { legend: leg, tooltip: tooltipPie } }
      });
      new Chart(document.getElementById('pieStatus').getContext('2d'), {
        type: 'pie',
        data: {
          labels: STATUSES,
          datasets: [{ data: STATUSES.map(s => BY_STATUS[s]), backgroundColor: STATUSES.map((_, i) => COLORS[i % COLORS.length]), borderWidth: 2, borderColor: '#161b22' }]
        },
        options: { responsive: true, maintainAspectRatio: true, plugins: { legend: leg, tooltip: tooltipPie } }
      });
      new Chart(document.getElementById('barAssignee').getContext('2d'), {
        type: 'bar',
        data: {
          labels: ASSIGNEES.map(a => a.length > 16 ? a.slice(0,14) + '…' : a),
          datasets: [{ label: 'Work items', data: ASSIGNEES.map(a => BY_ASSIGNEE[a]), backgroundColor: ASSIGNEES.map((_, i) => COLORS[i % COLORS.length]), borderWidth: 0 }]
        },
        options: {
          indexAxis: 'y',
          responsive: true,
          maintainAspectRatio: true,
          plugins: {
            legend: { display: false },
            tooltip: {
              callbacks: {
                title: function(it) { return ASSIGNEES[it[0].dataIndex]; },
                label: function(it) { var v = it.raw; return v + ' work item(s) (' + pct(v) + '% of total)'; }
              }
            }
          },
          scales: {
            x: { beginAtZero: true, grid: { color: '#30363d' }, ticks: { color: '#8b949e', font: { size: 11 } } },
            y: { grid: { display: false }, ticks: { color: '#e6edf3', font: { size: 11 } } }
          }
        }
      });
    }
    init();
  </script>
</body>
</html>
`;

  const outPath = path.resolve(process.cwd(), 'jira-dashboard-11401.html');
  fs.writeFileSync(outPath, html, 'utf8');
  console.log(`Written: ${outPath}`);

  const docsDir = path.resolve(process.cwd(), 'docs');
  if (!fs.existsSync(docsDir)) fs.mkdirSync(docsDir, { recursive: true });
  const docsPath = path.join(docsDir, 'jira-dashboard-11401.html');
  fs.writeFileSync(docsPath, html, 'utf8');
  console.log(`Written (public): ${docsPath}`);
  console.log('To make it publicly accessible: enable GitHub Pages (Source: branch main, folder /docs).');
  return outPath;
}

main()
  .then((p) => console.log('Open in browser:', p))
  .catch((e) => {
    console.error(e.message || e);
    process.exit(1);
  });
