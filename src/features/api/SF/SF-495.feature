# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-495 - Contacts field consolidation 
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2025-12-19T21:41:22.508Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Contacts field consolidation 
# Primary Entity: Contact
#
# Fields Involved (1):
#   • consolidation (consolidation__c) - modify
#
# Test Requirements (2):
#   REQ-1: @@Naveen Sakhamuri Hi @@Abby Parker / @@Niraj Thakker what should
#     → Test Type: BOTH | Priority: p2
#   REQ-2: @@Ahmed Al-Raweshidy long text field is fine for contact notes
#     → Test Type: BOTH | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# API TESTS - Comprehensive Coverage
#
# VALID VALUES FOR API TESTING:
#   • Inactive
#
# NEGATIVE/BOUNDARY:
#   - Invalid values rejected
#   - Null/blank handling
#   - Field-level security
#
# ══════════════════════════════════════════════════════════════════════════════

@api @salesforce @SF-495 @medium @auto-populate @field-mapping @contact
Feature: API - SF-495 - Contacts field consolidation 

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-495 @SF-495-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Contact_Status__c field exists on Contact
    When I describe the Contact object fields
    Then the "Contact_Status__c" field should exist

  @SF-495 @SF-495-API-002 @p1 @field-exists
  Scenario: API - Verify Contact_Status__c field exists on Account
    When I describe the Account object fields
    Then the "Contact_Status__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION VIA API
  # ══════════════════════════════════════════════════════════════════════════

  @SF-495 @SF-495-API-003 @smoke @p1 @auto-populate
  Scenario: API - Verify Contact_Status__c is inherited from Account on Contact creation
    Given I have a test Account created via API with Contact_Status "EU"
    When I create a Contact for the Account via API
    Then the API should return status code 201
    And the Contact should have Contact_Status "EU"

  @SF-495 @SF-495-API-004 @p1 @auto-populate @data-driven
  Scenario Outline: API - Verify Contact_Status__c mapping for all valid values
    Given I have a test Account created via API with Contact_Status "<value>"
    When I create a Contact for the Account via API
    Then the API should return status code 201
    And the Contact should have Contact_Status "<value>"

    Examples:
      | value |
      | Inactive |

  @SF-495 @SF-495-API-005 @p1 @read-only @negative
  Scenario: API - Verify Contact_Status__c cannot be updated on Contact after creation
    Given I have a test Account created via API with Contact_Status "UK"
    And I have a test Contact created via API for the Account
    When I try to update the Contact Contact_Status to "US" via API
    Then the API should reject the Contact_Status update
    And the Contact Contact_Status should still be "UK"

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-495 @SF-495-API-006 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Contact_Status__c value
    When I create a new Contact via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Contact_Status__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Contact_Status"

  @SF-495 @SF-495-API-007 @p2 @negative @null-value
  Scenario: API - Handle null Contact_Status__c value
    Given I have a test Contact created via API without Contact_Status
    When I query the Contact record via API
    Then the "Contact_Status__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: @@Naveen Sakhamuri Hi @@Abby Parker / @@Niraj Thakker what should
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: @@Ahmed Al-Raweshidy long text field is fine for contact notes
  #     → Should be tested via BOTH | Priority: p2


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
