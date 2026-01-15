# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-513 - Remove Lead LOB Object and Redundant Location Fields
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-08T19:37:46.375Z (FeatureGenerator v3.1)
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
# Overview: Remove Lead LOB Object and Redundant Location Fields
# Primary Entity: Opportunity
#
# Fields Involved (2):
#   • Lead LOB Object (Lead_LOB_Object__c) - delete
#   • Redundant Location Fields (Redundant_Location_Fields__c) - delete
#
# Test Requirements (7):
#   REQ-1: Verify "Lead LOB Object" functionality on Opportunity
#     → Test Type: BOTH | Priority: p2
#   REQ-2: Verify "Redundant Location Fields" functionality on Opportunity
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Lead LOB custom object is deprecated
#     → Test Type: BOTH | Priority: p1
#   REQ-4: Remove country and state/province picklists from Lead
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Remove dependencies between Region and Country / State and Provin
#     → Test Type: BOTH | Priority: p2
#   REQ-6: Dependencies referencing removed components are updated
#     → Test Type: BOTH | Priority: p2
#   REQ-7: Maintain functionality of Line_of_Business_Created__c and Number_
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

@ui @salesforce @SF-513 @medium @field-visibility @opportunity
Feature: SF-513 - Remove Lead LOB Object and Redundant Location Fields
  As a Salesforce user
  I want to verify the Line_of_Business_Created__c functionality on Opportunity
  So that Opportunity records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-001 @p1 @smoke @positive @data-driven @field-visibility
  Scenario: Lead LOB custom object is deprecated
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Lead LOB custom object is no longer required
    Given The Lead LOB custom object must be removed from Salesforce
    Given Any references to it in page layouts, automation, or reports must be deleted or replaced
    When The Lead LOB custom object must be removed from Salesforce
    When Any references to it in page layouts, automation, or reports must be deleted or replaced
    Then The Lead LOB custom object must be removed from Salesforce
    Then Any references to it in page layouts, automation, or reports must be deleted or replaced
    Then Any references to it in page layouts, automation, or reports must be deleted or replaced
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-002 @p1 @positive @field-visibility
  Scenario: Remove country and state/province picklists from Lead
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Lead object contains fields for Country
    Given State/Province
    Given They must be removed from the Lead object
    Given The fields must no longer appear on any page layouts or forms
    When They must be removed from the Lead object
    When The fields must no longer appear on any page layouts or forms
    Then They must be removed from the Lead object
    Then The fields must no longer appear on any page layouts or forms
    Then State/Province
    Then The fields must no longer appear on any page layouts or forms
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-003 @p1 @positive @data-driven @field-visibility
  Scenario: Remove dependencies between Region and Country / State and Province fields
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Region field currently drives the Country or State/Province picklists
    Given The Country
    Given State/Province fields are removed
    Given All dependency logic, filters, or automation linking Region to these fields must also be removed
    Given The Region field must continue to function independently
    When The Country
    When State/Province fields are removed
    When All dependency logic, filters, or automation linking Region to these fields must also be removed
    When The Region field must continue to function independently
    Then All dependency logic, filters, or automation linking Region to these fields must also be removed
    Then The Region field must continue to function independently
    Then State/Province fields are removed
    Then The Region field must continue to function independently
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-004 @p2 @negative @data-driven @field-visibility @update
  Scenario: Dependencies referencing removed components are updated
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Lead LOB object
    Given Country, State
    Given Province fields are removed
    Given Automation, validation rules
    Given Integrations are reviewed
    When Automation, validation rules
    When Integrations are reviewed
    Then Country, State, and Province fields are removed
    Then Integrations are reviewed
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-005 @p2 @positive @data-driven @field-visibility @create
  Scenario: Maintain functionality of Line_of_Business_Created__c and Number_of_LOB_Created__c
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Lead LOB custom object is being removed
    Given The new Line of Business custom object is introduced
    Given The fields "Line_of_Business_Created__c"
    Given "Number_of_LOB_Created__c" must continue to provide the same functionality as they do today
    Given These fields must now reference
    Given Be linked to the new custom object instead of the deprecated Lead LOB object
    Given No loss of existing functionality or reporting capability must occur as a result of this change
    Given Line_of_Business_Created_c
    Given Number_Of_LOB_Created_c will be redundant when Lead LOB object has been removed, however the logic which is achieved by these two fields is still valid
    Given Should be applied to the new custom object which will be created
    Given Carry through Opportunity - Jira
    Given Missing to deploy through Gearset (object removal)
    When The new Line of Business custom object is introduced
    When The fields "Line_of_Business_Created__c"
    When "Number_of_LOB_Created__c" must continue to provide the same functionality as they do today
    When These fields must now reference
    When Be linked to the new custom object instead of the deprecated Lead LOB object
    When No loss of existing functionality or reporting capability must occur as a result of this change
    When Line_of_Business_Created_c
    When Number_Of_LOB_Created_c will be redundant when Lead LOB object has been removed, however the logic which is achieved by these two fields is still valid
    When Should be applied to the new custom object which will be created
    When Carry through Opportunity - Jira
    When Missing to deploy through Gearset (object removal)
    Then The fields "Line_of_Business_Created__c"
    Then "Number_of_LOB_Created__c" must continue to provide the same functionality as they do today
    Then These fields must now reference
    Then Be linked to the new custom object instead of the deprecated Lead LOB object
    Then No loss of existing functionality or reporting capability must occur as a result of this change
    Then Line_of_Business_Created_c
    Then Number_Of_LOB_Created_c will be redundant when Lead LOB object has been removed, however the logic which is achieved by these two fields is still valid
    Then Should be applied to the new custom object which will be created
    Then Carry through Opportunity - Jira
    Then Missing to deploy through Gearset (object removal)
    Then "Number_of_LOB_Created__c" must continue to provide the same functionality as they do today
    Then These fields must now reference and be linked to the new custom object instead of the deprecated Lead LOB object
    Then No loss of existing functionality or reporting capability must occur as a result of this change
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 2 field(s) on Opportunity
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-006 @smoke @p1 @admin
  Scenario: Verify "Lead LOB Object" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Opportunity object list
    And I click New to create a Opportunity
    Then the "Lead LOB Object" field should be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-007 @p2 @edit-form
  Scenario: Verify "Lead LOB Object" is visible on Opportunity edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    Then the "Lead LOB Object" field should be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-008 @smoke @p1 @admin
  Scenario: Verify "Redundant Location Fields" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Opportunity object list
    And I click New to create a Opportunity
    Then the "Redundant Location Fields" field should be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-009 @p2 @edit-form
  Scenario: Verify "Redundant Location Fields" is visible on Opportunity edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    Then the "Redundant Location Fields" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PICKLIST VALUES: Line_of_Business_Created__c on Opportunity
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-010 @smoke @p1 @data-driven
  Scenario Outline: Set Line_of_Business_Created__c to valid picklist values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    And I set the "Line_of_Business_Created__c" field to "<value>"
    And I save the record
    Then the Opportunity should be saved successfully
    And the "Line_of_Business_Created__c" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  @SF-513 @SF-513-UI-011 @p1 @picklist-options
  Scenario: Verify all Line_of_Business_Created__c picklist options are available
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    And I click on the "Line_of_Business_Created__c" picklist
    Then I should see all expected picklist values
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Line_of_Business_Created__c on Opportunity
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-012 @smoke @p1
  Scenario: Verify Line_of_Business_Created__c field is visible on Opportunity
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    Then the "Line_of_Business_Created__c" field should be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-013 @p1 @edit
  Scenario: Verify Line_of_Business_Created__c field can be edited on Opportunity
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    And I set the "Line_of_Business_Created__c" field to "Test Value"
    And I save the record
    Then the Opportunity should be saved successfully
    And the "Line_of_Business_Created__c" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-014 @p1 @data-driven
  Scenario Outline: Set Line_of_Business_Created__c to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    And I set the "Line_of_Business_Created__c" field to "<value>"
    And I save the record
    Then the "Line_of_Business_Created__c" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD REMOVAL: Lead_LOB_Object__c should NOT exist on Opportunity
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-015 @smoke @p1 @field-removal
  Scenario: Verify Lead_LOB_Object__c field does NOT exist on Opportunity
    Given I have an existing Opportunity record
    When I navigate to the Opportunity record
    Then the "Lead_LOB_Object__c" field should not be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-016 @p1 @field-removal
  Scenario: Verify Lead_LOB_Object__c field is not available in edit mode
    Given I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    Then the "Lead_LOB_Object__c" field should not be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-017 @p2 @field-removal
  Scenario: Verify Lead_LOB_Object__c field is not present on Opportunity detail page
    Given I have an existing Opportunity record
    When I navigate to the Opportunity record
    Then the "Lead_LOB_Object__c" field should not be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-018 @p2 @field-removal
  Scenario: Verify Lead_LOB_Object__c field is not visible for standard users
    Given I am logged in as a standard user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    Then the "Lead_LOB_Object__c" field should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-019 @p2 @negative @blank-value
  Scenario: Verify behavior when Line_of_Business_Created__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Opportunity created via API without "Line_of_Business_Created__c"
    When I navigate to the Opportunity record
    Then the "Line_of_Business_Created__c" field should be visible
    And the "Line_of_Business_Created__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-020 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Line_of_Business_Created__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Opportunity record
    When I navigate to the Opportunity record
    And I click Edit on the Opportunity
    Then the "Line_of_Business_Created__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-021 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Line_of_Business_Created__c
    Given I am logged in as a read-only user
    And I have a test Opportunity created via API
    When I navigate to the Opportunity record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-513 @SF-513-UI-022 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Line_of_Business_Created__c
    Given I am logged in as a standard user
    And I have a test Opportunity created via API
    When I navigate to the Opportunity record
    Then the "Line_of_Business_Created__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-513 @SF-513-UI-023 @p2 @ui-data-creation
  Scenario: Create Opportunity record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Opportunity object list
    And I click New to create a Opportunity
    And I fill in required Opportunity fields
    And I save the record
    Then the Opportunity should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 7
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (7):
  #   REQ-1: Verify "Lead LOB Object" functionality on Opportunity
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: Verify "Redundant Location Fields" functionality on Opportunity
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Lead LOB custom object is deprecated
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-4: Remove country and state/province picklists from Lead
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-5: Remove dependencies between Region and Country / State and Provin
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-6: Dependencies referencing removed components are updated
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-7: Maintain functionality of Line_of_Business_Created__c and Number_
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 176
  # Existing Steps Used: 176
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 176/176 (100%)
  #   - Feature-Specific Steps Used: 0
