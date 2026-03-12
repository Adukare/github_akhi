# JIRA: SF-660 - Member Onboarding Questionnaire Review
# Regenerated from Jira description (Mode 4 RBT) - no generator
# Mode: 4 - RBT: API optional - 1-2 minimal smoke scenarios only.

@api @salesforce @SF-660 @medium @salesforce @SF-660-RBT @opportunity @task
Feature: API - SF-660 - Member Onboarding Questionnaire Review

  Background:
    Given I have a valid Salesforce API token

  # RBT (RISK-BASED TESTING) - API MINIMAL 1-2 TESTS
  @SF-660 @SF-660-API-001 @smoke @p1 @rbt @field-exists
  Scenario: API (RBT) - Verify Opportunity and Task objects available for questionnaire review
    When I describe the Opportunity object fields
    Then the "Id" field should exist

  @SF-660 @SF-660-API-002 @p2 @rbt @field-exists
  Scenario: API (RBT) - Verify Task object exists for review tasks
    When I describe the Task object fields
    Then the "Subject" field should exist
