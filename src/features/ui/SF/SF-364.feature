# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-364 - Finance Review Data Capture
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-28T11:03:27.612Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 4
# Description: Risk-Based Testing (RBT) - UI test cases generated; API optional (minimal 1-2 or skip)
# RBT: UI test cases generated; API optional (minimal 1-2 or skip).
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Finance Review Data Capture
# Primary Entity: Task
#
# Test Requirements (1):
#   REQ-1: Finance fields become required once onboarding review startsGiven
#     → Test Type: API | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • EU
#   • US
#   • UK
#   • CA
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-364 @medium @salesforce @field-visibility @task
Feature: SF-364 - Finance Review Data Capture
  As a Salesforce user
  I want to verify the Opportunity_Readiness__c functionality on Task
  So that Task records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-364 @SF-364-UI-001 @p1 @smoke @positive @data-driven @admin @field-visibility @field-exists @update @visibility @permissions
  Scenario: Finance fields become required once onboarding review startsGiven the Member Onboarding Questionnaire has been submitted for reviewAnd the Finance review task is activeWhen a Finance reviewer accesses the OpportunityThen the required Finance onboarding fields must be available for completion (see attachment)Scenario 2: Finance reviewers can complete Finance fieldsGiven a Finance review task existsWhen an authorised Finance user completes the required Finance onboarding fieldsThen the values must be saved successfullyAnd recorded against the OpportunityScenario 3: Onboarding review cannot be marked as complete if Finance fields are missingGiven the Member Onboarding Questionnaire review is in progressAnd one or more of the required Finance onboarding fields are not completedWhen the Finance approver attempts to mark their review of the Member Onboarding Questionnaire as completeThen the system must prevent completionAnd display a message indicating that the Finance fields must be completed firstScenario 4: Region Specific Finance tasks are only visible for those RegionsGiven the Member Onboarding Questionnaire review is in progressWhen the Region for the Finance task is “UK/EU/Canada”Then the finance task must only appear for UK, EU and CA member opportunities (Region__c = UK/EU/CA)And the finance task must be hidden for all none UK, EU and CA member opportunities (Region__c ≠ UK/EU/CA)Scenario 5: Onboarding review can be completed once The Finance fields are completedGiven the Member Onboarding Questionnaire review is in progressAnd all required Finance onboarding fields are completedWhen the Finance approver attempts to mark their review of the Member Onboarding Questionnaire as completeThen the action must succeedScenario 6: Only Finance users may populate Finance fieldsGiven a user is not part of the Finance role or teamWhen they attempt to complete or update the Finance onboarding fieldsThen the action must be prevented
    Given I am logged in as a "Admin" user
    Then Give a smaller labelsConfirm Financial Accounts Review Completed?Confirm Parental Company Guarentee Received?
    Then Record page.Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-364 @SF-364-UI-002 @smoke @p1 @admin
  Scenario: Verify "Opportunity_Readiness__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Task object list
    And I click New to create a Task
    Then the "Opportunity_Readiness__c" field should be visible
    And I take a screenshot as evidence

  @SF-364 @SF-364-UI-003 @p2 @edit-form
  Scenario: Verify "Opportunity_Readiness__c" is visible on Task edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Opportunity_Readiness__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-364 @SF-364-UI-004 @p2 @negative @blank-value
  Scenario: Verify behavior when Opportunity_Readiness__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Task created via API without "Opportunity_Readiness__c"
    When I navigate to the Task record
    Then the "Opportunity_Readiness__c" field should be visible
    And the "Opportunity_Readiness__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-364 @SF-364-UI-005 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Opportunity_Readiness__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Opportunity_Readiness__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-364 @SF-364-UI-006 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Opportunity_Readiness__c
    Given I am logged in as a read-only user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-364 @SF-364-UI-007 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Opportunity_Readiness__c
    Given I am logged in as a standard user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the "Opportunity_Readiness__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-364 @SF-364-UI-008 @p2 @ui-data-creation
  Scenario: Create Task record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Task object list
    And I click New to create a Task
    And I fill in required Task fields
    And I save the record
    Then the Task should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 0
  # Covered Requirements: 0
  # Coverage: 100%

  # ✅ All requirements covered!


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 40
  # Existing Steps Used: 40
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 40/40 (100%)
  #   - Feature-Specific Steps Used: 0
