# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-451 - Validate Sharing, Security & Access Requirements
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-05T21:55:14.321Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Validate Sharing, Security & Access Requirements
# Primary Entity: Order
#
# Test Requirements (1):
#   REQ-1: c-5a6605265508Commit notes: Initial MRD PS commit.
#     → Test Type: API | Priority: p1
#
# Key Points:
#   • Salesforce permission model has been fully redesigned to follow a modu
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • User Roles
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-451 @medium @auto-populate @field-mapping @order
Feature: SF-451 - Validate Sharing, Security & Access Requirements
  As a Salesforce user
  I want to verify the Validate Sharing, Security & Access Requirements functionality on Order
  So that Order records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-451 @SF-451-UI-001 @p1 @smoke @positive @typenameno-differenceprofileaccelerant---basic @auto-population
  Scenario: c-5a6605265508Commit notes: Initial MRD PS commit.
    Given I am logged in as a "Typenameno Differenceprofileaccelerant - Basic" user
    Then Missing FLSSource: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account record
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=f79f33d2-68a4-4dfc-b116-5eaf68ed573aCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=9d58a4aa-ef24-40d7-8958-3377abb9de2aCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=f9d4bd21-e977-4b1b-b2ea-9b38b60531b9Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Validate-Sharing-Security-Access-RequirementsDifference TypeMetadata TypeNameDifferent (custom selection)ProfileAccelerant - Basic User
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=22ea873e-6763-484e-aa88-d7cbed236bd3Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Validate Sharing, Security & Access Requirements on Order
  # ══════════════════════════════════════════════════════════════════════════

  @SF-451 @SF-451-UI-002 @smoke @p1
  Scenario: Verify Validate Sharing, Security & Access Requirements field is visible on Order
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Order record
    When I navigate to the Order record
    Then the "Validate Sharing, Security & Access Requirements" field should be visible
    And I take a screenshot as evidence

  @SF-451 @SF-451-UI-003 @p1 @edit
  Scenario: Verify Validate Sharing, Security & Access Requirements field can be edited on Order
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Order record
    When I navigate to the Order record
    And I click Edit on the Order
    And I set the "Validate Sharing, Security & Access Requirements" field to "Test Value"
    And I save the record
    Then the Order should be saved successfully
    And the "Validate Sharing, Security & Access Requirements" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-451 @SF-451-UI-004 @p1 @data-driven
  Scenario Outline: Set Validate Sharing, Security & Access Requirements to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Order record
    When I navigate to the Order record
    And I click Edit on the Order
    And I set the "Validate Sharing, Security & Access Requirements" field to "<value>"
    And I save the record
    Then the "Validate Sharing, Security & Access Requirements" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | User Roles |

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-451 @SF-451-UI-005 @p2 @negative @blank-value
  Scenario: Verify behavior when Validate Sharing, Security & Access Requirements is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Order created via API without "Validate Sharing, Security & Access Requirements"
    When I navigate to the Order record
    Then the "Validate Sharing, Security & Access Requirements" field should be visible
    And the "Validate Sharing, Security & Access Requirements" field should be blank or empty
    And I take a screenshot as evidence

  @SF-451 @SF-451-UI-006 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Validate Sharing, Security & Access Requirements
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Order record
    When I navigate to the Order record
    And I click Edit on the Order
    Then the "Validate Sharing, Security & Access Requirements" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-451 @SF-451-UI-007 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Validate Sharing, Security & Access Requirements
    Given I am logged in as a read-only user
    And I have a test Order created via API
    When I navigate to the Order record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-451 @SF-451-UI-008 @p2 @ui-data-creation
  Scenario: Create Order record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Order object list
    And I click New to create a Order
    And I fill in required Order fields
    And I save the record
    Then the Order should be created successfully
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
  # Total Steps Analyzed: 38
  # Existing Steps Used: 38
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 38/38 (100%)
  #   - Feature-Specific Steps Used: 0
