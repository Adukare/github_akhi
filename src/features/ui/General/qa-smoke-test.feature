# ══════════════════════════════════════════════════════════════════════════════
# QA Smoke Test - Basic Functionality Verification
# Purpose: Verify basic system functionality and object access for QA MRD User
# Type: Smoke Test | Priority: P1
# Related Jira: SF-699
# Updated: 2026-03-11
# ══════════════════════════════════════════════════════════════════════════════
#
# BUILD VALIDATION (post-deploy / Gearset):
#   Use tag @build-validation for minimal, robust checks after each deployment.
#   Runs: Login + navigate to key object lists only (no UI record creation).
#   Command: npm run test:uat:build-validation  (or --tags "@build-validation")
#   Goal: Confirm deployment did not break auth or object access (~1–2 min).
#
# FULL SMOKE (@smoke):
#   All scenarios below, including UI record creation (Lead, Opportunity, etc.).
#   Use for manual QA or when you need higher confidence. Record names use
#   "UAT Smoke - {date} - {objectType} {timestamp}"; records are NOT deleted.
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @smoke @qa @mrd-user
Feature: QA Smoke Test - Basic Functionality Verification
  As a QA MRD User
  I want to verify basic system functionality and object access
  So that I can confirm the system is operational and accessible

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # LOGIN VERIFICATION (included in build-validation)
  # ══════════════════════════════════════════════════════════════════════════

  @smoke @p1 @login @build-validation @SF-699 @SMOKE-001
  Scenario: Verify QA MRD User can successfully log into Salesforce
    Given I am logged in as a "QA MRD User" user
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # OBJECT ACCESS VERIFICATION (included in build-validation – no record create)
  # ══════════════════════════════════════════════════════════════════════════

  @smoke @p1 @object-access @build-validation @SF-699 @SMOKE-002
  Scenario: Verify QA MRD User has access to Leads object
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Lead object list
    Then I take a screenshot as evidence

  @smoke @p1 @object-access @build-validation @SF-699 @SMOKE-003
  Scenario: Verify QA MRD User has access to Opportunities object
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Opportunity object list
    Then I take a screenshot as evidence

  @smoke @p1 @object-access @build-validation @SF-699 @SMOKE-004
  Scenario: Verify QA MRD User has access to Accounts object
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Account object list
    Then I take a screenshot as evidence

  @smoke @p1 @object-access @build-validation @SF-699 @SMOKE-005
  Scenario: Verify QA MRD User has access to Contacts object
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Contact object list
    Then I take a screenshot as evidence

  @smoke @p1 @object-access @build-validation @SF-699 @SMOKE-006
  Scenario: Verify QA MRD User has access to Country__c object
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Country__c object list
    Then I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # RECORD CREATION VERIFICATION (full smoke only – not in build-validation)
  # ══════════════════════════════════════════════════════════════════════════

  @smoke @p1 @ui-data-creation @SF-699 @SMOKE-007
  Scenario: Verify QA MRD User can create a Lead record via UI
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Lead object list
    And I click New to create a Lead
    And I set the "Company" field to a smoke test name for Lead
    And I set the "Last Name" field to a smoke test name for Lead
    And I fill in required Lead fields
    And I save the record
    Then the Lead should be created successfully
    And I take a screenshot as evidence

  @smoke @p1 @ui-data-creation @SF-699 @SMOKE-008
  Scenario: Verify QA MRD User can create an Opportunity record via UI
    Given I am logged in as a "QA MRD User" user
    And an Account exists via API for smoke test
    When I navigate to the Opportunity object list
    And I click New to create a Opportunity
    And I select the smoke test Account in the Account lookup
    And I set the "Opportunity Name" field to a smoke test name for Opportunity
    And I fill in required Opportunity fields
    And I save the record
    Then the Opportunity should be created successfully
    And I take a screenshot as evidence

  @smoke @p1 @ui-data-creation @SF-699 @SMOKE-009
  Scenario: Verify QA MRD User can create an Account record via UI
    Given I am logged in as a "QA MRD User" user
    When I navigate to the Account object list
    And I click New to create a Account
    And I set the "Account Name" field to a smoke test name for Account
    And I fill in required Account fields
    And I save the record
    Then the Account should be created successfully
    And I take a screenshot as evidence

  @smoke @p1 @ui-data-creation @SF-699 @SMOKE-010
  Scenario: Verify QA MRD User can create a Contact record via UI
    Given I am logged in as a "QA MRD User" user
    And an Account exists via API for smoke test
    When I navigate to the Contact object list
    And I click New to create a Contact
    And I select the smoke test Account in the Account lookup
    And I set the "Last Name" field to a smoke test name for Contact
    And I fill in required Contact fields
    And I save the record
    Then the Contact should be created successfully
    And I take a screenshot as evidence
