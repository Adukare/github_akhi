# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-574 - Delete Member Qualification Action Plan field on the lead
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: validation-rule
# Generated: 2026-01-05T21:57:32.045Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Delete Member Qualification Action Plan field on the lead
# Primary Entity: Lead
#
# Fields Involved (1):
#   • Member Qualification Action Plan (Member_Qualification_Action_Plan__c) - delete
#
# Test Requirements (4):
#   REQ-1: Member Qualification Action Plan field is deleted from Lead
#     → Test Type: API | Priority: p1
#   REQ-2: Field no longer appears on any Lead layout
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Remove validations tied to Member Qualification Action Plan
#     → Test Type: BOTH | Priority: p2
#   REQ-4: Lead status progression works without the field
#     → Test Type: API | Priority: p2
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

@ui @salesforce @SF-574 @medium @lead
Feature: SF-574 - Delete Member Qualification Action Plan field on the lead
  As a Salesforce user
  I want to verify the Member_Qualification_Action_Plan__c functionality on Lead
  So that Lead records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-UI-001 @p1 @smoke @positive @validation-rule
  Scenario: Member Qualification Action Plan field is deleted from Lead
    Given I am logged in as a "Accelerant - System administrator" user
    Given The Lead object contains the field "Member_Qualification_Action_Plan__c"
    Given The field must be deleted from the Lead object
    Given It must no longer exist in Salesforce metadata
    When The field must be deleted from the Lead object
    When It must no longer exist in Salesforce metadata
    Then The field must be deleted from the Lead object
    Then It must no longer exist in Salesforce metadata
    Then It must no longer exist in Salesforce metadata
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-002 @p1 @negative @data-driven @field-has-been-deleted-when @validation-rule
  Scenario: Field no longer appears on any Lead layout
    Given I am logged in as a "Field Has Been Deleted When" user
    Given The Member Qualification Action Plan field has been deleted
    Given Users view or edit any Lead
    When Users view or edit any Lead
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-003 @p1 @negative @data-driven @validation-rule
  Scenario: Remove validations tied to Member Qualification Action Plan
    Given I am logged in as a "Accelerant - System administrator" user
    Given Validation rules, flows, or other automation reference the Member Qualification Action Plan field
    Given The field is deleted
    Given All such validations
    Given Automation must be removed
    And I should see a validation error
    When The field is deleted
    When All such validations
    When Automation must be removed
    And I should see a validation error
    Then All such validations
    Then Automation must be removed
    Then I should see a validation error
    Then Automation must be removed
    Then I should see a validation error
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-004 @p2 @positive @validation-rule
  Scenario: Lead status progression works without the field
    Given I am logged in as a "Accelerant - System administrator" user
    Given A Lead is progressed through all Lead statuses
    Given The Member Qualification Action Plan field is no longer present
    Given The Lead must be able to move through all valid statuses
    Given No status transition must depend on this field
    Given ComponentComponnet typeLead.Member_Qualification_Action_Plan__cCutsom Field Require_Member_Qualification_Action_PlanValidation RuleHipTen_Lead_Record_Page_LayoutFlexi Page
    Given Commit succeeded: https://app.gearset.com/finished?deploymentId=a6c93dd6-c319-4e5c-8a34-9d68b040a5e3Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And the "Custom field" field should be visible
    Given :check_mark: Successfully merged PR #91 from gs-pipeline/SF-574/Delete-Member-Qualification-Action-Plan-field-on-the-lead_-_QA into QA
    When The Member Qualification Action Plan field is no longer present
    When The Lead must be able to move through all valid statuses
    When No status transition must depend on this field
    When ComponentComponnet typeLead.Member_Qualification_Action_Plan__cCutsom Field Require_Member_Qualification_Action_PlanValidation RuleHipTen_Lead_Record_Page_LayoutFlexi Page
    When Commit succeeded: https://app.gearset.com/finished?deploymentId=a6c93dd6-c319-4e5c-8a34-9d68b040a5e3Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And the "Custom field" field should be visible
    When :check_mark: Successfully merged PR #91 from gs-pipeline/SF-574/Delete-Member-Qualification-Action-Plan-field-on-the-lead_-_QA into QA
    Then The Lead must be able to move through all valid statuses
    Then No status transition must depend on this field
    Then ComponentComponnet typeLead.Member_Qualification_Action_Plan__cCutsom Field Require_Member_Qualification_Action_PlanValidation RuleHipTen_Lead_Record_Page_LayoutFlexi Page
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=a6c93dd6-c319-4e5c-8a34-9d68b040a5e3Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then the "Custom field" field should be visible
    Then :check_mark: Successfully merged PR #91 from gs-pipeline/SF-574/Delete-Member-Qualification-Action-Plan-field-on-the-lead_-_QA into QA
    Then No status transition must depend on this field
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD REMOVAL: Member_Qualification_Action_Plan__c should NOT exist on Lead
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-UI-005 @smoke @p1 @field-removal
  Scenario: Verify Member_Qualification_Action_Plan__c field does NOT exist on Lead
    Given I have an existing Lead record
    When I navigate to the Lead record
    Then the "Member_Qualification_Action_Plan__c" field should not be visible
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-006 @p1 @field-removal
  Scenario: Verify Member_Qualification_Action_Plan__c field is not available in edit mode
    Given I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    Then the "Member_Qualification_Action_Plan__c" field should not be visible
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-007 @p2 @field-removal
  Scenario: Verify Member_Qualification_Action_Plan__c field is not present on Lead detail page
    Given I have an existing Lead record
    When I navigate to the Lead record
    Then the "Member_Qualification_Action_Plan__c" field should not be visible
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-008 @p2 @field-removal
  Scenario: Verify Member_Qualification_Action_Plan__c field is not visible for standard users
    Given I am logged in as a standard user
    And I have an existing Lead record
    When I navigate to the Lead record
    Then the "Member_Qualification_Action_Plan__c" field should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Member_Qualification_Action_Plan__c on Lead
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-UI-009 @smoke @p1
  Scenario: Verify Member_Qualification_Action_Plan__c field is visible on Lead
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    Then the "Member_Qualification_Action_Plan__c" field should be visible
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-010 @p1 @edit
  Scenario: Verify Member_Qualification_Action_Plan__c field can be edited on Lead
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    And I set the "Member_Qualification_Action_Plan__c" field to "Test Value"
    And I save the record
    Then the Lead should be saved successfully
    And the "Member_Qualification_Action_Plan__c" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-011 @p1 @data-driven
  Scenario Outline: Set Member_Qualification_Action_Plan__c to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    And I set the "Member_Qualification_Action_Plan__c" field to "<value>"
    And I save the record
    Then the "Member_Qualification_Action_Plan__c" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-UI-012 @p2 @negative @blank-value
  Scenario: Verify behavior when Member_Qualification_Action_Plan__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Lead created via API without "Member_Qualification_Action_Plan__c"
    When I navigate to the Lead record
    Then the "Member_Qualification_Action_Plan__c" field should be visible
    And the "Member_Qualification_Action_Plan__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-013 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Member_Qualification_Action_Plan__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    Then the "Member_Qualification_Action_Plan__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-574 @SF-574-UI-014 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Member_Qualification_Action_Plan__c
    Given I am logged in as a read-only user
    And I have a test Lead created via API
    When I navigate to the Lead record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-574 @SF-574-UI-015 @p2 @ui-data-creation
  Scenario: Create Lead record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Lead object list
    And I click New to create a Lead
    And I fill in required Lead fields
    And I save the record
    Then the Lead should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 2
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (2):
  #   REQ-2: Field no longer appears on any Lead layout
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Remove validations tied to Member Qualification Action Plan
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 87
  # Existing Steps Used: 87
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 87/87 (100%)
  #   - Feature-Specific Steps Used: 0
