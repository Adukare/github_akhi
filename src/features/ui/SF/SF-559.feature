# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-559 - Add field Dataverse_ID_c field to contact object
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-13T21:44:35.956Z (FeatureGenerator v3.1)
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
# Overview: Add field Dataverse_ID_c field to contact object
# Primary Entity: Contact
#
# Fields Involved (1):
#   • Dataverse_ID_c field to contact object (Dataverse_ID_c_field_to_contact_object__c) - modify
#
# Test Requirements (7):
#   REQ-1: Verify "Dataverse_ID_c field to contact object" behavior on Conta
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Create hidden Dataverse ID field on Contact
#     → Test Type: UI | Priority: p1
#   REQ-3: New Salesforce Contact initially has no Dataverse ID
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Dataverse ID is populated only by MuleSoft integrationGiven a Con
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Prevent manual or non-integration updates to Dataverse IDGiven a 
#     → Test Type: UI | Priority: p2
#   REQ-6: Dataverse ID is immutable once setGiven Dataverse_ID__c is alread
#     → Test Type: BOTH | Priority: p2
#   REQ-7: mean to say once it is populated it cannot be edited? If in caes 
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

@ui @salesforce @SF-559 @medium @field-visibility @contact
Feature: SF-559 - Add field Dataverse_ID_c field to contact object
  As a Salesforce user
  I want to verify the Dataverse_ID__c functionality on Contact
  So that Contact records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-001 @p1 @smoke @positive @api-only-to-the-mulesoft-integration @field-visibility @create
  Scenario: Create hidden Dataverse ID field on Contact
    Given I am logged in as a "Api Only To The Mulesoft Integration" user
    Given The Contact object
    Given The field "Dataverse_ID__c" is created
    Given It must be of type Text(36)
    Given Labeled "Dataverse ID"
    Given Excluded from all page layouts
    Given Visible
    Given Writable via API only to the MuleSoft integration user
    When The field "Dataverse_ID__c" is created
    When It must be of type Text(36)
    When Labeled "Dataverse ID"
    When Excluded from all page layouts
    When Visible
    When Writable via API only to the MuleSoft integration user
    Then It must be of type Text(36)
    Then Labeled "Dataverse ID"
    Then Excluded from all page layouts
    Then Visible
    Then Writable via API only to the MuleSoft integration user
    Then Labeled "Dataverse ID"
    Then Excluded from all page layouts
    Then Visible and writable via API only to the MuleSoft integration user
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-002 @p1 @positive @field-visibility @create
  Scenario: New Salesforce Contact initially has no Dataverse ID
    Given I am logged in as a "Accelerant - System administrator" user
    Given A user creates a new Contact in Salesforce
    And the record should be saved successfully
    Then Dataverse_ID__c must be blank
    Then It must remain blank until a successful response is received from Dataverse via the MuleSoft integration
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-003 @p1 @positive @api-receives-the-dataverse-record-id-this-update-succeeds-without @field-visibility
  Scenario: Dataverse ID is populated only by MuleSoft integrationGiven a Contact record exists in Salesforce without a Dataverse ID
    Given I am logged in as a "Api Receives The Dataverse Record Id This Update Succeeds Without" user
    When The MuleSoft integration user sends the Contact to Dataverse
    When Receives the Dataverse record ID
    Then The MuleSoft integration user populates Dataverse_ID__c via API
    Then Receives the Dataverse record ID
    Then This update succeeds without user interaction
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-004 @p2 @negative @field-visibility @update
  Scenario: Prevent manual or non-integration updates to Dataverse IDGiven a user or system other than the MuleSoft integration user attempts to create or update Dataverse_ID__c
    Given I am logged in as a "Accelerant - System administrator" user
    And the record should be saved successfully
    Then The save is blocked
    Then I should see a validation error
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-005 @p2 @negative @field-visibility
  Scenario: Dataverse ID is immutable once setGiven Dataverse_ID__c is already populated on a Contact
    Given I am logged in as a "Accelerant - System administrator" user
    When Any user or system (including the MuleSoft integration) attempts to change or clear the value
    Then The save is blocked
    Then I should see a validation error
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-006 @p2 @negative @data-driven @differentiate-the-update-done-by-any @field-visibility @update @read-only
  Scenario: mean to say once it is populated it cannot be edited? If in caes we want to block field update just via UI or non-integration API, It might not be technically feasible.
    Given I am logged in as a "Differentiate The Update Done By Any" user
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-007 @smoke @p1 @admin
  Scenario: Verify "Dataverse_ID__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Contact object list
    And I click New to create a Contact
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-008 @p2 @edit-form
  Scenario: Verify "Dataverse_ID__c" is visible on Contact edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Dataverse_ID__c on Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-009 @smoke @p1
  Scenario: Verify Dataverse_ID__c field is visible on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    Then the "Dataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-010 @p1 @edit
  Scenario: Verify Dataverse_ID__c field can be edited on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    And I set the "Dataverse_ID__c" field to "Test Value"
    And I save the record
    Then the Contact should be saved successfully
    And the "Dataverse_ID__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD BEHAVIOR: Dataverse_ID_c_field_to_contact_object__c on Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-011 @smoke @p1 @read-only
  Scenario: Verify Dataverse_ID_c_field_to_contact_object__c is read-only on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    Then the "Dataverse_ID_c_field_to_contact_object__c" field should not be editable
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-012 @p1 @negative
  Scenario: Verify user cannot modify Dataverse_ID_c_field_to_contact_object__c after Contact creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    Then the "Dataverse_ID_c_field_to_contact_object__c" field should be read-only
    And attempting to edit the Dataverse_ID_c_field_to_contact_object__c should not be possible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-013 @p2 @negative @blank-value
  Scenario: Verify behavior when Dataverse_ID__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Contact created via API without "Dataverse_ID__c"
    When I navigate to the Contact record
    Then the "Dataverse_ID__c" field should be visible
    And the "Dataverse_ID__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-014 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Dataverse_ID__c
    Given I am logged in as a read-only user
    And I have a test Contact created via API
    When I navigate to the Contact record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-559 @SF-559-UI-015 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Dataverse_ID__c
    Given I am logged in as a standard user
    And I have a test Contact created via API
    When I navigate to the Contact record
    Then the "Dataverse_ID__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-559 @SF-559-UI-016 @p2 @ui-data-creation
  Scenario: Create Contact record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Contact object list
    And I click New to create a Contact
    And I fill in required Contact fields
    And I save the record
    Then the Contact should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 7
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (7):
  #   REQ-1: Verify "Dataverse_ID_c field to contact object" behavior on Conta
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: Create hidden Dataverse ID field on Contact
  #     → Should be tested via UI | Priority: p1
  #   REQ-3: New Salesforce Contact initially has no Dataverse ID
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: Dataverse ID is populated only by MuleSoft integrationGiven a Con
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Prevent manual or non-integration updates to Dataverse IDGiven a 
  #     → Should be tested via UI | Priority: p2
  #   REQ-6: Dataverse ID is immutable once setGiven Dataverse_ID__c is alread
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: mean to say once it is populated it cannot be edited? If in caes 
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 109
  # Existing Steps Used: 109
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 109/109 (100%)
  #   - Feature-Specific Steps Used: 0
