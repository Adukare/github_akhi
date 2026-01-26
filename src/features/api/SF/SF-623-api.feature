# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-623 - Map Lead.Type__c to Account.Type
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-13T21:44:42.585Z (FeatureGenerator v3.1)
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
# Overview: Map Lead.Type__c to Account.Type
# Primary Entity: Lead
#
# Fields Involved (1):
#   • Type (Type__c) - modify
#
# Test Requirements (2):
#   REQ-1: Verify "Type" behavior on Lead
#     → Test Type: BOTH | Priority: p2
#   REQ-2: a Lead exists with "Type__c" populatedWhen the Lead is convertedT
#     → Test Type: BOTH | Priority: p1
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

@api @salesforce @SF-623 @medium @auto-populate @field-mapping @lead
Feature: API - SF-623 - Map Lead.Type__c to Account.Type

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD EXISTENCE VERIFICATION
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Type__c field exists on Lead
    When I describe the Lead object fields
    Then the "Type__c" field should exist

  @SF-623 @SF-623-API-002 @p1 @field-exists
  Scenario: API - Verify Type__c field exists on Account
    When I describe the Account object fields
    Then the "Type__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # LEAD CONVERSION VIA API
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-API-003 @smoke @p1 @lead-conversion
  Scenario: API - Verify Type__c maps from Lead to Opportunity during conversion
    Given I have a test Lead created via API with Type "EU"
    When I convert the Lead to Opportunity via API
    Then the API should return status code 200
    And the Opportunity should have Type "EU"

  @SF-623 @SF-623-API-004 @p1 @lead-conversion @negative
  Scenario: API - Verify Type__c does NOT map to Account during Lead conversion
    Given I have a test Lead created via API with Type "UK"
    When I convert the Lead to Opportunity via API
    Then the API should return status code 200
    And the Opportunity should have Type "UK"
    And the Account should NOT have Type

  @SF-623 @SF-623-API-005 @p2 @lead-conversion
  Scenario: API - Verify Type__c value is preserved during Lead conversion
    Given I have a test Lead created via API with Type "US"
    When I convert the Lead to Opportunity via API
    Then the API should return status code 200
    And the Opportunity should have Type "US"
    And the Type value should match exactly what was on the Lead

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY API SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-API-006 @p2 @negative @invalid-value
  Scenario: API - Reject invalid Type__c value
    When I create a new Lead via POST with:
      | field | value |
      | Name  | Invalid Test |
      | Type__c | INVALID_VALUE_### |
    Then the API should return an error
    And the error response should mention "Type"

  @SF-623 @SF-623-API-007 @p2 @negative @null-value
  Scenario: API - Handle null Type__c value
    Given I have a test Lead created via API without Type
    When I query the Lead record via API
    Then the "Type__c" should be null or empty


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: Verify "Type" behavior on Lead
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: a Lead exists with "Type__c" populatedWhen the Lead is convertedT
  #     → Should be tested via BOTH | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 24
  # Existing Steps Used: 24
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 24/24 (100%)
  #   - Feature-Specific Steps Used: 0
