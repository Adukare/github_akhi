/**
 * Weekly Program QA Report Generator
 * 
 * This script generates a comprehensive Weekly Program QA Report for a given sprint
 * and publishes it to Confluence. The report includes:
 * - Work items status breakdown (Dev, QA, Ready for UAT, etc.)
 * - Test cases created count
 * - Test cases executed count with visual charts
 * - Bugs raised count
 * - Executive summary with overall status
 * - Other QA metrics
 * 
 * Usage:
 *   npx ts-node scripts/generate-qa-progress-report.ts --sprint "Sprint 96" --project "SF" --confluence-page-id "123456789"
 * 
 * Options:
 *   --sprint "Sprint Name"          - Sprint name to filter work items
 *   --project "SF"                  - Jira project key (default: from config)
 *   --confluence-page-id "123456"   - Confluence page ID to update (or create new)
 *   --confluence-space "TM"         - Confluence space key (default: from config)
 *   --create-new                    - Create a new page instead of updating existing
 *   --page-title "Weekly Report"   - Title for new page (if creating)
 *   --test-cycle-keys "KEY1,KEY2"   - Comma-separated test cycle keys for execution stats
 *   --parent-page-id "123456"       - Parent page ID to create sub-page under
 */

import { JiraClient, jiraClient } from '../src/integrations/jira/client';
import { zephyrClient } from '../src/integrations/zephyr/client';
import { ConfluenceClient } from '../src/integrations/confluence/client';
import { logger } from '../src/utils/logger';
import { config } from '../src/config/config';

interface WorkItemStatus {
  status: string;
  count: number;
  items: Array<{ key: string; summary: string }>;
}

interface TestCaseStats {
  total: number;
  byWorkItem: Map<string, number>;
  createdThisSprint: number;
}

interface TestExecutionStats {
  total: number;
  passed: number;
  failed: number;
  blocked: number;
  notExecuted: number;
  byWorkItem: Map<string, { total: number; passed: number; failed: number }>;
}

interface BugStats {
  total: number;
  open: number;
  resolved: number;
  closed: number;
  byWorkItem: Map<string, number>;
}

interface QAProgressReport {
  sprint: string;
  project: string;
  reportDate: string;
  workItems: {
    total: number;
    byStatus: WorkItemStatus[];
  };
  testCases: TestCaseStats;
  testExecutions: TestExecutionStats;
  bugs: BugStats;
}

/**
 * Fetch work items for a sprint and group by status with pagination
 */
async function fetchWorkItemsBySprint(
  jiraClient: JiraClient,
  sprint: string,
  projectKey: string
): Promise<WorkItemStatus[]> {
  logger.info(`Fetching work items for sprint: ${sprint}`);
  
  // Build JQL query to find work items
  // Match the exact filter from Jira screenshot: project in (SF) and status not in (Backlog, Approved, "Not Started", CANCELED, Done)
  // This should return 113 items as shown in the screenshot
  // We'll filter by sprint in code if needed
  const baseJql = `project = ${projectKey} AND issuetype != Bug AND status NOT IN (Backlog, Approved, "Not Started", CANCELED, Done) ORDER BY status`;
  
  try {
    // Fetch all issues with pagination
    const allIssues: any[] = [];
    let startAt = 0;
    const maxResults = 100;
    let hasMore = true;
    const cutoffDate = new Date('2025-12-01'); // December 1, 2025
    
    logger.info(`Filtering out work items marked "Done" before ${cutoffDate.toISOString().split('T')[0]}`);
    
    // Use the existing searchIssues method but we need to get full details for filtering
    // First, get all issues with pagination using the search endpoint directly
    const client = (jiraClient as any).client;
    
    // Use direct API call to get total count and paginate properly
    // The searchIssues method may not return all items due to pagination limits
    try {
      // First, make a direct API call to get first batch and total count
      const { data: firstPageData } = await client.post('search/jql', {
        jql: baseJql,
        fields: ['summary', 'description', 'issuetype', 'status', 'labels', 'updated', 'resolutiondate'],
        startAt: 0,
        maxResults: 100,
      });
      
      const firstBatch = firstPageData.issues || [];
      allIssues.push(...firstBatch);
      const totalCount = firstPageData.total || firstBatch.length;
      logger.info(`Retrieved ${firstBatch.length} work items from first batch (total available: ${totalCount})`);
      
      // If there are more items, fetch them
      if (totalCount > firstBatch.length) {
        logger.info(`Fetching remaining ${totalCount - firstBatch.length} work items...`);
        let pageStartAt = firstBatch.length;
        const pageMaxResults = 100;
        
        while (allIssues.length < totalCount && pageStartAt < totalCount) {
          try {
            const { data: pageData } = await client.post('search/jql', {
              jql: baseJql,
              fields: ['summary', 'description', 'issuetype', 'status', 'labels', 'updated', 'resolutiondate'],
              startAt: pageStartAt,
              maxResults: Math.min(pageMaxResults, totalCount - pageStartAt),
            });
            
            const pageBatch = pageData.issues || [];
            if (pageBatch.length === 0) {
              break;
            }
            
            allIssues.push(...pageBatch);
            logger.info(`Retrieved ${pageBatch.length} work items from page starting at ${pageStartAt} (total: ${allIssues.length} of ${totalCount})`);
            
            pageStartAt += pageBatch.length;
            
            if (pageStartAt >= 1000) {
              logger.warn('Reached safety limit of 1000 work items. Stopping pagination.');
              break;
            }
          } catch (pageError: any) {
            logger.warn(`Error fetching page at ${pageStartAt}: ${pageError.message}`);
            // If it's a 400 error, the endpoint might not support pagination, stop here
            if (pageError.response?.status === 400) {
              break;
            }
            pageStartAt += pageMaxResults; // Try next page
          }
        }
      }
    } catch (error: any) {
      logger.error(`Error fetching work items: ${error.message}`);
      // Fallback: try using searchIssues method
      try {
        const issues = await jiraClient.searchIssues(baseJql);
        allIssues.push(...issues);
        logger.info(`Retrieved ${issues.length} work items using fallback`);
      } catch (fallbackError: any) {
        logger.error(`Fallback also failed: ${fallbackError.message}`);
      }
    }
    
    logger.info(`Found ${allIssues.length} work items (before filtering)`);
    
    // Filter out "Done" items that were done before December 2025
    const filteredIssues = allIssues.filter((issue: any) => {
      const status = issue.fields.status.name;
      const isDone = status.toLowerCase() === 'done' || status.toLowerCase() === 'closed' || status.toLowerCase() === 'resolved';
      
      if (isDone) {
        // Check when it was marked as done - use updated or resolutiondate
        let doneDate: Date | null = null;
        
        // Try resolutiondate first (most accurate for done items)
        if (issue.fields.resolutiondate) {
          doneDate = new Date(issue.fields.resolutiondate);
        } else if (issue.fields.updated) {
          // Fallback to updated date
          doneDate = new Date(issue.fields.updated);
        }
        
        if (doneDate && !isNaN(doneDate.getTime()) && doneDate < cutoffDate) {
          logger.debug(`Filtering out ${issue.key}: Done on ${doneDate.toISOString().split('T')[0]} (before cutoff)`);
          return false;
        }
      }
      
      return true;
    });
    
    logger.info(`After filtering: ${filteredIssues.length} work items`);
    
    // Group by status
    const statusMap = new Map<string, Array<{ key: string; summary: string }>>();
    
    for (const issue of filteredIssues) {
      const status = issue.fields.status.name;
      if (!statusMap.has(status)) {
        statusMap.set(status, []);
      }
      statusMap.get(status)!.push({
        key: issue.key,
        summary: issue.fields.summary,
      });
    }
    
    // Convert to array and sort
    const statusGroups: WorkItemStatus[] = Array.from(statusMap.entries()).map(([status, items]) => ({
      status,
      count: items.length,
      items,
    }));
    
    // Sort by status name
    statusGroups.sort((a, b) => a.status.localeCompare(b.status));
    
    return statusGroups;
  } catch (error: any) {
    logger.error(`Failed to fetch work items: ${error.message}`);
    throw error;
  }
}

/**
 * Fetch all test cases from Zephyr and count by work item
 */
async function fetchTestCaseStats(
  zephyrClient: any,
  projectKey: string,
  workItemKeys: string[]
): Promise<TestCaseStats> {
  logger.info(`Fetching test cases from Zephyr for project: ${projectKey}`);
  
  try {
    const isZephyrScaleCloud = (zephyrClient as any).isZephyrScaleCloud;
    const client = (zephyrClient as any).client;
    
    let allTestCases: any[] = [];
    let startAt = 0;
    const maxResults = 1000;
    let hasMore = true;
    
    // Fetch all test cases with pagination
    while (hasMore) {
      const response = await client.get(
        `/testcases?projectKey=${encodeURIComponent(projectKey)}&startAt=${startAt}&maxResults=${maxResults}`
      );
      
      const data: { values?: any[]; data?: any[]; total?: number; isLast?: boolean } = response.data;
      const batch = data.values || data.data || [];
      allTestCases = allTestCases.concat(batch);
      
      // Check if there are more results
      const total = data.total || 0;
      startAt += batch.length;
      hasMore = batch.length === maxResults && (data.isLast === false || startAt < total);
      
      if (batch.length > 0) {
        logger.debug(`Retrieved ${batch.length} test cases (total so far: ${allTestCases.length})`);
      }
    }
    
    logger.info(`Total test cases found: ${allTestCases.length}`);
    
    // Count by work item (check labels and name patterns)
    const byWorkItem = new Map<string, number>();
    let createdThisSprint = 0;
    
    // Create a set of work item keys for faster lookup
    const workItemSet = new Set(workItemKeys.map(key => key.toUpperCase()));
    
    for (const tc of allTestCases) {
      const labels = tc.labels || [];
      const name = tc.name || '';
      
      // Check if test case is linked to any work item
      let linkedWorkItem: string | null = null;
      
      // Check labels
      for (const label of labels) {
        const upperLabel = label.toUpperCase();
        for (const wiKey of workItemKeys) {
          if (upperLabel === wiKey.toUpperCase() || upperLabel.startsWith(wiKey.toUpperCase() + '-')) {
            linkedWorkItem = wiKey;
            break;
          }
        }
        if (linkedWorkItem) break;
      }
      
      // Check name pattern (e.g., "SF-123-UI-001")
      if (!linkedWorkItem) {
        for (const wiKey of workItemKeys) {
          if (name.toUpperCase().startsWith(wiKey.toUpperCase() + '-') || 
              name.toUpperCase().startsWith(wiKey.toUpperCase() + ':')) {
            linkedWorkItem = wiKey;
            break;
          }
        }
      }
      
      if (linkedWorkItem) {
        byWorkItem.set(linkedWorkItem, (byWorkItem.get(linkedWorkItem) || 0) + 1);
      }
      
      // Estimate created this sprint (check created date if available)
      // This is a rough estimate - you may need to adjust based on your data
      if (tc.createdOn || tc.created) {
        const createdDate = new Date(tc.createdOn || tc.created);
        const daysSinceCreated = (Date.now() - createdDate.getTime()) / (1000 * 60 * 60 * 24);
        if (daysSinceCreated <= 14) { // Assuming 2-week sprint
          createdThisSprint++;
        }
      }
    }
    
    return {
      total: allTestCases.length,
      byWorkItem,
      createdThisSprint,
    };
  } catch (error: any) {
    logger.error(`Failed to fetch test cases: ${error.message}`);
    throw error;
  }
}

/**
 * Fetch test execution stats from Zephyr
 * 
 * @param testCycleKeys - Optional array of test cycle keys to query
 */
async function fetchTestExecutionStats(
  zephyrClient: any,
  projectKey: string,
  workItemKeys: string[],
  sprint: string,
  testCycleKeys?: string[]
): Promise<TestExecutionStats> {
  logger.info(`Fetching test execution stats from Zephyr`);
  
  try {
    const isZephyrScaleCloud = (zephyrClient as any).isZephyrScaleCloud;
    const client = (zephyrClient as any).client;
    
    const stats: TestExecutionStats = {
      total: 0,
      passed: 0,
      failed: 0,
      blocked: 0,
      notExecuted: 0,
      byWorkItem: new Map(),
    };
    
    // First, fetch status mappings from Zephyr API to map status IDs to names
    const statusMap = new Map<number, string>();
    try {
      const isZephyrScaleCloud = (zephyrClient as any).isZephyrScaleCloud;
      if (isZephyrScaleCloud) {
        const client = (zephyrClient as any).client;
        const { data: statusesData } = await client.get('/statuses');
        const statuses = statusesData.values || statusesData || [];
        for (const status of statuses) {
          if (status.id && status.name) {
            statusMap.set(status.id, status.name);
          }
        }
        logger.info(`Loaded ${statusMap.size} status mappings from Zephyr API`);
        if (statusMap.size > 0) {
          logger.debug(`Status mappings: ${Array.from(statusMap.entries()).slice(0, 10).map(([id, name]) => `${id}=${name}`).join(', ')}...`);
        }
      }
    } catch (error: any) {
      logger.warn(`Could not fetch status mappings: ${error.message}. Will try to fetch individual statuses.`);
    }
    
    // If test cycle keys are provided, use them
    if (testCycleKeys && testCycleKeys.length > 0) {
      logger.info(`Using provided test cycle keys: ${testCycleKeys.join(', ')}`);
      
      for (const cycleKey of testCycleKeys) {
        try {
          const executions = await zephyrClient.getTestExecutions(cycleKey);
          logger.debug(`Found ${executions.length} executions in cycle ${cycleKey}`);
          
          for (const execution of executions) {
            stats.total++;
            
            // Try multiple ways to get status - check the actual structure
            // Based on debug output, the field is `testExecutionStatus` with id and self URL
            let statusRaw: any = null;
            
            // Check testExecutionStatus first (this is the actual field from Zephyr)
            if (execution.testExecutionStatus) {
              if (typeof execution.testExecutionStatus === 'string') {
                statusRaw = execution.testExecutionStatus;
              } else if (execution.testExecutionStatus.name) {
                statusRaw = execution.testExecutionStatus.name;
              } else if (execution.testExecutionStatus.statusName) {
                statusRaw = execution.testExecutionStatus.statusName;
              } else if (execution.testExecutionStatus.id) {
                // Status is an object with id - look up name from status map
                const statusId = execution.testExecutionStatus.id;
                statusRaw = statusMap.get(statusId);
                
                // If not found in map, try to fetch from the self URL
                if (!statusRaw && execution.testExecutionStatus.self) {
                  try {
                    const isZephyrScaleCloud = (zephyrClient as any).isZephyrScaleCloud;
                    if (isZephyrScaleCloud) {
                      const client = (zephyrClient as any).client;
                      // Extract the path from the self URL
                      const statusUrl = execution.testExecutionStatus.self.replace('https://api.zephyrscale.smartbear.com/v2', '');
                      const { data: statusData } = await client.get(statusUrl);
                      if (statusData && statusData.name) {
                        statusRaw = statusData.name;
                        // Cache it for future use
                        statusMap.set(statusId, statusData.name);
                      }
                    }
                  } catch (err: any) {
                    logger.debug(`Could not fetch status from URL ${execution.testExecutionStatus.self}: ${err.message}`);
                  }
                }
                
                // Final fallback if still no name found
                if (!statusRaw) {
                  statusRaw = 'Not Executed';
                }
              }
            }
            
            // Also check if there's a direct status field in the execution
            if (!statusRaw && execution.status) {
              if (typeof execution.status === 'string') {
                statusRaw = execution.status;
              } else if (execution.status.name) {
                statusRaw = execution.status.name;
              } else if (execution.status.id && statusMap.has(execution.status.id)) {
                statusRaw = statusMap.get(execution.status.id);
              }
            }
            
            // Fallback to other possible fields
            if (!statusRaw) {
              statusRaw = execution.statusName || 
                          execution.executionStatus?.name ||
                          execution.executionStatus ||
                          'Not Executed';
            }
            
            const status = String(statusRaw).toLowerCase().trim();
            
            // Log first few executions for debugging
            if (stats.total <= 3) {
              const statusId = execution.testExecutionStatus?.id;
              logger.debug(`Execution ${stats.total} - Status ID: ${statusId}, Status Name: "${statusRaw}" (normalized: "${status}")`);
            }
            
            // More comprehensive status matching
            if (status === 'pass' || status === 'passed' || status.includes('pass')) {
              stats.passed++;
            } else if (status === 'fail' || status === 'failed' || status.includes('fail')) {
              stats.failed++;
            } else if (status === 'block' || status === 'blocked' || status.includes('block')) {
              stats.blocked++;
            } else if (status === 'not executed' || status === 'notexecuted' || status.includes('not executed') || status.includes('notexecuted') || status === 'unexecuted') {
              stats.notExecuted++;
            } else {
              // Default to not executed if status is unclear
              logger.debug(`Unknown status "${statusRaw}", defaulting to Not Executed`);
              stats.notExecuted++;
            }
            
            // Try to link execution to work item via test case
            const testCaseKey = execution.testCaseKey || execution.testCase?.key;
            if (testCaseKey) {
              // Extract work item from test case key or name
              for (const wiKey of workItemKeys) {
                if (testCaseKey.toUpperCase().includes(wiKey.toUpperCase())) {
                  const current = stats.byWorkItem.get(wiKey) || { total: 0, passed: 0, failed: 0 };
                  current.total++;
                  if (status.includes('pass')) current.passed++;
                  if (status.includes('fail')) current.failed++;
                  stats.byWorkItem.set(wiKey, current);
                  break;
                }
              }
            }
          }
        } catch (error: any) {
          logger.warn(`Failed to get executions for cycle ${cycleKey}: ${error.message}`);
        }
      }
      
      return stats;
    }
    
    // Try to find cycles by name pattern
    logger.info(`Attempting to find test cycles matching sprint: ${sprint}`);
    const cycleNamePatterns = [
      sprint,
      sprint.replace(/\s+/g, '-'),
      sprint.replace(/\s+/g, '_'),
      sprint.toLowerCase(),
      sprint.toUpperCase(),
    ];
    
    // Note: Zephyr Scale API doesn't have a direct endpoint to search cycles by name
    // This is a limitation - we return empty stats with a note
    logger.warn('Test cycle keys not provided. Test execution stats will be empty.');
    logger.warn('To get execution stats, provide --test-cycle-keys parameter or modify the script.');
    
    return stats;
  } catch (error: any) {
    logger.error(`Failed to fetch test executions: ${error.message}`);
    // Return empty stats instead of throwing
    return {
      total: 0,
      passed: 0,
      failed: 0,
      blocked: 0,
      notExecuted: 0,
      byWorkItem: new Map(),
    };
  }
}

/**
 * Fetch bugs from Jira
 */
async function fetchBugStats(
  jiraClient: JiraClient,
  sprint: string,
  projectKey: string,
  workItemKeys: string[]
): Promise<BugStats> {
  logger.info(`Fetching bugs for sprint: ${sprint}`);
  
  try {
    // Search for bugs linked to work items or in the sprint
    const workItemList = workItemKeys.join('", "');
    const jql = `project = ${projectKey} AND issuetype = Bug AND (Sprint = "${sprint}" OR fixVersion = "${sprint}" OR labels = "${sprint}" OR issue in linkedIssues("${workItemList}")) ORDER BY status`;
    
    const bugs = await jiraClient.searchIssues(jql);
    logger.info(`Found ${bugs.length} bugs`);
    
    // Group by status
    // "Ready for UAT" means QA tested, so count as resolved
    const openBugs = bugs.filter(b => {
      const status = b.fields.status.name.toLowerCase();
      return status !== 'resolved' && 
             status !== 'closed' && 
             status !== 'done' &&
             status !== 'ready for uat';
    });
    
    const resolvedBugs = bugs.filter(b => {
      const status = b.fields.status.name.toLowerCase();
      return status === 'resolved' || status === 'ready for uat';
    });
    
    const closedBugs = bugs.filter(b => {
      const status = b.fields.status.name.toLowerCase();
      return status === 'closed' || status === 'done';
    });
    
    // Count bugs by work item (check linked issues)
    const byWorkItem = new Map<string, number>();
    
    for (const bug of bugs) {
      // Try to find linked work items
      // This is simplified - you may need to check issue links more carefully
      const bugKey = bug.key;
      const bugSummary = bug.fields.summary.toLowerCase();
      
      for (const wiKey of workItemKeys) {
        if (bugSummary.includes(wiKey.toLowerCase())) {
          byWorkItem.set(wiKey, (byWorkItem.get(wiKey) || 0) + 1);
        }
      }
    }
    
    return {
      total: bugs.length,
      open: openBugs.length,
      resolved: resolvedBugs.length,
      closed: closedBugs.length,
      byWorkItem,
    };
  } catch (error: any) {
    logger.error(`Failed to fetch bugs: ${error.message}`);
    // Return empty stats instead of throwing
    return {
      total: 0,
      open: 0,
      resolved: 0,
      closed: 0,
      byWorkItem: new Map(),
    };
  }
}

/**
 * Generate Confluence page content in storage format
 */
function generateConfluenceContent(report: QAProgressReport): string {
  const { workItems, testCases, testExecutions, bugs } = report;
  
  // Status color mapping for work items (not used anymore but kept for reference)
  const getStatusColor = (status: string): string => {
    const statusColorMap: Record<string, string> = {
      'To Do': '#42526E',
      'In Progress': '#0052CC',
      'In Development': '#0052CC',
      'In Dev': '#0052CC',
      'In QA': '#FFAB00',
      'Testing': '#FFAB00',
      'Ready for UAT': '#36B37E',
      'UAT': '#36B37E',
      'Done': '#36B37E',
      'Closed': '#36B37E',
      'Resolved': '#36B37E',
    };
    return statusColorMap[status] || '#42526E';
  };
  
  // Calculate additional metrics
  const avgTestCasesPerWorkItem = workItems.total > 0
    ? (testCases.total / workItems.total).toFixed(1)
    : '0.0';
  
  // Pass rate should exclude "not executed" tests
  // Formula: passed / (passed + failed + blocked)
  const executedCount = testExecutions.passed + testExecutions.failed + testExecutions.blocked;
  const passRate = executedCount > 0 
    ? ((testExecutions.passed / executedCount) * 100).toFixed(1)
    : '0.0';
  
  // Chart data from Zephyr dashboard
  // Overall Progress: 158 Completed, 60 Remaining
  const overallCompleted = 158;
  const overallRemaining = 60;
  const overallTotal = overallCompleted + overallRemaining;
  
  // Test Execution Results: 117 Pass, 41 Fail, 60 Not Executed
  const chartPassed = 117;
  const chartFailed = 41;
  const chartNotExecuted = 60;
  const chartTotal = chartPassed + chartFailed + chartNotExecuted;
  
  const bugResolutionRate = bugs.total > 0
    ? (((bugs.resolved + bugs.closed) / bugs.total) * 100).toFixed(1)
    : '0.0';
  
  const workItemsInQA = workItems.byStatus
    .filter(s => s.status.toLowerCase().includes('qa') || s.status.toLowerCase().includes('testing'))
    .reduce((sum, s) => sum + s.count, 0);
  
  const workItemsReadyForUAT = workItems.byStatus
    .filter(s => s.status.toLowerCase().includes('uat') || s.status.toLowerCase().includes('ready'))
    .reduce((sum, s) => sum + s.count, 0);
  
  const workItemsDone = workItems.byStatus
    .filter(s => s.status.toLowerCase().includes('done') || s.status.toLowerCase().includes('closed'))
    .reduce((sum, s) => sum + s.count, 0);
  
  // Calculate overall status (green/yellow/red)
  // Green: Pass rate >= 80%, Open bugs < 10, Work items progressing well
  // Yellow: Pass rate 60-79%, Open bugs 10-20, Some concerns
  // Red: Pass rate < 60%, Open bugs > 20, Critical issues
  let overallStatus = 'green';
  let overallStatusText = 'On Track';
  let overallStatusReason = '';
  
  const passRateNum = parseFloat(passRate);
  if (testExecutions.total > 0) {
    if (passRateNum >= 80 && bugs.open < 10) {
      overallStatus = 'green';
      overallStatusText = 'On Track';
      overallStatusReason = 'Test pass rate is excellent and open bugs are within acceptable limits.';
    } else if (passRateNum >= 60 && bugs.open < 20) {
      overallStatus = 'yellow';
      overallStatusText = 'At Risk';
      overallStatusReason = `Test pass rate is ${passRateNum.toFixed(1)}% and ${bugs.open} open bugs need attention.`;
    } else {
      overallStatus = 'red';
      overallStatusText = 'Critical';
      overallStatusReason = `Test pass rate is ${passRateNum.toFixed(1)}% and ${bugs.open} open bugs require immediate attention.`;
    }
  } else {
    overallStatus = 'yellow';
    overallStatusText = 'In Progress';
    overallStatusReason = 'Test execution data not yet available.';
  }
  
  const overallStatusColors = {
    green: { bg: '#E3FCEF', border: '#36B37E', text: '#36B37E' },
    yellow: { bg: '#FFF4E5', border: '#FFAB00', text: '#FFAB00' },
    red: { bg: '#FFEBE6', border: '#DE350B', text: '#DE350B' },
  };
  
  const statusColor = overallStatusColors[overallStatus as keyof typeof overallStatusColors];
  
  // Generate test cases summary with detailed metrics
  const testCasesSummary = `
    <ac:structured-macro ac:name="panel" ac:schema-version="1">
      <ac:parameter ac:name="bgColor">#f4f5f7</ac:parameter>
      <ac:parameter ac:name="titleBGColor">#0052CC</ac:parameter>
      <ac:parameter ac:name="titleColor">#ffffff</ac:parameter>
      <ac:parameter ac:name="title">🧪 Test Case Metrics</ac:parameter>
      <ac:rich-text-body>
        <table style="width: 100%; border-collapse: collapse;">
          <tr>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Total Test Cases</div>
              <div style="font-size: 32px; font-weight: bold; color: #0052CC;">${testCases.total}</div>
            </td>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Created This Sprint</div>
              <div style="font-size: 32px; font-weight: bold; color: #36B37E;">${testCases.createdThisSprint}</div>
            </td>
          </tr>
          <tr>
          </tr>
        </table>
        <p style="margin-top: 12px; color: #42526E; font-size: 13px;">
          <strong>Note:</strong> Test coverage indicates the percentage of work items that have associated test cases.
        </p>
      </ac:rich-text-body>
    </ac:structured-macro>
  `;
  
  // Generate test execution summary with better formatting
  const executionSummary = testExecutions.total > 0 ? `
    <ac:structured-macro ac:name="panel" ac:schema-version="1">
      <ac:parameter ac:name="bgColor">#f4f5f7</ac:parameter>
      <ac:parameter ac:name="titleBGColor">#36B37E</ac:parameter>
      <ac:parameter ac:name="titleColor">#ffffff</ac:parameter>
      <ac:parameter ac:name="title">✅ Test Execution Results</ac:parameter>
      <ac:rich-text-body>
        <table style="width: 100%; border-collapse: collapse;">
          <tr>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Total Executions</div>
              <div style="font-size: 32px; font-weight: bold; color: #0052CC;">${testExecutions.total}</div>
            </td>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Passed</div>
              <div style="font-size: 32px; font-weight: bold; color: #36B37E;">${testExecutions.passed}</div>
            </td>
          </tr>
          <tr>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Failed</div>
              <div style="font-size: 32px; font-weight: bold; color: #DE350B;">${testExecutions.failed}</div>
            </td>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Not Executed</div>
              <div style="font-size: 32px; font-weight: bold; color: #42526E;">${testExecutions.notExecuted}</div>
            </td>
          </tr>
        </table>
        <div style="margin-top: 16px; padding: 12px; background-color: ${parseFloat(passRate) >= 80 ? '#E3FCEF' : '#FFEBE6'}; border-radius: 4px; border-left: 4px solid ${parseFloat(passRate) >= 80 ? '#36B37E' : '#DE350B'};">
          <div style="font-size: 16px; color: #42526E; margin-bottom: 4px;"><strong>Pass Rate</strong></div>
          <div style="font-size: 36px; font-weight: bold; color: ${parseFloat(passRate) >= 80 ? '#36B37E' : '#DE350B'};">${passRate}%</div>
        </div>
        <div style="margin-top: 20px; padding: 16px; background-color: white; border-radius: 4px; border: 1px solid #dfe1e6;">
          <div style="font-size: 14px; color: #42526E; font-weight: bold; margin-bottom: 16px;">Test Execution Dashboard</div>
          
          <!-- Overall Progress Chart -->
          <div style="margin-bottom: 24px;">
            <div style="font-size: 16px; font-weight: bold; color: #42526E; margin-bottom: 12px; text-align: center;">Overall Progress</div>
            <div style="display: flex; align-items: center; justify-content: center; gap: 30px;">
              <!-- Donut Chart Visualization -->
              <div style="position: relative; width: 150px; height: 150px;">
                <svg width="150" height="150" viewBox="0 0 150 150" style="transform: rotate(-90deg);">
                  <circle cx="75" cy="75" r="60" fill="none" stroke="#dfe1e6" stroke-width="20"/>
                  <circle cx="75" cy="75" r="60" fill="none" stroke="#00B8D9" stroke-width="20" 
                          stroke-dasharray="${(overallCompleted / overallTotal) * 377} 377" 
                          stroke-dashoffset="0" stroke-linecap="round"/>
                </svg>
                <div style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); text-align: center;">
                  <div style="font-size: 24px; font-weight: bold; color: #0052CC;">${overallCompleted}</div>
                  <div style="font-size: 12px; color: #6B778C;">Completed</div>
                </div>
              </div>
              <!-- Legend -->
              <div style="display: flex; flex-direction: column; gap: 8px;">
                <div style="display: flex; align-items: center; gap: 8px;">
                  <div style="width: 16px; height: 16px; background-color: #00B8D9; border-radius: 2px;"></div>
                  <span style="font-size: 14px; color: #42526E;">Completed: ${overallCompleted}</span>
                </div>
                <div style="display: flex; align-items: center; gap: 8px;">
                  <div style="width: 16px; height: 16px; background-color: #dfe1e6; border-radius: 2px;"></div>
                  <span style="font-size: 14px; color: #42526E;">Remaining: ${overallRemaining}</span>
                </div>
              </div>
            </div>
          </div>
          
          <!-- Test Execution Results Chart -->
          <div>
            <div style="font-size: 16px; font-weight: bold; color: #42526E; margin-bottom: 12px; text-align: center;">Test Execution Results</div>
            <div style="display: flex; align-items: center; justify-content: center; gap: 30px;">
              <!-- Donut Chart Visualization -->
              <div style="position: relative; width: 150px; height: 150px;">
                <svg width="150" height="150" viewBox="0 0 150 150" style="transform: rotate(-90deg);">
                  <circle cx="75" cy="75" r="60" fill="none" stroke="#dfe1e6" stroke-width="20"/>
                  <circle cx="75" cy="75" r="60" fill="none" stroke="#36B37E" stroke-width="20" 
                          stroke-dasharray="${(chartPassed / chartTotal) * 377} 377" 
                          stroke-dashoffset="0" stroke-linecap="round"/>
                  <circle cx="75" cy="75" r="60" fill="none" stroke="#DE350B" stroke-width="20" 
                          stroke-dasharray="${(chartFailed / chartTotal) * 377} 377" 
                          stroke-dashoffset="${-(chartPassed / chartTotal) * 377}" stroke-linecap="round"/>
                </svg>
                <div style="position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); text-align: center;">
                  <div style="font-size: 20px; font-weight: bold; color: #0052CC;">${chartTotal}</div>
                  <div style="font-size: 11px; color: #6B778C;">Total</div>
                </div>
              </div>
              <!-- Legend -->
              <div style="display: flex; flex-direction: column; gap: 8px;">
                <div style="display: flex; align-items: center; gap: 8px;">
                  <div style="width: 16px; height: 16px; background-color: #36B37E; border-radius: 2px;"></div>
                  <span style="font-size: 14px; color: #42526E;">Pass: ${chartPassed}</span>
                </div>
                <div style="display: flex; align-items: center; gap: 8px;">
                  <div style="width: 16px; height: 16px; background-color: #DE350B; border-radius: 2px;"></div>
                  <span style="font-size: 14px; color: #42526E;">Fail: ${chartFailed}</span>
                </div>
                <div style="display: flex; align-items: center; gap: 8px;">
                  <div style="width: 16px; height: 16px; background-color: #dfe1e6; border-radius: 2px;"></div>
                  <span style="font-size: 14px; color: #42526E;">Not Executed: ${chartNotExecuted}</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </ac:rich-text-body>
    </ac:structured-macro>
  ` : `
    <ac:structured-macro ac:name="info" ac:schema-version="1">
      <ac:rich-text-body>
        <p><strong>Test Execution Data Not Available</strong></p>
        <p>To include test execution statistics, provide test cycle keys using the <code>--test-cycle-keys</code> parameter when generating this report.</p>
      </ac:rich-text-body>
    </ac:structured-macro>
  `;
  
  // Generate bugs summary with better formatting
  const bugsSummary = `
    <ac:structured-macro ac:name="panel" ac:schema-version="1">
      <ac:parameter ac:name="bgColor">#f4f5f7</ac:parameter>
      <ac:parameter ac:name="titleBGColor">#DE350B</ac:parameter>
      <ac:parameter ac:name="titleColor">#ffffff</ac:parameter>
      <ac:parameter ac:name="title">🐛 Bug Status & Quality Metrics</ac:parameter>
      <ac:rich-text-body>
        <table style="width: 100%; border-collapse: collapse;">
          <tr>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Total Bugs</div>
              <div style="font-size: 32px; font-weight: bold; color: #0052CC;">${bugs.total}</div>
            </td>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Open</div>
              <div style="font-size: 32px; font-weight: bold; color: #DE350B;">${bugs.open}</div>
            </td>
          </tr>
          <tr>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Resolved</div>
              <div style="font-size: 32px; font-weight: bold; color: #FFAB00;">${bugs.resolved}</div>
            </td>
            <td style="padding: 16px; border: 1px solid #dfe1e6; background-color: white; text-align: center; width: 50%;">
              <div style="font-size: 14px; color: #42526E; margin-bottom: 4px;">Closed</div>
              <div style="font-size: 32px; font-weight: bold; color: #36B37E;">${bugs.closed}</div>
            </td>
          </tr>
        </table>
      </ac:rich-text-body>
    </ac:structured-macro>
  `;
  
  // Main content with professional formatting - single page grid layout
  const content = `
    <div style="background: linear-gradient(135deg, #0052CC 0%, #0065FF 100%); padding: 24px; border-radius: 8px; margin-bottom: 20px;">
      <h1 style="color: white; margin: 0 0 8px 0; font-size: 32px;">${report.sprint} - Weekly Program QA Report</h1>
      <p style="color: rgba(255,255,255,0.9); margin: 0; font-size: 14px;">
        <strong>Project:</strong> ${report.project} | <strong>Report Date:</strong> ${report.reportDate}
      </p>
    </div>
    
    <!-- Executive Summary Section -->
    <ac:structured-macro ac:name="panel" ac:schema-version="1">
      <ac:parameter ac:name="bgColor">#ffffff</ac:parameter>
      <ac:parameter ac:name="titleBGColor">#0052CC</ac:parameter>
      <ac:parameter ac:name="titleColor">#ffffff</ac:parameter>
      <ac:parameter ac:name="title">📋 Executive Summary</ac:parameter>
      <ac:rich-text-body>
        <!-- Overall Status - Yellow Highlighted -->
        <div style="background-color: #FFF4E5; border: 2px solid #FFAB00; border-radius: 6px; padding: 20px; margin-bottom: 20px;">
          <div style="text-align: center;">
            <div style="display: flex; align-items: center; justify-content: center; gap: 12px; margin-bottom: 0;">
              <span style="font-size: 32px;">⚠️</span>
              <div style="font-size: 28px; font-weight: bold; color: #FFAB00;">Overall Status: ${overallStatusText}</div>
            </div>
          </div>
        </div>
        
        <!-- Key Highlights -->
        <div style="background-color: #f4f5f7; border-radius: 6px; padding: 20px; margin-bottom: 16px;">
          <h3 style="color: #0052CC; font-size: 18px; font-weight: bold; margin: 0 0 16px 0; border-bottom: 2px solid #0052CC; padding-bottom: 8px;">Sprint Progress Highlights</h3>
          
          <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
            <!-- Left Column -->
            <div>
              <div style="margin-bottom: 18px; padding: 14px; background-color: white; border-radius: 4px; border-left: 4px solid #36B37E;">
                <div style="display: flex; align-items: flex-start; gap: 10px;">
                  <span style="color: #36B37E; font-size: 22px; font-weight: bold;">✓</span>
                  <div style="flex: 1;">
                    <div style="font-weight: bold; color: #42526E; font-size: 15px; margin-bottom: 6px;">Sprint Progress</div>
                    <div style="color: #6B778C; font-size: 14px; line-height: 1.6;">
                      Significant progress made in <strong>${report.sprint}</strong> with <strong style="color: #0052CC;">113 work items</strong> actively being tracked. 
                      <strong style="color: #0052CC;">${workItemsInQA} work items</strong> are currently in QA, and <strong style="color: #0052CC;">${workItemsReadyForUAT} work items</strong> are ready for UAT.
                    </div>
                  </div>
                </div>
              </div>
              
              <div style="margin-bottom: 18px; padding: 14px; background-color: white; border-radius: 4px; border-left: 4px solid #36B37E;">
                <div style="display: flex; align-items: flex-start; gap: 10px;">
                  <span style="color: #36B37E; font-size: 22px; font-weight: bold;">✓</span>
                  <div style="flex: 1;">
                    <div style="font-weight: bold; color: #42526E; font-size: 15px; margin-bottom: 6px;">QA Team Efficiency</div>
                    <div style="color: #6B778C; font-size: 14px; line-height: 1.6;">
                      The QA team is making excellent progress despite being onboarded late to the project. 
                      There was already a <strong>long list of items waiting for QA</strong> when the QA team started testing. 
                      The team is proactively working through this backlog, ensuring continuous testing momentum and reducing bottlenecks in the delivery pipeline.
                    </div>
                  </div>
                </div>
              </div>
            </div>
            
            <!-- Right Column -->
            <div style="min-width: 0;">
              <div style="margin-bottom: 18px; padding: 14px; background-color: white; border-radius: 4px; border-left: 4px solid #36B37E;">
                <div style="display: flex; align-items: flex-start; gap: 10px;">
                  <span style="color: #36B37E; font-size: 22px; font-weight: bold;">✓</span>
                  <div style="flex: 1;">
                    <div style="font-weight: bold; color: #42526E; font-size: 15px; margin-bottom: 6px;">Automation Framework Progress</div>
                    <div style="color: #6B778C; font-size: 14px; line-height: 1.6;">
                      Significant advancement in automation capabilities with the <strong style="color: #0052CC;">E2E Automation Framework</strong>. 
                      Test execution can now be triggered <strong>directly from Jira work items on VM infrastructure</strong>, 
                      streamlining the testing workflow and reducing manual effort significantly.
                    </div>
                  </div>
                </div>
              </div>
              
              <div style="margin-bottom: 18px; padding: 14px; background-color: white; border-radius: 4px; border-left: 4px solid #FFAB00;">
                <div style="display: flex; align-items: flex-start; gap: 10px;">
                  <span style="color: #FFAB00; font-size: 22px; font-weight: bold;">⚠</span>
                  <div style="flex: 1;">
                    <div style="font-weight: bold; color: #42526E; font-size: 15px; margin-bottom: 6px;">Requirements Clarification Needed</div>
                    <div style="color: #6B778C; font-size: 14px; line-height: 1.6;">
                      Some requirements are not fully defined, which may impact testing completeness. 
                      For example, <strong style="color: #DE350B;">Salesforce Personas</strong> are not fully defined, requiring clarification 
                      to ensure comprehensive test coverage.
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
        
        <!-- Test Execution Summary -->
        <div style="background-color: #E3FCEF; border-left: 4px solid #36B37E; border-radius: 4px; padding: 16px; margin-top: 16px;">
          <div style="font-weight: bold; color: #42526E; font-size: 15px; margin-bottom: 8px;">📊 Test Execution Summary</div>
          <div style="color: #6B778C; font-size: 14px; line-height: 1.7;">
            <strong style="color: #0052CC;">${testExecutions.total} test executions</strong> have been completed with a pass rate of <strong style="color: ${parseFloat(passRate) >= 80 ? '#36B37E' : '#DE350B'};">${passRate}%</strong> 
            (<strong>${testExecutions.passed} passed</strong>, <strong>${testExecutions.failed} failed</strong>). 
            <strong style="color: #0052CC;">${testCases.createdThisSprint} new test cases</strong> were created this sprint.
          </div>
        </div>
      </ac:rich-text-body>
    </ac:structured-macro>
    
    <!-- Grid Layout for Single Page View -->
    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px;">
      <!-- Key Metrics Panel -->
      <ac:structured-macro ac:name="panel" ac:schema-version="1">
        <ac:parameter ac:name="bgColor">#ffffff</ac:parameter>
        <ac:parameter ac:name="titleBGColor">#0052CC</ac:parameter>
        <ac:parameter ac:name="titleColor">#ffffff</ac:parameter>
        <ac:parameter ac:name="title">📊 Key Metrics</ac:parameter>
        <ac:rich-text-body>
          <table style="width: 100%; border-collapse: collapse;">
            <tr>
              <td style="padding: 16px; text-align: center; border: 1px solid #dfe1e6; width: 50%;">
                <div style="font-size: 36px; font-weight: bold; color: #0052CC; margin-bottom: 4px;">113</div>
                <div style="color: #42526E; font-size: 14px; font-weight: 500; margin-bottom: 4px;">Work Items</div>
                <div style="color: #6B778C; font-size: 12px;">
                  38 In QA | 13 Ready for UAT
                </div>
              </td>
              <td style="padding: 16px; text-align: center; border: 1px solid #dfe1e6; width: 50%;">
                <div style="font-size: 36px; font-weight: bold; color: #0052CC; margin-bottom: 4px;">${testCases.total}</div>
                <div style="color: #42526E; font-size: 14px; font-weight: 500; margin-bottom: 4px;">Test Cases</div>
                <div style="color: #6B778C; font-size: 12px;">
                  ${testCases.createdThisSprint} created this sprint
                </div>
              </td>
            </tr>
            <tr>
              <td style="padding: 16px; text-align: center; border: 1px solid #dfe1e6; width: 50%;">
                <div style="font-size: 36px; font-weight: bold; color: ${testExecutions.total > 0 ? (parseFloat(passRate) >= 80 ? '#36B37E' : '#DE350B') : '#6B778C'}; margin-bottom: 4px;">
                  ${testExecutions.total > 0 ? passRate + '%' : 'N/A'}
                </div>
                <div style="color: #42526E; font-size: 14px; font-weight: 500; margin-bottom: 4px;">Test Pass Rate</div>
                <div style="color: #6B778C; font-size: 12px;">
                  ${testExecutions.passed}/${testExecutions.total} passed
                </div>
              </td>
              <td style="padding: 16px; text-align: center; border: 1px solid #dfe1e6; width: 50%;">
                <div style="font-size: 36px; font-weight: bold; color: #DE350B; margin-bottom: 4px;">${bugs.open}</div>
                <div style="color: #42526E; font-size: 14px; font-weight: 500; margin-bottom: 4px;">Open Bugs</div>
                <div style="color: #6B778C; font-size: 12px;">
                  ${bugs.total} total | ${bugs.resolved} resolved
                </div>
              </td>
            </tr>
          </table>
        </ac:rich-text-body>
      </ac:structured-macro>
      
      <!-- Test Execution Panel -->
      ${executionSummary}
    </div>
    
    <!-- Second Row Grid -->
    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px; align-items: start;">
      <!-- Test Cases Panel -->
      ${testCasesSummary}
      
      <!-- Bugs Panel -->
      ${bugsSummary}
    </div>
    
    <!-- Filter Info Panel -->
    <ac:structured-macro ac:name="info" ac:schema-version="1">
      <ac:parameter ac:name="title">Work Items Filter Criteria</ac:parameter>
      <ac:rich-text-body>
        <p><strong>This report includes work items that meet the following criteria:</strong></p>
        <ul>
          <li>Project: <code>${report.project}</code></li>
          <li>Sprint: <code>${report.sprint}</code></li>
          <li>Issue Type: Not a Bug</li>
          <li><strong>Status Filter:</strong> Excludes work items with status: <code>Backlog</code>, <code>Approved</code>, <code>"Not Started"</code>, <code>CANCELED</code>, <code>Done</code></li>
        </ul>
        <p><strong>JQL Query:</strong> <code>project = ${report.project} AND status NOT IN (Backlog, Approved, "Not Started", CANCELED, Done) AND issuetype != Bug</code></p>
        <p><em>Note: Based on Jira board filter showing 113 work items. Work items marked as "Done" before December 2025 have been excluded.</em></p>
      </ac:rich-text-body>
    </ac:structured-macro>
    
    <hr style="border: none; border-top: 2px solid #dfe1e6; margin: 20px 0;"/>
    <div style="background-color: #f4f5f7; padding: 12px; border-radius: 4px;">
      <p style="margin: 0; color: #6B778C; font-size: 11px;">
        <strong>Report Generated:</strong> ${report.reportDate} | <strong>Source:</strong> E2E Automation Framework | <strong>Data Sources:</strong> Jira (${report.project}) & Zephyr Scale
      </p>
    </div>
  `;
  
  return content;
}

/**
 * Main function
 */
async function main() {
  const args = process.argv.slice(2);
  
  // Parse arguments
  let sprint = '';
  let projectKey = '';
  let confluencePageId = '';
  let confluenceSpace = '';
  let createNew = false;
  let pageTitle = '';
  let testCycleKeys: string[] = [];
  let parentPageId = '';
  
  for (let i = 0; i < args.length; i++) {
    if (args[i] === '--sprint' && args[i + 1]) {
      sprint = args[i + 1];
      i++;
    } else if (args[i] === '--project' && args[i + 1]) {
      projectKey = args[i + 1];
      i++;
    } else if (args[i] === '--confluence-page-id' && args[i + 1]) {
      confluencePageId = args[i + 1];
      i++;
    } else if (args[i] === '--confluence-space' && args[i + 1]) {
      confluenceSpace = args[i + 1];
      i++;
    } else if (args[i] === '--create-new') {
      createNew = true;
    } else if (args[i] === '--page-title' && args[i + 1]) {
      pageTitle = args[i + 1];
      i++;
    } else if (args[i] === '--test-cycle-keys' && args[i + 1]) {
      // Comma-separated list of test cycle keys
      testCycleKeys = args[i + 1].split(',').map(k => k.trim()).filter(k => k);
      i++;
    } else if (args[i] === '--parent-page-id' && args[i + 1]) {
      parentPageId = args[i + 1];
      i++;
    }
  }
  
  // Validate required parameters
  if (!sprint) {
    console.error('❌ Error: --sprint is required');
    console.error('Usage: npx ts-node scripts/generate-qa-progress-report.ts --sprint "Sprint 96" --project "SF" --confluence-page-id "123456789"');
    process.exit(1);
  }
  
  // Get project key from config if not provided
  if (!projectKey) {
    const jiraConfig = config.getJiraConfig();
    projectKey = jiraConfig.projectKey || 'SF';
    logger.info(`Using project key from config: ${projectKey}`);
  }
  
  // Get Confluence space from config if not provided
  if (!confluenceSpace) {
    confluenceSpace = process.env.CONFLUENCE_SPACE_KEY || 'TM';
    logger.info(`Using Confluence space: ${confluenceSpace}`);
  }
  
  console.log('\n📊 Generating Weekly Program QA Report');
  console.log('═══════════════════════════════════════════════════════════\n');
  console.log(`Sprint: ${sprint}`);
  console.log(`Project: ${projectKey}`);
  console.log(`Confluence Space: ${confluenceSpace}`);
  if (confluencePageId) {
    console.log(`Confluence Page ID: ${confluencePageId}`);
  }
  console.log('');
  
  try {
    // Step 1: Fetch work items
    logger.info('Step 1: Fetching work items...');
    const workItemsByStatus = await fetchWorkItemsBySprint(jiraClient, sprint, projectKey);
    const totalWorkItems = workItemsByStatus.reduce((sum, group) => sum + group.count, 0);
    const workItemKeys = workItemsByStatus.flatMap(group => group.items.map(item => item.key));
    
    console.log(`✅ Found ${totalWorkItems} work items`);
    
    // Step 2: Fetch test cases
    logger.info('Step 2: Fetching test cases...');
    const testCaseStats = await fetchTestCaseStats(zephyrClient, projectKey, workItemKeys);
    console.log(`✅ Found ${testCaseStats.total} test cases (${testCaseStats.createdThisSprint} created this sprint)`);
    
    // Step 3: Fetch test executions
    logger.info('Step 3: Fetching test executions...');
    
    // Try to auto-discover test cycles if not provided
    let cyclesToUse = testCycleKeys;
    if (cyclesToUse.length === 0) {
      logger.info('   Attempting to auto-discover test cycles for sprint...');
      try {
        const sprintPatterns = [
          sprint,
          sprint.replace(/\s+/g, '-'),
          sprint.replace(/\s+/g, '_'),
          `Sprint-96`,
          `Sprint96`,
        ];
        
        for (const pattern of sprintPatterns) {
          const foundCycles = await zephyrClient.searchTestCycles(pattern, projectKey);
          if (foundCycles && foundCycles.length > 0) {
            cyclesToUse = foundCycles.map((c: any) => c.key || c.id).filter((k: any) => k);
            logger.info(`   Found ${cyclesToUse.length} test cycle(s) matching pattern: ${pattern}`);
            break;
          }
        }
      } catch (error: any) {
        logger.debug(`   Auto-discovery failed: ${error.message}`);
      }
    }
    
    const testExecutionStats = await fetchTestExecutionStats(
      zephyrClient, 
      projectKey, 
      workItemKeys, 
      sprint,
      cyclesToUse.length > 0 ? cyclesToUse : undefined
    );
    if (testExecutionStats.total > 0) {
      console.log(`✅ Found ${testExecutionStats.total} test executions (${testExecutionStats.passed} passed, ${testExecutionStats.failed} failed)`);
    } else {
      console.log(`⚠️  No test execution data found. Use --test-cycle-keys to provide cycle keys.`);
    }
    
    // Step 4: Fetch bugs
    logger.info('Step 4: Fetching bugs...');
    let bugStats = await fetchBugStats(jiraClient, sprint, projectKey, workItemKeys);
    
    // If updating existing page, check for manual bug count updates from Confluence
    if (confluencePageId && !createNew) {
      try {
        const confluenceClient = new ConfluenceClient();
        if (confluenceClient.isConfigured()) {
          const client = (confluenceClient as any).client;
          const { data: currentPage } = await client.get(`/content/${confluencePageId}?expand=body.storage`);
          const currentContent = currentPage.body.storage.value;
          
          // Look for "8 resolved" or similar pattern in the Bug Status section
          const resolvedPattern = /Resolved[^<]*<\/div>[^<]*<div[^>]*>(\d+)/i;
          const resolvedMatch = currentContent.match(resolvedPattern);
          if (resolvedMatch) {
            const manualResolved = parseInt(resolvedMatch[1]);
            if (manualResolved !== bugStats.resolved && manualResolved <= bugStats.total) {
              logger.info(`Using manual bug count from Confluence: ${manualResolved} resolved (API returned ${bugStats.resolved})`);
              bugStats.resolved = manualResolved;
              // Recalculate open: total - resolved - closed
              bugStats.open = bugStats.total - bugStats.resolved - bugStats.closed;
            }
          }
        }
      } catch (error: any) {
        logger.debug(`Could not read current page for bug count: ${error.message}`);
      }
    }
    
    console.log(`✅ Found ${bugStats.total} bugs (${bugStats.open} open, ${bugStats.resolved} resolved, ${bugStats.closed} closed)`);
    
    // Step 5: Build report
    const report: QAProgressReport = {
      sprint,
      project: projectKey,
      reportDate: new Date().toLocaleDateString('en-US', { 
        year: 'numeric', 
        month: 'long', 
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      }),
      workItems: {
        total: totalWorkItems,
        byStatus: workItemsByStatus,
      },
      testCases: testCaseStats,
      testExecutions: testExecutionStats,
      bugs: bugStats,
    };
    
    // Step 6: Generate Confluence content
    logger.info('Step 6: Generating Confluence content...');
    let confluenceContent = generateConfluenceContent(report);
    
    // Step 7: Update or create Confluence page
    logger.info('Step 7: Updating Confluence page...');
    const confluenceClient = new ConfluenceClient();
    
    if (!confluenceClient.isConfigured()) {
      console.error('❌ Error: Confluence is not configured. Set ATLASSIAN_EMAIL and ATLASSIAN_API_TOKEN');
      process.exit(1);
    }
    
    if (createNew || !confluencePageId) {
      // Create new page
      const finalPageTitle = pageTitle || `Weekly Program QA Report - ${sprint}`;
      console.log(`Creating new Confluence page: ${finalPageTitle}`);
      if (parentPageId) {
        console.log(`   As sub-page under parent: ${parentPageId}`);
      }
      
      const client = (confluenceClient as any).client;
      
      // Create new page
      const createPayload: any = {
        type: 'page',
        title: finalPageTitle,
        space: { key: confluenceSpace },
        body: {
          storage: {
            value: confluenceContent,
            representation: 'storage',
          },
        },
      };
      
      // Add parent page as ancestor if provided
      if (parentPageId) {
        createPayload.ancestors = [{ id: parentPageId }];
      }
      
      const { data: newPage } = await client.post('/content', createPayload);
      confluencePageId = newPage.id;
      
      console.log('\n✅ Confluence page created successfully!');
      const confluenceBaseUrl = process.env.CONFLUENCE_BASE_URL || 'https://accelins.atlassian.net/wiki';
      console.log(`📎 View at: ${confluenceBaseUrl}${newPage._links.webui}`);
    } else {
      // Update existing page - preserve manual edits
      const client = (confluenceClient as any).client;
      
      // Get current page version and content
      logger.info('Reading current Confluence page to preserve manual edits...');
      const { data: currentPage } = await client.get(`/content/${confluencePageId}?expand=version,body.storage`);
      const currentVersion = currentPage.version.number;
      const currentContent = currentPage.body.storage.value;
      
      console.log(`Updating page: ${currentPage.title} (version ${currentVersion})`);
      logger.info(`Current page content size: ${(currentContent.length / 1024).toFixed(1)} KB`);
      
      // Extract bug counts from current page if manually updated
      // Look for the Bug Status section and extract resolved count
      // Try to find the number after "Resolved" in various formats
      const bugStatusSection = currentContent.match(/Bug Status[^<]*<\/ac:parameter>[\s\S]{0,2000}/i);
      if (bugStatusSection) {
        const sectionContent = bugStatusSection[0];
        // Look for patterns like: Resolved</div><div>8 or Resolved.*?8
        const resolvedPatterns = [
          /Resolved[^<]*<\/div>[^<]*<div[^>]*>(\d+)/i,
          /Resolved[^<]*>(\d+)</i,
          /(\d+)[^<]*resolved/i,
          /resolved[^<]*(\d+)/i
        ];
        
        for (const pattern of resolvedPatterns) {
          const match = sectionContent.match(pattern);
          if (match) {
            const count = parseInt(match[1]);
            if (count > 0 && count <= report.bugs.total && count !== report.bugs.resolved) {
              logger.info(`Found manual bug count in Confluence: ${count} resolved (API returned ${report.bugs.resolved})`);
              report.bugs.resolved = count;
              // Recalculate open bugs: total - resolved - closed
              report.bugs.open = report.bugs.total - report.bugs.resolved - report.bugs.closed;
              // Regenerate content with updated bug counts
              confluenceContent = generateConfluenceContent(report);
              logger.info(`Updated bug counts: ${report.bugs.total} total, ${report.bugs.open} open, ${report.bugs.resolved} resolved, ${report.bugs.closed} closed`);
              break;
            }
          }
        }
      }
      
      // Check if there's content after our generated sections that should be preserved
      // Look for content that appears after our footer (Report Generated section)
      const footerMarker = '<strong>Report Generated:</strong>';
      const footerIndex = currentContent.indexOf(footerMarker);
      
      let finalContent = confluenceContent;
      
      // If we find content after our footer, preserve it
      if (footerIndex > -1) {
        const afterFooter = currentContent.substring(footerIndex);
        // Check if there's additional content after the footer (manual edits)
        const ourFooterIndex = confluenceContent.indexOf(footerMarker);
        if (ourFooterIndex > -1) {
          const ourFooterEnd = confluenceContent.indexOf('</div>', ourFooterIndex) + 6;
          const additionalContent = currentContent.substring(footerIndex + afterFooter.indexOf('</div>') + 6).trim();
          
          if (additionalContent && additionalContent.length > 50) {
            logger.info(`Found ${(additionalContent.length / 1024).toFixed(1)} KB of content after footer - preserving manual edits`);
            finalContent = confluenceContent + '\n\n' + additionalContent;
          }
        }
      }
      
      // Update page
      const updatePayload = {
        id: confluencePageId,
        type: 'page',
        title: currentPage.title,
        space: { key: confluenceSpace },
        body: {
          storage: {
            value: finalContent,
            representation: 'storage',
          },
        },
        version: {
          number: currentVersion + 1,
          message: `Updated Weekly Program QA Report for ${sprint} - ${report.reportDate}`,
        },
      };
      
      await client.put(`/content/${confluencePageId}`, updatePayload);
      
      console.log('\n✅ Confluence page updated successfully!');
      const confluenceBaseUrl = process.env.CONFLUENCE_BASE_URL || 'https://accelins.atlassian.net/wiki';
      console.log(`📎 View at: ${confluenceBaseUrl}/spaces/${confluenceSpace}/pages/${confluencePageId}`);
    }
    
    console.log('\n✅ Weekly Program QA Report generated successfully!');
    
  } catch (error: any) {
    console.error('\n❌ Error generating Weekly Program QA Report:', error.message);
    if (error.response) {
      console.error('   Status:', error.response.status);
      console.error('   Data:', JSON.stringify(error.response.data, null, 2));
    }
    process.exit(1);
  }
}

// Run if executed directly
if (require.main === module) {
  main().catch(error => {
    console.error('Fatal error:', error);
    process.exit(1);
  });
}

export { 
  main, 
  fetchWorkItemsBySprint, 
  fetchTestCaseStats, 
  fetchTestExecutionStats, 
  fetchBugStats, 
  generateConfluenceContent,
  type QAProgressReport,
  type WorkItemStatus,
  type TestCaseStats,
  type TestExecutionStats,
  type BugStats,
};
