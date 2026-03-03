# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-653 - Assign Onboarding Team
# Type: Story | Status: Ready for QA | Priority: Highest
# Feature Type: field-visibility
# Generated: 2026-02-13T22:53:35.048Z (FeatureGenerator v3.1)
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
# Overview: Assign Onboarding Team
# Primary Entity: Opportunity
#
# Test Requirements (2):
#   REQ-1: Role assignment requirements are identified at Due DiligenceGiven
#     → Test Type: API | Priority: p1
#   REQ-2: ba04fCommit notes: adding missing fieldSource: Dev (gearsetintegr
#     → Test Type: API | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# API TESTS - Comprehensive Coverage
#
# VALID VALUES FOR API TESTING:
#   • Operations Manager
#   • Claims Manager
#   • Lead Actuary
#
# NEGATIVE/BOUNDARY:
#   - Invalid values rejected
#   - Null/blank handling
#   - Field-level security
#
# ══════════════════════════════════════════════════════════════════════════════

@api @salesforce @SF-653 @highest @salesforce @field-visibility @opportunity
Feature: API - SF-653 - Assign Onboarding Team

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # API SMOKE TEST (Mode 4 - Field Existence)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-653 @SF-653-API-001 @smoke @p1 @field-exists
  Scenario: API - Verify New_Business__c field exists on Opportunity
    When I describe the Opportunity object fields
    Then the "New_Business__c" field should exist


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: Role assignment requirements are identified at Due DiligenceGiven
  #     → Should be tested via API | Priority: p1
  #   REQ-2: ba04fCommit notes: adding missing fieldSource: Dev (gearsetintegr
  #     → Should be tested via API | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 2
  # Existing Steps Used: 2
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 2/2 (100%)
  #   - Feature-Specific Steps Used: 0
