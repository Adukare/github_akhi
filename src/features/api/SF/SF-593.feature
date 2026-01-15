# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-593 - Make Dataverse field identifiers available in Salesforce for integration - Account -> Party
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-08T19:38:52.369Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 3
# Description: Generator Only - Full automatic generation from Jira data (current behavior)
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Tab ‘Party Integration’Picklist Value Mappings.xlsx
# Primary Entity: Account
#
# Fields Involved (1):
#   • identifiers available in Salesforce (identifiers_available_in_Salesforce__c) - modify
#
# Test Requirements (5):
#   REQ-1: Verify "identifiers available in Salesforce" behavior on Account
#     → Test Type: BOTH | Priority: p2
#   REQ-2: the Account-to-Party field → I query Salesforce to resolve the Da
#     → Test Type: BOTH | Priority: p1
#   REQ-3: I am processing a Salesforce Account that is eligible to be sent 
#     → Test Type: BOTH | Priority: p2
#   REQ-4: I am processing an Account with an integrated field value that re
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
#     → Test Type: API | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# API TESTS - Comprehensive Coverage
#
# NEGATIVE/BOUNDARY:
#   - Invalid values rejected
#   - Null/blank handling
#   - Field-level security
#
# ══════════════════════════════════════════════════════════════════════════════

@api @salesforce @SF-593 @medium @field-visibility @account
Feature: API - SF-593 - Make Dataverse field identifiers available in Salesforce for integration - Account -> Party

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify identifiers_available_in_Salesforce__c field exists on Account
    When I describe the Account object fields
    Then the "identifiers_available_in_Salesforce__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-API-002 @p1 @api-create
  Scenario: API - Create Account with identifiers available in Salesforce
    When I create a new Account via POST with:
      | field | value |
      | Name  | API Test Account |
    Then the API should return status code 201
    And the response should contain the new Account ID

  @SF-593 @SF-593-API-003 @p1 @api-update
  Scenario: API - Update identifiers_available_in_Salesforce__c on Account
    Given I have an existing Account record
    When I update the Account field "identifiers_available_in_Salesforce__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-593 @SF-593-API-004 @p2 @api-query
  Scenario: API - Query Account by identifiers available in Salesforce
    Given I have an existing Account record
    When I query all Account records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid identifiers_available_in_Salesforce__c value
    When I create a new Account via POST with:
      | field | value |
      | Name  | Invalid Test |
      | identifiers_available_in_Salesforce__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "identifiers_available_in_Salesforce"

  @SF-593 @SF-593-API-006 @p2 @negative @null-value
  Scenario: API - Handle null identifiers_available_in_Salesforce__c value
    Given I have a test Account created via API without identifiers_available_in_Salesforce
    When I query the Account record via API
    Then the "identifiers_available_in_Salesforce__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 5
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (5):
  #   REQ-1: Verify "identifiers available in Salesforce" behavior on Account
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: the Account-to-Party field → I query Salesforce to resolve the Da
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-3: I am processing a Salesforce Account that is eligible to be sent 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: I am processing an Account with an integrated field value that re
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
  #     → Should be tested via API | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 17
  # Existing Steps Used: 17
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 17/17 (100%)
  #   - Feature-Specific Steps Used: 0
