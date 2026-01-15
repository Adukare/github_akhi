# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-623 - Map Lead.Type__c to Account.Type
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: auto-population
# Generated: 2026-01-13T21:44:42.553Z (FeatureGenerator v3.1)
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
# Overview: Map Lead.Type__c to Account.Type
# Primary Entity: Lead
#
# Fields Involved (1):
#   • Type (Type__c) - modify
#
# Test Requirements (2):
#   REQ-1: Verify "Type" behavior on Lead
#     → Test Type: BOTH | Priority: p2
#   REQ-2: a Lead exists with "Type__c" populatedWhen the Lead is convertedT
#     → Test Type: BOTH | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-623 @medium @auto-populate @field-mapping @lead
Feature: SF-623 - Map Lead.Type__c to Account.Type
  As a Salesforce user
  I want to verify the Type__c functionality on Lead
  So that Lead records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-UI-001 @p1 @smoke @negative @auto-population
  Scenario: Scenario 1
    Given I am logged in as a "Accelerant - System administrator" user
    And the "Type__c" field should be blank or empty
    And the Lead should be saved successfully
    Given An Account validation rule exists that normally requires "Type" to be populatedWhen the Lead is converted
    Given A new Account is createdThen the Lead conversion completes successfully
    Given The Account Type validation rule is bypassed during conversion
    Given The new Account is created even if "Type" is not populated at the point of conversion
    Given A post-conversion Flow maps the Lead "Type__c" value to the Account "Type" after the account has been created Scenario: Account Type is populated by Flow after Account creationGiven a Lead exists with "Type__c" populated
    Given An Account validation rule exists that normally requires "Type" to be populated
    When The Lead is converted
    When A new Account is created
    Then The Lead conversion completes successfully
    Then The Account Type validation rule is bypassed during conversion
    Then The created Account has "Type" populated to the mapped value derived from Lead "Type__c" after account creation
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # LEAD CONVERSION: Type__c mapping from Lead to Opportunity
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-UI-002 @smoke @p1 @lead-conversion
  Scenario: Verify Type__c maps from Lead to Opportunity during conversion
    Given I have a test Lead created via API with:
      | field   | value    |
      | Type__c | EU       |
    When I convert the Lead to Opportunity
    Then the Opportunity should have Type__c "EU"
    And I take a screenshot as evidence

  @SF-623 @SF-623-UI-003 @p1 @lead-conversion @negative
  Scenario: Verify Type__c does NOT map to Account during Lead conversion
    Given I have a test Lead created via API with:
      | field   | value    |
      | Type__c | UK       |
    When I convert the Lead to Opportunity
    Then the Opportunity should have Type__c "UK"
    And the Account should NOT have Type__c
    And I take a screenshot as evidence

  @SF-623 @SF-623-UI-004 @p2 @lead-conversion
  Scenario: Verify Type__c value is preserved during Lead conversion
    Given I have a test Lead created via API with Type__c "US"
    When I convert the Lead to Opportunity
    Then the Opportunity should have Type__c "US"
    And the Type__c value should match exactly what was on the Lead
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD BEHAVIOR: Type__c on Lead
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-UI-005 @smoke @p1 @read-only
  Scenario: Verify Type__c is read-only on Lead
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    Then the "Type__c" field should not be editable
    And I take a screenshot as evidence

  @SF-623 @SF-623-UI-006 @p1 @negative
  Scenario: Verify user cannot modify Type__c after Lead creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Lead record
    When I navigate to the Lead record
    And I click Edit on the Lead
    Then the "Type__c" field should be read-only
    And attempting to edit the Type__c should not be possible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-UI-007 @p2 @negative @blank-value
  Scenario: Verify behavior when Type__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Lead created via API without "Type__c"
    When I navigate to the Lead record
    Then the "Type__c" field should be visible
    And the "Type__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-623 @SF-623-UI-008 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Type__c
    Given I am logged in as a read-only user
    And I have a test Lead created via API
    When I navigate to the Lead record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-623 @SF-623-UI-009 @p2 @ui-data-creation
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
  #   REQ-1: Verify "Type" behavior on Lead
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: a Lead exists with "Type__c" populatedWhen the Lead is convertedT
  #     → Should be tested via BOTH | Priority: p1


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 60
  # Existing Steps Used: 60
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 60/60 (100%)
  #   - Feature-Specific Steps Used: 0
