# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-517 - Create Dataverse ID Field on Account
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-13T21:44:34.986Z (FeatureGenerator v3.1)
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
# Overview: Create Dataverse ID Field on Account
# Primary Entity: Account
#
# Fields Involved (1):
#   • on Account (on_Account__c) - modify
#
# Test Requirements (9):
#   REQ-1: Verify "on Account" behavior on Account
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Create hidden Dataverse ID field on Account
#     → Test Type: UI | Priority: p1
#   REQ-3: New Salesforce Account initially has no Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Integration populates Dataverse ID after round-trip
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
#     → Test Type: BOTH | Priority: p2
#   REQ-6: Prevent manual edits to Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-7: , this will be taken care by the integration implementation team 
#     → Test Type: BOTH | Priority: p2
#   REQ-8: Integration populates Dataverse ID after round-trip
#     → Test Type: BOTH | Priority: p2
#   REQ-9: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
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

@ui @salesforce @SF-517 @medium @field-visibility @account
Feature: SF-517 - Create Dataverse ID Field on Account
  As a Salesforce user
  I want to verify the Dataverse_ID__c functionality on Account
  So that Account records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-001 @p1 @smoke @positive @api-to-integration @field-visibility @create
  Scenario: Create hidden Dataverse ID field on Account
    Given I am logged in as a "Api To Integration" user
    Given The Account object
    Given The field "Dataverse_ID__c" is created
    Given It must be of type Text(36)
    Given Labeled "Dataverse ID"
    Given Excluded from all page layouts
    Given Visible via API to integration users
    When The field "Dataverse_ID__c" is created
    When It must be of type Text(36)
    When Labeled "Dataverse ID"
    When Excluded from all page layouts
    When Visible via API to integration users
    Then It must be of type Text(36)
    Then Labeled "Dataverse ID"
    Then Excluded from all page layouts
    Then Visible via API to integration users
    Then Labeled "Dataverse ID"
    Then Excluded from all page layouts
    Then Visible via API to integration users
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-002 @p1 @positive @field-visibility @create
  Scenario: New Salesforce Account initially has no Dataverse ID
    Given I am logged in as a "Accelerant - System administrator" user
    Given A user creates a new Account in Salesforce
    And the record should be saved successfully
    Given "Dataverse_ID__c" should be blank
    And the record should be saved successfully
    When "Dataverse_ID__c" should be blank
    Then "Dataverse_ID__c" should be blank
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-003 @p1 @positive @read-only-user @field-visibility
  Scenario: Integration populates Dataverse ID after round-trip
    Given I am logged in as a "Read-Only User" user
    Given An Account in Salesforce without a Dataverse ID
    Given The Account has been sent to Dataverse
    Given Dataverse assigns a GUID
    Given Sends it back via the integration
    Given The integration must update "Dataverse_ID__c" with the 36-character ID
    And the "{fieldName}" field should not be visible or should be read-only
    When Dataverse assigns a GUID
    When Sends it back via the integration
    When The integration must update "Dataverse_ID__c" with the 36-character ID
    And the "{fieldName}" field should not be visible or should be read-only
    Then The integration must update "Dataverse_ID__c" with the 36-character ID
    Then the "{fieldName}" field should not be visible or should be read-only
    Then The Account has been sent to Dataverse
    Then Sends it back via the integration
    Then the "{fieldName}" field should not be visible or should be read-only
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-004 @p2 @negative @when-a @field-visibility @update
  Scenario: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged)
    Given I am logged in as a "When A" user
    Given An Account has a value in "Dataverse_ID__c"
    Given A user updates other Account fields in Salesforce
    Given Those updates are sent to Dataverse
    Given "Dataverse_ID__c" must not be changed or cleared
    When A user updates other Account fields in Salesforce
    When Those updates are sent to Dataverse
    When "Dataverse_ID__c" must not be changed or cleared
    Then Those updates are sent to Dataverse
    Then "Dataverse_ID__c" must not be changed or cleared
    Then "Dataverse_ID__c" must not be changed or cleared
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-005 @p2 @negative @what-are-the-integration @field-visibility @update
  Scenario: Prevent manual edits to Dataverse ID
    Given I am logged in as a "What Are The Integration" user
    Given A user attempts to edit "Dataverse_ID__c" in the UI or via non-integration API
    And the record should be saved successfully
    Given The save is blocked
    Given A message is shown: "Dataverse ID is system-managed
    And the "{fieldName}" field should not be visible or should be read-only
    Given Some questions please clarify:What are the Integration profiles to whom the field should be accessible?For
    And the record should be saved successfully
    When The save is blocked
    When A message is shown: "Dataverse ID is system-managed
    And the "{fieldName}" field should not be visible or should be read-only
    When Some questions please clarify:What are the Integration profiles to whom the field should be accessible?For
    Then The save is blocked
    Then A message is shown: "Dataverse ID is system-managed
    Then the "{fieldName}" field should not be visible or should be read-only
    Then Some questions please clarify:What are the Integration profiles to whom the field should be accessible?For
    Then the "{fieldName}" field should not be visible or should be read-only
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-006 @p2 @positive @data-driven @read-only-user @field-visibility @read-only
  Scenario: , this will be taken care by the integration implementation team or I need to handle as part of the ticket?For Scenario 3, The field shall become read-only for integration users only or for all profile users?Scenario 4, needs to be implemented as part of this story or it will be done by some integration team?
    Given I am logged in as a "Read-Only User" user
    Then Deployed independently
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-007 @p2 @positive @read-only-user @field-visibility
  Scenario: Integration populates Dataverse ID after round-trip
    Given I am logged in as a "Read-Only User" user
    Given An Account in Salesforce without a Dataverse ID
    Given The Account has been sent to Dataverse
    Given Dataverse assigns a GUID
    Given Sends it back via the integration
    Given The integration must update "Dataverse_ID__c" with the 36-character ID
    And the "{fieldName}" field should not be visible or should be read-only
    When Dataverse assigns a GUID
    When Sends it back via the integration
    When The integration must update "Dataverse_ID__c" with the 36-character ID
    And the "{fieldName}" field should not be visible or should be read-only
    Then The integration must update "Dataverse_ID__c" with the 36-character ID
    Then the "{fieldName}" field should not be visible or should be read-only
    Then The Account has been sent to Dataverse
    Then Sends it back via the integration
    Then the "{fieldName}" field should not be visible or should be read-only
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-008 @p2 @negative @data-driven @when-a @field-visibility @update
  Scenario: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged)
    Given I am logged in as a "When A" user
    Given An Account has a value in "Dataverse_ID__c"
    Given A user updates other Account fields in Salesforce
    Given Those updates are sent to Dataverse
    Given "Dataverse_ID__c" must not be changed or cleared
    Given Replicate in Dev Sandbox (sbxcmn)
    Given Let you know
    Given Commit succeeded: https://app.gearset.com/finished?deploymentId=7f9f6989-18c6-465c-ad54-e6328d232165Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And the "{fieldName}" field should not be visible or should be read-only
    Given :check_mark: Successfully merged PR #102 from gs-pipeline/SF-517/Create-Dataverse-ID-Field-on-Account_-_QA into QA
    When A user updates other Account fields in Salesforce
    When Those updates are sent to Dataverse
    When "Dataverse_ID__c" must not be changed or cleared
    When Replicate in Dev Sandbox (sbxcmn)
    When Let you know
    When Commit succeeded: https://app.gearset.com/finished?deploymentId=7f9f6989-18c6-465c-ad54-e6328d232165Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And the "{fieldName}" field should not be visible or should be read-only
    When :check_mark: Successfully merged PR #102 from gs-pipeline/SF-517/Create-Dataverse-ID-Field-on-Account_-_QA into QA
    Then Those updates are sent to Dataverse
    Then "Dataverse_ID__c" must not be changed or cleared
    Then Replicate in Dev Sandbox (sbxcmn)
    Then Let you know
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=7f9f6989-18c6-465c-ad54-e6328d232165Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then the "{fieldName}" field should not be visible or should be read-only
    Then :check_mark: Successfully merged PR #102 from gs-pipeline/SF-517/Create-Dataverse-ID-Field-on-Account_-_QA into QA
    Then "Dataverse_ID__c" must not be changed or cleared
    Then Replicate in Dev Sandbox (sbxcmn) and let you know
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-009 @smoke @p1 @admin
  Scenario: Verify "Dataverse_ID__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Account object list
    And I click New to create a Account
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-010 @p2 @edit-form
  Scenario: Verify "Dataverse_ID__c" is visible on Account edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Dataverse_ID__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-011 @smoke @p1
  Scenario: Verify Dataverse_ID__c field is visible on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-012 @p1 @edit
  Scenario: Verify Dataverse_ID__c field can be edited on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    And I set the "Dataverse_ID__c" field to "Test Value"
    And I save the record
    Then the Account should be saved successfully
    And the "Dataverse_ID__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD BEHAVIOR: on_Account__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-013 @smoke @p1 @read-only
  Scenario: Verify on_Account__c is read-only on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "on_Account__c" field should not be editable
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-014 @p1 @negative
  Scenario: Verify user cannot modify on_Account__c after Account creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "on_Account__c" field should be read-only
    And attempting to edit the on_Account__c should not be possible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Dataverse_ID__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-015 @smoke @p1
  Scenario: Verify Dataverse_ID__c field is visible on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-016 @p1 @edit
  Scenario: Verify Dataverse_ID__c field can be edited on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    And I set the "Dataverse_ID__c" field to "Test Value"
    And I save the record
    Then the Account should be saved successfully
    And the "Dataverse_ID__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-017 @p2 @negative @blank-value
  Scenario: Verify behavior when Dataverse_ID__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API without "Dataverse_ID__c"
    When I navigate to the Account record
    Then the "Dataverse_ID__c" field should be visible
    And the "Dataverse_ID__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-018 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Dataverse_ID__c
    Given I am logged in as a read-only user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-517 @SF-517-UI-019 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Dataverse_ID__c
    Given I am logged in as a standard user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the "Dataverse_ID__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-517 @SF-517-UI-020 @p2 @ui-data-creation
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
  # Total Requirements: 8
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (8):
  #   REQ-1: Verify "on Account" behavior on Account
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: Create hidden Dataverse ID field on Account
  #     → Should be tested via UI | Priority: p1
  #   REQ-3: New Salesforce Account initially has no Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: Integration populates Dataverse ID after round-trip
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Ongoing updates flow Salesforce → Dataverse (ID remains unchanged
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-6: Prevent manual edits to Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: , this will be taken care by the integration implementation team 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-8: Integration populates Dataverse ID after round-trip
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 170
  # Existing Steps Used: 170
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 170/170 (100%)
  #   - Feature-Specific Steps Used: 0
