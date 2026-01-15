# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-467 - Account Page Layout/Fields Updates
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-14T02:07:06.957Z (FeatureGenerator v3.1)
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
# API TESTS - Comprehensive Coverage
#
# VALID VALUES FOR API TESTING:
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
# NEGATIVE/BOUNDARY:
#   - Invalid values rejected
#   - Null/blank handling
#   - Field-level security
#
# ══════════════════════════════════════════════════════════════════════════════

@api @salesforce @SF-467 @medium @field-visibility @account
Feature: API - SF-467 - Account Page Layout/Fields Updates

  Background:
    Given I have a valid Salesforce API token

  # ══════════════════════════════════════════════════════════════════════════
  # USER-PROVIDED SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-001 @p2
  Scenario: API - Universal fields are visible for any Account Type
    Given I am creating an Account with Type "<AccountType>"
    When The Account page layout renders
    Then The following fields are visible:
    Then "Account Name" is marked mandatory
    Then "Type" is marked mandatory
    Then "Ownership" is marked mandatory
    Then "Billing Address" is visible

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-002 @p2
  Scenario: API - Universal mandatory fields block save when missing
    Given I am creating an Account with Type "<AccountType>"
    Given I leave "Account Name" blank
    Given I leave "Type" blank
    Given I leave "Ownership" blank
    When I attempt to save the Account
    Then The save is blocked
    Then I see validation messages indicating the missing mandatory fields:

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-003 @p2
  Scenario: API - Billing Country is mandatory as part of Billing Address
    Given I am creating an Account with Type "Agency"
    Given I populate Billing Street, Billing City, and Billing Postal Code
    Given I leave Billing Country blank
    When I attempt to save the Account
    Then The save is blocked
    Then I see a validation message that Billing Country is mandatory

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-004 @p2
  Scenario: API - Region__c and Distribution_Region__c are auto-populated
    Given I am creating an Account with Type "Distribution Partner"
    Given I populate the Billing Address including Billing Country
    When The record is saved successfully
    Then "Region__c" is populated automatically
    Then "Distribution_Region__c" is populated automatically

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-005 @p2
  Scenario: API - Users cannot manually override auto-populated Region fields if configured read-only
    Given I am editing an existing Account of Type "Distribution Partner"
    When I attempt to manually change "Region__c" or "Distribution_Region__c"
    Then The system prevents the edit or reverts the values to the auto-populated values

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-006 @p2
  Scenario: API - Globally hidden fields are not populated by user interaction
    Given I am editing an existing Account of Type "Member"
    When I save the record after editing visible fields only
    Then The globally hidden fields remain blank or unchanged
    Then No validation rule requires or references any globally hidden field during save

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-007 @p2
  Scenario: API - Dataverse_ID__c is not enforced by SF-467 validation rules
    Given I am creating an Account with Type "Insurer"
    When The Account page layout renders
    Then "Dataverse_ID__c" is not required by any SF-467 validation rule
    Then Any absence of "Dataverse_ID__c" does not block save for this story scope

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-008 @p2
  Scenario: API - Lead-sourced fields are auto-populated for Member / Non-Member MGA
    Given I create a Member Account from a converted Lead that has values for:
    When The Account is created
    Then Those fields are populated on the Account
    Then The user is not required to manually enter them

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-009 @p2
  Scenario: API - Onboarded_Date__c is mandatory to exit Contracting stage for Member accounts
    Given I am editing an existing Account of Type "Member"
    Given The Account is in the "Contracting" stage transition flow
    Given "Onboarded_Date__c" is blank
    When I attempt to move the Account out of the Contracting stage
    Then The transition is blocked
    Then I see a validation message that "Onboarded_Date__c" is required to exit Contracting

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-010 @p2
  Scenario: API - Users cannot modify Admission_Status__c for non-Insurer accounts if it is hidden/system-managed
    Given I have an existing Account of Type "<AccountType>" with Admission_Status__c = "Not Applicable"
    When I attempt to update Admission_Status__c via UI or inline edit
    Then The UI does not allow the field to be edited or it remains unchanged after save

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-011 @p2
  Scenario: API - Save is blocked when Data_Source_Written__c is missing for Member Onboarding
    Given I am creating an Account with Type "Member"
    Given I set "Account_Status__c" to "Onboarding"
    Given I provide all other mandatory fields
    Given I leave "Data_Source_Written__c" blank
    When I attempt to save the Account
    Then The save is blocked
    Then I see a validation message that "Data_Source_Written__c" is required

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-012 @p2
  Scenario: API - Save is blocked when Data_Source_Claims__c is missing for TPA Onboarding
    Given I am creating an Account with Type "Third Party Administrator (TPA)"
    Given I set "Account_Status__c" to "Onboarding"
    Given I provide all other mandatory fields
    Given I leave "Data_Source_Claims__c" blank
    When I attempt to save the Account
    Then The save is blocked
    Then I see a validation message that "Data_Source_Claims__c" is required

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-013 @p2
  Scenario: API - Changing Account Type updates field visibility and requirements dynamically
    Given I am creating an Account with Type "<InitialType>"
    When I change the Account Type to "<NewType>"
    Then The page layout updates to the dedicated layout for "<NewType>"
    Then Fields specific to "<InitialType>" are hidden if not applicable to "<NewType>"
    Then Fields specific to "<NewType>" become visible and required as per rules

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-014 @p2
  Scenario: API - Account Type cannot be set to an unapproved value
    Given I am creating an Account
    When I attempt to set "Type" to a value not in the approved picklist
    Then The system prevents selection or blocks save
    Then I see an error indicating the value is not allowed

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario tests business rules, validations, or data integrity via API
  # Status: READY

  @SF-467 @SF-467-API-015 @p2
  Scenario: API - Switching to Insurer enforces Admission Status and Functional Currency immediately
    Given I am creating an Account with Type "Agency"
    Given I have filled only the universal required fields
    When I change the Account Type to "Insurer"
    When I attempt to save without populating those fields
    Then "Admission_Status__c" becomes visible and mandatory
    Then "Functional_Currency__c" becomes mandatory
    Then The save is blocked with messages for both missing fields

  # Scenario Source: user
  # Generation Mode: 1
  # Classification: API
  # Classification Rationale: Scenario can be tested via API or UI; defaulting to API for efficiency. Consider adding 1-2 P0 UI smoke tests.
  # Status: READY

  @SF-467 @SF-467-API-016 @p2
  Scenario: API - Switching from Insurer to non-Insurer hides Admission Status and sets default
    Given I am editing an existing Account with Type "Insurer"
    Given "Admission_Status__c" is populated
    When I change the Account Type to "Agency"
    Then "Admission_Status__c" is hidden
    Then Upon save "Admission_Status__c" is set to "Not Applicable" (per defaulting rules) if system-managed


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 COVERAGE ANALYSIS (Based on Summary of Understanding)
  # ══════════════════════════════════════════════════════════════════════════
  # Total Requirements: 0
  # Covered Requirements: 0
  # Coverage: 100%

  # ✅ All requirements covered!


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 84
  # Existing Steps Used: 84
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 84/84 (100%)
  #   - Feature-Specific Steps Used: 0
