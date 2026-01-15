# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-517 - Create Dataverse ID Field on Account
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-13T21:44:35.069Z (FeatureGenerator v3.1)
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
# Overview: Create Dataverse ID Field on Account
# Primary Entity: Account
#
# Fields Involved (1):
#   • on Account (on_Account__c) - modify
#
# Test Requirements (9):
#   REQ-1: Verify "on Account" behavior on Account
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Create hidden Dataverse ID field on Account
#     → Test Type: UI | Priority: p1
#   REQ-3: New Salesforce Account initially has no Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Integration populates Dataverse ID after round-trip
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
#     → Test Type: BOTH | Priority: p2
#   REQ-6: Prevent manual edits to Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-7: , this will be taken care by the integration implementation team 
#     → Test Type: BOTH | Priority: p2
#   REQ-8: Integration populates Dataverse ID after round-trip
#     → Test Type: BOTH | Priority: p2
#   REQ-9: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
#     → Test Type: API | Priority: p2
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

@api @salesforce @SF-517 @medium @field-visibility @account
Feature: API - SF-517 - Create Dataverse ID Field on Account

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify on_Account__c field exists on Account
    When I describe the Account object fields
    Then the "on_Account__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL API OPERATIONS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-API-002 @p1 @api-create
  Scenario: API - Create Account with on Account
    When I create a new Account via POST with:
      | field | value |
      | Name  | API Test Account |
    Then the API should return status code 201
    And the response should contain the new Account ID

  @SF-517 @SF-517-API-003 @p1 @api-update
  Scenario: API - Update on_Account__c on Account
    Given I have an existing Account record
    When I update the Account field "on_Account__c" to "Updated Value" via API
    Then the API should return status code 204

  @SF-517 @SF-517-API-004 @p2 @api-query
  Scenario: API - Query Account by on Account
    Given I have an existing Account record
    When I query all Account records via API
    Then the API should return status code 200

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-API-005 @p2 @negative @invalid-value
  Scenario: API - Reject invalid on_Account__c value
    When I create a new Account via POST with:
      | field | value |
      | Name  | Invalid Test |
      | on_Account__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "on_Account"

  @SF-517 @SF-517-API-006 @p2 @negative @null-value
  Scenario: API - Handle null on_Account__c value
    Given I have a test Account created via API without on_Account
    When I query the Account record via API
    Then the "on_Account__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 8
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (8):
  #   REQ-1: Verify "on Account" behavior on Account
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: New Salesforce Account initially has no Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: Integration populates Dataverse ID after round-trip
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-6: Prevent manual edits to Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: , this will be taken care by the integration implementation team 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-8: Integration populates Dataverse ID after round-trip
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-9: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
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
