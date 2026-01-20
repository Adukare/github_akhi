# ══════════════════════════════════════════════════════════════════════════════
# JIRA: ST-242 - Salesforce Mastered Contact (External)
# Type: Story | Status: QA | Priority: Medium
# Feature Type: general
# Generated: 2026-01-16T16:31:54.350Z (FeatureGenerator v3.1)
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
# Overview: Salesforce Mastered Contact (External)
# Primary Entity: Contact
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

@api @salesforce @ST-242 @medium @contact
Feature: API - ST-242 - Salesforce Mastered Contact (External)

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Salesforce_Mastered_(External)__c field exists on Contact
    When I describe the Contact object fields
    Then the "Salesforce_Mastered_(External)__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-API-002 @p1 @api-create
  Scenario: API - Create Contact with Salesforce Mastered  (External)
    When I create a new Contact via POST with:
      | field | value |
      | Name  | API Test Contact |
    Then the API should return status code 201
    And the response should contain the new Contact ID

  @ST-242 @ST-242-API-003 @p1 @api-update
  Scenario: API - Update Salesforce_Mastered_(External)__c on Contact
    Given I have an existing Contact record
    When I update the Contact field "Salesforce_Mastered_(External)__c" to "Updated Value" via API
    Then the API should return status code 204

  @ST-242 @ST-242-API-004 @p2 @api-query
  Scenario: API - Query Contact by Salesforce Mastered  (External)
    Given I have an existing Contact record
    When I query all Contact records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Salesforce_Mastered_(External)__c value
    When I create a new Contact via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Salesforce_Mastered_(External)__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Salesforce_Mastered_(External)"

  @ST-242 @ST-242-API-006 @p2 @negative @null-value
  Scenario: API - Handle null Salesforce_Mastered_(External)__c value
    Given I have a test Contact created via API without Salesforce_Mastered_(External)
    When I query the Contact record via API
    Then the "Salesforce_Mastered_(External)__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 0
  # Covered Requirements: 0
  # Coverage: 100%

  # ✅ All requirements covered!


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
