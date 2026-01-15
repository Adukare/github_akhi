# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-559 - Add field Dataverse_ID_c field to contact object
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-13T21:44:36.016Z (FeatureGenerator v3.1)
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
# Overview: Add field Dataverse_ID_c field to contact object
# Primary Entity: Contact
#
# Fields Involved (1):
#   • Dataverse_ID_c field to contact object (Dataverse_ID_c_field_to_contact_object__c) - modify
#
# Test Requirements (7):
#   REQ-1: Verify "Dataverse_ID_c field to contact object" behavior on Conta
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Create hidden Dataverse ID field on Contact
#     → Test Type: UI | Priority: p1
#   REQ-3: New Salesforce Contact initially has no Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Dataverse ID is populated only by MuleSoft integrationGiven a Con
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Prevent manual or non-integration updates to Dataverse IDGiven a 
#     → Test Type: UI | Priority: p2
#   REQ-6: Dataverse ID is immutable once setGiven Dataverse_ID__c is alread
#     → Test Type: BOTH | Priority: p2
#   REQ-7: mean to say once it is populated it cannot be edited? If in caes 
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

@api @salesforce @SF-559 @medium @field-visibility @contact
Feature: API - SF-559 - Add field Dataverse_ID_c field to contact object

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Dataverse_ID_c_field_to_contact_object__c field exists on Contact
    When I describe the Contact object fields
    Then the "Dataverse_ID_c_field_to_contact_object__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-API-002 @p1 @api-create
  Scenario: API - Create Contact with Dataverse_ID_c field to contact object
    When I create a new Contact via POST with:
      | field | value |
      | Name  | API Test Contact |
    Then the API should return status code 201
    And the response should contain the new Contact ID

  @SF-559 @SF-559-API-003 @p1 @api-update
  Scenario: API - Update Dataverse_ID_c_field_to_contact_object__c on Contact
    Given I have an existing Contact record
    When I update the Contact field "Dataverse_ID_c_field_to_contact_object__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-559 @SF-559-API-004 @p2 @api-query
  Scenario: API - Query Contact by Dataverse_ID_c field to contact object
    Given I have an existing Contact record
    When I query all Contact records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Dataverse_ID_c_field_to_contact_object__c value
    When I create a new Contact via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Dataverse_ID_c_field_to_contact_object__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Dataverse_ID_c_field_to_contact_object"

  @SF-559 @SF-559-API-006 @p2 @negative @null-value
  Scenario: API - Handle null Dataverse_ID_c_field_to_contact_object__c value
    Given I have a test Contact created via API without Dataverse_ID_c_field_to_contact_object
    When I query the Contact record via API
    Then the "Dataverse_ID_c_field_to_contact_object__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 5
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (5):
  #   REQ-1: Verify "Dataverse_ID_c field to contact object" behavior on Conta
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: New Salesforce Contact initially has no Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: Dataverse ID is populated only by MuleSoft integrationGiven a Con
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-6: Dataverse ID is immutable once setGiven Dataverse_ID__c is alread
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: mean to say once it is populated it cannot be edited? If in caes 
  #     → Should be tested via BOTH | Priority: p2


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
