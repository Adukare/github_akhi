/**
 * MuleSoft Anypoint Platform API Client
 * Extends BaseAPIClient to provide MuleSoft-specific API methods
 * Focuses on CloudHub Management API for application logs
 */

import { APIRequestContext, APIResponse } from '@playwright/test';
import { BaseAPIClient } from '../base/BaseAPIClient';
import { config } from '../../config/config';
import { logger } from '../../utils/logger';
import { MuleSoftAuth } from '../../utils/mulesoft-auth';

export interface MuleSoftApplication {
  id: string;
  name: string;
  domain: string;
  status: string;
  targetId: string;
  targetName: string;
  targetType: string;
  [key: string]: any;
}

export interface MuleSoftLogEntry {
  timestamp: string;
  level: string;
  message: string;
  logger: string;
  thread: string;
  [key: string]: any;
}

export interface MuleSoftLogResponse {
  data: MuleSoftLogEntry[];
  total: number;
  [key: string]: any;
}

export interface MuleSoftDeployment {
  id: string;
  applicationId: string;
  applicationName: string;
  status: string;
  [key: string]: any;
}

/**
 * MuleSoft Anypoint Platform API Client
 * Handles API interactions with MuleSoft Anypoint Platform
 * Primary focus: CloudHub Management API for application logs
 */
export class MuleSoftAPIClient extends BaseAPIClient {
  private organizationId?: string;
  private environmentId?: string;

  constructor(apiContext: APIRequestContext) {
    const mulesoftConfig = config.getMuleSoftConfig();
    // Application Manager API base URL (for CloudHub 2.0 Private Spaces)
    // Format: https://anypoint.mulesoft.com/amc/application-manager/api/v2
    // This is the correct endpoint for CloudHub 2.0 deployments
    // Endpoint structure: /organizations/{orgId}/environments/{envId}/deployments/{deploymentId}
    const baseUrl = mulesoftConfig.apiBaseUrl || `${mulesoftConfig.baseUrl}/amc/application-manager/api/v2`;
    super(apiContext, baseUrl);
    
    // Organization and environment IDs can be set via config or environment variables
    this.organizationId = process.env.MULESOFT_ORGANIZATION_ID || mulesoftConfig.organizationId;
    this.environmentId = process.env.MULESOFT_ENVIRONMENT_ID || mulesoftConfig.environmentId;
  }

  /**
   * Authenticate and get access token using OAuth2 client credentials
   */
  async authenticate(): Promise<string> {
    logger.info('Authenticating with MuleSoft Anypoint Platform using OAuth2 client credentials...');

    try {
      const authResult = await MuleSoftAuth.authenticate();
      this.setAccessToken(authResult.accessToken);

      logger.info('MuleSoft OAuth2 authentication successful');
      return authResult.accessToken;
    } catch (error: any) {
      logger.error(`MuleSoft authentication error: ${error.message}`);
      const envName = config.getEnvironment();
      throw new Error(
        `MuleSoft OAuth2 authentication failed. Please configure OAuth2 credentials in src/config/env/.env.${envName}. Error: ${error.message}`
      );
    }
  }

  /**
   * Override getDefaultHeaders to use MuleSoft-specific headers
   * Removes Salesforce-specific headers from base class
   */
  protected getDefaultHeaders(): Record<string, string> {
    const headers: Record<string, string> = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      // Note: We don't include 'Sforce-Duplicate-Rule-Header' from base class
    };

    if (this.accessToken) {
      headers['Authorization'] = `Bearer ${this.accessToken}`;
    }

    // Add organization ID header if available (required for some endpoints)
    if (this.organizationId) {
      headers['X-ANYPNT-ORG-ID'] = this.organizationId;
    }

    // Add environment ID header if available (required for some endpoints)
    if (this.environmentId) {
      headers['X-ANYPNT-ENV-ID'] = this.environmentId;
    }

    return headers;
  }

  /**
   * Get minimal headers (for GET requests that don't need Content-Type)
   */
  protected getMinimalHeaders(): Record<string, string> {
    const headers: Record<string, string> = {
      'Accept': 'application/json',
    };

    if (this.accessToken) {
      headers['Authorization'] = `Bearer ${this.accessToken}`;
    }

    if (this.organizationId) {
      headers['X-ANYPNT-ORG-ID'] = this.organizationId;
    }

    if (this.environmentId) {
      headers['X-ANYPNT-ENV-ID'] = this.environmentId;
    }

    return headers;
  }

  /**
   * Set organization ID (can be called after authentication if needed)
   */
  setOrganizationId(orgId: string): void {
    this.organizationId = orgId;
    logger.debug(`Organization ID set: ${orgId}`);
  }

  /**
   * Set environment ID (can be called after authentication if needed)
   */
  setEnvironmentId(envId: string): void {
    this.environmentId = envId;
    logger.debug(`Environment ID set: ${envId}`);
  }

  // ============================================================================
  // APPLICATION MANAGEMENT
  // ============================================================================

  /**
   * List all applications
   * GET /applications
   */
  async listApplications(): Promise<MuleSoftApplication[]> {
    const endpoint = '/applications';
    logger.info('Listing all MuleSoft applications');

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to list applications: ${errorText}`);
    }

    const result = await this.parseJSON<MuleSoftApplication[]>(response);
    logger.info(`Found ${Array.isArray(result) ? result.length : 0} applications`);
    return Array.isArray(result) ? result : [];
  }

  /**
   * Get application by name
   * GET /applications/{applicationName}
   */
  async getApplication(applicationName: string): Promise<MuleSoftApplication> {
    const endpoint = `/applications/${encodeURIComponent(applicationName)}`;
    logger.info(`Getting MuleSoft application: ${applicationName}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get application ${applicationName}: ${errorText}`);
    }

    return await this.parseJSON<MuleSoftApplication>(response);
  }

  /**
   * Find application by name (returns null if not found)
   */
  async findApplication(applicationName: string): Promise<MuleSoftApplication | null> {
    try {
      return await this.getApplication(applicationName);
    } catch (error: any) {
      if (error.message.includes('404') || error.message.includes('Not Found')) {
        logger.debug(`Application ${applicationName} not found`);
        return null;
      }
      throw error;
    }
  }

  // ============================================================================
  // LOG RETRIEVAL
  // ============================================================================

  /**
   * Get deployment logs (CloudHub 2.0)
   * GET /organizations/{orgId}/environments/{envId}/deployments/{deploymentId}/logs
   * 
   * @param deploymentId - Deployment ID (not application name)
   * @param options - Optional parameters for log filtering
   */
  async getDeploymentLogs(
    deploymentId: string,
    options?: {
      startDate?: string; // ISO 8601 format
      endDate?: string; // ISO 8601 format
      limit?: number;
      offset?: number;
      level?: string; // ERROR, WARN, INFO, DEBUG, etc.
      searchText?: string; // Search for specific text in logs
    }
  ): Promise<MuleSoftLogResponse> {
    if (!this.organizationId || !this.environmentId) {
      throw new Error('Organization ID and Environment ID must be set to access deployment logs');
    }

    let endpoint = `/organizations/${encodeURIComponent(this.organizationId)}/environments/${encodeURIComponent(this.environmentId)}/deployments/${encodeURIComponent(deploymentId)}/logs`;
    
    // Build query parameters
    const params: string[] = [];
    if (options?.startDate) {
      params.push(`startDate=${encodeURIComponent(options.startDate)}`);
    }
    if (options?.endDate) {
      params.push(`endDate=${encodeURIComponent(options.endDate)}`);
    }
    if (options?.limit) {
      params.push(`limit=${options.limit}`);
    }
    if (options?.offset) {
      params.push(`offset=${options.offset}`);
    }
    if (options?.level) {
      params.push(`level=${encodeURIComponent(options.level)}`);
    }
    if (options?.searchText) {
      params.push(`searchText=${encodeURIComponent(options.searchText)}`);
    }
    
    if (params.length > 0) {
      endpoint += `?${params.join('&')}`;
    }

    logger.info(`Getting logs for deployment: ${deploymentId}`);
    if (options) {
      logger.debug(`Log options: ${JSON.stringify(options)}`);
    }

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get logs for deployment ${deploymentId}: ${errorText}`);
    }

    return await this.parseJSON<MuleSoftLogResponse>(response);
  }

  /**
   * Get application logs (legacy method - kept for backward compatibility)
   * For CloudHub 2.0, use getDeploymentLogs() instead
   * GET /applications/{applicationName}/logs
   * 
   * @param applicationName - Name of the application
   * @param options - Optional parameters for log filtering
   */
  async getApplicationLogs(
    applicationName: string,
    options?: {
      startDate?: string; // ISO 8601 format
      endDate?: string; // ISO 8601 format
      limit?: number;
      offset?: number;
      level?: string; // ERROR, WARN, INFO, DEBUG, etc.
      searchText?: string; // Search for specific text in logs
    }
  ): Promise<MuleSoftLogResponse> {
    let endpoint = `/applications/${encodeURIComponent(applicationName)}/logs`;
    
    // Build query parameters
    const params: string[] = [];
    if (options?.startDate) {
      params.push(`startDate=${encodeURIComponent(options.startDate)}`);
    }
    if (options?.endDate) {
      params.push(`endDate=${encodeURIComponent(options.endDate)}`);
    }
    if (options?.limit) {
      params.push(`limit=${options.limit}`);
    }
    if (options?.offset) {
      params.push(`offset=${options.offset}`);
    }
    if (options?.level) {
      params.push(`level=${encodeURIComponent(options.level)}`);
    }
    if (options?.searchText) {
      params.push(`searchText=${encodeURIComponent(options.searchText)}`);
    }
    
    if (params.length > 0) {
      endpoint += `?${params.join('&')}`;
    }

    logger.info(`Getting logs for application: ${applicationName}`);
    if (options) {
      logger.debug(`Log options: ${JSON.stringify(options)}`);
    }

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get logs for application ${applicationName}: ${errorText}`);
    }

    return await this.parseJSON<MuleSoftLogResponse>(response);
  }

  /**
   * Get logs for a specific application instance
   * GET /applications/{applicationName}/instances/{instanceId}/logs
   */
  async getInstanceLogs(
    applicationName: string,
    instanceId: string,
    options?: {
      startDate?: string;
      endDate?: string;
      limit?: number;
      offset?: number;
      level?: string;
      searchText?: string;
    }
  ): Promise<MuleSoftLogResponse> {
    let endpoint = `/applications/${encodeURIComponent(applicationName)}/instances/${encodeURIComponent(instanceId)}/logs`;
    
    // Build query parameters
    const params: string[] = [];
    if (options?.startDate) {
      params.push(`startDate=${encodeURIComponent(options.startDate)}`);
    }
    if (options?.endDate) {
      params.push(`endDate=${encodeURIComponent(options.endDate)}`);
    }
    if (options?.limit) {
      params.push(`limit=${options.limit}`);
    }
    if (options?.offset) {
      params.push(`offset=${options.offset}`);
    }
    if (options?.level) {
      params.push(`level=${encodeURIComponent(options.level)}`);
    }
    if (options?.searchText) {
      params.push(`searchText=${encodeURIComponent(options.searchText)}`);
    }
    
    if (params.length > 0) {
      endpoint += `?${params.join('&')}`;
    }

    logger.info(`Getting logs for application instance: ${applicationName}/${instanceId}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to get logs for instance ${instanceId}: ${errorText}`);
    }

    return await this.parseJSON<MuleSoftLogResponse>(response);
  }

  /**
   * Download log file for an application
   * GET /applications/{applicationName}/log-file
   * Returns the raw log file content
   */
  async downloadApplicationLogFile(applicationName: string): Promise<string> {
    const endpoint = `/applications/${encodeURIComponent(applicationName)}/log-file`;
    logger.info(`Downloading log file for application: ${applicationName}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to download log file for application ${applicationName}: ${errorText}`);
    }

    return await response.text();
  }

  /**
   * Download log file for a specific instance
   * GET /applications/{applicationName}/instances/{instanceId}/log-file
   */
  async downloadInstanceLogFile(applicationName: string, instanceId: string): Promise<string> {
    const endpoint = `/applications/${encodeURIComponent(applicationName)}/instances/${encodeURIComponent(instanceId)}/log-file`;
    logger.info(`Downloading log file for instance: ${applicationName}/${instanceId}`);

    const response = await this.get(endpoint);

    if (!this.isSuccess(response)) {
      const errorText = await response.text();
      throw new Error(`Failed to download log file for instance ${instanceId}: ${errorText}`);
    }

    return await response.text();
  }

  // ============================================================================
  // LOG ANALYSIS HELPERS
  // ============================================================================

  /**
   * Search for errors in application logs
   * Returns log entries with ERROR level or containing error keywords
   */
  async searchErrors(
    applicationName: string,
    options?: {
      startDate?: string;
      endDate?: string;
      limit?: number;
    }
  ): Promise<MuleSoftLogEntry[]> {
    logger.info(`Searching for errors in application: ${applicationName}`);
    
    const logResponse = await this.getApplicationLogs(applicationName, {
      ...options,
      level: 'ERROR',
    });

    return logResponse.data || [];
  }

  /**
   * Search for specific text in application logs
   */
  async searchLogs(
    applicationName: string,
    searchText: string,
    options?: {
      startDate?: string;
      endDate?: string;
      limit?: number;
      level?: string;
    }
  ): Promise<MuleSoftLogEntry[]> {
    logger.info(`Searching logs for "${searchText}" in application: ${applicationName}`);
    
    const logResponse = await this.getApplicationLogs(applicationName, {
      ...options,
      searchText: searchText,
    });

    return logResponse.data || [];
  }

  /**
   * Check if application has errors in recent logs
   * Returns true if any ERROR level logs found within the specified time range
   */
  async hasErrors(
    applicationName: string,
    options?: {
      startDate?: string;
      endDate?: string;
    }
  ): Promise<boolean> {
    const errors = await this.searchErrors(applicationName, options);
    return errors.length > 0;
  }

  /**
   * Get log entries by correlation ID
   * Useful for tracing a specific request/transaction through the logs
   */
  async getLogsByCorrelationId(
    applicationName: string,
    correlationId: string,
    options?: {
      startDate?: string;
      endDate?: string;
      limit?: number;
    }
  ): Promise<MuleSoftLogEntry[]> {
    return await this.searchLogs(applicationName, correlationId, options);
  }
}
