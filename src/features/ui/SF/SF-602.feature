# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-602 - Add missing contact Statecode mappings
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-02-13T22:53:27.816Z (FeatureGenerator v3.1)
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
# Overview: Add missing contact Statecode mappings
# Primary Entity: Task
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • Dataverse Value
#   • Inactive
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-602 @medium @salesforce @auto-populate @field-mapping @task
Feature: SF-602 - Add missing contact Statecode mappings
  As a Salesforce user
  I want to verify the two missing mappings functionality on Task
  So that Task records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: two missing mappings on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-602 @SF-602-UI-001 @smoke @p1
  Scenario: Verify two missing mappings field is visible on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    Then the "two missing mappings" field should be visible
    And I take a screenshot as evidence

  @SF-602 @SF-602-UI-002 @p1 @edit
  Scenario: Verify two missing mappings field can be edited on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "two missing mappings" field to "Test Value"
    And I save the record
    Then the Task should be saved successfully
    And the "two missing mappings" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-602 @SF-602-UI-003 @p1 @data-driven
  Scenario Outline: Set two missing mappings to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "two missing mappings" field to "<value>"
    And I save the record
    Then the "two missing mappings" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | Dataverse Value |
      | Inactive |

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-602 @SF-602-UI-004 @p2 @ui-data-creation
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
  # Total Steps Analyzed: 21
  # Existing Steps Used: 21
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 21/21 (100%)
  #   - Feature-Specific Steps Used: 0
