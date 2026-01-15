# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-589 - Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: general
# Generated: 2026-01-13T21:44:38.014Z (FeatureGenerator v3.1)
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
# Overview: Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence
# Primary Entity: Task
#
# Account Types Involved (1):
#   • Member
#
# Test Requirements (2):
#   REQ-1: an Opportunity stage is updated to “Opportunity – Due Diligence” 
#     → Test Type: BOTH | Priority: p1
#   REQ-2: the Underwriter clicks the link in the notification → it opens → 
#     → Test Type: BOTH | Priority: p2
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

@api @salesforce @SF-589 @medium @task
Feature: API - SF-589 - Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Field__c field exists on Task
    When I describe the Task object fields
    Then the "Field__c" field should exist

  @SF-589 @SF-589-API-002 @p1 @field-exists
  Scenario: API - Verify Field__c field exists on Account
    When I describe the Account object fields
    Then the "Field__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-API-003 @p1 @api-create
  Scenario: API - Create Task with Field
    When I create a new Task via POST with:
      | field | value |
      | Name  | API Test Task |
    Then the API should return status code 201
    And the response should contain the new Task ID

  @SF-589 @SF-589-API-004 @p1 @api-update
  Scenario: API - Update Field__c on Task
    Given I have an existing Task record
    When I update the Task field "Field__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-589 @SF-589-API-005 @p2 @api-query
  Scenario: API - Query Task by Field
    Given I have an existing Task record
    When I query all Task records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-API-006 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Field__c value
    When I create a new Task via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Field__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Field"

  @SF-589 @SF-589-API-007 @p2 @negative @null-value
  Scenario: API - Handle null Field__c value
    Given I have a test Task created via API without Field
    When I query the Task record via API
    Then the "Field__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: an Opportunity stage is updated to “Opportunity – Due Diligence” 
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: the Underwriter clicks the link in the notification → it opens → 
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 19
  # Existing Steps Used: 19
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 19/19 (100%)
  #   - Feature-Specific Steps Used: 0
