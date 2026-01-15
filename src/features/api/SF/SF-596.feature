# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-596 - Publish Account Platform Events from Salesforce
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-08T19:39:07.122Z (FeatureGenerator v3.1)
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
# Overview: Publish Account Platform Events from Salesforce
# Primary Entity: Account
#
# Account Types Involved (17):
#   • Acquisition Company
#   • Agency
#   • Agency Branch
#   • Distribution Partner
#   • Group
#   • Insurer
#   • Insurer Branch
#   • Legal Entity
#   • Member
#   • Non-Member MGA
#   • Placing Broker
#   • Reinsurance Broker
#   • Reinsurer
#   • Reinsurer Branch
#   • Service Company
#   • Third Party Administrator (TPA)
#   • TPA Group
#
# Test Requirements (2):
#   REQ-1: Verify Account Type field dropdown shows all 17 Account Types: Ac
#     → Test Type: UI | Priority: p1
#   REQ-2: an eligible Account is created in Salesforce → the event is proce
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

@api @salesforce @SF-596 @medium @auto-populate @field-mapping @account
Feature: API - SF-596 - Publish Account Platform Events from Salesforce

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-596 @SF-596-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify RecordId__c field exists on Account
    When I describe the Account object fields
    Then the "RecordId__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION VIA API
  # ══════════════════════════════════════════════════════════════════════════

  @SF-596 @SF-596-API-002 @smoke @p1 @auto-populate
  Scenario: API - Verify RecordId__c is inherited from Account on Account creation
    Given I have a test Account created via API with RecordId "EU"
    When I create a Account for the Account via API
    Then the API should return status code 201
    And the Account should have RecordId "EU"

  @SF-596 @SF-596-API-003 @p1 @read-only @negative
  Scenario: API - Verify RecordId__c cannot be updated on Account after creation
    Given I have a test Account created via API with RecordId "UK"
    And I have a test Account created via API for the Account
    When I try to update the Account RecordId to "US" via API
    Then the API should reject the RecordId update
    And the Account RecordId should still be "UK"

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-596 @SF-596-API-004 @p2 @negative @invalid-value
  Scenario: API - Reject invalid RecordId__c value
    When I create a new Account via POST with:
      | field | value |
      | Name  | Invalid Test |
      | RecordId__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "RecordId"

  @SF-596 @SF-596-API-005 @p2 @negative @null-value
  Scenario: API - Handle null RecordId__c value
    Given I have a test Account created via API without RecordId
    When I query the Account record via API
    Then the "RecordId__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 1
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (1):
  #   REQ-2: an eligible Account is created in Salesforce → the event is proce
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
