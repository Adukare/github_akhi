#!/usr/bin/env ts-node

/**
 * Diagnostic script to identify duplicate test cases in Zephyr for a work item
 * 
 * Usage:
 *   npm run diagnose:duplicates -- SF-567
 *   ts-node scripts/diagnose-zephyr-duplicates.ts SF-567
 */

import { zephyrClient } from '../src/integrations/zephyr/client';
import { logger } from '../src/utils/logger';
import { parseJiraKey } from '../src/utils/helpers';

interface TestCaseInfo {
  key: string;
  name: string;
  labels: string[];
  testCaseId?: string;
  created?: string;
  updated?: string;
}

async function diagnoseDuplicates(workItem: string): Promise<void> {
  const parsedKey = parseJiraKey(workItem);
  
  if (!parsedKey) {
    logger.error(`❌ Invalid Jira key format: ${workItem}`);
    process.exit(1);
  }

  logger.info('\n' + '='.repeat(80));
  logger.info(`🔍 DIAGNOSING DUPLICATES FOR: ${parsedKey}`);
  logger.info('='.repeat(80) + '\n');

  try {
    const projectKey = process.env.ZEPHYR_PROJECT_KEY || 'SF';
    
    // Search for all test cases with the work item label
    logger.info(`📋 Searching for test cases with label "${parsedKey}"...`);
    let allTestCases = await zephyrClient.searchTestCasesByLabel(parsedKey, projectKey);
    
    // If no results by label, try fallback search by name pattern
    if (allTestCases.length === 0) {
      logger.warn(`⚠️  No test cases found with label "${parsedKey}"`);
      logger.info(`   Attempting fallback search by name pattern...`);
      
      try {
        const isZephyrScaleCloud = (zephyrClient as any).isZephyrScaleCloud;
        if (isZephyrScaleCloud) {
          const response = await (zephyrClient as any).client.get(
            `/testcases?projectKey=${encodeURIComponent(projectKey)}&maxResults=1000`
          );
          const data: { values?: any[]; data?: any[] } = response.data;
          const allTestCasesRaw = data.values || data.data || [];
          
          // Filter by name that starts with work item
          allTestCases = allTestCasesRaw.filter((tc: any) => {
            const name = tc.name || '';
            return name.startsWith(parsedKey);
          });
          
          logger.info(`   Found ${allTestCases.length} test case(s) by name pattern`);
        }
      } catch (error: any) {
        logger.warn(`   Fallback search failed: ${error.message}`);
      }
    }
    
    logger.info(`✅ Found ${allTestCases.length} test case(s) for "${parsedKey}"\n`);

    // Group by test case ID
    const testCaseMap = new Map<string, TestCaseInfo[]>();
    
    for (const tc of allTestCases) {
      const tcAny = tc as any;
      const labels = tcAny.labels || [];
      const testCaseId = labels.find((l: string) => /^[A-Z]+-\d+-(UI|API)-\d+$/.test(l));
      
      const info: TestCaseInfo = {
        key: tcAny.key || 'UNKNOWN',
        name: tcAny.name || 'Unknown',
        labels: labels,
        testCaseId: testCaseId,
        created: tcAny.created || tcAny.creationDate,
        updated: tcAny.updated || tcAny.updateDate,
      };

      if (testCaseId) {
        if (!testCaseMap.has(testCaseId)) {
          testCaseMap.set(testCaseId, []);
        }
        testCaseMap.get(testCaseId)!.push(info);
      } else {
        // Test case without proper ID label
        const noIdKey = `NO-ID-${tcAny.key}`;
        if (!testCaseMap.has(noIdKey)) {
          testCaseMap.set(noIdKey, []);
        }
        testCaseMap.get(noIdKey)!.push(info);
      }
    }

    // Identify duplicates
    const duplicates: Array<{ testCaseId: string; count: number; testCases: TestCaseInfo[] }> = [];
    const unique: Array<{ testCaseId: string; testCase: TestCaseInfo }> = [];

    for (const [testCaseId, testCases] of testCaseMap.entries()) {
      if (testCases.length > 1) {
        duplicates.push({ testCaseId, count: testCases.length, testCases });
      } else {
        unique.push({ testCaseId, testCase: testCases[0] });
      }
    }

    // Report results
    logger.info('📊 ANALYSIS RESULTS');
    logger.info('='.repeat(80));
    logger.info(`\nTotal test cases found: ${allTestCases.length}`);
    logger.info(`Unique test cases: ${unique.length}`);
    logger.info(`Duplicate groups: ${duplicates.length}\n`);

    if (duplicates.length > 0) {
      logger.info('⚠️  DUPLICATES FOUND:\n');
      for (const dup of duplicates) {
        logger.info(`   ${dup.testCaseId}: ${dup.count} copies`);
        for (const tc of dup.testCases) {
          logger.info(`      - ${tc.key}: ${tc.name}`);
          logger.info(`        Labels: ${tc.labels.join(', ')}`);
          if (tc.created) logger.info(`        Created: ${tc.created}`);
        }
        logger.info('');
      }

      logger.info('\n💡 RECOMMENDATION:');
      logger.info('   Delete duplicate test cases, keeping the most recent one.');
      logger.info('   You can delete duplicates manually in Zephyr or use a cleanup script.\n');
    } else {
      logger.info('✅ No duplicates found! All test cases are unique.\n');
    }

    // Show unique test cases
    logger.info('📋 UNIQUE TEST CASES:\n');
    for (const item of unique) {
      logger.info(`   ${item.testCaseId || 'NO-ID'}: ${item.testCase.key} - ${item.testCase.name}`);
    }

    // Check for test cases missing the work item label
    logger.info('\n🔍 CHECKING FOR MISSING WORK ITEM LABEL:\n');
    const missingWorkItemLabel = allTestCases.filter((tc: any) => {
      const labels = tc.labels || [];
      return !labels.includes(parsedKey);
    });

    if (missingWorkItemLabel.length > 0) {
      logger.warn(`⚠️  Found ${missingWorkItemLabel.length} test case(s) without the "${parsedKey}" label:`);
      for (const tc of missingWorkItemLabel) {
        const tcAny = tc as any;
        logger.warn(`   - ${tcAny.key}: ${tcAny.name}`);
        logger.warn(`     Labels: ${(tcAny.labels || []).join(', ')}`);
      }
      logger.info('\n💡 These test cases may not be found when linking to Jira.\n');
    } else {
      logger.info('✅ All test cases have the work item label.\n');
    }

    // Summary
    logger.info('='.repeat(80));
    logger.info('📊 SUMMARY');
    logger.info('='.repeat(80));
    logger.info(`   Total test cases: ${allTestCases.length}`);
    logger.info(`   Unique: ${unique.length}`);
    logger.info(`   Duplicates: ${duplicates.length} groups`);
    logger.info(`   Missing work item label: ${missingWorkItemLabel.length}`);
    logger.info('');

  } catch (error: any) {
    logger.error(`❌ Error diagnosing duplicates: ${error.message}`);
    if (error.stack) {
      logger.debug(error.stack);
    }
    process.exit(1);
  }
}

// Main
const args = process.argv.slice(2);
if (args.length === 0) {
  logger.error('❌ Please provide a work item ID (e.g., SF-567)');
  logger.error('');
  logger.error('Usage:');
  logger.error('  npm run diagnose:duplicates -- SF-567');
  logger.error('  ts-node scripts/diagnose-zephyr-duplicates.ts SF-567');
  process.exit(1);
}

diagnoseDuplicates(args[0]).catch((error) => {
  logger.error(`Fatal error: ${error.message}`);
  process.exit(1);
});

