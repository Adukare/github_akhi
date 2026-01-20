# ══════════════════════════════════════════════════════════════════════════════
# JIRA: ST-191 - Salesforce Mastered Account
# Type: Story | Status: QA | Priority: Medium
# Purpose: Validate Salesforce Mastered Account changes (create/update/status change/delete) 
#         are published one-way into Dynamics in near-real time via MuleSoft
# Flow: Create/Update Account → Update Status → Platform Event → MuleSoft → Dynamics
# ══════════════════════════════════════════════════════════════════════════════

@integration @mulesoft @salesforce @dynamics @ST-191 @entity_account @entity_party @sf_to_d365 @salesforce_mastered
Feature: ST-191 - Salesforce Mastered Account Integration
  As a Product Owner
  I want Salesforce Mastered Account changes (create/update/status change/delete) to be published one-way into Dynamics in near-real time
  So that mastered account user in Dynamics is always consistent

  Background:
    Given I have valid API access to both Dynamics CRM and Salesforce

  # ═══════════════════════════════════════════════════════════════════════════
  # CREATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-UI-001 @smoke @positive @integration @sf_to_d365
  Scenario: Create Salesforce Mastered Account and sync to Dynamics Party
    Given I have a test Account name "Salesforce Mastered Account ST-191-001"
    When I create an Account in Salesforce with:
      | Name | Salesforce Mastered Account ST-191-001 |
      | Type | Customer |
      | Account_Status__c | New |
    Then the Account should be created with a SalesforceID
    And the Account should have PTY_Code__c auto-generated
    And the Account should have Dataverse_ID__c as null
    When I update the Account Status to "Active" to trigger integration
    And I wait 3 seconds for MuleSoft processing
    Then the Account should have Dataverse_ID__c populated
    And I retrieve the Party from Dynamics using Party MasterId
    And the Party should exist in Dynamics with matching Party MasterId
    And the Party should have PTY Code matching Salesforce Account
    And all mapped fields should match between Salesforce Account and Dynamics Party

  # ═══════════════════════════════════════════════════════════════════════════
  # UPDATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-UI-002 @positive @integration @sf_to_d365
  Scenario: Update Salesforce Mastered Account and sync to Dynamics Party
    Given I have an existing Account in Salesforce with Status "Active"
    And the Account has Dataverse_ID__c populated
    And I have captured the Account SalesforceID
    When I update the Account in Salesforce with:
      | Name | Updated Salesforce Mastered Account ST-191 |
      | Phone | 555-999-8888 |
    And I wait 3 seconds for MuleSoft processing
    Then I retrieve the Party from Dynamics using Party MasterId
    And the Party name should be "Updated Salesforce Mastered Account ST-191"
    And the Party phone should be "555-999-8888"

  # ═══════════════════════════════════════════════════════════════════════════
  # STATUS CHANGE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-191 @ST-191-UI-003 @positive @integration @sf_to_d365
  Scenario: Change Salesforce Mastered Account status and sync to Dynamics
    Given I have an existing Account in Salesforce with Status "New"
    And the Account has Dataverse_ID__c as null
    And I have captured the Account SalesforceID
    When I update the Account Status to "Active" to trigger integration
    And I wait 3 seconds for MuleSoft processing
    Then the Account should have Dataverse_ID__c populated
    And I retrieve the Party from Dynamics using Party MasterId
    And the Party should exist in Dynamics with matching Party MasterId

  # ═══════════════════════════════════════════════════════════════════════════
  # DELETE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════
  # Note: Delete behavior to be confirmed with MuleSoft architect
  # Current assumption: Account delete may deactivate Party in Dynamics

  @ST-191 @ST-191-UI-004 @positive @integration @sf_to_d365 @delete
  Scenario: Delete Salesforce Mastered Account and verify Dynamics Party handling
    Given I have an existing Account in Salesforce with Status "Active"
    And the Account has Dataverse_ID__c populated
    And I have captured the Account SalesforceID and Party MasterId
    When I delete the Account from Salesforce
    And I wait 3 seconds for MuleSoft processing
    Then I retrieve the Party from Dynamics using Party MasterId
    # Note: Verify Party deactivation or deletion based on business rules
    # This step may need adjustment based on actual delete behavior
