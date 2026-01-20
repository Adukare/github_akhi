# ══════════════════════════════════════════════════════════════════════════════
# JIRA: ST-242 - Salesforce Mastered Contact (External)
# Type: Story | Status: QA | Priority: Medium
# Purpose: Validate Salesforce Mastered External Contact changes (create/update/delete) 
#         are published one-way into Dynamics in near-real time via MuleSoft
# Flow: Create Account (with Dataverse_ID__c) → Create Contact → Platform Event → MuleSoft → Dynamics
# Dependency: Parent Account must have Dataverse_ID__c populated
# ══════════════════════════════════════════════════════════════════════════════

@integration @mulesoft @salesforce @dynamics @ST-242 @entity_contact @external_contact @sf_to_d365 @salesforce_mastered
Feature: ST-242 - Salesforce Mastered Contact (External) Integration
  As a Product Owner
  I want Salesforce Mastered Contact (External) changes (create/update/delete) to be published one-way into Dynamics in near-real time
  So that mastered external contact user in Dynamics is always consistent

  Background:
    Given I have valid API access to both Dynamics CRM and Salesforce
    # Note: Contact can only sync if parent Account has Dataverse_ID__c populated

  # ═══════════════════════════════════════════════════════════════════════════
  # CREATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-UI-001 @smoke @positive @integration @sf_to_d365 @external_contact
  Scenario: Create Salesforce Mastered External Contact and sync to Dynamics
    Given I have a parent Account in Salesforce with Status "Active" and Dataverse_ID__c populated
    And I have captured the Account SalesforceID and Dataverse_ID__c
    And I have a test External Contact name "Salesforce Mastered External Contact ST-242-001"
    When I create an External Contact in Salesforce with:
      | FirstName | Salesforce Mastered |
      | LastName | External Contact ST-242-001 |
      | Email | external.st242001@test.com |
      | Phone | 555-111-2222 |
      | AccountId | <parentAccountId> |
    Then the Contact should be created with a SalesforceID
    And I wait 3 seconds for MuleSoft processing
    Then the Contact should have Dataverse_ID__c populated
    And I retrieve the Contact from Dynamics using Party MasterId
    And the Contact should exist in Dynamics with matching Party MasterId
    And the Contact should have parent Party lookup matching Account Dataverse_ID__c
    And all mapped fields should match between Salesforce Contact and Dynamics Contact

  # ═══════════════════════════════════════════════════════════════════════════
  # UPDATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-UI-002 @positive @integration @sf_to_d365 @external_contact
  Scenario: Update Salesforce Mastered External Contact and sync to Dynamics
    Given I have an existing External Contact in Salesforce with Dataverse_ID__c populated
    And I have captured the Contact SalesforceID
    When I update the External Contact in Salesforce with:
      | Email | updated.external.st242@test.com |
      | Phone | 555-999-8888 |
    And I wait 3 seconds for MuleSoft processing
    Then I retrieve the Contact from Dynamics using Party MasterId
    And the Contact email should be "updated.external.st242@test.com" in Dynamics
    And the Contact phone should be "555-999-8888" in Dynamics

  # ═══════════════════════════════════════════════════════════════════════════
  # DELETE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════
  # Note: Delete behavior to be confirmed with MuleSoft architect

  @ST-242 @ST-242-UI-003 @positive @integration @sf_to_d365 @external_contact @delete
  Scenario: Delete Salesforce Mastered External Contact and verify Dynamics handling
    Given I have an existing External Contact in Salesforce with Dataverse_ID__c populated
    And I have captured the Contact SalesforceID and Party MasterId
    When I delete the Contact from Salesforce
    And I wait 3 seconds for MuleSoft processing
    Then I retrieve the Contact from Dynamics using Party MasterId
    # Note: Verify Contact deactivation or deletion based on business rules
    # This step may need adjustment based on actual delete behavior

  # ═══════════════════════════════════════════════════════════════════════════
  # NEGATIVE SCENARIOS
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-242 @ST-242-UI-004 @negative @integration @external_contact
  Scenario: Create External Contact with parent Account missing Dataverse_ID__c should not sync
    Given I have a parent Account in Salesforce with Status "New" and Dataverse_ID__c as null
    And I have captured the Account SalesforceID
    And I have a test External Contact name "External Contact No Sync ST-242"
    When I create an External Contact in Salesforce with:
      | FirstName | External |
      | LastName | Contact No Sync ST-242 |
      | Email | external.nosync.st242@test.com |
      | AccountId | <parentAccountId> |
    Then the Contact should be created with a SalesforceID
    And I wait 3 seconds for MuleSoft processing
    Then the Contact should still have Dataverse_ID__c as null
    And the Contact should not exist in Dynamics for this Party MasterId
