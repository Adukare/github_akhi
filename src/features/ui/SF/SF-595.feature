# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-595 - Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-08T19:39:02.636Z (FeatureGenerator v3.1)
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
# Overview: Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact
# Primary Entity: Contact
#
# Fields Involved (1):
#   • identifiers available in Salesforce (identifiers_available_in_Salesforce__c) - modify
#
# Test Requirements (5):
#   REQ-1: Verify "identifiers available in Salesforce" behavior on Contact
#     → Test Type: BOTH | Priority: p2
#   REQ-2: the Account Team Member-to-Internal Contact field → I query Sales
#     → Test Type: BOTH | Priority: p1
#   REQ-3: I am processing a Salesforce Account Team Member record that is e
#     → Test Type: BOTH | Priority: p2
#   REQ-4: I am processing an Account Team Member record with an integrated 
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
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

@ui @salesforce @SF-595 @medium @auto-populate @field-mapping @contact
Feature: SF-595 - Make Dataverse field identifiers available in Salesforce for integration - AccountTeamMember -> Internal Contact
  As a Salesforce user
  I want to verify the Account Team Member record contains one or more integrated functionality on Contact
  So that Contact records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-001 @p1 @smoke @positive @the-account-team-member-to-internal-contact-field-value-mappings-are-defined-in-the-referenced-mapping-artefact-salesforce-holds-the-dataverse-identifiers-needed-to-satisfy-those-mappings-i-have-api-access-to-query-salesforce-as-the-mulesoft-integration @auto-population
  Scenario: Scenario 1
    Given I am logged in as a "The Account Team Member-to-internal Contact Field Value Mappings Are Defined In The Referenced Mapping Artefact Salesforce Holds The Dataverse Identifiers Needed To Satisfy Those Mappings I Have Api Access To Query Salesforce As The Mulesoft Integration" user
    Given The Account Team Member-to-Internal Contact field
    Given Value mappings are defined in the referenced mapping artefact
    Given Salesforce holds the Dataverse identifiers needed to satisfy those mappings
    When I query Salesforce to resolve the Dataverse ID for that value
    Then Salesforce returns the Dataverse ID needed for the Dataverse Internal Contact payload
    Then No Dataverse IDs or value-to-ID mappings are hard-coded in MuleSoftScenario: Only current/valid Dataverse IDs are returned for integration useGiven Salesforce holds Dataverse IDs for both current
    Then Historical mappings
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-002 @p1 @positive @auto-population
  Scenario: Scenario 2
    Given I am logged in as a "Accelerant - System administrator" user
    Given I am processing a Salesforce Account Team Member record that is eligible to be sent to Dataverse
    Given The Account Team Member record contains one or more integrated fields that require Dataverse IDs in the Internal Contact payload
    When I query Salesforce for the Dataverse IDs corresponding to the Account Team Member’s mapped field values
    Then Salesforce returns the Dataverse IDs for those values
    And I navigate to the Contact object list
    Then One or more integrated fields on the Account Team Member record have changed
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-003 @p1 @positive @auto-population
  Scenario: Scenario 3
    Given I am logged in as a "Accelerant - System administrator" user
    Given I am processing an Account Team Member record with an integrated field value that requires a Dataverse ID
    Given Salesforce does not hold a valid Dataverse ID for that value
    When I query Salesforce to resolve the Dataverse ID
    Then Salesforce indicates that no valid Dataverse ID is available
    Then I can raise a controlled integration exception that includes the field name
    Then Field valueScenario: Changes to Dataverse IDs are reflected in Salesforce without MuleSoft code changesGiven a Dataverse ID for an integrated field value changes
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-004 @p2 @positive @auto-population
  Scenario: Scenario 4
    Given I am logged in as a "Accelerant - System administrator" user
    Given Salesforce-held Dataverse IDs can change over time
    When An integration issue is investigated
    Then Who performed the change
    Then What value
    Then Mapping domain the change related toReference artefact: “Picklist Value Mappings.xlsx” (Integration Internal Contact tab)Picklist Value Mappings.xlsx
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION: Account Team Member record contains one or more integrated from Account to Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-005 @smoke @p1 @auto-populate
  Scenario: Verify Account Team Member record contains one or more integrated auto-populates from Account to Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API with:
      | field   | value    |
      | Account Team Member record contains one or more integrated | EU       |
    And I have a test Contact created via API for the Account
    When I navigate to the Contact record
    Then the "Account Team Member record contains one or more integrated" field should display "EU"
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-006 @p1 @read-only
  Scenario: Verify Account Team Member record contains one or more integrated is NOT editable on Contact after creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API with Account Team Member record contains one or more integrated "UK"
    And I have a test Contact created via API for the Account
    When I navigate to the Contact record
    And I click Edit on the Contact
    Then the "Account Team Member record contains one or more integrated" field should not be editable
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-007 @p1 @visibility
  Scenario: Verify Account Team Member record contains one or more integrated field is visible on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API with Account Team Member record contains one or more integrated "US"
    And I have a test Contact created via API for the Account
    When I navigate to the Contact record
    Then the "Account Team Member record contains one or more integrated" field should be visible
    And the "Account Team Member record contains one or more integrated" field should display "US"
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-008 @p2 @exact-match
  Scenario: Verify Account Team Member record contains one or more integrated value matches exactly from Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API with Account Team Member record contains one or more integrated "APAC"
    And I have a test Contact created via API for the Account
    When I navigate to the Contact record
    Then the "Account Team Member record contains one or more integrated" field should display "APAC"
    And the Account Team Member record contains one or more integrated value should match exactly what was on the Account
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Account Team Member record contains one or more integrated on Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-009 @smoke @p1
  Scenario: Verify Account Team Member record contains one or more integrated field is visible on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    Then the "Account Team Member record contains one or more integrated" field should be visible
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-010 @p1 @edit
  Scenario: Verify Account Team Member record contains one or more integrated field can be edited on Contact
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    And I set the "Account Team Member record contains one or more integrated" field to "Test Value"
    And I save the record
    Then the Contact should be saved successfully
    And the "Account Team Member record contains one or more integrated" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PICKLIST VALUES: identifiers_available_in_Salesforce__c on Contact
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-011 @p1 @picklist-options
  Scenario: Verify all identifiers_available_in_Salesforce__c picklist options are available
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Contact record
    When I navigate to the Contact record
    And I click Edit on the Contact
    And I click on the "identifiers_available_in_Salesforce__c" picklist
    Then I should see all expected picklist values
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-012 @p2 @negative @blank-value
  Scenario: Verify behavior when Account Team Member record contains one or more integrated is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Contact created via API without "Account Team Member record contains one or more integrated"
    When I navigate to the Contact record
    Then the "Account Team Member record contains one or more integrated" field should be visible
    And the "Account Team Member record contains one or more integrated" field should be blank or empty
    And I take a screenshot as evidence

  @SF-595 @SF-595-UI-013 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Account Team Member record contains one or more integrated
    Given I am logged in as a read-only user
    And I have a test Contact created via API
    When I navigate to the Contact record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-595 @SF-595-UI-014 @p2 @ui-data-creation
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
  # Total Requirements: 5
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (5):
  #   REQ-1: Verify "identifiers available in Salesforce" behavior on Contact
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: the Account Team Member-to-Internal Contact field → I query Sales
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-3: I am processing a Salesforce Account Team Member record that is e
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: I am processing an Account Team Member record with an integrated 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 98
  # Existing Steps Used: 98
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 98/98 (100%)
  #   - Feature-Specific Steps Used: 0
