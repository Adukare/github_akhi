# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-614 - Derive and maintain Is_Active__c on Member Legal Entity Relationship records
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-28T11:03:30.487Z (FeatureGenerator v3.1)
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
# Overview: Derive and maintain Is_Active__c on Member Legal Entity Relationship records
# Primary Entity: Record
#
# Fields Involved (1):
#   • Is Active (Is_Active__c) - modify
#
# Test Requirements (3):
#   REQ-1: Verify "Is Active" behavior on Record
#     → Test Type: BOTH | Priority: p2
#   REQ-2: to make it more explicit that we want to add this field. The othe
#     → Test Type: API | Priority: p1
#   REQ-3: d2cdcCommit notes: Utils classSource: Dev (gearsetintegration@acc
#     → Test Type: API | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-614 @medium @salesforce @field-visibility
Feature: SF-614 - Derive and maintain Is_Active__c on Member Legal Entity Relationship records
  As a Salesforce user
  I want to verify the Is_Active__c functionality on Record
  So that Record records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-001 @p1 @smoke @positive @data-driven @field-visibility @create
  Scenario: to make it more explicit that we want to add this field. The other parts you are talking about will be covered in  - I have notes there but the full analysis and write up needs to be done.
    Given I am logged in as a "Accelerant - System administrator" user
    Then Batch classSource: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-002 @p1 @positive @qa-mrd-user @field-visibility
  Scenario: d2cdcCommit notes: Utils classSource: Dev (gearsetintegration@accelins.com.sbxcmn)
    Given I am logged in as a "QA MRD User" user
    Then Salesforce Inspector to test some scenarios
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Is_Active__c on Record
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-003 @smoke @p1
  Scenario: Verify Is_Active__c field is visible on Record
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Record record
    When I navigate to the Record record
    Then the "Is_Active__c" field should be visible
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-004 @p1 @edit
  Scenario: Verify Is_Active__c field can be edited on Record
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Record record
    When I navigate to the Record record
    And I click Edit on the Record
    And I set the "Is_Active__c" field to "Test Value"
    And I save the record
    Then the Record should be saved successfully
    And the "Is_Active__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PERMISSION-BASED: Is_Active__c on Record
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-005 @smoke @p1 @admin
  Scenario: Verify admin user can access Is_Active__c
    Given I am logged in as an admin user
    And I have an existing Record record
    When I navigate to the Record record
    Then the "Is_Active__c" field should be visible
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-006 @p1 @standard-user @negative
  Scenario: Verify standard user cannot access Is_Active__c
    Given I am logged in as a standard user
    And I have an existing Record record
    When I navigate to the Record record
    Then the "Is_Active__c" field should not be visible
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-007 @p2 @read-only-user @negative
  Scenario: Verify read-only user cannot edit Is_Active__c
    Given I am logged in as a read-only user
    And I have an existing Record record
    When I navigate to the Record record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD BEHAVIOR: Is_Active__c on Record
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-008 @smoke @p1 @read-only
  Scenario: Verify Is_Active__c is read-only on Record
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Record record
    When I navigate to the Record record
    And I click Edit on the Record
    Then the "Is_Active__c" field should not be editable
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-009 @p1 @negative
  Scenario: Verify user cannot modify Is_Active__c after Record creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Record record
    When I navigate to the Record record
    And I click Edit on the Record
    Then the "Is_Active__c" field should be read-only
    And attempting to edit the Is_Active__c should not be possible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-010 @p2 @negative @blank-value
  Scenario: Verify behavior when Is_Active__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Record created via API without "Is_Active__c"
    When I navigate to the Record record
    Then the "Is_Active__c" field should be visible
    And the "Is_Active__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-011 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Is_Active__c
    Given I am logged in as a read-only user
    And I have a test Record created via API
    When I navigate to the Record record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-614 @SF-614-UI-012 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Is_Active__c
    Given I am logged in as a standard user
    And I have a test Record created via API
    When I navigate to the Record record
    Then the "Is_Active__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-614 @SF-614-UI-013 @p2 @ui-data-creation
  Scenario: Create Record record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Record object list
    And I click New to create a Record
    And I fill in required Record fields
    And I save the record
    Then the Record should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 1
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (1):
  #   REQ-1: Verify "Is Active" behavior on Record
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 65
  # Existing Steps Used: 65
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 65/65 (100%)
  #   - Feature-Specific Steps Used: 0
