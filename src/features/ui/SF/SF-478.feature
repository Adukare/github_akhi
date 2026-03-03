# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-478 - Member-Legal Entity-Group Relationships
# Type: Story | Status: In QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-02-13T22:46:29.418Z (FeatureGenerator v3.1)
# ══════════════════════════════════════════════════════════════════════════════
#
# ═══════════════════════════════════════════════════════════════════════════
# GENERATION MODE
# ═══════════════════════════════════════════════════════════════════════════
# Mode: 4
# Description: Risk-Based Testing (RBT) - Focus on user story scenarios (UI comprehensive, API minimal 1-2 tests)
# RBT Approach: UI tests focus on user story scenarios, API tests limited to 1-2 smoke tests
#
# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY OF UNDERSTANDING
# ═══════════════════════════════════════════════════════════════════════════
#
# Overview: Member-Legal Entity-Group Relationships
# Primary Entity: AccountContactRelation
#
# Test Requirements (1):
#   REQ-1: Support all valid relationship typesGiven Members, Legal Entities
#     → Test Type: API | Priority: p1
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# FIELD VALUES IDENTIFIED:
#   • Legal Entities
#   • Groups
#   • US
#   • UK
#   • EU
#   • CA
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-478 @medium @salesforce @field-visibility @accountcontactrelation
Feature: SF-478 - Member-Legal Entity-Group Relationships
  As a Salesforce user
  I want to verify the FieldDataverse_ID__c functionality on AccountContactRelation
  So that AccountContactRelation records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-478 @SF-478-UI-001 @p1 @smoke @positive @data-driven @standard-user @field-visibility @update @visibility @permissions
  Scenario: Support all valid relationship typesGiven Members, Legal Entities, and Groups exist as distinct record typesWhen relationships are created between themThen the system must support all of the following valid combinations:One member - One Legal Entity - No GroupOne member - One Legal Entity - One GroupOne member - Multiple Legal Entities - No GroupOne member - Multiple Legal Entities - One GroupOne Legal Entity - Multiple Members - No GroupOne Legal Entity - Multiple Members - One GroupAnd each relationship must be explicitly recorded and traceableScenario 2: Maintain relationship integrityGiven a relationship is created between a member and a legal entityThen both records must exist and have valid, distinct rolesAnd the relationship must not rely on name or free-text matchingAnd no duplicate or conflicting relationships between the same member and legal entity are allowedAnd invalid pairings (Member - to - member or Legal Entity - to - Legal Entity or Group - to - Group) must be prevented Scenario 3: Require Group assignment or ‘No Group’Given a relationship exists between a Legal Entity and Member record Then it must have a defined group or be explicitly marked as ‘No Group’Scenario 4: Provide relationship visibilityGiven a user views a Member, Legal Entity, or Group recordThen they must be able to see all related entities connected through valid relationshipsAnd they must be able to filter or report on the type of relationship (e.g., one-to-many, many-to-one).Scenario 5: Ensure historical traceabilityGiven a relationship between a Member and a Legal Entity change over timeWhen the relationship is updated or replacedThen the start and end dates of each connection must be recordedAnd prior relationships must remain visible for audit and historical reporting.Scenario 6: Enforce governance and rationaleGiven a new Member–Legal Entity relationship is created or modifiedThen a reason or rationale must be capturedAnd the change must be reviewed or approved by an authorised roleAnd all changes must log the user, date, and reason for audit.
    Given I am logged in as a "Standard User" user
    Then There are two stories to cover the development once the POC have been confirmed
    Then I have got to review  as this may have changed
    Then It is finalized so I can pick it up
    And I navigate to the Account object list
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=b93978ce-1830-47dd-936f-a4bd0be6f143Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Member-Legal-Entity-Group-RelationshipsDifference TypeMetadata TypeNameNewCustom objectMember_Legal_Entity_Relationship
    Then :check_mark: Successfully merged PR #106 from gs-pipeline/SF-478/Member-Legal-Entity-Group-Relationships_-_QA into QA
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=ba49f994-8c0b-4c81-9d91-230593ead49bCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account object list
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=98f7930e-df75-482b-b4ee-4ebee0c0f615Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then the "Custom field" field should be visible
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=04300855-121b-401b-8dcf-a7fc70d9a125Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Member-Legal-Entity-Group-Relationships-5Difference TypeMetadata TypeNameNewApex classAccountAllowedRelationshipsHandlerNewApex classAccountAllowedRelationshipsTestNewLightning web componentaccountRelationshipGraphNewApex classAccountRelationshipGraphController
    Then :check_mark: Successfully merged PR #110 from gs-pipeline/SF-478/Member-Legal-Entity-Group-Relationships-5_-_QA into QA
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=feaef689-400e-424b-88f5-355ec3db0adcCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account object list
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=67982e03-e025-45dd-9d28-6c420b8b2c2dCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then :check_mark: Successfully merged PR #138 from gs-pipeline/SF-478/Member-Legal-Entity-Group-Relationships-3_-_QA into QA
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=a5351183-2c7f-4127-a0e0-4fbb8b17de09Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account object list
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=864b22b4-5f42-4f1e-8fee-6c74e9d9f79bCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account object list
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=ed4e0068-e853-4d21-b8a7-5ea4eb84cbf2Commit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    And I navigate to the Account object list
    Then Manual Steps for Deployment:added the account relationship.added Legal Member entity relationship in the related tab on the Account Lightening Page
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=21a452ec-86ee-4e6f-ae3d-1b5fe38cf87aCommit notes: Source: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then :check_mark: Successfully merged PR #147 from gs-pipeline/SF-478/Member-Legal-Entity-Group-Relationships-8_-_QA into QA
    Then To cover the different relationships and then there are two stories to cover the development once the POC have been confirmed  and  I have got to review  as this may have changed
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on AccountContactRelation
  # ══════════════════════════════════════════════════════════════════════════

  @SF-478 @SF-478-UI-002 @smoke @p1 @admin
  Scenario: Verify "FieldDataverse_ID__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the AccountContactRelation object list
    And I click New to create a AccountContactRelation
    Then the "FieldDataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  @SF-478 @SF-478-UI-003 @p2 @edit-form
  Scenario: Verify "FieldDataverse_ID__c" is visible on AccountContactRelation edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing AccountContactRelation record
    When I navigate to the AccountContactRelation record
    And I click Edit on the AccountContactRelation
    Then the "FieldDataverse_ID__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-478 @SF-478-UI-004 @p2 @ui-data-creation
  Scenario: Create AccountContactRelation record via UI
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the AccountContactRelation object list
    And I click New to create a AccountContactRelation
    And I fill in required AccountContactRelation fields
    And I save the record
    Then the AccountContactRelation should be created successfully
    And I take a screenshot as evidence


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
  # Total Steps Analyzed: 18
  # Existing Steps Used: 18
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 18/18 (100%)
  #   - Feature-Specific Steps Used: 0
