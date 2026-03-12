# JIRA: SF-660 - Member Onboarding Questionnaire Review
# Regenerated from Jira description (Mode 4 RBT) - no generator
# Mode: 4 - Risk-Based Testing (RBT)
# RBT: UI test cases from acceptance criteria; API minimal 1-2 smoke tests.
#
# Story: As an MRD I want all required onboarding roles and control teams to
# review the Member Onboarding Questionnaire and confirm when complete, so that
# onboarding information is validated before the opportunity can progress.

@ui @salesforce @SF-660 @medium @salesforce @SF-660-RBT @opportunity @questionnaire @mrd
Feature: SF-660 - Member Onboarding Questionnaire Review
  As an MRD
  I want all required onboarding roles and control teams to review the Member Onboarding Questionnaire and confirm when complete
  So that onboarding information is validated before the opportunity can progress

  Background:
    Given I am logged in as a "QA MRD User" user

  # RBT: Scenario 1 - Review tasks created for all required reviewers
  @SF-660 @SF-660-UI-001 @p1 @smoke @rbt @review-tasks
  Scenario: Review tasks are created for all required reviewers when questionnaire is received
    Given an Opportunity exists in stage "Due Diligence" with Type "New Business"
    And the Member Onboarding Questionnaire has been received
    When the review process begins
    Then the review task "Review Member Onboarding Questionnaire" must be created for each required onboarding role
    And each review task must include access to the questionnaire document
    And I take a screenshot as evidence

  # RBT: Scenario 2 - Assigned roles complete their review
  @SF-660 @SF-660-UI-002 @p1 @rbt @roles-complete
  Scenario: Onboarding roles (Actuary, Underwriting, Claims Manager, Operations Manager) can complete review
    Given the review task "Review Member Onboarding Questionnaire" exists for an assigned onboarding role
    When the role holder completes their review
    Then the system must record the reviewer, date, and comments
    And I take a screenshot as evidence

  # RBT: Scenario 3 - Control teams complete their review
  @SF-660 @SF-660-UI-003 @p1 @rbt @control-teams
  Scenario: Control and oversight teams (Compliance, IT Security, Finance) can complete their review
    Given the review task "Review Member Onboarding Questionnaire" exists for a control or oversight team
    When an authorised member of that team completes the review
    Then the system must record the user, date, and comments
    And I take a screenshot as evidence

  # RBT: Scenario 4 - Cannot complete questionnaire until all reviews complete
  @SF-660 @SF-660-UI-004 @p1 @rbt @block-completion
  Scenario: MRD cannot mark questionnaire complete until all required reviews are complete
    Given one or more required review tasks are not marked as Complete
    When the MRD attempts to mark the Member Onboarding Questionnaire as complete
    Then the system must prevent completion
    And display the message "Not all required reviews have been completed - Task cannot be completed"
    And I take a screenshot as evidence

  # RBT: Scenario 5 - 3 working days reminder notification
  @SF-660 @SF-660-UI-005 @p2 @rbt @reminder
  Scenario: Reminder notification sent after 3 working days pending review
    Given the review task "Review Member Onboarding Questionnaire" exists and has been pending for 3 working days
    When the reminder is triggered
    Then a notification must be sent to remind reviewers
    And the message must indicate "The following Onboarding Questionnaire needs to be reviewed - Please review"
    And reviewers who have already completed must not receive the reminder
    And I take a screenshot as evidence

  # RBT: Scenario 6 - Questionnaire completed when all reviews complete
  @SF-660 @SF-660-UI-006 @p1 @rbt @completion
  Scenario: MRD can mark questionnaire complete when all required reviews are complete
    Given all required review tasks have been marked as Complete
    When the MRD marks the Member Onboarding Questionnaire as complete
    Then the system must allow completion
    And record the completion
    And I take a screenshot as evidence

  # RBT: Scenario 7 - New Business only
  @SF-660 @SF-660-UI-007 @p2 @rbt @new-business-only
  Scenario: Review requirements apply only to New Business onboarding
    Given an Opportunity exists and Type is not "New Business"
    When the MRD views the Opportunity onboarding
    Then these review requirements must not be enforced for this Opportunity
    And I take a screenshot as evidence
