# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-589 - Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: general
# Generated: 2026-01-13T21:44:37.981Z (FeatureGenerator v3.1)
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
# Overview: Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence
# Primary Entity: Task
#
# Account Types Involved (1):
#   • Member
#
# Test Requirements (2):
#   REQ-1: an Opportunity stage is updated to “Opportunity – Due Diligence” 
#     → Test Type: BOTH | Priority: p1
#   REQ-2: the Underwriter clicks the link in the notification → it opens → 
#     → Test Type: BOTH | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-589 @medium @task
Feature: SF-589 - Automatically create Underwriter task and send notifications when Opportunity enters Due Diligence
  As a Salesforce user
  I want to verify the Field functionality on Task
  So that Task records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-UI-001 @p1 @smoke @positive @general
  Scenario: Scenario 1
    Given I am logged in as a "Accelerant - System administrator" user
    When The update is saved
    Then A task is automatically created for the assigned Underwriter with a due date 3 days in the futureB. NotificationsGIVEN the task is created
    And I take a screenshot as evidence

  @SF-589 @SF-589-UI-002 @p1 @positive @data-driven @general
  Scenario: Scenario 2
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Underwriter clicks the link in the notification
    When It opens
    Then They are taken directly to the relevant Coding Questionnaire in Salesforce
    Then Completed
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Field on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-UI-003 @smoke @p1
  Scenario: Verify Field field is visible on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    Then the "Field" field should be visible
    And I take a screenshot as evidence

  @SF-589 @SF-589-UI-004 @p1 @edit
  Scenario: Verify Field field can be edited on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "Field" field to "Test Value"
    And I save the record
    Then the Task should be saved successfully
    And the "Field" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-UI-005 @p2 @negative @blank-value
  Scenario: Verify behavior when Field is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Task created via API without "Field"
    When I navigate to the Task record
    Then the "Field" field should be visible
    And the "Field" field should be blank or empty
    And I take a screenshot as evidence

  @SF-589 @SF-589-UI-006 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Field
    Given I am logged in as a read-only user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-589 @SF-589-UI-007 @p2 @ui-data-creation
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
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: an Opportunity stage is updated to “Opportunity – Due Diligence” 
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: the Underwriter clicks the link in the notification → it opens → 
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 42
  # Existing Steps Used: 42
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 42/42 (100%)
  #   - Feature-Specific Steps Used: 0
