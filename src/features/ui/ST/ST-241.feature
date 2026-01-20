# ══════════════════════════════════════════════════════════════════════════════
# JIRA: ST-241 - Salesforce Mastered Contact (Internal)
# Type: Story | Status: QA | Priority: Medium
# Purpose: Validate Salesforce Mastered Internal Contact changes (create/update/delete) 
#         are published one-way into Dynamics in near-real time via MuleSoft
# Flow: Create Account (with Dataverse_ID__c) → Add AccountTeamMember → Platform Event → MuleSoft → Dynamics
# Dependency: Parent Account must have Dataverse_ID__c populated
# Status Mapping: Create = Active, Delete = Inactive
# ══════════════════════════════════════════════════════════════════════════════

@integration @mulesoft @salesforce @dynamics @ST-241 @entity_accountteammember @entity_internal_contact @sf_to_d365 @salesforce_mastered
Feature: ST-241 - Salesforce Mastered Contact (Internal) Integration
  As a Product Owner
  I want Salesforce Mastered Contact (Internal) changes (create/update/delete) to be published one-way into Dynamics in near-real time
  So that mastered internal contact user in Dynamics is always consistent

  Background:
    Given I have valid API access to both Dynamics CRM and Salesforce
    # Note: AccountTeamMember can only sync if parent Account has Dataverse_ID__c populated
    # Note: User must have Azure_AD_Object_ID__c populated for user mapping

  # ═══════════════════════════════════════════════════════════════════════════
  # CREATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-241 @ST-241-UI-001 @smoke @positive @integration @sf_to_d365 @internal_contact
  Scenario: Add Salesforce Mastered Internal Contact and sync to Dynamics
    Given I have a parent Account in Salesforce with Status "Active" and Dataverse_ID__c populated
    And I have captured the Account SalesforceID and Dataverse_ID__c
    And I have a Salesforce User with Azure_AD_Object_ID__c populated
    When I add an AccountTeamMember to the Account with:
      | UserId | <userId> |
      | TeamMemberRole | Member Relationship Director |
    Then the AccountTeamMember should be created with a SalesforceID
    And I wait 3 seconds for MuleSoft processing
    Then the Internal Contact should be created in Dynamics
    And I retrieve the Internal Contact from Dynamics using AccountTeamMember Party MasterId
    And the Internal Contact should exist in Dynamics with matching Party MasterId
    And the Internal Contact should have status "Active"
    And the Internal Contact should have parent Party lookup matching Account Dataverse_ID__c
    And the Internal Contact should have user lookup matching Azure AD Object ID

  # ═══════════════════════════════════════════════════════════════════════════
  # DELETE/DEACTIVATE SYNC (SF → D365)
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-241 @ST-241-UI-002 @positive @integration @sf_to_d365 @internal_contact @delete
  Scenario: Remove Salesforce Mastered Internal Contact and deactivate in Dynamics
    Given I have an existing AccountTeamMember in Salesforce with Internal Contact in Dynamics
    And the Internal Contact has status "Active" in Dynamics
    And I have captured the AccountTeamMember SalesforceID
    When I delete the AccountTeamMember from Salesforce
    And I wait 3 seconds for MuleSoft processing
    Then I retrieve the Internal Contact from Dynamics using AccountTeamMember Party MasterId
    And the Internal Contact should have status "Inactive" in Dynamics
    And the Internal Contact statuscode should be "Inactive"

  # ═══════════════════════════════════════════════════════════════════════════
  # NEGATIVE SCENARIOS
  # ═══════════════════════════════════════════════════════════════════════════

  @ST-241 @ST-241-UI-003 @negative @integration @internal_contact
  Scenario: Add Internal Contact with parent Account missing Dataverse_ID__c should not sync
    Given I have a parent Account in Salesforce with Status "New" and Dataverse_ID__c as null
    And I have captured the Account SalesforceID
    And I have a Salesforce User with Azure_AD_Object_ID__c populated
    When I add an AccountTeamMember to the Account with:
      | UserId | <userId> |
      | TeamMemberRole | Member Relationship Director |
    Then the AccountTeamMember should be created with a SalesforceID
    And I wait 3 seconds for MuleSoft processing
    Then the Internal Contact should not exist in Dynamics for this AccountTeamMember
    # Note: Contact should not sync until parent Account has Dataverse_ID__c
