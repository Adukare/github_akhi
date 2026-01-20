import { APIRequestContext } from '@playwright/test';
import { BaseAPIClient } from '../base/BaseAPIClient';
import { config } from '../../config/config';
import { logger } from '../../utils/logger';
import { SalesforceJWTAuth } from '../../utils/jwt-auth';

export interface SalesforceAccount {
  Name: string;
  Type?: string;
  Industry?: string;
  Phone?: string;
  Website?: string;
  [key: string]: any;
}

export interface SalesforceResponse {
  id?: string;
  success?: boolean;
  errors?: Array<{ message: string; statusCode: string }>;
  [key: string]: any;
}

export class SalesforceAPIClient extends BaseAPIClient {
  private apiVersion: string;

  constructor(apiContext: APIRequestContext) {
    const sfConfig = config.getSalesforceConfig();
    super(apiContext, sfConfig.baseUrl);
    this.apiVersion = sfConfig.apiVersion;
  }

  /**
   * Authenticate and get access token using JWT
   */
  async authenticate(): Promise<string> {
    logger.info('Authenticating with Salesforce using JWT...');

    try {
      // Use JWT authentication
      const authResult = await SalesforceJWTAuth.authenticate();
      
      this.setAccessToken(authResult.accessToken);
      this.baseURL = authResult.instanceUrl;

      logger.info('JWT authentication successful');
      return authResult.accessToken;
    } catch (error: any) {
      logger.error(`JWT authentication error: ${error.message}`);
      const envName = config.getEnvironment();
      throw new Error(
        `JWT authentication failed. Please configure JWT credentials in src/config/env/.env.${envName}. Error: ${error.message}`
      );
    }
  }

  /**
   * Get API endpoint URL
   */
  private getAPIEndpoint(path: string): string {
    // Strip 'v' prefix from API version if present (e.g., "v60.0" -> "60.0")
    const apiVersion = this.apiVersion.startsWith('v') ? this.apiVersion.substring(1) : this.apiVersion;
    return `/services/data/${apiVersion}${path}`;
  }

  /**
   * Create a record
   */
  async createRecord(sobjectType: string, record: Record<string, any>): Promise<SalesforceResponse> {
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/`);
    logger.info(`Creating ${sobjectType} record`);
    logger.debug(`Request payload: ${JSON.stringify(record, null, 2)}`);

    const response = await this.post(endpoint, record);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      let errorMessage = errorText;
      try {
        const errorData = JSON.parse(errorText);
        // Salesforce returns array of errors
        if (Array.isArray(errorData)) {
          errorMessage = errorData.map((e: any) => e.message || JSON.stringify(e)).join('; ');
        } else if (errorData.message) {
          errorMessage = errorData.message;
        } else if (errorData.errors) {
          errorMessage = JSON.stringify(errorData.errors);
        }
      } catch {
        // Keep original text if not JSON
      }
      throw new Error(`Failed to create record: ${errorMessage}`);
    }

    return await this.parseJSON<SalesforceResponse>(response);
  }

  /**
   * Get a record by ID
   */
  async getRecord(sobjectType: string, recordId: string): Promise<SalesforceResponse> {
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/${recordId}`);
    logger.info(`Getting ${sobjectType} record: ${recordId}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get record: ${errorText}`);
    }

    return await this.parseJSON<SalesforceResponse>(response);
  }

  /**
   * Update a record
   */
  async updateRecord(
    sobjectType: string,
    recordId: string,
    record: Record<string, any>
  ): Promise<void> {
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/${recordId}`);
    logger.info(`Updating ${sobjectType} record: ${recordId}`);

    const response = await this.patch(endpoint, record);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to update record: ${errorText}`);
    }
  }

  /**
   * Delete a record
   */
  async deleteRecord(sobjectType: string, recordId: string): Promise<void> {
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/${recordId}`);
    logger.info(`Deleting ${sobjectType} record: ${recordId}`);

    const response = await this.delete(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to delete record: ${errorText}`);
    }
  }

  /**
   * Query records using SOQL
   */
  async query(soql: string): Promise<SalesforceResponse> {
    const endpoint = this.getAPIEndpoint(`/query/`);
    logger.info(`Executing SOQL query: ${soql.replace(/\s+/g, ' ').trim()}`);

    // URL encode the SOQL query properly
    const encodedSoql = encodeURIComponent(soql.replace(/\s+/g, ' ').trim());

    const response = await this.get(endpoint, {
      params: { q: encodedSoql },
    });

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Query failed: ${errorText}`);
    }

    return await this.parseJSON<SalesforceResponse>(response);
  }

  /**
   * PATCH request (for updates)
   */
  private async patch(
    endpoint: string,
    data?: any,
    options: any = {}
  ): Promise<any> {
    const url = `${this.baseURL}${endpoint}`;
    logger.info(`PATCH ${url}`);

    const response = await this.apiContext.fetch(url, {
      method: 'PATCH',
      headers: { ...this.getDefaultHeaders(), ...options.headers },
      data,
      timeout: options.timeout || this.timeouts.api,
    });

    logger.debug(`Response status: ${response.status}`);
    return response;
  }

  /**
   * Create an Account
   */
  async createAccount(account: SalesforceAccount): Promise<SalesforceResponse> {
    return await this.createRecord('Account', account);
  }

  /**
   * Get Account by ID
   */
  async getAccount(accountId: string): Promise<SalesforceResponse> {
    return await this.getRecord('Account', accountId);
  }

  /**
   * Find Account by Name
   */
  async findAccountByName(accountName: string): Promise<SalesforceResponse | null> {
    const soql = `SELECT Id, Name FROM Account WHERE Name = '${accountName}' LIMIT 1`;
    const result = await this.query(soql);

    if (result.records && result.records.length > 0) {
      return result.records[0];
    }

    return null;
  }

  /**
   * Delete Account by Name (idempotent)
   */
  async deleteAccountByName(accountName: string): Promise<void> {
    const account = await this.findAccountByName(accountName);
    if (account && account.Id) {
      await this.deleteRecord('Account', account.Id);
      logger.info(`Deleted existing account: ${accountName}`);
    }
  }

  /**
   * Describe an SObject to get field metadata
   * Used for verifying field existence and FLS
   */
  async describeSObject(sobjectType: string): Promise<any> {
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/describe`);
    logger.info(`Describing SObject: ${sobjectType}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to describe ${sobjectType}: ${errorText}`);
    }

    return await this.parseJSON(response);
  }

  /**
   * Get a record by ID with specific fields
   */
  async getRecordWithFields(
    sobjectType: string, 
    recordId: string, 
    fields: string[]
  ): Promise<SalesforceResponse> {
    const fieldsParam = fields.join(',');
    const endpoint = this.getAPIEndpoint(`/sobjects/${sobjectType}/${recordId}?fields=${fieldsParam}`);
    logger.info(`Getting ${sobjectType} record ${recordId} with fields: ${fieldsParam}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get record: ${errorText}`);
    }

    return await this.parseJSON<SalesforceResponse>(response);
  }

  /**
   * Convert a Lead to Opportunity, Account, and Contact
   * @param leadId The ID of the Lead to convert
   * @param options Conversion options
   * @returns Conversion result with opportunityId, accountId, contactId
   */
  async convertLead(
    leadId: string,
    options: {
      convertedStatus?: string;
      doNotCreateOpportunity?: boolean;
      opportunityName?: string;
      overwriteLeadSource?: boolean;
      accountId?: string;
      contactId?: string;
      ownerId?: string;
    } = {}
  ): Promise<{
    success: boolean;
    opportunityId?: string;
    accountId?: string;
    contactId?: string;
    errors?: Array<{ message: string; statusCode: string }>;
  }> {
    // Verify Lead exists using SOQL (more reliable than getRecord)
    try {
      const soql = `SELECT Id, Status, IsConverted FROM Lead WHERE Id = '${leadId}' LIMIT 1`;
      const queryResult = await this.query(soql);
      if (queryResult.records && queryResult.records.length > 0) {
        const lead = queryResult.records[0];
        logger.debug(`Lead verified: Status=${lead.Status}, IsConverted=${lead.IsConverted}`);
        if (lead.IsConverted) {
          throw new Error(`Lead ${leadId} is already converted`);
        }
      } else {
        logger.warn(`Lead ${leadId} not found via SOQL query`);
      }
    } catch (error: any) {
      if (error.message?.includes('already converted')) {
        throw error;
      }
      logger.warn(`Could not verify Lead ${leadId} before conversion: ${error.message}`);
    }

    // Use API version 58.0 for Lead conversion (same as TestDataFactory uses)
    // API version 60.0 may not support Lead conversion endpoint
    const convertApiVersion = '58.0';
    const endpoint = `/services/data/${convertApiVersion}/sobjects/Lead/${leadId}/convert`;
    logger.info(`Converting Lead ${leadId} to Opportunity`);
    logger.debug(`Using endpoint: ${endpoint} (API version ${convertApiVersion})`);

    const payload = {
      convertedStatus: options.convertedStatus || 'Qualified',
      doNotCreateOpportunity: options.doNotCreateOpportunity || false,
      opportunityName: options.opportunityName || `Test Opportunity ${Date.now()}`,
      overwriteLeadSource: options.overwriteLeadSource || false,
      ...(options.accountId && { accountId: options.accountId }),
      ...(options.contactId && { contactId: options.contactId }),
      ...(options.ownerId && { ownerId: options.ownerId }),
    };

    logger.debug(`Conversion payload: ${JSON.stringify(payload, null, 2)}`);

    const response = await this.post(endpoint, payload);

    if (!this.isSuccess(response)) {
      const status = response.status();
      const errorText = await response.text();
      let errorMessage = errorText;
      
      try {
        const errorData = JSON.parse(errorText);
        if (Array.isArray(errorData)) {
          errorMessage = errorData.map((e: any) => e.message || JSON.stringify(e)).join('; ');
        } else if (errorData.message) {
          errorMessage = errorData.message;
        } else if (errorData.errors) {
          errorMessage = JSON.stringify(errorData.errors);
        }
      } catch {
        // Keep original text if not JSON
      }
      
      // Provide more helpful error message for 404
      if (status === 404) {
        throw new Error(
          `Failed to convert Lead: The convert endpoint returned 404. ` +
          `Possible causes: (1) API user lacks "Convert Leads" permission, ` +
          `(2) Lead conversion via API is disabled in org settings, ` +
          `(3) The Lead ${leadId} does not exist or is not accessible, ` +
          `(4) API version ${convertApiVersion} endpoint format issue. ` +
          `Original error: ${errorMessage}. ` +
          `Please verify: User has "Convert Leads" permission and Lead conversion is enabled for API.`
        );
      }
      
      throw new Error(`Failed to convert Lead: ${errorMessage}`);
    }

    const result = await this.parseJSON<{
      success: boolean;
      opportunityId?: string;
      accountId?: string;
      contactId?: string;
      errors?: Array<{ message: string; statusCode: string }>;
    }>(response);

    logger.info(`✅ Lead converted successfully. Opportunity: ${result.opportunityId}, Account: ${result.accountId}, Contact: ${result.contactId}`);
    return result;
  }
}

