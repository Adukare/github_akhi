# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-361 - Operations Manager Review Data Capture
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-28T11:03:22.909Z (FeatureGenerator v3.1)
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
# Overview: Operations Manager Review Data Capture
# Primary Entity: Order
#
# Test Requirements (1):
#   REQ-1: Operations fields become required once onboarding review startsGi
#     → Test Type: BOTH | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-361 @medium @salesforce @field-visibility @order
Feature: SF-361 - Operations Manager Review Data Capture
  As a Salesforce user
  I want to verify the Operations Manager may complete the Operations functionality on Order
  So that Order records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-361 @SF-361-UI-001 @p1 @smoke @positive @data-driven @field-visibility @field-exists @update @visibility @permissions
  Scenario: Operations fields become required once onboarding review startsGiven the Member Onboarding Questionnaire has been submitted for reviewAnd the Operations review task is activeWhen the Operations Manager accesses the OpportunityThen the required Operations onboarding fields must be available for completion (see attachment)Scenario 2: Operations reviewers can complete Operations fieldsGiven a Operations review task existsWhen the Operations Manager for that opportunity completes the required Operations onboarding fieldsThen the values must be saved successfullyAnd recorded against the OpportunityScenario 3: Onboarding review cannot be marked as complete if Operations fields are not completedGiven the Member Onboarding Questionnaire review is in progressAnd one or more required Operations onboarding fields are not completedWhen the Operations Manager attempts to mark their review of the Member Onboarding Questionnaire as completeThen the system must prevent completionAnd display a message indicating that Operations fields must be completed firstScenario 4: Onboarding review can be completed once Required Operations fields are completedGiven the Member Onboarding Questionnaire review is in progressAnd all required Operations onboarding fields are completedWhen the Operations Manager attempts to mark their review of the Member Onboarding Questionnaire as completeThen the action must succeedScenario 5: Only the Operations Manager may complete the Operations fieldsGiven a user is not part the Operations manager for the OpportunityWhen they attempt to complete or update the Operations onboarding fieldsThen the action must be prevented
    Given I am logged in as a "Accelerant - System administrator" user
    Then Suggest a smaller name?
    Then Requirements agreedConfirm Premium Remittance & Cash Receipt Process AgreedConfirm data feeds been setup? (Transactional, Paid, Exposure)
    Then Requirements agreedBDX Cadence and Requirements AgreedConfirm Premium Remittance & Cash Receipt Process AgreedPremium Remittance AgreedConfirm Premium Remittance & Cash Receipt Process AgreedCash Receipt Process AgreedConfirm data feeds been setup? (Transactional, Paid, Exposure)Transactional Data Feeds SetupConfirm data feeds been setup? (Transactional, Paid, Exposure)Paid Data Feeds SetupConfirm data feeds been setup? (Transactional, Paid, Exposure)Exposure Data Feeds Setup
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Order
  # ══════════════════════════════════════════════════════════════════════════

  @SF-361 @SF-361-UI-002 @smoke @p1 @admin
  Scenario: Verify "Operations Manager may complete the Operations" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Order object list
    And I click New to create a Order
    Then the "Operations Manager may complete the Operations" field should be visible
    And I take a screenshot as evidence

  @SF-361 @SF-361-UI-003 @p2 @edit-form
  Scenario: Verify "Operations Manager may complete the Operations" is visible on Order edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Order record
    When I navigate to the Order record
    And I click Edit on the Order
    Then the "Operations Manager may complete the Operations" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-361 @SF-361-UI-004 @p2 @negative @blank-value
  Scenario: Verify behavior when Operations Manager may complete the Operations is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Order created via API without "Operations Manager may complete the Operations"
    When I navigate to the Order record
    Then the "Operations Manager may complete the Operations" field should be visible
    And the "Operations Manager may complete the Operations" field should be blank or empty
    And I take a screenshot as evidence

  @SF-361 @SF-361-UI-005 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Operations Manager may complete the Operations
    Given I am logged in as a read-only user
    And I have a test Order created via API
    When I navigate to the Order record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-361 @SF-361-UI-006 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Operations Manager may complete the Operations
    Given I am logged in as a standard user
    And I have a test Order created via API
    When I navigate to the Order record
    Then the "Operations Manager may complete the Operations" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-361 @SF-361-UI-007 @p2 @ui-data-creation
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
  # Total Requirements: 1
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (1):
  #   REQ-1: Operations fields become required once onboarding review startsGi
  #     → Should be tested via BOTH | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 39
  # Existing Steps Used: 39
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 39/39 (100%)
  #   - Feature-Specific Steps Used: 0
