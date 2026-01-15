#!/usr/bin/env ts-node

/**
 * ╔════════════════════════════════════════════════════════════════════════════╗
 * ║                                                                            ║
 * ║   Postman Collection Generator & Validator                                 ║
 * ║                                                                            ║
 * ║   Generates and validates Postman collections for a given work item       ║
 * ║   from API feature files.                                                  ║
 * ║                                                                            ║
 * ║   Usage:                                                                   ║
 * ║   npm run postman:generate -- --work-item SF-113                           ║
 * ║   npm run postman:generate -- --work-item SF-113 --verify                 ║
 * ║   npm run postman:verify -- --work-item SF-113                             ║
 * ║                                                                            ║
 * ╚════════════════════════════════════════════════════════════════════════════╝
 */

import * as fs from 'fs';
import * as path from 'path';
import { globSync } from 'glob';

interface Scenario {
  name: string;
  tags: string[];
  steps: Step[];
  examples?: Array<Record<string, string>>;
}

interface Step {
  keyword: string;
  text: string;
}

interface WorkItem {
  id: string;
  name: string;
  featurePath: string;
  scenarios: Scenario[];
  description?: string;
}

interface PostmanRequest {
  name: string;
  event?: Array<{
    listen: string;
    script: {
      exec: string[];
      type: string;
    };
  }>;
  request: {
    method: string;
    header: Array<{ key: string; value: string }>;
    body?: {
      mode: string;
      raw?: string;
      urlencoded?: Array<{ key: string; value: string; type: string }>;
    };
    url: {
      raw: string;
      host: string[];
      path: string[];
      query?: Array<{ key: string; value: string }>;
    };
    description?: string;
  };
  response: any[];
}

interface PostmanCollection {
  info: {
    _postman_id: string;
    name: string;
    description: string;
    schema: string;
  };
  auth: {
    type: string;
    bearer: Array<{ key: string; value: string; type: string }>;
  };
  variable: Array<{ key: string; value: string; type: string }>;
  item: PostmanRequest[];
}

class PostmanCollectionGenerator {
  private outputDir: string;
  private readonly TEST_CASE_ID_REGEX = /^@[A-Z]+-\d+-(UI|API)-\d+$/;

  constructor(outputDir: string) {
    this.outputDir = outputDir;
    if (!fs.existsSync(outputDir)) {
      fs.mkdirSync(outputDir, { recursive: true });
    }
  }

  /**
   * Find API feature file for a work item
   */
  findFeatureFile(workItemId: string): string | null {
    const featureDir = path.join(process.cwd(), 'src', 'features', 'api');
    const pattern = `**/${workItemId}.feature`;
    const files = globSync(pattern, { cwd: featureDir });
    
    if (files.length > 0) {
      return path.join(featureDir, files[0]);
    }
    
    return null;
  }

  /**
   * Parse feature file and extract work item information
   */
  parseFeatureFile(filePath: string): WorkItem | null {
    const content = fs.readFileSync(filePath, 'utf-8');
    const lines = content.split('\n');

    // Extract work item ID from tags or filename
    let workItemId = '';
    let workItemName = '';
    let description = '';
    const scenarios: Scenario[] = [];
    let currentScenario: Scenario | null = null;
    let inExamples = false;
    let examples: Array<Record<string, string>> = [];
    let exampleHeaders: string[] = [];

    // Try to extract work item ID from tags
    const tagMatch = content.match(/@(\w+-\d+)/);
    if (tagMatch) {
      workItemId = tagMatch[1];
    } else {
      // Extract from filename
      const fileName = path.basename(filePath, '.feature');
      if (fileName.startsWith('SF-') || fileName.startsWith('SQL-')) {
        workItemId = fileName;
      } else {
        return null;
      }
    }

    // Extract feature name
    const featureMatch = content.match(/Feature:\s*(.+)/);
    if (featureMatch) {
      workItemName = featureMatch[1].trim();
    }

    // Extract description from comments
    const descriptionLines: string[] = [];
    for (const line of lines) {
      if (line.trim().startsWith('#') && !line.includes('JIRA:') && !line.includes('Type:')) {
        const desc = line.replace(/^#\s*/, '').trim();
        if (desc && desc.length > 0) {
          descriptionLines.push(desc);
        }
      }
    }
    description = descriptionLines.join('\n').substring(0, 500);

    // Parse scenarios
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();

      // Start of scenario
      if (line.startsWith('Scenario:') || line.startsWith('Scenario Outline:')) {
        if (currentScenario) {
          scenarios.push(currentScenario);
        }
        const scenarioName = line.replace(/Scenario( Outline)?:\s*/, '').trim();
        const scenarioTags: string[] = [];
        
        // Look for tags on previous lines
        let j = i - 1;
        while (j >= 0 && lines[j].trim().startsWith('@')) {
          const tagLine = lines[j].trim();
          const tags = tagLine.match(/@(\w+[-\w]*)/g);
          if (tags) {
            scenarioTags.push(...tags.map(t => t.substring(1)));
          }
          j--;
        }

        currentScenario = {
          name: scenarioName,
          tags: scenarioTags,
          steps: [],
        };
        inExamples = false;
        examples = [];
        exampleHeaders = [];
      }

      // Examples table
      else if (line.startsWith('Examples:') || line.startsWith('|')) {
        if (line.startsWith('Examples:')) {
          inExamples = true;
        } else if (inExamples && line.startsWith('|')) {
          const cells = line.split('|').map(c => c.trim()).filter(c => c);
          if (cells.length > 0) {
            if (exampleHeaders.length === 0) {
              exampleHeaders = cells;
            } else {
              const example: Record<string, string> = {};
              cells.forEach((cell, idx) => {
                if (idx < exampleHeaders.length) {
                  example[exampleHeaders[idx]] = cell;
                }
              });
              if (Object.keys(example).length > 0) {
                examples.push(example);
              }
            }
          }
        }
      }

      // Steps
      else if (currentScenario && (line.startsWith('Given ') || line.startsWith('When ') || 
               line.startsWith('Then ') || line.startsWith('And '))) {
        const keywordMatch = line.match(/^(Given|When|Then|And)\s+(.+)/);
        if (keywordMatch) {
          currentScenario.steps.push({
            keyword: keywordMatch[1],
            text: keywordMatch[2],
          });
        }
      }
    }

    // Add last scenario
    if (currentScenario) {
      if (examples.length > 0) {
        currentScenario.examples = examples;
      }
      scenarios.push(currentScenario);
    }

    if (!workItemId) {
      return null;
    }

    return {
      id: workItemId,
      name: workItemName || workItemId,
      featurePath: filePath,
      scenarios,
      description,
    };
  }

  /**
   * Convert scenario to Postman requests
   */
  scenarioToPostmanRequests(workItem: WorkItem, scenario: Scenario): PostmanRequest[] {
    const requests: PostmanRequest[] = [];
    const apiSteps = scenario.steps.filter(s => 
      s.text.includes('via API') || 
      s.text.includes('via POST') || 
      s.text.includes('via PATCH') ||
      s.text.includes('query') ||
      s.text.includes('describe')
    );

    if (apiSteps.length === 0) {
      return requests;
    }

    // Extract test case ID from tags
    const testCaseId = scenario.tags.find(tag => this.TEST_CASE_ID_REGEX.test(`@${tag}`));
    const testCaseIdTag = testCaseId ? `@${testCaseId}` : '';

    // Extract object type and operation from steps
    let objectType = 'Account';
    let operation = 'query';
    let method = 'GET';
    let endpoint = '';
    let body: any = null;
    let queryParams: Array<{ key: string; value: string }> = [];

    for (const step of apiSteps) {
      // CREATE operations
      if (step.text.includes('create a new') && step.text.includes('via POST')) {
        operation = 'create';
        method = 'POST';
        
        const createMatch = step.text.match(/create a new (\w+)/i);
        if (createMatch) {
          objectType = createMatch[1];
        }

        // Extract fields from data table
        const dataTableStep = scenario.steps.find(s => s.text.includes('with:'));
        if (dataTableStep) {
          // Try to extract from examples
          if (scenario.examples && scenario.examples.length > 0) {
            const example = scenario.examples[0];
            body = {};
            Object.entries(example).forEach(([key, value]) => {
              if (key.toLowerCase() !== 'account_type' && key.toLowerCase() !== 'value') {
                body[key] = value;
              }
            });
          } else {
            body = this.getDefaultBodyForObject(objectType);
          }
        } else {
          body = this.getDefaultBodyForObject(objectType);
        }

        endpoint = `/services/data/{{api_version}}/sobjects/${objectType}/`;
      }

      // UPDATE operations
      else if (step.text.includes('update') && (step.text.includes('via PATCH') || step.text.includes('via API'))) {
        operation = 'update';
        method = 'PATCH';
        
        const updateMatch = step.text.match(/update (?:the )?(\w+)/i);
        if (updateMatch) {
          objectType = updateMatch[1];
        }

        const fieldMatch = step.text.match(/field "?([^"]+)"? to "?([^"]+)"?/i);
        if (fieldMatch) {
          body = { [fieldMatch[1]]: fieldMatch[2] };
        } else {
          body = this.getDefaultUpdateBodyForObject(objectType);
        }

        endpoint = `/services/data/{{api_version}}/sobjects/${objectType}/{{record_id}}`;
      }

      // QUERY operations
      else if (step.text.includes('query')) {
        operation = 'query';
        method = 'GET';
        
        const queryMatch = step.text.match(/query (?:all )?(\w+)/i);
        if (queryMatch) {
          objectType = queryMatch[1];
        }

        let soql = `SELECT Id, Name FROM ${objectType} LIMIT 10`;
        const whereMatch = step.text.match(/where (\w+) equals "?([^"]+)"?/i);
        if (whereMatch) {
          soql = `SELECT Id, Name, ${whereMatch[1]} FROM ${objectType} WHERE ${whereMatch[1]} = '${whereMatch[2]}' LIMIT 10`;
        }

        endpoint = `/services/data/{{api_version}}/query/`;
        queryParams = [{ key: 'q', value: soql }];
      }

      // DESCRIBE operations
      else if (step.text.includes('describe')) {
        operation = 'describe';
        method = 'GET';
        
        const describeMatch = step.text.match(/describe (?:the )?(\w+)/i);
        if (describeMatch) {
          objectType = describeMatch[1];
        }

        endpoint = `/services/data/{{api_version}}/sobjects/${objectType}/describe`;
      }
    }

    // Create request name
    const requestName = `${scenario.name.substring(0, 50)}`;

    // Build URL
    const urlParts = endpoint.split('/').filter(p => p);
    const host = ['{{base_url}}'];

    const request: PostmanRequest = {
      name: requestName,
      event: [{
        listen: 'test',
        script: {
          exec: this.generateTestScript(operation, method, scenario),
          type: 'text/javascript',
        },
      }],
      request: {
        method,
        header: method === 'POST' || method === 'PATCH' ? [
          { key: 'Content-Type', value: 'application/json' }
        ] : [],
        url: {
          raw: `{{base_url}}${endpoint}${queryParams.length > 0 ? '?' + queryParams.map(p => `${p.key}=${encodeURIComponent(p.value)}`).join('&') : ''}`,
          host,
          path: urlParts,
          query: queryParams.length > 0 ? queryParams : undefined,
        },
        description: this.generateRequestDescription(workItem, scenario, testCaseIdTag),
      },
      response: [],
    };

    // Add body for POST/PATCH
    if (body && (method === 'POST' || method === 'PATCH')) {
      request.request.body = {
        mode: 'raw',
        raw: JSON.stringify(body, null, 2),
      };
    }

    requests.push(request);

    // If scenario has examples, create additional requests
    if (scenario.examples && scenario.examples.length > 0 && operation === 'create') {
      scenario.examples.forEach((example, idx) => {
        const exampleBody = { ...body };
        Object.entries(example).forEach(([key, value]) => {
          if (key.toLowerCase().includes('type')) {
            exampleBody.Type = value;
          } else if (key.toLowerCase().includes('status')) {
            exampleBody.Account_Status__c = value;
          } else if (key.toLowerCase().includes('name')) {
            exampleBody.Name = value;
          } else {
            exampleBody[key] = value;
          }
        });

        const exampleRequest: PostmanRequest = {
          name: `${requestName} - Example ${idx + 1}`,
          event: [{
            listen: 'test',
            script: {
              exec: this.generateTestScript(operation, method, scenario),
              type: 'text/javascript',
            },
          }],
          request: {
            ...request.request,
            body: {
              mode: 'raw',
              raw: JSON.stringify(exampleBody, null, 2),
            },
            description: `${request.request.description}\n\nExample ${idx + 1}:\n${JSON.stringify(example, null, 2)}`,
          },
          response: [],
        };

        requests.push(exampleRequest);
      });
    }

    return requests;
  }

  /**
   * Generate test script for Postman request
   */
  generateTestScript(operation: string, method: string, scenario: Scenario): string[] {
    const scripts: string[] = [];

    if (method === 'GET') {
      scripts.push('pm.test("Status code is 200", function () {');
      scripts.push('    pm.response.to.have.status(200);');
      scripts.push('});');
      
      if (operation === 'describe') {
        scripts.push('');
        scripts.push('pm.test("Response contains fields", function () {');
        scripts.push('    var jsonData = pm.response.json();');
        scripts.push('    pm.expect(jsonData.fields).to.be.an("array");');
        scripts.push('});');
      } else if (operation === 'query') {
        scripts.push('');
        scripts.push('pm.test("Response contains records", function () {');
        scripts.push('    var jsonData = pm.response.json();');
        scripts.push('    pm.expect(jsonData).to.have.property("records");');
        scripts.push('    pm.expect(jsonData.records).to.be.an("array");');
        scripts.push('});');
      }
    } else if (method === 'POST') {
      scripts.push('pm.test("Status code is 201", function () {');
      scripts.push('    pm.response.to.have.status(201);');
      scripts.push('});');
      scripts.push('');
      scripts.push('pm.test("Response contains record ID", function () {');
      scripts.push('    var jsonData = pm.response.json();');
      scripts.push('    pm.expect(jsonData).to.have.property("id");');
      scripts.push('    pm.expect(jsonData.id).to.not.be.empty;');
      scripts.push('    pm.collectionVariables.set("record_id", jsonData.id);');
      scripts.push('});');
    } else if (method === 'PATCH') {
      scripts.push('pm.test("Status code is 204", function () {');
      scripts.push('    pm.response.to.have.status(204);');
      scripts.push('});');
    }

    return scripts;
  }

  /**
   * Generate request description
   */
  generateRequestDescription(workItem: WorkItem, scenario: Scenario, testCaseId: string): string {
    const tags = scenario.tags.filter(t => !t.startsWith(workItem.id));
    const priority = tags.find(t => t.startsWith('p')) || '';
    const testType = tags.find(t => ['smoke', 'regression', 'negative'].includes(t)) || '';
    
    let desc = `API - ${scenario.name}\n\n`;
    if (testCaseId) {
      desc += `**Test ID:** ${testCaseId.replace('@', '')}\n`;
    }
    if (priority) {
      desc += `**Priority:** ${priority}\n`;
    }
    if (testType) {
      desc += `**Tags:** @${testType}\n`;
    }
    desc += `\n**Feature:** ${workItem.name}\n`;
    
    return desc;
  }

  /**
   * Get default body for object creation
   */
  getDefaultBodyForObject(objectType: string): Record<string, any> {
    const defaults: Record<string, Record<string, any>> = {
      Account: {
        Name: 'Test Account via API',
        Type: 'Agency',
      },
      Lead: {
        LastName: 'Test Lead',
        Company: 'Test Company',
      },
      Order: {
        Name: 'Test Order via API',
      },
    };

    return defaults[objectType] || { Name: `Test ${objectType}` };
  }

  /**
   * Get default update body
   */
  getDefaultUpdateBodyForObject(objectType: string): Record<string, any> {
    return {
      Name: `Updated ${objectType} Name`,
    };
  }

  /**
   * Generate Postman collection
   */
  generateCollection(workItem: WorkItem): PostmanCollection {
    const requests: PostmanRequest[] = [];

    for (const scenario of workItem.scenarios) {
      const scenarioRequests = this.scenarioToPostmanRequests(workItem, scenario);
      requests.push(...scenarioRequests);
    }

    if (requests.length === 0) {
      requests.push({
        name: 'Query Records',
        request: {
          method: 'GET',
          header: [],
          url: {
            raw: '{{base_url}}/services/data/{{api_version}}/query/?q=SELECT Id, Name FROM Account LIMIT 10',
            host: ['{{base_url}}'],
            path: ['services', 'data', '{{api_version}}', 'query', ''],
            query: [{ key: 'q', value: 'SELECT Id, Name FROM Account LIMIT 10' }],
          },
          description: 'Basic query request for manual testing',
        },
        response: [],
      });
    }

    const collection: PostmanCollection = {
      info: {
        _postman_id: `work-item-${workItem.id.toLowerCase()}`,
        name: `${workItem.id} - API Tests`,
        description: `${workItem.name}\n\n${workItem.description || ''}\n\nGenerated from: ${workItem.featurePath}\n\n## Setup Instructions:\n1. Import this collection into Postman\n2. Create a new environment (or use existing Salesforce QA environment)\n3. Set the following environment variables:\n   - \`sf_base_url\`: https://arx--qa.sandbox.my.salesforce.com\n   - \`sf_api_version\`: v60.0\n   - \`sf_access_token\`: Your Salesforce access token (get via OAuth or JWT)\n   - \`sf_instance_url\`: Your Salesforce instance URL\n\n## Authentication:\nThis collection uses Bearer Token authentication. Obtain an access token via:\n- OAuth 2.0 flow\n- JWT Bearer Token flow\n- Username/Password flow`,
        schema: 'https://schema.getpostman.com/json/collection/v2.1.0/collection.json',
      },
      auth: {
        type: 'bearer',
        bearer: [{
          key: 'token',
          value: '{{sf_access_token}}',
          type: 'string',
        }],
      },
      variable: [
        {
          key: 'base_url',
          value: '{{sf_base_url}}',
          type: 'string',
        },
        {
          key: 'api_version',
          value: '{{sf_api_version}}',
          type: 'string',
        },
        {
          key: 'record_id',
          value: '',
          type: 'string',
        },
      ],
      item: requests,
    };

    return collection;
  }

  /**
   * Save collection to file
   */
  saveCollection(workItem: WorkItem, collection: PostmanCollection): string {
    const fileName = `${workItem.id}-Postman-Collection.json`;
    const filePath = path.join(this.outputDir, fileName);
    
    fs.writeFileSync(filePath, JSON.stringify(collection, null, '\t'), 'utf-8');
    return filePath;
  }

  /**
   * Verify JSON file is valid
   */
  verifyJSON(filePath: string): { valid: boolean; error?: string } {
    try {
      const content = fs.readFileSync(filePath, 'utf-8');
      JSON.parse(content);
      return { valid: true };
    } catch (error: any) {
      return { valid: false, error: error.message };
    }
  }
}

// Main execution
async function main() {
  const args = process.argv.slice(2);
  let workItemId: string | null = null;
  let verifyOnly = false;
  let generateOnly = false;

  for (let i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--work-item':
        workItemId = args[++i];
        break;
      case '--verify':
        verifyOnly = true;
        break;
      case '--generate':
        generateOnly = true;
        break;
      case '--help':
        console.log(`
Usage: npm run postman:generate -- --work-item <WORK_ITEM_ID> [options]

Options:
  --work-item <id>    Work item ID (e.g., SF-113, SF-461)
  --verify            Only verify existing collection (don't generate)
  --generate          Only generate collection (don't verify)
  --help              Show this help message

Examples:
  npm run postman:generate -- --work-item SF-113
  npm run postman:generate -- --work-item SF-113 --verify
  npm run postman:verify -- --work-item SF-113
        `);
        process.exit(0);
    }
  }

  if (!workItemId) {
    console.error('❌ Work item ID is required. Use --work-item <id>');
    console.log('Example: npm run postman:generate -- --work-item SF-113');
    process.exit(1);
  }

  const outputDir = path.join(process.cwd(), 'postman-collections');
  const generator = new PostmanCollectionGenerator(outputDir);

  // Verify existing collection
  const collectionFileName = `${workItemId}-Postman-Collection.json`;
  const collectionPath = path.join(outputDir, collectionFileName);

  if (fs.existsSync(collectionPath)) {
    console.log(`\n📋 Found existing collection: ${collectionFileName}`);
    const verifyResult = generator.verifyJSON(collectionPath);
    if (verifyResult.valid) {
      console.log('✅ Collection JSON is valid');
    } else {
      console.error(`❌ Collection JSON is invalid: ${verifyResult.error}`);
      if (!verifyOnly) {
        console.log('⚠️  Will regenerate collection...');
      } else {
        process.exit(1);
      }
    }
  } else {
    console.log(`\n📋 Collection not found: ${collectionFileName}`);
    if (verifyOnly) {
      console.error('❌ Cannot verify - collection does not exist');
      process.exit(1);
    }
  }

  // Generate collection
  if (!verifyOnly) {
    console.log(`\n🚀 Generating Postman collection for ${workItemId}...\n`);

    const featureFile = generator.findFeatureFile(workItemId);
    if (!featureFile) {
      console.error(`❌ Feature file not found for ${workItemId}`);
      console.log(`   Searched in: src/features/api/**/${workItemId}.feature`);
      process.exit(1);
    }

    console.log(`📄 Found feature file: ${featureFile}`);

    const workItem = generator.parseFeatureFile(featureFile);
    if (!workItem) {
      console.error(`❌ Failed to parse feature file: ${featureFile}`);
      process.exit(1);
    }

    console.log(`📊 Found ${workItem.scenarios.length} scenario(s)`);

    const collection = generator.generateCollection(workItem);
    const savedPath = generator.saveCollection(workItem, collection);

    console.log(`\n✅ Generated: ${savedPath}`);

    // Verify generated collection
    const verifyResult = generator.verifyJSON(savedPath);
    if (verifyResult.valid) {
      console.log('✅ Generated collection JSON is valid');
      console.log(`\n📦 Collection ready to import into Postman!`);
    } else {
      console.error(`❌ Generated collection JSON is invalid: ${verifyResult.error}`);
      process.exit(1);
    }
  }

  console.log('\n✨ Done!');
}

main().catch((error) => {
  console.error(`Fatal error: ${error.message}`);
  process.exit(1);
});

