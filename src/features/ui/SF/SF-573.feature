# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-573 - Account.Ownership field should be mandatory
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2025-12-24T19:13:14.124Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Account.Ownership field should be mandatory
# Primary Entity: Account
#
# Fields Involved (1):
#   • should be mandatory (should_be_mandatory__c) - modify
#
# Test Requirements (3):
#   REQ-1: Ownership field is mandatory on all Account Types
#     → Test Type: UI | Priority: p1
#   REQ-2: Ownership field visible on all Account Types
#     → Test Type: UI | Priority: p2
#   REQ-3: Consistency across integrations and reporting
#     → Test Type: API | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-573 @medium @field-visibility @account
Feature: SF-573 - Account.Ownership field should be mandatory
  As a Salesforce user
  I want to verify the Ownership functionality on Account
  So that Account records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-001 @p1 @smoke @negative @user-is-creating-or-editing-an-account-record-when-the @field-visibility
  Scenario: Ownership field is mandatory on all Account Types
    Given I am logged in as a "User Is Creating Or Editing An Account Record When The" user
    And I click Edit on the Account
    And I save the record
    Given The "Ownership" field must be populated
    Given The save must be blocked if Ownership is blank
    And I should see a validation error
    Given "Ownership is required for all Accounts."
    When I save the record
    When The "Ownership" field must be populated
    When The save must be blocked if Ownership is blank
    And I should see a validation error
    When "Ownership is required for all Accounts."
    Then The "Ownership" field must be populated
    Then The save must be blocked if Ownership is blank
    Then I should see a validation error
    Then "Ownership is required for all Accounts."
    Then The save must be blocked if Ownership is blank
    Then I should see a validation error
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-002 @p1 @negative @the-ownership-field-exists-on-the-account-object-when-the @field-visibility @visibility
  Scenario: Ownership field visible on all Account Types
    Given I am logged in as a "The Ownership Field Exists On The Account Object When The" user
    Given The Ownership field exists on the Account object
    And I navigate to the Account record
    Given The Ownership field must be visible on all Account record types
    Given Must not be hidden for any Account type
    When I navigate to the Account record
    When The Ownership field must be visible on all Account record types
    When Must not be hidden for any Account type
    Then The Ownership field must be visible on all Account record types
    Then Must not be hidden for any Account type
    Then Must not be hidden for any Account type
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-003 @p1 @negative @field-visibility
  Scenario: Consistency across integrations and reporting
    Given I am logged in as a "Accelerant - System administrator" user
    Given Ownership is required for all Accounts
    Given Ownership data is passed to integrations or used in reporting
    Given The field must always contain one of the approved values
    Given Must not be null or empty
    Given Commit succeeded: https://app.gearset.com/finished?deploymentId=c6e41ef1-d0d3-41f9-9d77-113783520987Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Given Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameDifferentCustom fieldAccount.OwnershipNo differenceCustom objectAccount
    Given Commit succeeded: https://app.gearset.com/finished?deploymentId=b964c1dc-de06-4f9b-b298-918c017cc044Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Given Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameNewValidation ruleAccount.Ownership_MandatoryNo differenceCustom objectAccount
    Given :check_mark: Successfully merged PR #87 from gs-pipeline/SF-573/Account-Ownership-field-should-be-mandatory_-_QA into QA
    When Ownership data is passed to integrations or used in reporting
    When The field must always contain one of the approved values
    When Must not be null or empty
    When Commit succeeded: https://app.gearset.com/finished?deploymentId=c6e41ef1-d0d3-41f9-9d77-113783520987Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    When Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameDifferentCustom fieldAccount.OwnershipNo differenceCustom objectAccount
    When Commit succeeded: https://app.gearset.com/finished?deploymentId=b964c1dc-de06-4f9b-b298-918c017cc044Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    When Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameNewValidation ruleAccount.Ownership_MandatoryNo differenceCustom objectAccount
    When :check_mark: Successfully merged PR #87 from gs-pipeline/SF-573/Account-Ownership-field-should-be-mandatory_-_QA into QA
    Then The field must always contain one of the approved values
    Then Must not be null or empty
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=c6e41ef1-d0d3-41f9-9d77-113783520987Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameDifferentCustom fieldAccount.OwnershipNo differenceCustom objectAccount
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=b964c1dc-de06-4f9b-b298-918c017cc044Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Account-Ownership-field-should-be-mandatoryDifference TypeMetadata TypeNameNewValidation ruleAccount.Ownership_MandatoryNo differenceCustom objectAccount
    Then :check_mark: Successfully merged PR #87 from gs-pipeline/SF-573/Account-Ownership-field-should-be-mandatory_-_QA into QA
    Then Must not be null or empty
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Ownership on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-004 @smoke @p1
  Scenario: Verify Ownership field is visible on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Ownership" field should be visible
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-005 @p1 @edit
  Scenario: Verify Ownership field can be edited on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    And I set the "Ownership" field to "Test Value"
    And I save the record
    Then the Account should be saved successfully
    And the "Ownership" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: Ownership on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-006 @smoke @p1 @admin
  Scenario: Verify Ownership is visible for admin users
    Given I am logged in as an admin user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Ownership" field should be visible
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-007 @p1 @standard-user @negative
  Scenario: Verify Ownership is NOT visible for standard users
    Given I am logged in as a standard user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Ownership" field should not be visible
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-008 @p2 @detail-view
  Scenario: Verify Ownership visibility on Account detail page
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Ownership" field should be visible in the details section
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD BEHAVIOR: should_be_mandatory__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-009 @smoke @p1 @read-only
  Scenario: Verify should_be_mandatory__c is read-only on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "should_be_mandatory__c" field should not be editable
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-010 @p1 @negative
  Scenario: Verify user cannot modify should_be_mandatory__c after Account creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "should_be_mandatory__c" field should be read-only
    And attempting to edit the should_be_mandatory__c should not be possible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-011 @p2 @negative @blank-value
  Scenario: Verify behavior when Ownership is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API without "Ownership"
    When I navigate to the Account record
    Then the "Ownership" field should be visible
    And the "Ownership" field should be blank or empty
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-012 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Ownership
    Given I am logged in as a read-only user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-573 @SF-573-UI-013 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Ownership
    Given I am logged in as a standard user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the "Ownership" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-573 @SF-573-UI-014 @p2 @ui-data-creation
  Scenario: Create Account record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Account object list
    And I click New to create a Account
    And I fill in required Account fields
    And I save the record
    Then the Account should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-1: Ownership field is mandatory on all Account Types
  #     → Should be tested via UI | Priority: p1
  #   REQ-2: Ownership field visible on all Account Types
  #     → Should be tested via UI | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 96
  # Existing Steps Used: 96
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 96/96 (100%)
  #   - Feature-Specific Steps Used: 0
