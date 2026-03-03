# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-620 - Add Dataverse_Id__c field on the Member Legal Entity Relationship object
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-13T22:53:29.947Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 4
# Description: Risk-Based Testing (RBT) - Focus on user story scenarios (UI comprehensive, API minimal 1-2 tests)
# RBT Approach: UI tests focus on user story scenarios, API tests limited to 1-2 smoke tests
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Add Dataverse_Id__c field on the Member Legal Entity Relationship object
# Primary Entity: Record
#
# Fields Involved (1):
#   • Dataverse Id (Dataverse_Id__c) - create
#
# Test Requirements (3):
#   REQ-1: Verify "Dataverse Id" functionality on Record
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Create hidden Dataverse ID field on Member Legal Entity Relations
#     → Test Type: BOTH | Priority: p1
#   REQ-3: and Scenario 3, MuleSoft integration is mentioned. How can we ide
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

@api @salesforce @SF-620 @medium @salesforce @field-visibility
Feature: API - SF-620 - Add Dataverse_Id__c field on the Member Legal Entity Relationship object

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # API SMOKE TEST (Mode 4 - Field Existence)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-620 @SF-620-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify Dataverse_Id__c field exists on Record
    When I describe the Record object fields
    Then the "Dataverse_Id__c" field should exist

  # ══════════════════════════════════════════════════════════════════════════
  # API SMOKE TEST (Mode 4 - Integration Only)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-620 @SF-620-API-002 @smoke @p1 @api-create
  Scenario: API - Create Record with Dataverse_Id__c (Integration Smoke Test)
    When I create a new Record via POST with:
      | field | value |
      | Name | Test Value |
      | Dataverse_Id__c | <test_value> |
    Then the API should return status code 201
    And the response should contain the new Record ID


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 3
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (3):
  #   REQ-1: Verify "Dataverse Id" functionality on Record
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: Create hidden Dataverse ID field on Member Legal Entity Relations
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-3: and Scenario 3, MuleSoft integration is mentioned. How can we ide
  #     → Should be tested via BOTH | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 5
  # Existing Steps Used: 5
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 5/5 (100%)
  #   - Feature-Specific Steps Used: 0
