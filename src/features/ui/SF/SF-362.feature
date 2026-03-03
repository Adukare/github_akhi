# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-362 - Compliance Data Capture for Member Onboarding Review
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-28T11:03:24.609Z (FeatureGenerator v3.1)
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
# Overview: Compliance Data Capture for Member Onboarding Review
# Primary Entity: Task
#
# Test Requirements (1):
#   REQ-1: Compliance fields become required once onboarding review startsGi
#     → Test Type: BOTH | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • US
#   • UK
#   • EU
#   • CA
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-362 @medium @salesforce @field-visibility @task
Feature: SF-362 - Compliance Data Capture for Member Onboarding Review
  As a Salesforce user
  I want to verify the Region__c functionality on Task
  So that Task records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-362 @SF-362-UI-001 @p1 @smoke @positive @field-visibility @field-exists @update @visibility @permissions
  Scenario: Compliance fields become required once onboarding review startsGiven the Member Onboarding Questionnaire has been submitted for reviewAnd the Compliance review task is activeWhen a Compliance reviewer accesses the OpportunityThen the required Compliance onboarding fields must be available for completion (see attachment)Scenario 2: Compliance reviewers can complete compliance fieldsGiven a Compliance review task existsWhen an authorised Compliance user complete the required Compliance onboarding fieldsThen the values must be saved successfullyAnd recorded against the OpportunityScenario 3: Onboarding review cannot be marked as complete if Compliance fields are missingGiven the Member Onboarding Questionnaire review is in progressAnd one or more required Compliance onboarding fields are not completedWhen the Compliance approver attempts to mark their review of the Member Onboarding Questionnaire as completeThen the system must prevent completionAnd display a message indicating that Compliance fields must be completed firstScenario 4: Region Specific Compliance tasks are only visible for those RegionsGiven the Member Onboarding Questionnaire review is in progressWhen the Region for the Compliance task is “US”Then the Compliance task must only appear for US member opportunities (Region__c = US)And thee Compliance task must be hidden for all none US member opportunities (Region__c ≠ US)Scenario 5: Onboarding review can be completed once Compliance fields are completedGiven the Member Onboarding Questionnaire review is in progressAnd all required Compliance onboarding fields are completedWhen the Compliance approver attempts to mark their review of the Member Onboarding Questionnaire as completeThen the action must succeedScenario 6: Only Compliance users may complete Compliance fieldsGiven a user is not part of the Compliance role or teamWhen they attempt to complete or update the Compliance onboarding fieldsThen the action must be prevented
    Given I am logged in as a "Accelerant - System administrator" user
    Then Suggest smaller names?
    Then Each of the individual producers
    Then Each of the individual producersNational Producer Number for the AgencyNational Producer Number for the agency and each of the individual producersNational Producer Number for the Producer
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-362 @SF-362-UI-002 @smoke @p1 @admin
  Scenario: Verify "Region__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Task object list
    And I click New to create a Task
    Then the "Region__c" field should be visible
    And I take a screenshot as evidence

  @SF-362 @SF-362-UI-003 @p2 @edit-form
  Scenario: Verify "Region__c" is visible on Task edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Region__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-362 @SF-362-UI-004 @p2 @negative @blank-value
  Scenario: Verify behavior when Region__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Task created via API without "Region__c"
    When I navigate to the Task record
    Then the "Region__c" field should be visible
    And the "Region__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-362 @SF-362-UI-005 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Region__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Region__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-362 @SF-362-UI-006 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Region__c
    Given I am logged in as a read-only user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-362 @SF-362-UI-007 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Region__c
    Given I am logged in as a standard user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the "Region__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-362 @SF-362-UI-008 @p2 @ui-data-creation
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
  # Total Requirements: 1
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (1):
  #   REQ-1: Compliance fields become required once onboarding review startsGi
  #     → Should be tested via BOTH | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 45
  # Existing Steps Used: 45
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 45/45 (100%)
  #   - Feature-Specific Steps Used: 0
