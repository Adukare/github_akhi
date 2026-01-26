/**
 * Common Platform Event Step Definitions
 * Shared steps for Platform Event tests across different work items (SF-596, SF-599, SF-600, SF-606)
 * 
 * These steps are generic and work with any Platform Event type (Account__e, Contact__e, etc.)
 * Work item-specific steps should be in their respective files (sf-596-platform-events.steps.ts, etc.)
 */

import { Given, When, Then } from '@cucumber/cucumber';
import { AutomationWorld } from '../../hooks/world';
import { SalesforceAPIClient } from '../../api-clients/salesforce/SalesforceAPIClient';
import { SalesforceStreamingClient } from '../../utils/salesforce-streaming-client';
import { logger } from '../../utils/logger';

// ═══════════════════════════════════════════════════════════════════════════
// INTERFACE: Generic Platform Event Structure
// ═══════════════════════════════════════════════════════════════════════════

export interface PlatformEvent {
  Id: string;
  CreatedDate: string;
  CreatedById: string;
  RecordId__c: string;
  Identifier__c: string;
  EventUuid: string;
  ReplayId: string;
  EventApiName: string;
}

// ═══════════════════════════════════════════════════════════════════════════
// STREAMING API STEPS: Real-time Platform Event Subscription (Generic)
// ═══════════════════════════════════════════════════════════════════════════

/**
 * Generic Platform Event subscription step
 * Usage: Given I subscribe to {eventType} Platform Events
 * Example: Given I subscribe to Account Platform Events
 *          Given I subscribe to Contact Platform Events
 */
Given(/^I subscribe to (.+) Platform Events$/, async function (this: AutomationWorld, eventType: string) {
  const apiClient = this.testContext.apiClient as SalesforceAPIClient;
  if (!apiClient) {
    throw new Error('API client not initialized.');
  }

  // Map event type to channel name
  const eventChannelMap: Record<string, string> = {
    'Account': '/event/Account__e',
    'Contact': '/event/Contact__e',
    'Account Team Member': '/event/AccountTeamMember__e',
    'Country': '/event/Country__e',
  };

  const channel = eventChannelMap[eventType] || `/event/${eventType.replace(/\s+/g, '')}__e`;
  
  // Get access token and instance URL from SalesforceJWTAuth
  try {
    const { SalesforceJWTAuth } = await import('../../utils/jwt-auth');
    const authResult = await SalesforceJWTAuth.authenticate();
    
    const accessToken = authResult.accessToken;
    const instanceUrl = authResult.instanceUrl;

    if (!accessToken || !instanceUrl) {
      throw new Error('Failed to get access token or instance URL from authentication.');
    }

    try {
      // Create streaming client
      const streamingClient = new SalesforceStreamingClient(apiClient, accessToken, instanceUrl);
      
      // Connect and subscribe
      await streamingClient.connect();
      await streamingClient.subscribe(channel);

      // Store in test context
      this.testContext.streamingClient = streamingClient;
      this.testContext.platformEventType = eventType;

      logger.info(`✅ Subscribed to ${eventType} Platform Events via Streaming API`);
    } catch (error: any) {
      logger.error(`❌ Failed to subscribe to Platform Events: ${error.message}`);
      // Clean up on error
      if (this.testContext.streamingClient) {
        try {
          await (this.testContext.streamingClient as SalesforceStreamingClient).disconnect();
        } catch (cleanupError: any) {
          logger.warn(`Failed to cleanup streaming client: ${cleanupError.message}`);
        }
        this.testContext.streamingClient = null;
      }
      throw error;
    }
  } catch (error: any) {
    logger.error(`❌ Failed to authenticate for Streaming API: ${error.message}`);
    throw error;
  }
});

/**
 * Generic Platform Event unsubscription step
 * Usage: Given I unsubscribe from {eventType} Platform Events
 */
Given(/^I unsubscribe from (.+) Platform Events$/, async function (this: AutomationWorld, eventType: string) {
  const streamingClient = this.testContext.streamingClient as SalesforceStreamingClient;
  if (streamingClient) {
    try {
      await streamingClient.disconnect();
      logger.info(`✅ Unsubscribed from ${eventType} Platform Events`);
    } catch (error: any) {
      logger.warn(`⚠️  Error disconnecting streaming client: ${error.message}`);
    }
    this.testContext.streamingClient = null;
    this.testContext.platformEventType = null;
  }
});

// ═══════════════════════════════════════════════════════════════════════════
// WHEN STEPS: Wait for Platform Events (Generic)
// ═══════════════════════════════════════════════════════════════════════════

When('I wait {int} seconds for Platform Event to be published', async function (
  this: AutomationWorld,
  waitSeconds: number
) {
  const waitTime = waitSeconds * 1000;
  logger.info(`⏳ Waiting ${waitSeconds} seconds for Platform Event to be published...`);
  await new Promise(resolve => setTimeout(resolve, waitTime));
  logger.info(`✅ Wait complete`);
});

// ═══════════════════════════════════════════════════════════════════════════
// THEN STEPS: Verify Platform Events (Generic)
// ═══════════════════════════════════════════════════════════════════════════

/**
 * Generic step to receive Platform Event within timeout
 * Usage: Then I should receive a/an {eventType} Platform Event within {int} seconds
 * Matches both "a Account" and "an Account" patterns
 */
Then(/^I should receive (?:a|an) (.+) Platform Event within (\d+) seconds$/, async function (
  this: AutomationWorld,
  eventType: string,
  timeoutSeconds: string
) {
  const timeoutSecondsNum = parseInt(timeoutSeconds, 10);
  const streamingClient = this.testContext.streamingClient as SalesforceStreamingClient;
  if (!streamingClient) {
    throw new Error('Streaming client not initialized.');
  }

  // Get record ID from context (could be accountId, contactId, countryId, etc.)
  const recordId = this.testContext.accountId || 
                   this.testContext.contactId || 
                   this.testContext.accountTeamMemberId ||
                   this.testContext.countryId ||
                   this.testContext.recordId;

  if (!recordId) {
    throw new Error(`${eventType} ID not found in test context.`);
  }

  try {
    logger.info(`⏳ Waiting for Platform Event for ${eventType} ${recordId} (timeout: ${timeoutSecondsNum}s)...`);

    const event = await streamingClient.waitForEvent(
      {
        recordId: recordId,
      },
      timeoutSecondsNum * 1000
    );

    // Convert to PlatformEvent format
    const platformEvent: PlatformEvent = {
      Id: event.event.EventUuid,
      CreatedDate: event.payload.CreatedDate,
      CreatedById: event.payload.CreatedById,
      RecordId__c: event.payload.RecordId__c,
      Identifier__c: event.payload.Identifier__c,
      EventUuid: event.event.EventUuid,
      ReplayId: event.event.replayId.toString(),
      EventApiName: event.event.EventApiName,
    };

    this.testContext.platformEvents = [platformEvent];
    this.testContext.latestPlatformEvent = platformEvent;

    logger.info(`✅ Received Platform Event via Streaming API`);
  } catch (error: any) {
    logger.error(`❌ Failed to receive Platform Event: ${error.message}`);
    throw error;
  }
});

/**
 * Generic step to receive Platform Event with specific Identifier__c
 * Usage: Then I should receive a/an {eventType} Platform Event within {int} seconds with Identifier__c = {string}
 * Matches both "a Account" and "an Account" patterns
 */
Then(/^I should receive (?:a|an) (.+) Platform Event within (\d+) seconds with Identifier__c = "(.+)"$/, async function (
  this: AutomationWorld,
  eventType: string,
  timeoutSeconds: string,
  expectedIdentifier: string
) {
  const timeoutSecondsNum = parseInt(timeoutSeconds, 10);
  const streamingClient = this.testContext.streamingClient as SalesforceStreamingClient;
  if (!streamingClient) {
    throw new Error('Streaming client not initialized. Subscribe to events first.');
  }

  // Get record ID from context
  const recordId = this.testContext.accountId || 
                   this.testContext.contactId || 
                   this.testContext.accountTeamMemberId ||
                   this.testContext.recordId;

  if (!recordId) {
    throw new Error(`${eventType} ID not found in test context.`);
  }

  // Map event type to EventApiName
  const eventApiNameMap: Record<string, string> = {
    'Account': 'Account__e',
    'Contact': 'Contact__e',
    'Account Team Member': 'AccountTeamMember__e',
    'Country': 'Country__e',
  };

  const eventApiName = eventApiNameMap[eventType] || `${eventType.replace(/\s+/g, '')}__e`;

  logger.info(`⏳ Waiting for ${eventType} Platform Event with Identifier__c="${expectedIdentifier}" for ${eventType} ID: ${recordId} via Streaming API (timeout: ${timeoutSecondsNum}s)`);

  try {
    // Wait for event with specific identifier
    const event = await streamingClient.waitForEvent(
      {
        recordId: recordId,
        identifier: expectedIdentifier,
        eventApiName: eventApiName,
      },
      timeoutSecondsNum * 1000
    );

    // Convert to PlatformEvent format
    const platformEvent: PlatformEvent = {
      Id: event.event.EventUuid,
      CreatedDate: event.payload.CreatedDate,
      CreatedById: event.payload.CreatedById,
      RecordId__c: event.payload.RecordId__c,
      Identifier__c: event.payload.Identifier__c,
      EventUuid: event.event.EventUuid,
      ReplayId: event.event.replayId.toString(),
      EventApiName: event.event.EventApiName,
    };

    this.testContext.platformEvents = [platformEvent];
    this.testContext.latestPlatformEvent = platformEvent;

    logger.info(`✅ Received matching Platform Event for ${eventType} ID: ${recordId} with Identifier__c="${expectedIdentifier}"`);
    logger.info(`   EventUuid: ${event.event.EventUuid}`);
    logger.info(`   ReplayId: ${event.event.replayId}`);
  } catch (error: any) {
    logger.error(`❌ Failed to receive Platform Event with Identifier__c="${expectedIdentifier}": ${error.message}`);
    throw error;
  }
});

/**
 * Generic step to verify Platform Event action
 * Usage: Then the event action is {string}
 */
Then('the event action is {string}', async function (this: AutomationWorld, expectedAction: string) {
  const events = this.testContext.platformEvents || [];
  if (events.length === 0) {
    throw new Error(`❌ No Platform Event found. Expected event with Identifier__c = "${expectedAction}".`);
  }

  const latestEvent = events[0] as PlatformEvent;
  const actualAction = latestEvent.Identifier__c?.toLowerCase();
  const expectedActionLower = expectedAction.toLowerCase();

  if (actualAction !== expectedActionLower) {
    throw new Error(
      `❌ Platform Event action mismatch. Expected "${expectedAction}", but got "${latestEvent.Identifier__c}"`
    );
  }

  logger.info(`✅ Platform Event action matches: "${expectedAction}"`);
});

/**
 * Generic step to verify Platform Event includes Record ID
 * Usage: Then the event includes the Record ID
 */
Then('the event includes the Record ID', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  // Get record ID from context (could be accountId, contactId, countryId, etc.)
  const recordId = this.testContext.accountId || 
                   this.testContext.contactId || 
                   this.testContext.accountTeamMemberId ||
                   this.testContext.countryId ||
                   this.testContext.recordId;

  if (!recordId) {
    throw new Error('Record ID not found in test context.');
  }

  if (latestEvent.RecordId__c !== recordId) {
    throw new Error(
      `❌ Platform Event RecordId__c mismatch. Expected "${recordId}", but got "${latestEvent.RecordId__c}"`
    );
  }

  logger.info(`✅ Platform Event includes Record ID: ${latestEvent.RecordId__c}`);
});

/**
 * Generic step to verify Platform Event includes unique event identifier
 * Usage: Then the event includes a unique event identifier
 */
Then('the event includes a unique event identifier', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (!latestEvent.EventUuid || latestEvent.EventUuid.trim() === '') {
    throw new Error('❌ Platform Event missing unique event identifier (EventUuid).');
  }

  logger.info(`✅ Platform Event includes unique event identifier: ${latestEvent.EventUuid}`);
});

/**
 * Generic step to verify Platform Event metadata fields
 */
Then('the event should include a unique EventUuid', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (!latestEvent.EventUuid || latestEvent.EventUuid.trim() === '') {
    throw new Error('❌ Platform Event missing EventUuid field.');
  }

  logger.info(`✅ Platform Event includes EventUuid: ${latestEvent.EventUuid}`);
});

Then('the event should include a CreatedDate timestamp', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (!latestEvent.CreatedDate) {
    throw new Error('❌ Platform Event missing CreatedDate field.');
  }

  // Verify timestamp is recent (within last 10 minutes)
  const eventTime = new Date(latestEvent.CreatedDate);
  const now = new Date();
  const diffMinutes = (now.getTime() - eventTime.getTime()) / 1000 / 60;

  if (diffMinutes > 10) {
    throw new Error(
      `❌ Platform Event timestamp is too old: ${diffMinutes.toFixed(2)} minutes ago. ` +
      `Expected event within last 10 minutes.`
    );
  }

  logger.info(`✅ Platform Event includes valid CreatedDate: ${latestEvent.CreatedDate} (${diffMinutes.toFixed(2)} minutes ago)`);
});

Then('the event should include ReplayId', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (!latestEvent.ReplayId) {
    throw new Error('❌ Platform Event missing ReplayId field.');
  }

  logger.info(`✅ Platform Event includes ReplayId: ${latestEvent.ReplayId}`);
});

Then('the event includes an event timestamp', async function (this: AutomationWorld) {
  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (!latestEvent.CreatedDate || latestEvent.CreatedDate.trim() === '') {
    throw new Error('❌ Platform Event missing CreatedDate timestamp.');
  }

  logger.info(`✅ Platform Event includes event timestamp: ${latestEvent.CreatedDate}`);
});

Then('the event action is populated', async function (this: AutomationWorld) {
  const events = this.testContext.platformEvents || [];
  if (events.length === 0) {
    throw new Error('No Platform Event found');
  }

  const latestEvent = events[0] as PlatformEvent;
  if (!latestEvent.Identifier__c || latestEvent.Identifier__c.trim() === '') {
    throw new Error('❌ Event action (Identifier__c) is not populated');
  }

  logger.info(`✅ Event action is populated: "${latestEvent.Identifier__c}"`);
});

/**
 * Generic step to verify no Platform Event is published
 * Usage: Then no {eventType} Platform Event is published
 */
/**
 * Generic step to verify a Platform Event is published
 * Usage: Then a/an {eventType} Platform Event is published
 * Matches both "a Account" and "an Account" patterns
 */
Then(/^(?:a|an) (.+) Platform Event is published$/, async function (this: AutomationWorld, eventType: string) {
  // Use events already received via Streaming API (if available)
  let events = this.testContext.platformEvents || [];
  let latestEvent = this.testContext.latestPlatformEvent;

  // If no events from previous step, and we have a streaming client, try waiting for event
  if (events.length === 0 && this.testContext.streamingClient) {
    const streamingClient = this.testContext.streamingClient as SalesforceStreamingClient;
    
    // Get record ID from context (could be accountId, contactId, accountTeamMemberId, etc.)
    const recordId = this.testContext.accountId || 
                     this.testContext.contactId || 
                     this.testContext.accountTeamMemberId ||
                     this.testContext.countryId ||
                     this.testContext.recordId;
    
    if (recordId) {
      try {
        logger.info(`⏳ Waiting for ${eventType} Platform Event via Streaming API (timeout: 10s)...`);
        const event = await streamingClient.waitForEvent(
          { recordId: recordId },
          10000 // 10 seconds
        );

        // Convert to PlatformEvent format
        const platformEvent: PlatformEvent = {
          Id: event.event.EventUuid,
          CreatedDate: event.payload.CreatedDate,
          CreatedById: event.payload.CreatedById,
          RecordId__c: event.payload.RecordId__c,
          Identifier__c: event.payload.Identifier__c,
          EventUuid: event.event.EventUuid,
          ReplayId: event.event.replayId.toString(),
          EventApiName: event.event.EventApiName,
        };

        events = [platformEvent];
        latestEvent = platformEvent;
        this.testContext.platformEvents = events;
        this.testContext.latestPlatformEvent = latestEvent;
      } catch (streamingError: any) {
        logger.warn(`⚠️  Streaming API failed: ${streamingError.message}`);
      }
    }
  }

  if (events.length === 0) {
    // Streaming API is the only way to verify events in this environment
    logger.warn(`⚠️  No ${eventType} Platform Events found via Streaming API.`);
    logger.warn(`   To verify events, subscribe to Streaming API BEFORE the event is published.`);
    throw new Error(
      `No ${eventType} Platform Event found. Platform Events must be verified via Streaming API ` +
      '(subscribe BEFORE the event is published).'
    );
  }

  logger.info(`✅ ${eventType} Platform Event is published (${events.length} event(s) found)`);
  if (latestEvent) {
    logger.info(`   Event ID: ${latestEvent.Id}`);
    logger.info(`   RecordId__c: ${latestEvent.RecordId__c}`);
    logger.info(`   Identifier__c: ${latestEvent.Identifier__c}`);
    logger.info(`   CreatedDate: ${latestEvent.CreatedDate}`);
  }
});

Then(/^no (.+) Platform Event is published$/, async function (this: AutomationWorld, eventType: string) {
  const events = this.testContext.platformEvents || [];
  if (events.length > 0) {
    throw new Error(`❌ Found ${events.length} Platform Event(s), but expected none.`);
  }
  logger.info(`✅ No ${eventType} Platform Event published (as expected)`);
});

Then(/^no (.+) Platform Event should be published$/, async function (this: AutomationWorld, eventType: string) {
  const events = this.testContext.platformEvents || [];
  
  if (events.length > 0) {
    const latestEvent = events[0] as PlatformEvent;
    throw new Error(
      `❌ Unexpected Platform Event found. Expected no events, but found ${events.length} event(s). ` +
      `Latest event: ${latestEvent.Identifier__c} at ${latestEvent.CreatedDate}`
    );
  }

  logger.info(`✅ Verified: No ${eventType} Platform Event published (as expected)`);
});

Then(/^a (.+) Platform Event should be published$/, async function (this: AutomationWorld, eventType: string) {
  const events = this.testContext.platformEvents || [];
  
  if (events.length === 0) {
    throw new Error(`❌ No ${eventType} Platform Event found. Expected at least one event to be published.`);
  }

  const latestEvent = events[0] as PlatformEvent;
  logger.info(`✅ ${eventType} Platform Event verified:`);
  logger.info(`   Event ID: ${latestEvent.Id}`);
  logger.info(`   RecordId__c: ${latestEvent.RecordId__c}`);
  logger.info(`   Identifier__c: ${latestEvent.Identifier__c}`);
  logger.info(`   CreatedDate: ${latestEvent.CreatedDate}`);
});

Then(/^(?:a|an) (.+) Platform Event should be published with Identifier__c = "(.+)"$/, async function (
  this: AutomationWorld,
  eventType: string,
  expectedAction: string
) {
  const events = this.testContext.platformEvents || [];
  
  if (events.length === 0) {
    throw new Error(`❌ No ${eventType} Platform Event found. Expected event with Identifier__c = "${expectedAction}".`);
  }

  const latestEvent = events[0] as PlatformEvent;
  const actualAction = latestEvent.Identifier__c?.toLowerCase();
  const expectedActionLower = expectedAction.toLowerCase();

  if (actualAction !== expectedActionLower) {
    throw new Error(
      `❌ Platform Event action mismatch. Expected "${expectedAction}", but got "${latestEvent.Identifier__c}"`
    );
  }

  logger.info(`✅ ${eventType} Platform Event verified with Identifier__c = "${expectedAction}"`);
  logger.info(`   Event ID: ${latestEvent.Id}`);
  logger.info(`   RecordId__c: ${latestEvent.RecordId__c}`);
  logger.info(`   CreatedDate: ${latestEvent.CreatedDate}`);
});

Then(/^the event RecordId__c should match the (.+) Id$/, async function (this: AutomationWorld, entityType: string) {
  // Get record ID from context based on entity type
  let recordId: string | undefined;
  if (entityType === 'Account') {
    recordId = this.testContext.accountId;
  } else if (entityType === 'Contact') {
    recordId = this.testContext.contactId;
  } else if (entityType === 'Account Team Member') {
    recordId = this.testContext.accountTeamMemberId;
  } else if (entityType === 'Country') {
    recordId = this.testContext.countryId || this.testContext.recordId;
  } else {
    recordId = this.testContext.recordId;
  }

  if (!recordId) {
    throw new Error(`${entityType} ID not found in test context.`);
  }

  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (latestEvent.RecordId__c !== recordId) {
    throw new Error(
      `❌ Platform Event RecordId__c mismatch. Expected "${recordId}", but got "${latestEvent.RecordId__c}"`
    );
  }

  logger.info(`✅ Platform Event RecordId__c matches ${entityType} Id: ${recordId}`);
});

Then(/^the event includes the Salesforce (.+) Id$/, async function (this: AutomationWorld, entityType: string) {
  // Get record ID from context based on entity type
  let recordId: string | undefined;
  if (entityType === 'Account') {
    recordId = this.testContext.accountId;
  } else if (entityType === 'Contact') {
    recordId = this.testContext.contactId;
  } else if (entityType === 'Account Team Member') {
    recordId = this.testContext.accountTeamMemberId;
  } else if (entityType === 'Country') {
    recordId = this.testContext.countryId || this.testContext.recordId;
  } else {
    recordId = this.testContext.recordId;
  }

  if (!recordId) {
    throw new Error(`${entityType} ID not found in test context.`);
  }

  const latestEvent = this.testContext.latestPlatformEvent as PlatformEvent;
  if (!latestEvent) {
    throw new Error('No Platform Event found. Query Platform Events first.');
  }

  if (latestEvent.RecordId__c !== recordId) {
    throw new Error(
      `❌ Platform Event RecordId__c mismatch. Expected "${recordId}", but got "${latestEvent.RecordId__c}"`
    );
  }

  logger.info(`✅ Platform Event includes Salesforce ${entityType} Id: ${latestEvent.RecordId__c}`);
});

Then('no delete event is published', async function (this: AutomationWorld) {
  // Check events from test context (received via Streaming API)
  const events = this.testContext.platformEvents || [];
  const deleteEvents = events.filter((e: any) => e.Identifier__c?.toLowerCase() === 'delete');
  
  if (deleteEvents.length > 0) {
    throw new Error(`❌ Found ${deleteEvents.length} delete event(s), but none should be published`);
  }
  logger.info(`✅ No delete events found (as expected)`);
});
