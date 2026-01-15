# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-513 - Remove Lead LOB Object and Redundant Location Fields
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-08T19:37:46.472Z (FeatureGenerator v3.1)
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
# Overview: Remove Lead LOB Object and Redundant Location Fields
# Primary Entity: Opportunity
#
# Fields Involved (2):
#   • Lead LOB Object (Lead_LOB_Object__c) - delete
#   • Redundant Location Fields (Redundant_Location_Fields__c) - delete
#
# Test Requirements (7):
#   REQ-1: Verify "Lead LOB Object" functionality on Opportunity
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Verify "Redundant Location Fields" functionality on Opportunity
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Lead LOB custom object is deprecated
#     → Test Type: BOTH | Priority: p1
#   REQ-4: Remove country and state/province picklists from Lead
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Remove dependencies between Region and Country / State and Provin
#     → Test Type: BOTH | Priority: p2
#   REQ-6: Dependencies referencing removed components are updated
#     → Test Type: BOTH | Priority: p2
#   REQ-7: Maintain functionality of Line_of_Business_Created__c and Number_
#     → Test Type: BOTH | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# API TESTS - Comprehensive Coverage
#
# VALID VALUES FOR API TESTING:
#   • US
#   • UK
#   • EU
#   • CA
#
# NEGATIVE/BOUNDARY:
#   - Invalid values rejected
#   - Null/blank handling
#   - Field-level security
#
# ══════════════════════════════════════════════════════════════════════════════

@api @salesforce @SF-513 @medium @field-visibility @opportunity
Feature: API - SF-513 - Remove Lead LOB Object and Redundant Location Fields

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Lead_LOB_Object__c field exists on Opportunity
    When I describe the Opportunity object fields
    Then the "Lead_LOB_Object__c" field should exist

  @SF-513 @SF-513-API-002 @p1 @field-exists
  Scenario: API - Verify Lead_LOB_Object__c field exists on Lead
    When I describe the Lead object fields
    Then the "Lead_LOB_Object__c" field should exist

  @SF-513 @SF-513-API-003 @smoke @p1 @field-exists
  Scenario: API - Verify Redundant_Location_Fields__c field exists on Opportunity
    When I describe the Opportunity object fields
    Then the "Redundant_Location_Fields__c" field should exist

  @SF-513 @SF-513-API-004 @p1 @field-exists
  Scenario: API - Verify Redundant_Location_Fields__c field exists on Lead
    When I describe the Lead object fields
    Then the "Redundant_Location_Fields__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-API-005 @p1 @api-create
  Scenario: API - Create Opportunity with Lead LOB Object
    When I create a new Opportunity via POST with:
      | field | value |
      | Name  | API Test Opportunity |
      | Lead_LOB_Object__c | US |
    Then the API should return status code 201
    And the response should contain the new Opportunity ID

  @SF-513 @SF-513-API-006 @p1 @api-update
  Scenario: API - Update Lead_LOB_Object__c on Opportunity
    Given I have an existing Opportunity record
    When I update the Opportunity field "Lead_LOB_Object__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-513 @SF-513-API-007 @p2 @api-query
  Scenario: API - Query Opportunity by Lead LOB Object
    Given I have an existing Opportunity record
    When I query Opportunity where "Lead_LOB_Object__c" equals "US"
    Then the API should return status code 200

  @SF-513 @SF-513-API-008 @p2 @data-driven
  Scenario Outline: API - Create Opportunity with each valid Lead LOB Object
    When I create a new Opportunity via POST with:
      | field | value |
      | Name  | API Test <value> |
      | Lead_LOB_Object__c | <value> |
    Then the API should return status code 201

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-API-009 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Lead_LOB_Object__c value
    When I create a new Opportunity via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Lead_LOB_Object__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Lead_LOB_Object"

  @SF-513 @SF-513-API-010 @p2 @negative @null-value
  Scenario: API - Handle null Lead_LOB_Object__c value
    Given I have a test Opportunity created via API without Lead_LOB_Object
    When I query the Opportunity record via API
    Then the "Lead_LOB_Object__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 7
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (7):
  #   REQ-1: Verify "Lead LOB Object" functionality on Opportunity
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: Verify "Redundant Location Fields" functionality on Opportunity
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Lead LOB custom object is deprecated
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-4: Remove country and state/province picklists from Lead
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Remove dependencies between Region and Country / State and Provin
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-6: Dependencies referencing removed components are updated
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: Maintain functionality of Line_of_Business_Created__c and Number_
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 23
  # Existing Steps Used: 23
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 23/23 (100%)
  #   - Feature-Specific Steps Used: 0
