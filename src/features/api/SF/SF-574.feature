# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-574 - Delete Member Qualification Action Plan field on the lead
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: validation-rule
# Generated: 2026-01-05T21:57:32.310Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Delete Member Qualification Action Plan field on the lead
# Primary Entity: Lead
#
# Fields Involved (1):
#   • Member Qualification Action Plan (Member_Qualification_Action_Plan__c) - delete
#
# Test Requirements (4):
#   REQ-1: Member Qualification Action Plan field is deleted from Lead
#     → Test Type: API | Priority: p1
#   REQ-2: Field no longer appears on any Lead layout
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Remove validations tied to Member Qualification Action Plan
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Lead status progression works without the field
#     → Test Type: API | Priority: p2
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

@api @salesforce @SF-574 @medium @lead
Feature: API - SF-574 - Delete Member Qualification Action Plan field on the lead

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Member_Qualification_Action_Plan__c field exists on Lead
    When I describe the Lead object fields
    Then the "Member_Qualification_Action_Plan__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-API-002 @p1 @api-create
  Scenario: API - Create Lead with Member_Qualification_Action_Plan__c
    When I create a new Lead via POST with:
      | field | value |
      | Name  | API Test Lead |
      | Member_Qualification_Action_Plan__c | US |
    Then the API should return status code 201
    And the response should contain the new Lead ID

  @SF-574 @SF-574-API-003 @p1 @api-update
  Scenario: API - Update Member_Qualification_Action_Plan__c on Lead
    Given I have an existing Lead record
    When I update the Lead field "Member_Qualification_Action_Plan__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-574 @SF-574-API-004 @p2 @api-query
  Scenario: API - Query Lead by Member_Qualification_Action_Plan__c
    Given I have an existing Lead record
    When I query Lead where "Member_Qualification_Action_Plan__c" equals "US"
    Then the API should return status code 200

  @SF-574 @SF-574-API-005 @p2 @data-driven
  Scenario Outline: API - Create Lead with each valid Member_Qualification_Action_Plan__c
    When I create a new Lead via POST with:
      | field | value |
      | Name  | API Test <value> |
      | Member_Qualification_Action_Plan__c | <value> |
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

  @SF-574 @SF-574-API-006 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Member_Qualification_Action_Plan__c value
    When I create a new Lead via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Member_Qualification_Action_Plan__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Member_Qualification_Action_Plan"

  @SF-574 @SF-574-API-007 @p2 @negative @null-value
  Scenario: API - Handle null Member_Qualification_Action_Plan__c value
    Given I have a test Lead created via API without Member_Qualification_Action_Plan
    When I query the Lead record via API
    Then the "Member_Qualification_Action_Plan__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 4
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (4):
  #   REQ-1: Member Qualification Action Plan field is deleted from Lead
  #     → Should be tested via API | Priority: p1
  #   REQ-2: Field no longer appears on any Lead layout
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Remove validations tied to Member Qualification Action Plan
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: Lead status progression works without the field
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
