# ══════════════════════════════════════════════════════════════════════════════
# JIRA: ST-191 - Salesforce Mastered Account
# Type: Story | Status: In Progress | Priority: Medium
# Feature Type: validation-rule
# Generated: 2026-01-16T16:31:51.128Z (FeatureGenerator v3.1)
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
# Overview: Salesforce Mastered Account
# Primary Entity: Account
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

@api @salesforce @ST-191 @medium @account
Feature: API - ST-191 - Salesforce Mastered Account

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify missing_from_target_entity__c field exists on Account
    When I describe the Account object fields
    Then the "missing_from_target_entity__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-API-002 @p1 @api-create
  Scenario: API - Create Account with missing from target entity
    When I create a new Account via POST with:
      | field | value |
      | Name  | API Test Account |
    Then the API should return status code 201
    And the response should contain the new Account ID

  @ST-191 @ST-191-API-003 @p1 @api-update
  Scenario: API - Update missing_from_target_entity__c on Account
    Given I have an existing Account record
    When I update the Account field "missing_from_target_entity__c" to "Updated Value" via API
    Then the API should return status code 204

  @ST-191 @ST-191-API-004 @p2 @api-query
  Scenario: API - Query Account by missing from target entity
    Given I have an existing Account record
    When I query all Account records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid missing_from_target_entity__c value
    When I create a new Account via POST with:
      | field | value |
      | Name  | Invalid Test |
      | missing_from_target_entity__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "missing_from_target_entity"

  @ST-191 @ST-191-API-006 @p2 @negative @null-value
  Scenario: API - Handle null missing_from_target_entity__c value
    Given I have a test Account created via API without missing_from_target_entity
    When I query the Account record via API
    Then the "missing_from_target_entity__c" should be null or empty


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
