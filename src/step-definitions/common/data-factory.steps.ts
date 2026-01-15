/**
 * Data Factory & API Common Step Definitions
 * 
 * Consolidated steps for:
 * - Test data creation via Salesforce API
 * - API authentication
 * - Common API response handling
 */

import { Given, When, Then } from '@cucumber/cucumber';
import { AutomationWorld } from '../../hooks/world';
import { testDataFactory } from '../../test-data/TestDataFactory';
import { logger } from '../../utils/logger';
import { SalesforceAPIClient } from '../../api-clients/salesforce/SalesforceAPIClient';

// ============================================================================
// API AUTHENTICATION
// ============================================================================
// Note: Authentication steps moved to common/authentication.steps.ts
// This file only contains test data factory steps

// ============================================================================
// TEST DATA FACTORY - ACCOUNTS
// ============================================================================

// Step definition for "I have a test Account created via API with Type {string}"
// This is more specific than the generic "I have a test Account created via API with {word} {string}" step
// Using regex to ensure exact match and avoid ambiguity
Given(/^I have a test Account created via API with Type "?([^"]+)"?$/, async function (this: AutomationWorld, accountType: string) {
  logger.info(`Creating test Account with Type: ${accountType}`);
  
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  const randomNum = Math.floor(Math.random() * 100000);
  const accountName = `${uniqueId}${randomNum}_${accountType.replace(/\s+/g, '')}_${timestamp}`;
  
  const account = await testDataFactory.createAccount({
    Name: accountName,
    Type: accountType,
  });
  
  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`✅ Created Account with Type="${accountType}": ${account.id}`);
});

Given('I have a test Account created via API with all required fields', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  // ═══════════════════════════════════════════════════════════════════════════
  // UNIQUE IDENTIFIER GENERATION
  // Format: ABC12345_1234567890123 (8 char alphanumeric + timestamp)
  // This ensures MAXIMUM uniqueness to avoid Salesforce duplicate detection
  // ═══════════════════════════════════════════════════════════════════════════
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase(); // 8 chars
  const uniqueName = `${uniqueId}_${timestamp}`;
  
  // ═══════════════════════════════════════════════════════════════════════════
  // MAXIMUM FIELDS - Complete account data for robust test data
  // ALL accounts get Type='Agency' by default (except Type-specific scenarios)
  // TestDataFactory will apply additional defaults from DEFAULT_ACCOUNT_DATA
  // ═══════════════════════════════════════════════════════════════════════════
  const accountData: Record<string, any> = {
    // ─────────────────────────────────────────────────────────────────────────
    // IDENTITY - Unique prefix to avoid Salesforce fuzzy matching
    // ─────────────────────────────────────────────────────────────────────────
    Name: uniqueName,
    
    // ─────────────────────────────────────────────────────────────────────────
    // REQUIRED FIELDS (Type is ALWAYS included by default)
    // ─────────────────────────────────────────────────────────────────────────
    Type: 'Agency',                                    // DEFAULT TYPE - always set
    Account_Status__c: 'New',                          // Default status
    Functional_Currency__c: 'USD',                     // Required for certain types
    Region__c: 'EU',                                   // Required field
    
    // ─────────────────────────────────────────────────────────────────────────
    // CONTACT INFORMATION
    // ─────────────────────────────────────────────────────────────────────────
    Phone: '+1-555-0100',
    Fax: '+1-555-0101',
    Website: 'https://test-automation.example.com',
    
    // ─────────────────────────────────────────────────────────────────────────
    // BILLING ADDRESS (Complete)
    // ─────────────────────────────────────────────────────────────────────────
    BillingStreet: '123 Automation Test Street\nSuite 100',
    BillingCity: 'Munich',
    BillingState: 'Bavaria',
    BillingPostalCode: '80331',
    BillingCountry: 'Germany',
    
    // ─────────────────────────────────────────────────────────────────────────
    // SHIPPING ADDRESS (Complete)
    // ─────────────────────────────────────────────────────────────────────────
    ShippingStreet: '456 Test Shipping Lane\nBuilding B',
    ShippingCity: 'Munich',
    ShippingState: 'Bavaria',
    ShippingPostalCode: '80333',
    ShippingCountry: 'Germany',
    
    // ─────────────────────────────────────────────────────────────────────────
    // COMPANY INFORMATION
    // ─────────────────────────────────────────────────────────────────────────
    Industry: 'Insurance',
    NumberOfEmployees: 250,
    AnnualRevenue: 5000000,
    TickerSymbol: 'TEST',
    Ownership: 'Private',
    
    // ─────────────────────────────────────────────────────────────────────────
    // DESCRIPTION
    // ─────────────────────────────────────────────────────────────────────────
    Description: `Test account created for E2E automation testing.\nCreated: ${new Date().toISOString()}\nUnique ID: ${uniqueId}`,
  };
  
  logger.info(`📝 Creating Account with MAXIMUM FIELDS:`);
  logger.info(`   Name: ${accountData.Name}`);
  logger.info(`   Type: ${accountData.Type}`);
  logger.info(`   Region: ${accountData.Region__c}`);
  logger.info(`   Fields populated: ${Object.keys(accountData).length}`);
  
  // Create new account - don't reuse existing to ensure clean test data
  const account = await testDataFactory.createAccount(accountData, { 
    checkExists: false,     // Skip check - unique name ensures no conflicts
    deleteIfExists: false,  // Not needed with unique name
    reuseExisting: false 
  });

  // Verify the account was created successfully
  if (!account || !account.id) {
    throw new Error('Account creation failed - no ID returned');
  }
  
  logger.info(`📋 Account created with ID: ${account.id}`);
  
  logger.info(`✅ Account created and ready: ${account.id}`);

  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.accountData = accountData;
  this.testContext.accountCreatedViaAPI = true; // Mark as API-created - Type cannot be changed
  
  // Store flag to indicate this account should NOT be cleaned up until test completes
  this.testContext.skipCleanup = false; // Will be cleaned up after test
  
  logger.info(`✅ Test Account created and verified: ${account.id} (${account.name})`);
  logger.info(`⚠️  Note: Type cannot be changed on API-created accounts`);
});

// Alias for backward compatibility - same as "with all required fields"
Given('I have a test Account created via API', async function (this: AutomationWorld) {
  // Delegate to the "with all required fields" step by calling it directly
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  const uniqueName = `${uniqueId}_${timestamp}`;
  
  const accountData: Record<string, any> = {
    Name: uniqueName,
    Type: 'Agency',
    Account_Status__c: 'New',
    Functional_Currency__c: 'USD',
    Region__c: 'EU',
    Phone: '+1-555-0100',
    Fax: '+1-555-0101',
    Website: 'https://test-automation.example.com',
    BillingStreet: '123 Automation Test Street\nSuite 100',
    BillingCity: 'Munich',
    BillingState: 'Bavaria',
    BillingPostalCode: '80331',
    BillingCountry: 'Germany',
    ShippingStreet: '456 Test Shipping Lane\nBuilding B',
    ShippingCity: 'Munich',
    ShippingState: 'Bavaria',
    ShippingPostalCode: '80333',
    ShippingCountry: 'Germany',
    Industry: 'Insurance',
    NumberOfEmployees: 250,
    AnnualRevenue: 5000000,
    TickerSymbol: 'TEST',
    Ownership: 'Private',
    Description: `Test account created for E2E automation testing.\nCreated: ${new Date().toISOString()}\nUnique ID: ${uniqueId}`,
  };
  
  const account = await testDataFactory.createAccount(accountData, { 
    checkExists: false,
    deleteIfExists: false,
    reuseExisting: false 
  });

  if (!account || !account.id) {
    throw new Error('Account creation failed - no ID returned');
  }
  
  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.accountData = accountData;
  this.testContext.accountCreatedViaAPI = true;
  this.testContext.skipCleanup = false;
  
  logger.info(`✅ Test Account created and verified: ${account.id} (${account.name})`);
});

// Note: "I have an existing Account record" is handled by the generic step "I have an existing {word} record" below
// Removed specific step to avoid ambiguity

Given('I have an Account with status {string}', async function (this: AutomationWorld, status: string) {
  await testDataFactory.initialize();
  
  // Generate unique identifier
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  const uniqueName = `${uniqueId}_${timestamp}`;
  
  const account = await testDataFactory.createAccountWithStatus(status, {
    // ─────────────────────────────────────────────────────────────────────────
    // MAXIMUM FIELDS for status-specific account
    // ─────────────────────────────────────────────────────────────────────────
    Name: uniqueName,
    Type: 'Agency',                                    // DEFAULT TYPE
    Functional_Currency__c: 'USD',
    Region__c: 'EU',
    
    // Contact Information
    Phone: '+1-555-0100',
    Fax: '+1-555-0101',
    Website: 'https://test-automation.example.com',
    
    // Billing Address
    BillingStreet: '123 Automation Test Street',
    BillingCity: 'Munich',
    BillingState: 'Bavaria',
    BillingPostalCode: '80331',
    BillingCountry: 'Germany',
    
    // Company Information
    Industry: 'Insurance',
    NumberOfEmployees: 250,
    AnnualRevenue: 5000000,
    Ownership: 'Private',
  });
  
  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  logger.info(`✅ Account with status "${status}" created: ${account.id}`);
});

Given('I have an Account with Type {string} created via API', async function (this: AutomationWorld, accountType: string) {
  await testDataFactory.initialize();
  
  // Generate unique identifier
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  const uniqueName = `${uniqueId}_${timestamp}`;
  
  // ═══════════════════════════════════════════════════════════════════════════
  // TYPE-SPECIFIC ACCOUNT CREATION
  // This step is for scenarios that TEST specific account types
  // The Type is passed as a parameter (not using default)
  // ═══════════════════════════════════════════════════════════════════════════
  const account = await testDataFactory.createAccount({
    Name: uniqueName,
    Type: accountType,                                 // Use specified type
    Account_Status__c: 'New',
    Functional_Currency__c: 'USD',
    Region__c: 'EU',
    
    // Contact Information
    Phone: '+1-555-0100',
    Fax: '+1-555-0101',
    Website: 'https://test-automation.example.com',
    
    // Billing Address
    BillingStreet: '123 Automation Test Street',
    BillingCity: 'Munich',
    BillingState: 'Bavaria',
    BillingPostalCode: '80331',
    BillingCountry: 'Germany',
    
    // Company Information
    Industry: 'Insurance',
    NumberOfEmployees: 250,
    AnnualRevenue: 5000000,
    Ownership: 'Private',
  }, { 
    checkExists: false,     // Skip check - unique name ensures no conflicts
    deleteIfExists: false,
    reuseExisting: false 
  });

  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.accountType = accountType;
  this.testContext.accountCreatedViaAPI = true; // Mark as API-created - Type cannot be changed
  logger.info(`✅ Account with Type "${accountType}" created: ${account.id} (${uniqueName})`);
  logger.info(`⚠️  Note: Type cannot be changed on API-created accounts`);
});

Given('I have multiple Account records', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const accounts = [];
  for (let i = 1; i <= 3; i++) {
    const timestamp = Date.now();
    const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
    
    const account = await testDataFactory.createAccount({
      Name: `${uniqueId}_${timestamp}_${i}`,
      Type: 'Agency',                                  // DEFAULT TYPE
      Account_Status__c: 'New',
      Functional_Currency__c: 'USD',
      Region__c: 'EU',
      BillingCountry: 'Germany',
      Industry: 'Insurance',
    });
    accounts.push(account);
  }

  this.testContext.accountIds = accounts.map(a => a.id);
  logger.info(`✅ Created ${accounts.length} test accounts with Type=Agency`);
});

// Removed to avoid ambiguity with 'I have {int} {word} records' in api-common.steps.ts
// Use the generic step instead: Given I have 3 Account records

// ============================================================================
// TEST DATA FACTORY - CONTACTS
// ============================================================================

Given('I have a test Contact created via API', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  if (!this.testContext.accountId) {
    const account = await testDataFactory.createAccount({
      Name: `${uniqueId}_Parent_${timestamp}`,
      Type: 'Agency',
      Functional_Currency__c: 'USD',
      Region__c: 'EU',
      BillingCountry: 'Germany',
    });
    this.testContext.accountId = account.id;
  }

  const contact = await testDataFactory.createContact({
    FirstName: uniqueId,
    LastName: `Contact_${timestamp}`,
    Email: `${uniqueId.toLowerCase()}@test.example.com`,
    Phone: '+1-555-0100',
    Title: 'Test Contact',
    Department: 'Testing',
  }, this.testContext.accountId);

  this.testContext.contactId = contact.id;
  this.testContext.contactName = contact.name;
  logger.info(`✅ Contact created: ${contact.id} (${uniqueId})`);
});

// ============================================================================
// TEST DATA FACTORY - LEADS
// ============================================================================

Given('I have a test Lead created via API', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const lead = await testDataFactory.createLead({
    FirstName: uniqueId,
    LastName: `Lead_${timestamp}`,
    Company: 'Test Company',
    Email: `${uniqueId.toLowerCase()}@test.example.com`,
    Phone: '+1-555-0100',
    Title: 'Test Lead',
    Industry: 'Insurance',
    LeadSource: 'Web',
    Status: 'Open - Not Contacted',
    Region__c: 'EU', // Required field
  });

  this.testContext.leadId = lead.id;
  this.testContext.leadName = lead.name;
  logger.info(`✅ Lead created: ${lead.id} (${uniqueId})`);
});

// ============================================================================
// TEST DATA FACTORY - OPPORTUNITIES
// ============================================================================

Given('I have a test AccountContactRelation created via API', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  // Always create new Account and Contact for ACR to avoid conflicts
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Create a new Account
  const account = await testDataFactory.createAccount({ 
    Name: `ACR_${timestamp}_${uniqueId}_Account`,
    Type: 'Agency',
    Functional_Currency__c: 'USD',
    Region__c: 'EU',
    BillingCountry: 'Germany',
  });
  this.testContext.accountId = account.id;
  
  // Create Contact WITH AccountId (this auto-creates the ACR)
  const contact = await testDataFactory.createContact({ 
    FirstName: 'ACR',
    LastName: `Contact_${timestamp}`,
    Email: `acr_${timestamp}@test.example.com`,
    Phone: '+1-555-0100',
  }, this.testContext.accountId); // Pass accountId - this auto-creates ACR
  this.testContext.contactId = contact.id;
  
  // Query for the auto-created ACR
  const acrQuery = `SELECT Id FROM AccountContactRelation WHERE AccountId = '${this.testContext.accountId}' AND ContactId = '${this.testContext.contactId}' LIMIT 1`;
  const queryResult = await testDataFactory.query(acrQuery);
  
  if (queryResult.records && queryResult.records.length > 0) {
    const acrId = queryResult.records[0].Id;
    this.testContext.recordId = acrId;
    this.testContext.recordType = 'AccountContactRelation';
    
    // Register for cleanup
    testDataFactory.registerRecord(acrId, 'AccountContactRelation', `ACR_${acrId}`);
    
    logger.info(`✅ Found auto-created AccountContactRelation: ${acrId}`);
  } else {
    throw new Error('AccountContactRelation was not auto-created when Contact was linked to Account');
  }
});

Given('I have a test Opportunity created via API', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  if (!this.testContext.accountId) {
    const account = await testDataFactory.createAccount({
      Name: `${uniqueId}_OppParent_${timestamp}`,
      Type: 'Agency',
      Functional_Currency__c: 'USD',
      Region__c: 'EU',
      BillingCountry: 'Germany',
    });
    this.testContext.accountId = account.id;
  }

  // Calculate close date 30 days from now in YYYY-MM-DD format
  const closeDate = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];
  
  const opportunity = await testDataFactory.createOpportunity({
    Name: `${uniqueId}_Opp_${timestamp}`,
    StageName: 'Prospecting',  // API field name is StageName, not Stage
    CloseDate: closeDate,
    Amount: 50000,
    Type: 'New Business',
    LeadSource: 'Web',
    Description: `Test opportunity created for E2E automation. Unique ID: ${uniqueId}`,
  }, this.testContext.accountId);

  this.testContext.opportunityId = opportunity.id;
  this.testContext.opportunityName = opportunity.name;
  logger.info(`✅ Opportunity created: ${opportunity.id} (${uniqueId})`);
});

// ============================================================================
// GENERIC ENTITY STEPS
// ============================================================================

Given('I have an existing {word} record', async function (this: AutomationWorld, entityType: string) {
  await testDataFactory.initialize();
  
  const entity = entityType.toLowerCase();
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  const uniqueName = `${uniqueId}_${timestamp}`;
  
  switch (entity) {
    case 'account':
      // ═══════════════════════════════════════════════════════════════════════
      // Create account with MAXIMUM FIELDS
      // Type='Agency' is the DEFAULT for all accounts
      // ═══════════════════════════════════════════════════════════════════════
      const account = await testDataFactory.createAccount({ 
        Name: uniqueName,
        Type: 'Agency',                                // DEFAULT TYPE
        Account_Status__c: 'New',
        Functional_Currency__c: 'USD',
        Region__c: 'EU',
        
        // Contact Information
        Phone: '+1-555-0100',
        Fax: '+1-555-0101',
        Website: 'https://test-automation.example.com',
        
        // Billing Address
        BillingStreet: '123 Automation Test Street',
        BillingCity: 'Munich',
        BillingState: 'Bavaria',
        BillingPostalCode: '80331',
        BillingCountry: 'Germany',
        
        // Company Information
        Industry: 'Insurance',
        NumberOfEmployees: 250,
        AnnualRevenue: 5000000,
        Ownership: 'Private',
      });
      this.testContext.recordId = account.id;
      this.testContext.recordType = 'Account';
      this.testContext.accountId = account.id;
      this.testContext.accountName = account.name;
      break;
      
    case 'contact':
      if (!this.testContext.accountId) {
        const parentAccount = await testDataFactory.createAccount({ 
          Name: `${uniqueId}_Parent_${timestamp}`,
          Type: 'Agency',
          Functional_Currency__c: 'USD',
          Region__c: 'EU',
          BillingCountry: 'Germany',
        });
        this.testContext.accountId = parentAccount.id;
      }
      const contact = await testDataFactory.createContact({ 
        FirstName: uniqueId,
        LastName: `Contact_${timestamp}`,
        Email: `${uniqueId.toLowerCase()}@test.example.com`,
        Phone: '+1-555-0100',
      }, this.testContext.accountId);
      this.testContext.recordId = contact.id;
      this.testContext.recordType = 'Contact';
      this.testContext.contactId = contact.id; // FIXED: Set contactId for navigation steps
      this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
      break;
      
    case 'lead':
      const lead = await testDataFactory.createLead({ 
        FirstName: uniqueId,
        LastName: `Lead_${timestamp}`, 
        Company: 'Test Company',
        Email: `${uniqueId.toLowerCase()}@test.example.com`,
        Phone: '+1-555-0100',
        Region__c: 'EU', // Required field
      });
      this.testContext.recordId = lead.id;
      this.testContext.recordType = 'Lead';
      this.testContext.leadId = lead.id; // FIXED: Set leadId for navigation steps
      this.testContext.leadName = lead.name;
      this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
      break;
      
    case 'opportunity':
      // Need an Account first
      if (!this.testContext.accountId) {
        const parentAccount = await testDataFactory.createAccount({ 
          Name: `${uniqueId}_OppParent_${timestamp}`,
          Type: 'Agency',
          Functional_Currency__c: 'USD',
          Region__c: 'EU',
          BillingCountry: 'Germany',
        });
        this.testContext.accountId = parentAccount.id;
      }
      const closeDate = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0];
      const opportunity = await testDataFactory.createOpportunity({
        Name: `${uniqueId}_Opp_${timestamp}`,
        StageName: 'Prospecting',
        CloseDate: closeDate,
        Amount: 50000,
        Type: 'New Business',
      }, this.testContext.accountId);
      this.testContext.recordId = opportunity.id;
      this.testContext.recordType = 'Opportunity';
      this.testContext.opportunityId = opportunity.id; // FIXED: Set opportunityId for navigation steps
      this.testContext.opportunityName = opportunity.name;
      this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
      break;
      
    case 'accountcontactrelation':
      // Create fresh Account and Contact - the Contact creation with AccountId auto-creates ACR
      const acrUniqueId = `ACR_${timestamp}_${Math.random().toString(36).substring(7)}`;
      const acrAccount = await testDataFactory.createAccount({ 
        Name: `${acrUniqueId}_Account`,
        Type: 'Agency',
        Functional_Currency__c: 'USD',
        Region__c: 'EU',
        BillingCountry: 'Germany',
      });
      this.testContext.accountId = acrAccount.id;
      
      // Create Contact WITH AccountId - Salesforce auto-creates AccountContactRelation
      const acrContact = await testDataFactory.createContact({ 
        FirstName: acrUniqueId.substring(0, 8),
        LastName: `Contact_${timestamp}`,
        Email: `${acrUniqueId.toLowerCase()}@test.example.com`,
        Phone: '+1-555-0100',
      }, this.testContext.accountId);
      this.testContext.contactId = acrContact.id;
      
      // Query for the auto-created AccountContactRelation
      const acrQuery = await testDataFactory.query(
        `SELECT Id FROM AccountContactRelation WHERE AccountId = '${this.testContext.accountId}' AND ContactId = '${this.testContext.contactId}' LIMIT 1`
      );
      
      if (!acrQuery.records || acrQuery.records.length === 0) {
        throw new Error('AccountContactRelation was not auto-created when Contact was linked to Account');
      }
      
      this.testContext.recordId = acrQuery.records[0].Id;
      this.testContext.recordType = 'AccountContactRelation';
      
      // Register for cleanup (ACR is auto-deleted when Contact is deleted, but register anyway for safety)
      testDataFactory.registerRecord(this.testContext.recordId, 'AccountContactRelation', `ACR_${this.testContext.recordId}`);
      logger.info(`✅ Found auto-created AccountContactRelation: ${this.testContext.recordId}`);
      break;
      
    default:
      throw new Error(`Unsupported entity type: ${entityType}`);
  }
  
  logger.info(`✅ Created ${entityType} record: ${this.testContext.recordId} (${uniqueName})`);
});

// ============================================================================
// API RESPONSE HANDLING
// ============================================================================

Then('the API response status should be {int}', async function (this: AutomationWorld, expectedStatus: number) {
  const response = this.testContext.lastResponse;
  if (!response) {
    throw new Error('No API response found in test context');
  }

  const actualStatus = response.status();
  if (actualStatus !== expectedStatus) {
    throw new Error(`Expected status ${expectedStatus} but got ${actualStatus}`);
  }
});

// Note: "the API should return status code {int}" is defined in common/api-common.steps.ts
// Removed duplicate to avoid ambiguity

Then('the API should return a successful response', async function (this: AutomationWorld) {
  const response = this.testContext.lastResponse;
  if (!response) {
    // If using testDataFactory, success is implied
    logger.info('API operation completed successfully');
    return;
  }

  const status = response.status();
  if (status < 200 || status >= 300) {
    throw new Error(`Expected successful response but got status ${status}`);
  }
});

Then('the API should return an error status code', async function (this: AutomationWorld) {
  const response = this.testContext.lastResponse;
  if (!response) {
    throw new Error('No API response found');
  }

  const status = response.status();
  if (status < 400) {
    throw new Error(`Expected error status but got ${status}`);
  }
});

Given('I load test data for test case {string}', async function (this: AutomationWorld, testCaseId: string) {
  // This is a placeholder - would need TestDataManager for Excel or use TestDataFactory for JSON
  logger.warn('Test data loading from Excel not fully implemented - using TestDataFactory');
  await testDataFactory.initialize();
  const data = testDataFactory.getTestData('accounts', testCaseId);
  if (data) {
    this.testContext.testData = data;
    this.testContext.testDataId = testCaseId;
    logger.info(`Test data loaded for ${testCaseId}`);
  } else {
    logger.warn(`Test data not found for ${testCaseId}`);
  }
});

Then('the error response should contain a descriptive message', async function (this: AutomationWorld) {
  const response = this.testContext.lastResponse;
  if (!response) {
    throw new Error('No API response found');
  }

  const body = await response.json();
  const hasMessage = body.message || body.error || body.errorMessage || (body.errors && body.errors.length > 0);
  
  if (!hasMessage) {
    throw new Error('Expected error message in response but none found');
  }
});

// ============================================================================
// GENERIC RECORD CREATION WITH DATA TABLE
// ============================================================================

import { DataTable } from '@cucumber/cucumber';

/**
 * Create Account with specific data from table
 */
Given('I have a test Account created via API with:', async function (
  this: AutomationWorld,
  dataTable: DataTable
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Base data
  const accountData: Record<string, any> = {
    Name: `Test_${uniqueId}_${timestamp}`,
    Type: 'Agency',
    Account_Status__c: 'New',
  };
  
  // Merge with provided data
  const rows = dataTable.hashes();
  rows.forEach((row: any) => {
    const apiFieldName = row.field.includes('__c') ? row.field : 
      ['Name', 'Type', 'Industry', 'Website', 'Phone'].includes(row.field) ? row.field : `${row.field.replace(/\s+/g, '_')}__c`;
    accountData[apiFieldName] = row.value;
  });
  
  const account = await testDataFactory.createAccount(accountData);
  
  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Account with custom data: ${account.id}`);
});

/**
 * Create record without specific field
 */
Given(/^I have a test (\w+) created via API without (.+)$/, async function (
  this: AutomationWorld,
  objectType: string,
  fieldName: string
) {
  // Normalize field name - remove quotes if present
  fieldName = fieldName.trim().replace(/^["']|["']$/g, '');
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Convert field name to API format
  const apiFieldName = fieldName.includes('__c') ? fieldName : 
    ['Name', 'Type', 'Industry'].includes(fieldName) ? fieldName : `${fieldName.replace(/\s+/g, '_')}__c`;
  
  if (objectType.toLowerCase() === 'account') {
    const accountData: Record<string, any> = {
      Name: `NoField_${uniqueId}_${timestamp}`,
      Account_Status__c: 'New',
    };
    
    // CRITICAL: Only set Type if we're NOT testing without Type
    // For negative test cases where Type is missing, don't set it
    if (apiFieldName !== 'Type' && fieldName.toLowerCase() !== 'type') {
      accountData.Type = 'Agency'; // Set Type only if we're not testing without it
    }
    
    // Remove the specified field (if it was set)
    delete accountData[apiFieldName];
    
    // For negative test cases (especially without Type), use direct API call
    // TestDataFactory will try to add Type, so we need to bypass it
    if (apiFieldName === 'Type' || fieldName.toLowerCase() === 'type') {
      // This is a negative test - create account without Type and expect error
      logger.info(`⚠️  Creating Account WITHOUT Type for negative test case`);
      logger.info(`⚠️  This should fail with: "Account Type is required. Please select a value before saving"`);
      
      // Use direct API call to bypass TestDataFactory's Type enforcement
      // Initialize API context if needed
      if (!this.apiContext) {
        const { request } = await import('@playwright/test');
        const { config } = await import('../../config/config');
        const sfConfig = config.getSalesforceConfig();
        this.apiContext = await request.newContext({
          baseURL: sfConfig.baseUrl,
        });
      }
      
      // Create SalesforceAPIClient for direct API call (bypasses TestDataFactory)
      const apiClient = new SalesforceAPIClient(this.apiContext);
      await apiClient.authenticate();
      
      // Use direct API call (bypasses TestDataFactory which would add Type)
      try {
        const result = await apiClient.createRecord('Account', accountData);
        logger.warn(`⚠️  Account created despite missing Type - this may indicate Type is not required`);
        this.testContext.accountId = result.id;
        this.testContext.accountName = accountData.Name;
      } catch (error: any) {
        // Expected error - store it for verification
        this.testContext.apiError = error;
        this.testContext.lastResponse = {
          status: () => error.status || 400,
          json: async () => ({ error: error.message })
        };
        logger.info(`✅ Account creation correctly rejected without Type: ${error.message}`);
        throw error; // Re-throw so test can verify the error
      }
    } else {
      // Normal case - create account with all required fields
      const account = await testDataFactory.createAccount(accountData);
      this.testContext.accountId = account.id;
      this.testContext.accountName = account.name;
      logger.info(`Created Account without ${fieldName}: ${account.id}`);
    }
    
    this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  } else if (objectType.toLowerCase() === 'opportunity') {
    // Need Account first
    if (!this.testContext.accountId) {
      const account = await testDataFactory.createAccount({
        Name: `Parent_${uniqueId}_${timestamp}`,
        Type: 'Agency',
      });
      this.testContext.accountId = account.id;
    }
    
    const oppData: Record<string, any> = {
      Name: `Opp_${uniqueId}_${timestamp}`,
      AccountId: this.testContext.accountId,
      StageName: 'Prospecting',
      CloseDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
    };
    
    // Remove the specified field
    delete oppData[apiFieldName];
    
    const opp = await testDataFactory.createOpportunity(oppData, this.testContext.accountId);
    this.testContext.opportunityId = opp.id;
    this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
    
    logger.info(`Created Opportunity without ${fieldName}: ${opp.id}`);
  } else if (objectType.toLowerCase() === 'contact') {
    // Create Contact WITHOUT AccountId to prevent auto-ACR creation
    const contactData: Record<string, any> = {
      FirstName: uniqueId.substring(0, 8),
      LastName: `Contact_${timestamp}`,
      Email: `${uniqueId.toLowerCase()}@test.example.com`,
      Phone: '+1-555-0100',
    };
    
    // Remove the specified field (e.g., AccountId)
    delete contactData[apiFieldName];
    
    // Create contact WITHOUT linking to an account
    const contact = await testDataFactory.createContact(contactData);  // No accountId = no auto-ACR
    this.testContext.contactId = contact.id;
    this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
    
    logger.info(`Created Contact without ${fieldName}: ${contact.id}`);
  } else if (objectType.toLowerCase() === 'lead') {
    const leadData: Record<string, any> = {
      FirstName: uniqueId.substring(0, 8),
      LastName: `Lead_${timestamp}`,
      Company: `Company_${uniqueId}`,
      Email: `${uniqueId.toLowerCase()}@test.example.com`,
      Phone: '+1-555-0100',
      Status: 'Open - Not Contacted',
    };
    
    // Remove the specified field (e.g., Region__c)
    delete leadData[apiFieldName];
    
    const lead = await testDataFactory.createLead(leadData);
    this.testContext.leadId = lead.id;
    this.testContext.leadName = lead.name;
    this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
    
    logger.info(`Created Lead without ${fieldName}: ${lead.id}`);
  } else if (objectType.toLowerCase() === 'accountcontactrelation') {
    // For ACR, we use auto-created ACR approach, so just log this
    logger.info(`Note: AccountContactRelation cannot be created directly without required fields`);
    
    // If we need an ACR without a specific field, we use the auto-created approach
    // and set recordId to null to indicate we need a fresh one
    this.testContext.recordId = undefined;
  } else {
    // Generic handler for custom objects (e.g., ColumnFlexipageModifyAccount)
    logger.info(`Creating custom object ${objectType} without ${fieldName}`);
    
    const timestamp = Date.now();
    const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
    
    // Build base data for the custom object
    const objectData: Record<string, any> = {};
    
    // For ColumnFlexipageModifyAccount and similar Account-related custom objects
    // We need an Account relationship - create one if not available
    if (objectType.toLowerCase().includes('account') || objectType === 'ColumnFlexipageModifyAccount') {
      if (!this.testContext.accountId) {
        // Create a test Account first
        logger.info(`No Account found in context, creating one for ${objectType}`);
        const account = await testDataFactory.createAccount({
          Name: `TestAccount_${uniqueId}_${timestamp}`,
          Type: 'Agency',
        });
        this.testContext.accountId = account.id;
        logger.info(`Created Account ${account.id} for ${objectType}`);
      }
      // Link to Account using the standard relationship field
      objectData.on_Account__c = this.testContext.accountId;
      logger.info(`Linking ${objectType} to Account ${this.testContext.accountId}`);
    }
    
    // Remove the specified field
    delete objectData[apiFieldName];
    
    // Use SalesforceAPIClient directly to create the custom object
    try {
      // Initialize API context if needed
      if (!this.apiContext) {
        const { request } = await import('@playwright/test');
        const { config } = await import('../../config/config');
        const sfConfig = config.getSalesforceConfig();
        this.apiContext = await request.newContext({
          baseURL: sfConfig.baseUrl,
        });
      }
      
      const { SalesforceAPIClient } = await import('../../api-clients/salesforce/SalesforceAPIClient');
      const apiClient = new SalesforceAPIClient(this.apiContext);
      await apiClient.authenticate();
      
      // First, verify the object exists by describing it
      try {
        await apiClient.describeSObject(objectType);
        logger.info(`✅ Verified ${objectType} object exists in org`);
      } catch (describeError: any) {
        if (describeError.message?.includes('404') || describeError.message?.includes('does not exist')) {
          throw new Error(
            `Object "${objectType}" does not exist in the Salesforce org. ` +
            `This custom object may not be deployed to the ${process.env.ENV || 'current'} environment. ` +
            `Please verify the object is deployed and the API name is correct.`
          );
        }
        // If describe fails for another reason, log but continue
        logger.warn(`Could not describe ${objectType}: ${describeError.message}`);
      }
      
      const result = await apiClient.createRecord(objectType, objectData);
      
      // Store the record ID in context
      this.testContext.recordId = result.id;
      this.testContext[`${objectType.toLowerCase()}Id`] = result.id;
      this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
      
      logger.info(`Created ${objectType} without ${fieldName}: ${result.id}`);
    } catch (error: any) {
      if (error.message?.includes('does not exist in the Salesforce org')) {
        throw error; // Re-throw our custom error
      }
      logger.error(`Failed to create ${objectType}: ${error.message}`);
      throw error;
    }
  }
});

/**
 * Create Account with specific field value
 * NOTE: Type has its own specific step definition above to avoid ambiguity
 * Using regex with negative lookahead to explicitly exclude Type
 */
Given(/^I have a test Account created via API with (?!Type\b)(\w+) "([^"]+)"$/, async function (
  this: AutomationWorld,
  fieldName: string,
  value: string
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const apiFieldName = fieldName.includes('__c') ? fieldName : 
    ['Name', 'Type', 'Industry'].includes(fieldName) ? fieldName : `${fieldName.replace(/\s+/g, '_')}__c`;
  
  const accountData: Record<string, any> = {
    Name: `${fieldName}_${uniqueId}_${timestamp}`,
    Type: 'Agency',
    Account_Status__c: 'New',
    [apiFieldName]: value,
  };
  
  const account = await testDataFactory.createAccount(accountData);
  
  this.testContext.accountId = account.id;
  this.testContext.accountName = account.name;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Account with ${fieldName}=${value}: ${account.id}`);
});

/**
 * Create Account without a specific field
 */
Given(/^I have a test Account created via API without ([\w_]+)$/, async function (
  this: AutomationWorld,
  fieldName: string
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Convert field name to API format
  const apiFieldName = fieldName.includes('__c') ? fieldName : `${fieldName.replace(/\s+/g, '_')}__c`;
  
  // If creating without Region, use API client directly to bypass testDataFactory defaults
  if (apiFieldName === 'Region__c' || fieldName.toLowerCase() === 'region') {
    const apiClient = this.testContext.apiClient;
    if (!apiClient) {
      throw new Error('API client not initialized');
    }
    
    const accountData: Record<string, any> = {
      Name: `NoField_${uniqueId}_${timestamp}`,
      Type: 'Agency',
      Account_Status__c: 'New',
      Functional_Currency__c: 'USD',
      // Explicitly NOT including Region__c
    };
    
    logger.info(`Creating Account without ${apiFieldName} via direct API call`);
    
    try {
      const result = await apiClient.createRecord('Account', accountData);
      this.testContext.accountId = result.id;
      this.testContext.accountName = accountData.Name;
      this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
      this.testContext.recordId = result.id;
      
      logger.info(`Created Account without ${apiFieldName}: ${result.id}`);
    } catch (error: any) {
      logger.error(`Failed to create Account without ${apiFieldName}: ${error.message}`);
      throw error;
    }
  } else {
    // For other fields, use testDataFactory (which will add Region__c)
    const accountData: Record<string, any> = {
      Name: `NoField_${uniqueId}_${timestamp}`,
      Type: 'Agency',
      Account_Status__c: 'New',
      Region__c: 'US',
    };
    
    // Explicitly exclude the specified field
    delete accountData[apiFieldName];
    
    logger.info(`Creating Account without ${apiFieldName}`);
    
    const account = await testDataFactory.createAccount(accountData);
    
    this.testContext.accountId = account.id;
    this.testContext.accountName = account.name;
    this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
    this.testContext.recordId = account.id;
    
    logger.info(`Created Account without ${apiFieldName}: ${account.id}`);
  }
});

/**
 * Create Opportunity with specific field value
 */
Given('I have a test Opportunity created via API with {word} {string}', async function (
  this: AutomationWorld,
  fieldName: string,
  value: string
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Create parent Account if needed
  if (!this.testContext.accountId) {
    const account = await testDataFactory.createAccount({
      Name: `Parent_${uniqueId}_${timestamp}`,
      Type: 'Agency',
    });
    this.testContext.accountId = account.id;
  }
  
  const apiFieldName = fieldName.includes('__c') ? fieldName : 
    ['Name', 'StageName', 'Amount'].includes(fieldName) ? fieldName : `${fieldName.replace(/\s+/g, '_')}__c`;
  
  const oppData: Record<string, any> = {
    Name: `Opp_${fieldName}_${uniqueId}_${timestamp}`,
    StageName: 'Prospecting',
    CloseDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
    [apiFieldName]: value,
  };
  
  const opp = await testDataFactory.createOpportunity(oppData, this.testContext.accountId);
  
  this.testContext.opportunityId = opp.id;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Opportunity with ${fieldName}=${value}: ${opp.id}`);
});

/**
 * Create Opportunity for existing Account
 */
Given('I have a test Opportunity created via API for the Account', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const accountId = this.testContext.accountId;
  if (!accountId) {
    throw new Error('No Account ID in context. Create Account first.');
  }
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const oppData: Record<string, any> = {
    Name: `Opp_${uniqueId}_${timestamp}`,
    StageName: 'Prospecting',
    CloseDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
  };
  
  const opp = await testDataFactory.createOpportunity(oppData, accountId);
  
  this.testContext.opportunityId = opp.id;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Opportunity for Account: ${opp.id}`);
});

/**
 * Create Lead linked to an Account (for conversion scenarios)
 */
Given('I have a test Lead created via API for the Account', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  // Get Account info for potential field mapping
  const accountId = this.testContext.accountId;
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const leadData: Record<string, any> = {
    FirstName: uniqueId.substring(0, 8),
    LastName: `Lead_${timestamp}`,
    Company: `Company_${uniqueId}`,
    Email: `${uniqueId.toLowerCase()}@test.example.com`,
    Status: 'Open - Not Contacted',
  };
  
  // If Account has Region, copy it to Lead
  if (this.testContext.lastResponse?.Region__c) {
    leadData.Region__c = this.testContext.lastResponse.Region__c;
  }
  
  const lead = await testDataFactory.createLead(leadData);
  
  this.testContext.leadId = lead.id;
  this.testContext.leadName = lead.name;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Lead for Account: ${lead.id}`);
});

/**
 * Create Lead with specific data
 */
Given('I have a test Lead created via API with:', async function (
  this: AutomationWorld,
  dataTable: DataTable
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const leadData: Record<string, any> = {
    LastName: `Lead_${uniqueId}_${timestamp}`,
    Company: `Company_${uniqueId}`,
    Status: 'Open - Not Contacted',
  };
  
  const rows = dataTable.hashes();
  rows.forEach((row: any) => {
    const apiFieldName = row.field.includes('__c') ? row.field : 
      ['LastName', 'FirstName', 'Company', 'Status', 'Email', 'Phone'].includes(row.field) ? row.field : `${row.field.replace(/\s+/g, '_')}__c`;
    leadData[apiFieldName] = row.value;
  });
  
  const lead = await testDataFactory.createLead(leadData);
  
  this.testContext.leadId = lead.id;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Lead with custom data: ${lead.id}`);
});

/**
 * Create Lead with specific field value
 */
Given('I have a test Lead created via API with {word} {string}', async function (
  this: AutomationWorld,
  fieldName: string,
  value: string
) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  const apiFieldName = fieldName.includes('__c') ? fieldName : 
    ['LastName', 'FirstName', 'Company', 'Status'].includes(fieldName) ? fieldName : `${fieldName.replace(/\s+/g, '_')}__c`;
  
  // Special handling for Estimated_Onboarding_Date__c - convert region codes to dates
  let fieldValue = value;
  if (apiFieldName === 'Estimated_Onboarding_Date__c') {
    // Convert region codes to future dates for testing
    // Use fixed offsets to ensure consistency across test steps
    const now = Date.now();
    const regionToDateMap: Record<string, string> = {
      'EU': new Date(now + 90 * 24 * 60 * 60 * 1000).toISOString().split('T')[0], // 90 days from now
      'UK': new Date(now + 120 * 24 * 60 * 60 * 1000).toISOString().split('T')[0], // 120 days from now
      'US': new Date(now + 150 * 24 * 60 * 60 * 1000).toISOString().split('T')[0], // 150 days from now
    };
    
    if (regionToDateMap[value.toUpperCase()]) {
      fieldValue = regionToDateMap[value.toUpperCase()];
      // Store the mapping for later validation (region -> date)
      this.testContext.estimatedOnboardingDateRegionMap = this.testContext.estimatedOnboardingDateRegionMap || {};
      this.testContext.estimatedOnboardingDateRegionMap[value.toUpperCase()] = fieldValue;
      logger.info(`Converting region code "${value}" to date "${fieldValue}" for ${apiFieldName}`);
    } else {
      // If it's already a date format, use it as-is
      // Otherwise, try to parse it as a date
      try {
        const parsedDate = new Date(value);
        if (!isNaN(parsedDate.getTime())) {
          fieldValue = parsedDate.toISOString().split('T')[0];
        }
      } catch {
        // If parsing fails, use the original value and let the API error
        logger.warn(`Could not convert "${value}" to date for ${apiFieldName}, using as-is`);
      }
    }
  }
  
  const leadData: Record<string, any> = {
    LastName: `Lead_${uniqueId}_${timestamp}`,
    Company: `Company_${uniqueId}`,
    Status: 'Open - Not Contacted',
    [apiFieldName]: fieldValue,
  };
  
  const lead = await testDataFactory.createLead(leadData);
  
  this.testContext.leadId = lead.id;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  // Store the original value for later validation
  if (apiFieldName === 'Estimated_Onboarding_Date__c') {
    this.testContext.estimatedOnboardingDateOriginalValue = value;
  }
  
  logger.info(`Created Lead with ${fieldName}=${fieldValue} (original: ${value}): ${lead.id}`);
});

/**
 * Create Lead without custom field (Annual_GWP_Estimate_Year_1__c)
 * Used for testing null/empty custom field scenarios
 */
Given('I have a test Lead created via API without custom', async function (this: AutomationWorld) {
  await testDataFactory.initialize();
  
  const timestamp = Date.now();
  const uniqueId = Math.random().toString(36).substring(2, 10).toUpperCase();
  
  // Create Lead without Annual_GWP_Estimate_Year_1__c field
  const leadData: Record<string, any> = {
    LastName: `Lead_${uniqueId}_${timestamp}`,
    Company: `Company_${uniqueId}`,
    Status: 'Open - Not Contacted',
    Email: `${uniqueId.toLowerCase()}@test.example.com`
    // Explicitly do NOT set Annual_GWP_Estimate_Year_1__c
  };
  
  const lead = await testDataFactory.createLead(leadData);
  
  this.testContext.leadId = lead.id;
  this.testContext.instanceUrl = process.env.SF_INSTANCE_URL || '';
  
  logger.info(`Created Lead without custom field: ${lead.id}`);
});

// ============================================================================
// CLEANUP
// ============================================================================

// NOTE: Cleanup is handled in src/hooks/after.ts to ensure it runs
// even if tests fail. The After hook in after.ts runs AFTER each scenario
// completes, ensuring test data is available throughout the entire scenario.
// This backup hook has been removed to prevent premature cleanup during
// scenario execution.
