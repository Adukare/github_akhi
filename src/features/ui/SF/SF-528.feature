# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-528 - Type on the lead to include only member or Non-Member MGA
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: picklist-values
# Generated: 2026-01-05T21:57:17.965Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Type on the lead to include only member or Non-Member MGA
# Primary Entity: Lead
#
# Test Requirements (4):
#   REQ-1: Lead Type field only displays Member and Non-Member MGA
#     → Test Type: BOTH | Priority: p1
#   REQ-2: Lead creation requires a valid Lead Type
#     → Test Type: BOTH | Priority: p2
#   REQ-3: Phase 1 scope enforcement
#     → Test Type: BOTH | Priority: p2
#   REQ-4: dbacf892167Commit notes: Source: Dev (gearsetintegration@accelins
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

@ui @salesforce @SF-528 @medium @picklist @lead
Feature: SF-528 - Type on the lead to include only member or Non-Member MGA
  As a Salesforce user
  I want to verify the Type__c functionality on Lead
  So that Lead records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-UI-001 @p1 @smoke @positive @user-is-creating-or-editing-a-lead-when-the @picklist-values @visibility
  Scenario: Lead Type field only displays Member and Non-Member MGA
    Given I am logged in as a "User Is Creating Or Editing A Lead When The" user
    Given A user is creating or editing a Lead
    Given The user selects a value in the Lead Type field
    Given The only available picklist values must be
    Given | Member          |
    Given | Non-Member MGA  |
    When The user selects a value in the Lead Type field
    When The only available picklist values must be
    When | Member          |
    When | Non-Member MGA  |
    Then The only available picklist values must be
    Then | Member          |
    Then | Non-Member MGA  |
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-002 @p1 @positive @picklist-values
  Scenario: Lead creation requires a valid Lead Type
    Given I am logged in as a "Accelerant - System administrator" user
    Given A Lead is being created
    Given The Lead Type field is completed
    Given The value must be either Member or Non-Member MGA
    Given The save must be blocked if the field is blank or contains an unsupported value
    When The Lead Type field is completed
    When The value must be either Member or Non-Member MGA
    When The save must be blocked if the field is blank or contains an unsupported value
    Then The value must be either Member or Non-Member MGA
    Then The save must be blocked if the field is blank or contains an unsupported value
    Then The save must be blocked if the field is blank or contains an unsupported value
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-003 @p1 @positive @picklist-values
  Scenario: Phase 1 scope enforcement
    Given I am logged in as a "Accelerant - System administrator" user
    Given The onboarding programme is limited to Member
    Given Non-Member MGA for Phase 1
    Given Leads are created or processed
    Given No Leads may be created or classified as any other account type
    Given ComponentComponnet typelead.Type__cCutsom Field
    Given Commit succeeded: https://app.gearset.com/finished?deploymentId=3f9b3f8d-9a73-4490-9d
    When Leads are created or processed
    When No Leads may be created or classified as any other account type
    When ComponentComponnet typelead.Type__cCutsom Field
    When Commit succeeded: https://app.gearset.com/finished?deploymentId=3f9b3f8d-9a73-4490-9d
    Then No Leads may be created or classified as any other account type
    Then ComponentComponnet typelead.Type__cCutsom Field
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=3f9b3f8d-9a73-4490-9d
    Then Non-Member MGA for Phase 1
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-004 @p2 @positive @picklist-values
  Scenario: dbacf892167Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Given I am logged in as a "Accelerant - System administrator" user
    Then Target: accelins / Salesforce_Devops / /Type-on-the-lead-to-include-only-member-or-Non-Member-MGADifference TypeMetadata TypeNameNewCustom fieldLead.TypeNo differenceCustom objectLead
    Then :check_mark: Successfully merged PR #93 from gs-pipeline/SF-528/Type-on-the-lead-to-include-only-member-or-Non-Member-MGA_-_QA into QA
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PICKLIST VALUES: Type__c on Lead
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-UI-005 @p1 @picklist-options
  Scenario: Verify all Type__c picklist options are available
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    And I click on the "Type__c" picklist
    Then I should see all expected picklist values
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Type__c on Lead
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-UI-006 @smoke @p1
  Scenario: Verify Type__c field is visible on Lead
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    Then the "Type__c" field should be visible
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-007 @p1 @edit
  Scenario: Verify Type__c field can be edited on Lead
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    And I set the "Type__c" field to "Test Value"
    And I save the record
    Then the Lead should be saved successfully
    And the "Type__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-UI-008 @p2 @negative @blank-value
  Scenario: Verify behavior when Type__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Lead created via API without "Type__c"
    When I navigate to the Lead record
    Then the "Type__c" field should be visible
    And the "Type__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-009 @p2 @negative @invalid-value
  Scenario: Verify invalid value cannot be set for Type__c
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    Then the "Type__c" picklist should not contain invalid values
    And I take a screenshot as evidence

  @SF-528 @SF-528-UI-010 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Type__c
    Given I am logged in as a read-only user
    And I have a test Lead created via API
    When I navigate to the Lead record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-528 @SF-528-UI-011 @p2 @ui-data-creation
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
  # Total Requirements: 3
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (3):
  #   REQ-1: Lead Type field only displays Member and Non-Member MGA
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-2: Lead creation requires a valid Lead Type
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-3: Phase 1 scope enforcement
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
