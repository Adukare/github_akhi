# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-600 - Publish Account Team Member Platform Events for Dataverse Synchronisation
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-13T21:44:40.101Z (FeatureGenerator v3.1)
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
# Overview: Publish Account Team Member Platform Events for Dataverse Synchronisation
# Primary Entity: Contact
#
# Test Requirements (1):
#   REQ-1: Salesforce publishes Account Team Member Platform Events for down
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

@api @salesforce @SF-600 @medium @auto-populate @field-mapping @contact
Feature: API - SF-600 - Publish Account Team Member Platform Events for Dataverse Synchronisation

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-600 @SF-600-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Dataverse_Id__c field exists on Contact
    When I describe the Contact object fields
    Then the "Dataverse_Id__c" field should exist

  @SF-600 @SF-600-API-002 @p1 @field-exists
  Scenario: API - Verify Dataverse_Id__c field exists on Account
    When I describe the Account object fields
    Then the "Dataverse_Id__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION VIA API
  # ══════════════════════════════════════════════════════════════════════════

  @SF-600 @SF-600-API-003 @smoke @p1 @auto-populate
  Scenario: API - Verify Dataverse_Id__c is inherited from Account on Contact creation
    Given I have a test Account created via API with Dataverse_Id "EU"
    When I create a Contact for the Account via API
    Then the API should return status code 201
    And the Contact should have Dataverse_Id "EU"

  @SF-600 @SF-600-API-004 @p1 @read-only @negative
  Scenario: API - Verify Dataverse_Id__c cannot be updated on Contact after creation
    Given I have a test Account created via API with Dataverse_Id "UK"
    And I have a test Contact created via API for the Account
    When I try to update the Contact Dataverse_Id to "US" via API
    Then the API should reject the Dataverse_Id update
    And the Contact Dataverse_Id should still be "UK"

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-600 @SF-600-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Dataverse_Id__c value
    When I create a new Contact via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Dataverse_Id__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Dataverse_Id"

  @SF-600 @SF-600-API-006 @p2 @negative @null-value
  Scenario: API - Handle null Dataverse_Id__c value
    Given I have a test Contact created via API without Dataverse_Id
    When I query the Contact record via API
    Then the "Dataverse_Id__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 1
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (1):
  #   REQ-1: Salesforce publishes Account Team Member Platform Events for down
  #     → Should be tested via API | Priority: p1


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
