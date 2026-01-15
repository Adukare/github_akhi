# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-482 - Hide Target Insured Industry field on Account
# Type: Story | Status: In development | Priority: Medium
# Feature Type: field-visibility
# Generated: 2025-12-19T15:08:12.820Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Hide Target Insured Industry field on Account
# Primary Entity: Account
#
# Fields Involved (1):
#   • Target Insured Industry (Target_Insured_Industry__c) - hide
#
# Test Requirements (4):
#   REQ-1: / WHEN / THEN):Account detail page (UI) → they open any Account r
#     → Test Type: UI | Priority: p1
#   REQ-2: a System Administrator or approved support role → they open any A
#     → Test Type: UI | Priority: p2
#   REQ-3: a non-admin user performs a global search or views lists/compact 
#     → Test Type: BOTH | Priority: p2
#   REQ-4: a non-admin user builds or views reports & dashboards → they try 
#     → Test Type: BOTH | Priority: p2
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

@ui @salesforce @SF-482 @medium @field-visibility @account
Feature: SF-482 - Hide Target Insured Industry field on Account
  As a Salesforce user
  I want to verify the Target Insured Industry functionality on Account
  So that Account records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-482 @SF-482-UI-001 @negative @data-driven @non-admin-user
  Scenario: Scenario 1
    Given I am logged in as a "Non-Admin User" user
    Given Account detail page (UI)
    When I navigate to the Account record
    Then Cannot be added through personalisation
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-002 @data-driven @admin
  Scenario: Scenario 2
    Given I am logged in as a "Admin" user
    Given A System Administrator or approved support role
    When I navigate to the Account record
    Then Target Insured Industry remains visibleSearch, Compact Layout & List Views
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-003 @data-driven @non-admin-user
  Scenario: Scenario 3
    Given I am logged in as a "Non-Admin User" user
    When Results or compact/list fields are shown
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-004 @data-driven @non-admin-user
  Scenario: Scenario 4
    Given I am logged in as a "Non-Admin User" user
    When They try to add or view Target Insured Industry
    Then The field is not available in the field picker
    Then Does not appear in report results for that user; admins can still report on the field
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: Target Insured Industry on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-482 @SF-482-UI-005 @smoke @p1 @admin
  Scenario: Verify Target Insured Industry is visible for admin users
    Given I am logged in as an admin user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Target Insured Industry" field should be visible
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-006 @p1 @standard-user @negative
  Scenario: Verify Target Insured Industry is NOT visible for standard users
    Given I am logged in as a standard user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Target Insured Industry" field should not be visible
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-007 @p2 @detail-view
  Scenario: Verify Target Insured Industry visibility on Account detail page
    Given I am logged in as a standard user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Target Insured Industry" field should be visible in the details section
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PERMISSION-BASED: Target_Insured_Industry__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-482 @SF-482-UI-008 @smoke @p1 @admin
  Scenario: Verify admin user can access Target_Insured_Industry__c
    Given I am logged in as an admin user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Target_Insured_Industry__c" field should be visible
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-009 @p1 @standard-user @negative
  Scenario: Verify standard user cannot access Target_Insured_Industry__c
    Given I am logged in as a standard user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Target_Insured_Industry__c" field should not be visible
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-010 @p2 @read-only-user @negative
  Scenario: Verify read-only user cannot edit Target_Insured_Industry__c
    Given I am logged in as a read-only user
    And I have an existing Account record
    When I navigate to the Account record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-482 @SF-482-UI-011 @p2 @negative @blank-value
  Scenario: Verify behavior when Target Insured Industry is blank
    Given I am logged in as a standard user
    And I have a test Account created via API without "Target Insured Industry"
    When I navigate to the Account record
    Then the "Target Insured Industry" field should be visible
    And the "Target Insured Industry" field should be blank or empty
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-012 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Target Insured Industry
    Given I am logged in as a standard user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "Target Insured Industry" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-013 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Target Insured Industry
    Given I am logged in as a read-only user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-482 @SF-482-UI-014 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Target Insured Industry
    Given I am logged in as a standard user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the "Target Insured Industry" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-482 @SF-482-UI-015 @p2 @ui-data-creation
  Scenario: Create Account record via UI
    Given I am logged in as a standard user
    When I navigate to the Account object list
    And I click New to create a Account
    And I fill in required Account fields
    And I save the record
    Then the Account should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 4
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (4):
  #   REQ-1: / WHEN / THEN):Account detail page (UI) → they open any Account r
  #     → Should be tested via UI | Priority: p1
  #   REQ-2: a System Administrator or approved support role → they open any A
  #     → Should be tested via UI | Priority: p2
  #   REQ-3: a non-admin user performs a global search or views lists/compact 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: a non-admin user builds or views reports & dashboards → they try 
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 77
  # Existing Steps Used: 77
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 77/77 (100%)
  #   - Feature-Specific Steps Used: 0
