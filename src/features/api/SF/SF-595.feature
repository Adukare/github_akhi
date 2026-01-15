# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-595 - Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-08T19:39:02.725Z (FeatureGenerator v3.1)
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
# Overview: Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact
# Primary Entity: Contact
#
# Fields Involved (1):
#   • identifiers available in Salesforce (identifiers_available_in_Salesforce__c) - modify
#
# Test Requirements (5):
#   REQ-1: Verify "identifiers available in Salesforce" behavior on Contact
#     → Test Type: BOTH | Priority: p2
#   REQ-2: the Account Team Member-to-Internal Contact field → I query Sales
#     → Test Type: BOTH | Priority: p1
#   REQ-3: I am processing a Salesforce Account Team Member record that is e
#     → Test Type: BOTH | Priority: p2
#   REQ-4: I am processing an Account Team Member record with an integrated 
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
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

@api @salesforce @SF-595 @medium @auto-populate @field-mapping @contact
Feature: API - SF-595 - Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify identifiers_available_in_Salesforce__c field exists on Contact
    When I describe the Contact object fields
    Then the "identifiers_available_in_Salesforce__c" field should exist

  @SF-595 @SF-595-API-002 @p1 @field-exists
  Scenario: API - Verify identifiers_available_in_Salesforce__c field exists on Account
    When I describe the Account object fields
    Then the "identifiers_available_in_Salesforce__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION VIA API
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-API-003 @smoke @p1 @auto-populate
  Scenario: API - Verify Account_Team_Member_record_contains_one_or_more_integrated__c is inherited from Account on Contact creation
    Given I have a test Account created via API with Account_Team_Member_record_contains_one_or_more_integrated "EU"
    When I create a Contact for the Account via API
    Then the API should return status code 201
    And the Contact should have Account_Team_Member_record_contains_one_or_more_integrated "EU"

  @SF-595 @SF-595-API-004 @p1 @read-only @negative
  Scenario: API - Verify Account_Team_Member_record_contains_one_or_more_integrated__c cannot be updated on Contact after creation
    Given I have a test Account created via API with Account_Team_Member_record_contains_one_or_more_integrated "UK"
    And I have a test Contact created via API for the Account
    When I try to update the Contact Account_Team_Member_record_contains_one_or_more_integrated to "US" via API
    Then the API should reject the Account_Team_Member_record_contains_one_or_more_integrated update
    And the Contact Account_Team_Member_record_contains_one_or_more_integrated should still be "UK"

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid identifiers_available_in_Salesforce__c value
    When I create a new Contact via POST with:
      | field | value |
      | Name  | Invalid Test |
      | identifiers_available_in_Salesforce__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "identifiers_available_in_Salesforce"

  @SF-595 @SF-595-API-006 @p2 @negative @null-value
  Scenario: API - Handle null identifiers_available_in_Salesforce__c value
    Given I have a test Contact created via API without identifiers_available_in_Salesforce
    When I query the Contact record via API
    Then the "identifiers_available_in_Salesforce__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 5
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (5):
  #   REQ-1: Verify "identifiers available in Salesforce" behavior on Contact
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: the Account Team Member-to-Internal Contact field → I query Sales
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-3: I am processing a Salesforce Account Team Member record that is e
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: I am processing an Account Team Member record with an integrated 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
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
