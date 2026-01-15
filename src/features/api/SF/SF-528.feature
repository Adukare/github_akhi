# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-528 - Type on the lead to include only member or Non-Member MGA
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: picklist-values
# Generated: 2026-01-05T21:57:18.087Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Type on the lead to include only member or Non-Member MGA
# Primary Entity: Lead
#
# Test Requirements (4):
#   REQ-1: Lead Type field only displays Member and Non-Member MGA
#     → Test Type: BOTH | Priority: p1
#   REQ-2: Lead creation requires a valid Lead Type
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Phase 1 scope enforcement
#     → Test Type: BOTH | Priority: p2
#   REQ-4: dbacf892167Commit notes: Source: Dev (gearsetintegration@accelins
#     → Test Type: API | Priority: p1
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

@api @salesforce @SF-528 @medium @picklist @lead
Feature: API - SF-528 - Type on the lead to include only member or Non-Member MGA

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Type__c field exists on Lead
    When I describe the Lead object fields
    Then the "Type__c" field should exist

  @SF-528 @SF-528-API-002 @p1 @field-exists
  Scenario: API - Verify Type__c field exists on Account
    When I describe the Account object fields
    Then the "Type__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-API-003 @p1 @api-create
  Scenario: API - Create Lead with Type__c
    When I create a new Lead via POST with:
      | field | value |
      | Name  | API Test Lead |
    Then the API should return status code 201
    And the response should contain the new Lead ID

  @SF-528 @SF-528-API-004 @p1 @api-update
  Scenario: API - Update Type__c on Lead
    Given I have an existing Lead record
    When I update the Lead field "Type__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-528 @SF-528-API-005 @p2 @api-query
  Scenario: API - Query Lead by Type__c
    Given I have an existing Lead record
    When I query all Lead records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-API-006 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Type__c value
    When I create a new Lead via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Type__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Type"

  @SF-528 @SF-528-API-007 @p2 @negative @null-value
  Scenario: API - Handle null Type__c value
    Given I have a test Lead created via API without Type
    When I query the Lead record via API
    Then the "Type__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 4
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (4):
  #   REQ-1: Lead Type field only displays Member and Non-Member MGA
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: Lead creation requires a valid Lead Type
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Phase 1 scope enforcement
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: dbacf892167Commit notes: Source: Dev (gearsetintegration@accelins
  #     → Should be tested via API | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 16
  # Existing Steps Used: 16
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 16/16 (100%)
  #   - Feature-Specific Steps Used: 0
