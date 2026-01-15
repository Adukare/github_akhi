# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-467 - Account Page Layout/Fields Updates
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-14T02:07:06.902Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 1
# Description: User Scenarios Only - Only user-provided scenarios are used, no generator scenarios
# User Scenarios Provided: 20
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Account Page Layout/Fields Updates
# Primary Entity: Account
#
# Fields Involved (24):
#   • Account Name (Account_Name) - validate
#   • Phone (Phone) - show
#   • Website (Website) - show
#   • Ticker Symbol (Ticker_Symbol__c) - show
#   • Type (Type) - validate
#   • Account_Status__c (Account_Status__c) - show
#   • Ownership (Ownership) - validate
#   • NumberOfEmployees (NumberOfEmployees__c) - show
#   • Billing Address (Billing_Address__c) - validate
#   • PTY_Code__c (PTY_Code__c) - show
#   • Party_Code__c (Party_Code__c) - show
#   • Primary_Contact__c (Primary_Contact__c) - show
#   • Member_Previously_Known_As_Name__c (Member_Previously_Known_As_Name__c) - show
#   • Description__c (Description__c) - show
#   • Region__c (Region__c) - show
#   • Distribution_Region__c (Distribution_Region__c) - show
#   • Data_Source_Written__c (Data_Source_Written__c) - show
#   • Data_Source_Claims__c (Data_Source_Claims__c) - show
#   • Written_Accounting_Period_Effective_From__c (Written_Accounting_Period_Effective_From__c) - show
#   • Claims_Production_Period_Effective_From__c (Claims_Production_Period_Effective_From__c) - show
#   • Admission_Status__c (Admission_Status__c) - hide
#   • Functional_Currency__c (Functional_Currency__c) - show
#   • Affiliate_Non_Affiliate__c (Affiliate_Non_Affiliate__c) - show
#   • Dataverse_ID__c (Dataverse_ID__c) - hide
#
# Account Types Involved (17):
#   • Acquisition Company
#   • Agency
#   • Agency Branch
#   • Distribution Partner
#   • Group
#   • Insurer
#   • Insurer Branch
#   • Legal Entity
#   • Member
#   • Non-Member MGA
#   • Placing Broker
#   • Reinsurance Broker
#   • Reinsurer
#   • Reinsurer Branch
#   • Service Company
#   • Third Party Administrator (TPA)
#   • TPA Group
#
# Test Requirements (25):
#   REQ-1: Verify Account Type field dropdown shows all 17 Account Types: Ac
#     → Test Type: UI | Priority: p1
#   REQ-2: Verify "Account Name" is mandatory on Account creation (for all 1
#     → Test Type: UI | Priority: p1
#   REQ-3: Verify "Phone" is visible on Account page layout for all Account 
#     → Test Type: UI | Priority: p1
#   REQ-4: Verify "Website" is visible on Account page layout for all Accoun
#     → Test Type: UI | Priority: p1
#   REQ-5: Verify "Ticker Symbol" is visible on Account page layout for all 
#     → Test Type: UI | Priority: p1
#   REQ-6: Verify "Type" is mandatory on Account creation (for all 17 Accoun
#     → Test Type: UI | Priority: p1
#   REQ-7: Verify "Account_Status__c" is visible on Account page layout for 
#     → Test Type: UI | Priority: p1
#   REQ-8: Verify "Ownership" is mandatory on Account creation (for all 17 A
#     → Test Type: UI | Priority: p1
#   REQ-9: Verify "NumberOfEmployees" is visible on Account page layout for 
#     → Test Type: UI | Priority: p1
#   REQ-10: Verify "Billing Address" is mandatory on Account creation (for al
#     → Test Type: UI | Priority: p1
#   REQ-11: Verify "PTY_Code__c" is visible on Account page layout for all Ac
#     → Test Type: UI | Priority: p1
#   REQ-12: Verify "Party_Code__c" is visible on Account page layout for all 
#     → Test Type: UI | Priority: p1
#   REQ-13: Verify "Primary_Contact__c" is visible on Account page layout for
#     → Test Type: UI | Priority: p1
#   REQ-14: Verify "Member_Previously_Known_As_Name__c" is visible on Account
#     → Test Type: UI | Priority: p1
#   REQ-15: Verify "Description__c" is visible on Account page layout for all
#     → Test Type: UI | Priority: p1
#   REQ-16: Verify "Region__c" is visible on Account page layout for all Acco
#     → Test Type: UI | Priority: p1
#   REQ-17: Verify "Distribution_Region__c" is visible on Account page layout
#     → Test Type: UI | Priority: p1
#   REQ-18: Verify "Data_Source_Written__c" is visible on Account page layout
#     → Test Type: UI | Priority: p1
#   REQ-19: Verify "Data_Source_Claims__c" is visible on Account page layout 
#     → Test Type: UI | Priority: p1
#   REQ-20: Verify "Written_Accounting_Period_Effective_From__c" is visible o
#     → Test Type: UI | Priority: p1
#   REQ-21: Verify "Claims_Production_Period_Effective_From__c" is visible on
#     → Test Type: UI | Priority: p1
#   REQ-22: Verify "Admission_Status__c" is hidden on Account page layout (fo
#     → Test Type: UI | Priority: p2
#   REQ-23: Verify "Functional_Currency__c" is visible on Account page layout
#     → Test Type: UI | Priority: p1
#   REQ-24: Verify "Affiliate_Non_Affiliate__c" is visible on Account page la
#     → Test Type: UI | Priority: p1
#   REQ-25: Verify "Dataverse_ID__c" is hidden on Account page layout (for al
#     → Test Type: UI | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • Phone
#   • Visible
#   • Website
#   • Ticker Symbol
#   • Ownership
#   • Billing Address
#   • Rating
#   • Email Address
#   • Fax
#   • Site
#   • Industry
#   • SIC
#   • Shipping Address
#   • Mandatory
#   • Hidden
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-467 @medium @field-visibility @account
Feature: SF-467 - Account Page Layout/Fields Updates
  As a Salesforce user
  I want to verify the  functionality on Account
  So that Account records are managed correctly

  Background:
    Given I log the environment as "MRD User"

  # ══════════════════════════════════════════════════════════════════════════
  # USER-PROVIDED SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: UI
  # Classification Rationale: Scenario requires user interaction, navigation, or UI-specific behavior
  # Status: READY

  @SF-467 @SF-467-UI-001 @p2
  Scenario: PTY_Code__c is auto-generated and visible
    Given I am creating an Account with Type "Legal Entity"
    When The record is saved successfully
    Then "PTY_Code__c" is populated with an auto-generated number
    Then "PTY_Code__c" remains visible on the page
    And I take a screenshot as evidence

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: UI
  # Classification Rationale: Scenario requires user interaction, navigation, or UI-specific behavior
  # Status: READY

  @SF-467 @SF-467-UI-002 @p2
  Scenario: Country and State/Province fields are not present as standalone fields
    Given I am creating an Account with Type "Agency"
    When The Account page layout renders
    Then There is no standalone "Country" field outside the Billing Address component
    Then There is no standalone "State/Province" field outside the Billing Address component
    And I take a screenshot as evidence

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: UI
  # Classification Rationale: Scenario requires user interaction, navigation, or UI-specific behavior
  # Status: READY

  @SF-467 @SF-467-UI-003 @p2
  Scenario: Admission_Status__c is visible and mandatory for Insurer accounts
    Given I am creating an Account with Type "Insurer"
    When The Account page layout renders
    Then "Admission_Status__c" is visible
    Then "Admission_Status__c" is marked mandatory
    And I take a screenshot as evidence

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: UI
  # Classification Rationale: Scenario requires user interaction, navigation, or UI-specific behavior
  # Status: READY

  @SF-467 @SF-467-UI-004 @p2
  Scenario: Data_Source_Claims__c is required when Account Type is TPA and Status is Onboarding
    Given I am creating an Account with Type "Third Party Administrator (TPA)"
    Given I set "Account_Status__c" to "Onboarding"
    When The Account page layout renders
    Then "Data_Source_Claims__c" is visible
    Then "Data_Source_Claims__c" is marked mandatory
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # ACCOUNT TYPE FIELD: Verify all 17 Account Types are available
  # ══════════════════════════════════════════════════════════════════════════

  @SF-467 @SF-467-UI-005 @smoke @p1 @account-type-validation
  Scenario: Verify Account Type field dropdown shows all 17 Account Types
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Account object list
    And I click New to create a Account
    And I click on the "Type" picklist
    Then I should see "Acquisition Company" in the "Type" field picklist
    Then I should see "Agency" in the "Type" field picklist
    Then I should see "Agency Branch" in the "Type" field picklist
    Then I should see "Distribution Partner" in the "Type" field picklist
    Then I should see "Group" in the "Type" field picklist
    Then I should see "Insurer" in the "Type" field picklist
    Then I should see "Insurer Branch" in the "Type" field picklist
    Then I should see "Legal Entity" in the "Type" field picklist
    Then I should see "Member" in the "Type" field picklist
    Then I should see "Non-Member MGA" in the "Type" field picklist
    Then I should see "Placing Broker" in the "Type" field picklist
    Then I should see "Reinsurance Broker" in the "Type" field picklist
    Then I should see "Reinsurer" in the "Type" field picklist
    Then I should see "Reinsurer Branch" in the "Type" field picklist
    Then I should see "Service Company" in the "Type" field picklist
    Then I should see "Third Party Administrator (TPA)" in the "Type" field picklist
    Then I should see "TPA Group" in the "Type" field picklist
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-467 @SF-467-UI-006 @p2 @ui-data-creation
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
  # Total Requirements: 25
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (25):
  #   REQ-1: Verify Account Type field dropdown shows all 17 Account Types: Ac
  #     → Should be tested via UI | Priority: p1
  #   REQ-2: Verify "Account Name" is mandatory on Account creation (for all 1
  #     → Should be tested via UI | Priority: p1
  #   REQ-3: Verify "Phone" is visible on Account page layout for all Account 
  #     → Should be tested via UI | Priority: p1
  #   REQ-4: Verify "Website" is visible on Account page layout for all Accoun
  #     → Should be tested via UI | Priority: p1
  #   REQ-5: Verify "Ticker Symbol" is visible on Account page layout for all 
  #     → Should be tested via UI | Priority: p1
  #   REQ-6: Verify "Type" is mandatory on Account creation (for all 17 Accoun
  #     → Should be tested via UI | Priority: p1
  #   REQ-7: Verify "Account_Status__c" is visible on Account page layout for 
  #     → Should be tested via UI | Priority: p1
  #   REQ-8: Verify "Ownership" is mandatory on Account creation (for all 17 A
  #     → Should be tested via UI | Priority: p1
  #   REQ-9: Verify "NumberOfEmployees" is visible on Account page layout for 
  #     → Should be tested via UI | Priority: p1
  #   REQ-10: Verify "Billing Address" is mandatory on Account creation (for al
  #     → Should be tested via UI | Priority: p1
  #   REQ-11: Verify "PTY_Code__c" is visible on Account page layout for all Ac
  #     → Should be tested via UI | Priority: p1
  #   REQ-12: Verify "Party_Code__c" is visible on Account page layout for all 
  #     → Should be tested via UI | Priority: p1
  #   REQ-13: Verify "Primary_Contact__c" is visible on Account page layout for
  #     → Should be tested via UI | Priority: p1
  #   REQ-14: Verify "Member_Previously_Known_As_Name__c" is visible on Account
  #     → Should be tested via UI | Priority: p1
  #   REQ-15: Verify "Description__c" is visible on Account page layout for all
  #     → Should be tested via UI | Priority: p1
  #   REQ-16: Verify "Region__c" is visible on Account page layout for all Acco
  #     → Should be tested via UI | Priority: p1
  #   REQ-17: Verify "Distribution_Region__c" is visible on Account page layout
  #     → Should be tested via UI | Priority: p1
  #   REQ-18: Verify "Data_Source_Written__c" is visible on Account page layout
  #     → Should be tested via UI | Priority: p1
  #   REQ-19: Verify "Data_Source_Claims__c" is visible on Account page layout 
  #     → Should be tested via UI | Priority: p1
  #   REQ-20: Verify "Written_Accounting_Period_Effective_From__c" is visible o
  #     → Should be tested via UI | Priority: p1
  #   REQ-21: Verify "Claims_Production_Period_Effective_From__c" is visible on
  #     → Should be tested via UI | Priority: p1
  #   REQ-22: Verify "Admission_Status__c" is hidden on Account page layout (fo
  #     → Should be tested via UI | Priority: p2
  #   REQ-23: Verify "Functional_Currency__c" is visible on Account page layout
  #     → Should be tested via UI | Priority: p1
  #   REQ-24: Verify "Affiliate_Non_Affiliate__c" is visible on Account page la
  #     → Should be tested via UI | Priority: p1
  #   REQ-25: Verify "Dataverse_ID__c" is hidden on Account page layout (for al
  #     → Should be tested via UI | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 50
  # Existing Steps Used: 50
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 50/50 (100%)
  #   - Feature-Specific Steps Used: 0
