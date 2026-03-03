# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-658 - Member Onboarding Questionnaire Completion
# Type: Story | Status: In QA | Priority: Highest
# Feature Type: field-visibility
# Generated: 2026-02-22T16:37:51.812Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# OPPORTUNITY SUMMARY CONTEXT (related stories):
#   SF-357: Opportunity Summary questionnaire (Opportunity Readiness); MRD completes fields, Submit for Approval.
#   SF-656: Approval routing by Member Operating Region; Executive Team approvers.
#   SF-648: Executive Approval on Opportunity; submission triggers approval; fields read-only until approved/returned.
#   SF-657: Approval outcomes (Approved / Rejected / Returned); stage progression to Due Diligence.
#   SF-658: Member Onboarding Questionnaire; questionnaire receipt task.
#   Field list: data/excel/Opportunity Summary Fields (1).xlsx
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
# Overview: Member Onboarding Questionnaire Completion
# Primary Entity: Task
#
# Account Types Involved (1):
#   • Member
#
# Test Requirements (4):
#   REQ-1: Moving Opportunity to Due Diligence triggers notification to MRDG
#     → Test Type: BOTH | Priority: p1
#   REQ-2: , I just want to make sure I’m understanding the intent correctly
#     → Test Type: BOTH | Priority: p2
#   REQ-3: (uploading the questionnaire document to SharePoint via the Oppor
#     → Test Type: BOTH | Priority: p2
#   REQ-4: and 5 - hopefully that works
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

@ui @salesforce @SF-658 @highest @salesforce @field-visibility @task
Feature: SF-658 - Member Onboarding Questionnaire Completion
  As a Salesforce user
  I want to verify the Questionnaires_Recipt__c functionality on Task
  So that Task records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-001 @p1 @smoke @positive @data-driven @field-visibility @create @update @permissions
  Scenario: Moving Opportunity to Due Diligence triggers notification to MRDGiven an Opportunity has Opportunity Type = "New Business"When the Opportunity Stage changes to "Due Diligence"Then the MRD must be notified that the Member Onboarding Questionnaire must be sent to the MemberScenario 2: Questionnaire is not required for non–New Business OpportunitiesGiven an Opportunity is moved to stage "Due Diligence"And the Opportunity.Type is NOT New BusinessWhen the stage change is savedThen the system must not trigger the Member Onboarding Questionnaire processAnd the Member Onboarding Questionnaire must not be requiredScenario 3: MRD uploads received questionnaire to SharePoint via the Opportunity - (this scenario will be tested in a smaller story once the SharePoint integration has been developed) Given the MRD has received the completed Member Onboarding Questionnaire from the memberWhen the MRD uploads the questionnaire to SharePoint from the Opportunity recordThen the questionnaire document must be accessible via the OpportunityAnd associated with the correct Opportunity recordScenario 4: Completing questionnaire received task initiates the review process - (please ensure the MRD can confirm the questionnaire receipt but the SharePoint integration doesn’t need to be addressed)Given a questionnaire document is uploaded and associated with the OpportunityAnd the MRD confirms questionnaire receiptThen the questionnaire must be available for internal reviewScenario 5: Only MRDs can complete questionnaire receipt tasks - (please ensure only MRD can confirm the questionnaire receipt)Given a user does not have MRD authorisationWhen they attempt to upload the questionnaire documentOr attempt to confirm questionnaire receiptThen the action must be prevented
    Given I am logged in as a "Accelerant - System administrator" user
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-002 @p1 @positive @data-driven @field-visibility
  Scenario: , I just want to make sure I’m understanding the intent correctly. When we say the MRD uploads the received questionnaire to SharePoint via the Opportunity, are we talking about uploading a physical document (for example, a PDF or Word file) that the member completed outside the system and then linking it back to the Opportunity?At the moment, the questionnaire itself is represented as a record associated with the Opportunity. I just want to clarify whether this scenario expects an actual document to be uploaded and stored, or if it’s only about referencing the questionnaire record. A bit of clarification here would help make sure we implement this the right way.
    Given I am logged in as a "Accelerant - System administrator" user
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-003 @p1 @positive @field-visibility
  Scenario: (uploading the questionnaire document to SharePoint via the Opportunity) will be covered under the SharePoint epic and not built or tested as part of this story, it looks like Scenario 4 and Scenario 5 are also dependent on that document upload.Can you confirm whether Scenarios 4 and 5 should also be considered out of scope for this ticket and instead validated once the SharePoint integration is available?
    Given I am logged in as a "Accelerant - System administrator" user
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-004 @p2 @positive @data-driven @deploying-all-components-listed-on @field-visibility
  Scenario: and 5 - hopefully that works
    Given I am logged in as a "Deploying All Components Listed On" user
    Then Task names
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Questionnaires_Recipt__c on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-005 @smoke @p1
  Scenario: Verify Questionnaires_Recipt__c field is visible on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    Then the "Questionnaires_Recipt__c" field should be visible
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-006 @p1 @edit
  Scenario: Verify Questionnaires_Recipt__c field can be edited on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "Questionnaires_Recipt__c" field to "Test Value"
    And I save the record
    Then the Task should be saved successfully
    And the "Questionnaires_Recipt__c" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-007 @p1 @data-driven
  Scenario Outline: Set Questionnaires_Recipt__c to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "Questionnaires_Recipt__c" field to "<value>"
    And I save the record
    Then the "Questionnaires_Recipt__c" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Questionnaires_Recipt__c on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-008 @smoke @p1
  Scenario: Verify Questionnaires_Recipt__c field is visible on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    Then the "Questionnaires_Recipt__c" field should be visible
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-009 @p1 @edit
  Scenario: Verify Questionnaires_Recipt__c field can be edited on Task
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "Questionnaires_Recipt__c" field to "Test Value"
    And I save the record
    Then the Task should be saved successfully
    And the "Questionnaires_Recipt__c" field should display "Test Value"
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-010 @p1 @data-driven
  Scenario Outline: Set Questionnaires_Recipt__c to valid values
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    And I set the "Questionnaires_Recipt__c" field to "<value>"
    And I save the record
    Then the "Questionnaires_Recipt__c" field should display "<value>"
    And I take a screenshot as evidence

    Examples:
      | value |
      | US |
      | UK |
      | EU |
      | CA |

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Task
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-011 @smoke @p1 @admin
  Scenario: Verify "Questionnaires_Recipt__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Task object list
    And I click New to create a Task
    Then the "Questionnaires_Recipt__c" field should be visible
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-012 @p2 @edit-form
  Scenario: Verify "Questionnaires_Recipt__c" is visible on Task edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Questionnaires_Recipt__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-013 @p2 @negative @blank-value
  Scenario: Verify behavior when Questionnaires_Recipt__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Task created via API without "Questionnaires_Recipt__c"
    When I navigate to the Task record
    Then the "Questionnaires_Recipt__c" field should be visible
    And the "Questionnaires_Recipt__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-014 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Questionnaires_Recipt__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Task record
    When I navigate to the Task record
    And I click Edit on the Task
    Then the "Questionnaires_Recipt__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-015 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Questionnaires_Recipt__c
    Given I am logged in as a read-only user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-658 @SF-658-UI-016 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Questionnaires_Recipt__c
    Given I am logged in as a standard user
    And I have a test Task created via API
    When I navigate to the Task record
    Then the "Questionnaires_Recipt__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-658 @SF-658-UI-017 @p2 @ui-data-creation
  Scenario: Create Task record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Task object list
    And I click New to create a Task
    And I fill in required Task fields
    And I save the record
    Then the Task should be created successfully
    And I take a screenshot as evidence


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 3
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (3):
  #   REQ-1: Moving Opportunity to Due Diligence triggers notification to MRDG
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: , I just want to make sure I’m understanding the intent correctly
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: (uploading the questionnaire document to SharePoint via the Oppor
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
