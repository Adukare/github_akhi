# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-658 - Member Onboarding Questionnaire Completion
# Type: Story | Status: In QA | Priority: Highest
# Feature Type: field-visibility
# Generated: 2026-02-22T16:37:51.857Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# OPPORTUNITY SUMMARY CONTEXT (related stories):
#   SF-357: Opportunity Summary questionnaire (Opportunity Readiness); MRD completes fields, Submit for Approval.
#   SF-656: Approval routing by Member Operating Region; Executive Team approvers.
#   SF-648: Executive Approval on Opportunity; submission triggers approval; fields read-only until approved/returned.
#   SF-657: Approval outcomes (Approved / Rejected / Returned); stage progression to Due Diligence.
#   SF-658: Member Onboarding Questionnaire; questionnaire receipt task.
#   Field list: data/excel/Opportunity Summary Fields (1).xlsx
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 4
# Description: Risk-Based Testing (RBT) - UI test cases generated; API optional (minimal 1-2 or skip)
# RBT: API optional - 1-2 minimal smoke scenarios only (skip API file if not needed).
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Member Onboarding Questionnaire Completion
# Primary Entity: Task
#
# Account Types Involved (1):
#   • Member
#
# Test Requirements (4):
#   REQ-1: Moving Opportunity to Due Diligence triggers notification to MRDG
#     → Test Type: BOTH | Priority: p1
#   REQ-2: , I just want to make sure I’m understanding the intent correctly
#     → Test Type: BOTH | Priority: p2
#   REQ-3: (uploading the questionnaire document to SharePoint via the Oppor
#     → Test Type: BOTH | Priority: p2
#   REQ-4: and 5 - hopefully that works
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

@api @salesforce @SF-658 @highest @salesforce @field-visibility @task
Feature: API - SF-658 - Member Onboarding Questionnaire Completion

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # RBT (RISK-BASED TESTING) - API MINIMAL 1-2 TESTS
  # ══════════════════════════════════════════════════════════════════════════
  # Mode 4 generates only minimal API smoke; define full risk-based API tests manually if needed.
  #

  @SF-658 @SF-658-API-001 @smoke @p1 @rbt @field-exists
  Scenario: API (RBT) - Verify critical field exists on Task
    When I describe the Task object fields
    Then the "Questionnaires_Recipt__c" field should exist


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 4
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (4):
  #   REQ-1: Moving Opportunity to Due Diligence triggers notification to MRDG
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: , I just want to make sure I’m understanding the intent correctly
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: (uploading the questionnaire document to SharePoint via the Oppor
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: and 5 - hopefully that works
  #     → Should be tested via API | Priority: p2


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
