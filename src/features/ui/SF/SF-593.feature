# ══════════════════════════════════════════════════════════════════════════════
# JIRA: SF-593 - Make Dataverse field identifiers available in Salesforce for integration - Account -> Party
# Type: Story | Status: Ready for QA | Priority: Medium
# Feature Type: field-visibility
# Generated: 2026-01-08T19:38:52.201Z (FeatureGenerator v3.1)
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
# Overview: Tab ‘Party Integration’Picklist Value Mappings.xlsx
# Primary Entity: Account
#
# Fields Involved (1):
#   • identifiers available in Salesforce (identifiers_available_in_Salesforce__c) - modify
#
# Test Requirements (5):
#   REQ-1: Verify "identifiers available in Salesforce" behavior on Account
#     → Test Type: BOTH | Priority: p2
#   REQ-2: the Account-to-Party field → I query Salesforce to resolve the Da
#     → Test Type: BOTH | Priority: p1
#   REQ-3: I am processing a Salesforce Account that is eligible to be sent 
#     → Test Type: BOTH | Priority: p2
#   REQ-4: I am processing an Account with an integrated field value that re
#     → Test Type: BOTH | Priority: p2
#   REQ-5: Salesforce-held Dataverse IDs can change over time → an integrati
#     → Test Type: API | Priority: p2
#
# ═══════════════════════════════════════════════════════════════════════════
#
# NEGATIVE/BOUNDARY SCENARIOS:
#   - Invalid values rejected
#   - Permission-based access control
#   - Blank/null value handling
#
# ══════════════════════════════════════════════════════════════════════════════

@ui @salesforce @SF-593 @medium @field-visibility @account
Feature: SF-593 - Make Dataverse field identifiers available in Salesforce for integration - Account -> Party
  As a Salesforce user
  I want to verify the Dataverse_Field__c functionality on Account
  So that Account records are managed correctly

  Background:
    Given I am an authenticated Salesforce user

  # ══════════════════════════════════════════════════════════════════════════
  # ACCEPTANCE CRITERIA SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-001 @p1 @smoke @positive @the-account-to-party-field-value-mappings-are-defined-in-the-referenced-mapping-artefact-salesforce-holds-the-dataverse-identifiers-needed-to-satisfy-those-mappings-i-have-api-access-to-query-salesforce-as-the-mulesoft-integration @field-visibility
  Scenario: Scenario 1
    Given I am logged in as a "The Account-to-party Field Value Mappings Are Defined In The Referenced Mapping Artefact Salesforce Holds The Dataverse Identifiers Needed To Satisfy Those Mappings I Have Api Access To Query Salesforce As The Mulesoft Integration" user
    Given The Account-to-Party field
    Given Value mappings are defined in the referenced mapping artefact
    Given Salesforce holds the Dataverse identifiers needed to satisfy those mappings
    When I query Salesforce to resolve the Dataverse ID for that value
    Then Salesforce returns the Dataverse ID needed for the Dataverse Party payload
    Then No Dataverse IDs or value-to-ID mappings are hard-coded in MuleSoftScenario: Only current/valid Dataverse IDs are returned for integration useGiven Salesforce holds Dataverse IDs for both current
    Then Historical mappings
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-002 @p1 @positive @field-visibility
  Scenario: Scenario 2
    Given I am logged in as a "Accelerant - System administrator" user
    Given I am processing a Salesforce Account that is eligible to be sent to Dataverse
    Given The Account contains one or more integrated fields that require Dataverse IDs in the Party payload
    When I query Salesforce for the Dataverse IDs corresponding to the Account’s mapped field values
    Then Salesforce returns the Dataverse IDs for those values
    Then I can populate the Dataverse Party create request using the returned IDsScenario: Retrieve Dataverse IDs for an Account update being sent to DataverseGiven I am processing an update to a Salesforce Account that is eligible to be sent to Dataverse
    Then One or more integrated fields on the Account have changed
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-003 @p1 @positive @field-visibility
  Scenario: Scenario 3
    Given I am logged in as a "Accelerant - System administrator" user
    Given I am processing an Account with an integrated field value that requires a Dataverse ID
    Given Salesforce does not hold a valid Dataverse ID for that value
    When I query Salesforce to resolve the Dataverse ID
    Then Salesforce indicates that no valid Dataverse ID is available
    Then I can raise a controlled integration exception that includes the field name
    Then Field valueScenario: Changes to Dataverse IDs are reflected in Salesforce without MuleSoft code changesGiven a Dataverse ID for an integrated field value changes
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-004 @p2 @positive @data-driven @field-visibility
  Scenario: Scenario 4
    Given I am logged in as a "Accelerant - System administrator" user
    Given Salesforce-held Dataverse IDs can change over time
    When An integration issue is investigated
    Then Who performed the change
    Then What value
    Then Mapping domain the change related toPlease see below spreadsheet which includes the mapping for the Account → Party fields. Tab ‘Party Integration’Picklist Value Mappings.xlsx
    Then the "salesforceField__c" field should be blank or empty
    Then Field__c = 'Account_Status__c'
    Then Value__c = 'Offboarded'Sample Response format[
    Then "attributes": {
    Then "type": "Dataverse_Mapping__mdt"
    Then "url": "/services/data/v65.0/sobjects/Dataverse_Mapping__mdt/m07DD000000Hxd7YAC"
    Then "Dataverse_Field__c": "accelins_party.statecode"
    Then "Dataverse_Value__c": "0"
    Then "attributes": {
    Then "type": "Dataverse_Mapping__mdt"
    Then "url": "/services/data/v65.0/sobjects/Dataverse_Mapping__mdt/m07DD000000HxeBYAS"
    Then "Dataverse_Field__c": "accelins_party.statuscode"
    Then "Dataverse_Value__c": "376140002"
    Then ]All Dataverse metadata records except for the one’s mapping not provided are inserted
    Then Commit succeeded: https://app.gearset.com/finished?deploymentId=3c82e2fd-fefd-4ca8-aab1-0783d8263081Commit notes: Custom metadata table
    Then RecordsSource: Dev (gearsetintegration@accelins.com.sbxcmn)
    Then Target: accelins / Salesforce_Devops / /Make-Dataverse-field-identifiers-available-in-Salesforce-for-integration-Account-PartyDifference TypeMetadata TypeNameNewCustom objectDataverse_MappingNewLayoutDataverse_Mapping__mdt-Dataverse Mapping LayoutNewCustom metadataDataverse_Mapping.DVMapping_1NewCustom metadataDataverse_Mapping.DVMapping_10NewCustom metadataDataverse_Mapping.DVMapping_100NewCustom metadataDataverse_Mapping.DVMapping_101NewCustom metadataDataverse_Mapping.DVMapping_102NewCustom metadataDataverse_Mapping.DVMapping_103NewCustom metadataDataverse_Mapping.DVMapping_104NewCustom metadataDataverse_Mapping.DVMapping_105NewCustom metadataDataverse_Mapping.DVMapping_106NewCustom metadataDataverse_Mapping.DVMapping_107NewCustom metadataDataverse_Mapping.DVMapping_108NewCustom metadataDataverse_Mapping.DVMapping_109NewCustom metadataDataverse_Mapping.DVMapping_11NewCustom metadataDataverse_Mapping.DVMapping_110NewCustom metadataDataverse_Mapping.DVMapping_111NewCustom metadataDataverse_Mapping.DVMapping_112NewCustom metadataDataverse_Mapping.DVMapping_113NewCustom metadataDataverse_Mapping.DVMapping_114NewCustom metadataDataverse_Mapping.DVMapping_115NewCustom metadataDataverse_Mapping.DVMapping_116NewCustom metadataDataverse_Mapping.DVMapping_117NewCustom metadataDataverse_Mapping.DVMapping_118NewCustom metadataDataverse_Mapping.DVMapping_119NewCustom metadataDataverse_Mapping.DVMapping_12NewCustom metadataDataverse_Mapping.DVMapping_120NewCustom metadataDataverse_Mapping.DVMapping_121NewCustom metadataDataverse_Mapping.DVMapping_122NewCustom metadataDataverse_Mapping.DVMapping_123NewCustom metadataDataverse_Mapping.DVMapping_124NewCustom metadataDataverse_Mapping.DVMapping_125NewCustom metadataDataverse_Mapping.DVMapping_126NewCustom metadataDataverse_Mapping.DVMapping_127NewCustom metadataDataverse_Mapping.DVMapping_128NewCustom metadataDataverse_Mapping.DVMapping_129NewCustom metadataDataverse_Mapping.DVMapping_13NewCustom metadataDataverse_Mapping.DVMapping_130NewCustom metadataDataverse_Mapping.DVMapping_131NewCustom metadataDataverse_Mapping.DVMapping_132NewCustom metadataDataverse_Mapping.DVMapping_133NewCustom metadataDataverse_Mapping.DVMapping_134NewCustom metadataDataverse_Mapping.DVMapping_135NewCustom metadataDataverse_Mapping.DVMapping_136NewCustom metadataDataverse_Mapping.DVMapping_137NewCustom metadataDataverse_Mapping.DVMapping_138NewCustom metadataDataverse_Mapping.DVMapping_139NewCustom metadataDataverse_Mapping.DVMapping_14NewCustom metadataDataverse_Mapping.DVMapping_140NewCustom metadataDataverse_Mapping.DVMapping_141NewCustom metadataDataverse_Mapping.DVMapping_142NewCustom metadataDataverse_Mapping.DVMapping_143NewCustom metadataDataverse_Mapping.DVMapping_144NewCustom metadataDataverse_Mapping.DVMapping_145NewCustom metadataDataverse_Mapping.DVMapping_146NewCustom metadataDataverse_Mapping.DVMapping_147NewCustom metadataDataverse_Mapping.DVMapping_148NewCustom metadataDataverse_Mapping.DVMapping_149NewCustom metadataDataverse_Mapping.DVMapping_15NewCustom metadataDataverse_Mapping.DVMapping_150NewCustom metadataDataverse_Mapping.DVMapping_151NewCustom metadataDataverse_Mapping.DVMapping_152NewCustom metadataDataverse_Mapping.DVMapping_153NewCustom metadataDataverse_Mapping.DVMapping_154NewCustom metadataDataverse_Mapping.DVMapping_155NewCustom metadataDataverse_Mapping.DVMapping_156NewCustom metadataDataverse_Mapping.DVMapping_157NewCustom metadataDataverse_Mapping.DVMapping_158NewCustom metadataDataverse_Mapping.DVMapping_159NewCustom metadataDataverse_Mapping.DVMapping_16NewCustom metadataDataverse_Mapping.DVMapping_160NewCustom metadataDataverse_Mapping.DVMapping_161NewCustom metadataDataverse_Mapping.DVMapping_162NewCustom metadataDataverse_Mapping.DVMapping_163NewCustom metadataDataverse_Mapping.DVMapping_164NewCustom metadataDataverse_Mapping.DVMapping_165NewCustom metadataDataverse_Mapping.DVMapping_166NewCustom metadataDataverse_Mapping.DVMapping_167NewCustom metadataDataverse_Mapping.DVMapping_168NewCustom metadataDataverse_Mapping.DVMapping_169NewCustom metadataDataverse_Mapping.DVMapping_17NewCustom metadataDataverse_Mapping.DVMapping_170NewCustom metadataDataverse_Mapping.DVMapping_171NewCustom metadataDataverse_Mapping.DVMapping_172NewCustom metadataDataverse_Mapping.DVMapping_173NewCustom metadataDataverse_Mapping.DVMapping_174NewCustom metadataDataverse_Mapping.DVMapping_175NewCustom metadataDataverse_Mapping.DVMapping_176NewCustom metadataDataverse_Mapping.DVMapping_177NewCustom metadataDataverse_Mapping.DVMapping_178NewCustom metadataDataverse_Mapping.DVMapping_179NewCustom metadataDataverse_Mapping.DVMapping_18NewCustom metadataDataverse_Mapping.DVMapping_180NewCustom metadataDataverse_Mapping.DVMapping_181NewCustom metadataDataverse_Mapping.DVMapping_182NewCustom metadataDataverse_Mapping.DVMapping_183NewCustom metadataDataverse_Mapping.DVMapping_184NewCustom metadataDataverse_Mapping.DVMapping_185NewCustom metadataDataverse_Mapping.DVMapping_186NewCustom metadataDataverse_Mapping.DVMapping_187NewCustom metadataDataverse_Mapping.DVMapping_188NewCustom metadataDataverse_Mapping.DVMapping_189NewCustom metadataDataverse_Mapping.DVMapping_19NewCustom metadataDataverse_Mapping.DVMapping_190NewCustom metadataDataverse_Mapping.DVMapping_191NewCustom metadataDataverse_Mapping.DVMapping_192NewCustom metadataDataverse_Mapping.DVMapping_193NewCustom metadataDataverse_Mapping.DVMapping_194NewCustom metadataDataverse_Mapping.DVMapping_195NewCustom metadataDataverse_Mapping.DVMapping_196NewCustom metadataDataverse_Mapping.DVMapping_197NewCustom metadataDataverse_Mapping.DVMapping_198NewCustom metadataDataverse_Mapping.DVMapping_199NewCustom metadataDataverse_Mapping.DVMapping_2NewCustom metadataDataverse_Mapping.DVMapping_20NewCustom metadataDataverse_Mapping.DVMapping_200NewCustom metadataDataverse_Mapping.DVMapping_201NewCustom metadataDataverse_Mapping.DVMapping_202NewCustom metadataDataverse_Mapping.DVMapping_203NewCustom metadataDataverse_Mapping.DVMapping_204NewCustom metadataDataverse_Mapping.DVMapping_205NewCustom metadataDataverse_Mapping.DVMapping_206NewCustom metadataDataverse_Mapping.DVMapping_207NewCustom metadataDataverse_Mapping.DVMapping_208NewCustom metadataDataverse_Mapping.DVMapping_209NewCustom metadataDataverse_Mapping.DVMapping_21NewCustom metadataDataverse_Mapping.DVMapping_210NewCustom metadataDataverse_Mapping.DVMapping_211NewCustom metadataDataverse_Mapping.DVMapping_212NewCustom metadataDataverse_Mapping.DVMapping_213NewCustom metadataDataverse_Mapping.DVMapping_214NewCustom metadataDataverse_Mapping.DVMapping_215NewCustom metadataDataverse_Mapping.DVMapping_216NewCustom metadataDataverse_Mapping.DVMapping_217NewCustom metadataDataverse_Mapping.DVMapping_218NewCustom metadataDataverse_Mapping.DVMapping_219NewCustom metadataDataverse_Mapping.DVMapping_22NewCustom metadataDataverse_Mapping.DVMapping_220NewCustom metadataDataverse_Mapping.DVMapping_221NewCustom metadataDataverse_Mapping.DVMapping_222NewCustom metadataDataverse_Mapping.DVMapping_223NewCustom metadataDataverse_Mapping.DVMapping_224NewCustom metadataDataverse_Mapping.DVMapping_225NewCustom metadataDataverse_Mapping.DVMapping_226NewCustom metadataDataverse_Mapping.DVMapping_227NewCustom metadataDataverse_Mapping.DVMapping_228NewCustom metadataDataverse_Mapping.DVMapping_229NewCustom metadataDataverse_Mapping.DVMapping_23NewCustom metadataDataverse_Mapping.DVMapping_230NewCustom metadataDataverse_Mapping.DVMapping_231NewCustom metadataDataverse_Mapping.DVMapping_232NewCustom metadataDataverse_Mapping.DVMapping_233NewCustom metadataDataverse_Mapping.DVMapping_234NewCustom metadataDataverse_Mapping.DVMapping_235NewCustom metadataDataverse_Mapping.DVMapping_236NewCustom metadataDataverse_Mapping.DVMapping_237NewCustom metadataDataverse_Mapping.DVMapping_238NewCustom metadataDataverse_Mapping.DVMapping_239NewCustom metadataDataverse_Mapping.DVMapping_24NewCustom metadataDataverse_Mapping.DVMapping_240NewCustom metadataDataverse_Mapping.DVMapping_241NewCustom metadataDataverse_Mapping.DVMapping_242NewCustom metadataDataverse_Mapping.DVMapping_243NewCustom metadataDataverse_Mapping.DVMapping_244NewCustom metadataDataverse_Mapping.DVMapping_245NewCustom metadataDataverse_Mapping.DVMapping_246NewCustom metadataDataverse_Mapping.DVMapping_247NewCustom metadataDataverse_Mapping.DVMapping_248NewCustom metadataDataverse_Mapping.DVMapping_249NewCustom metadataDataverse_Mapping.DVMapping_25NewCustom metadataDataverse_Mapping.DVMapping_250NewCustom metadataDataverse_Mapping.DVMapping_251NewCustom metadataDataverse_Mapping.DVMapping_252NewCustom metadataDataverse_Mapping.DVMapping_253NewCustom metadataDataverse_Mapping.DVMapping_254NewCustom metadataDataverse_Mapping.DVMapping_255NewCustom metadataDataverse_Mapping.DVMapping_256NewCustom metadataDataverse_Mapping.DVMapping_257NewCustom metadataDataverse_Mapping.DVMapping_258NewCustom metadataDataverse_Mapping.DVMapping_259NewCustom metadataDataverse_Mapping.DVMapping_26NewCustom metadataDataverse_Mapping.DVMapping_260NewCustom metadataDataverse_Mapping.DVMapping_261NewCustom metadataDataverse_Mapping.DVMapping_262NewCustom metadataDataverse_Mapping.DVMapping_263NewCustom metadataDataverse_Mapping.DVMapping_264NewCustom metadataDataverse_Mapping.DVMapping_265NewCustom metadataDataverse_Mapping.DVMapping_266NewCustom metadataDataverse_Mapping.DVMapping_267NewCustom metadataDataverse_Mapping.DVMapping_268NewCustom metadataDataverse_Mapping.DVMapping_269NewCustom metadataDataverse_Mapping.DVMapping_27NewCustom metadataDataverse_Mapping.DVMapping_270NewCustom metadataDataverse_Mapping.DVMapping_271NewCustom metadataDataverse_Mapping.DVMapping_272NewCustom metadataDataverse_Mapping.DVMapping_273NewCustom metadataDataverse_Mapping.DVMapping_274NewCustom metadataDataverse_Mapping.DVMapping_275NewCustom metadataDataverse_Mapping.DVMapping_276NewCustom metadataDataverse_Mapping.DVMapping_277NewCustom metadataDataverse_Mapping.DVMapping_278NewCustom metadataDataverse_Mapping.DVMapping_279NewCustom metadataDataverse_Mapping.DVMapping_28NewCustom metadataDataverse_Mapping.DVMapping_280NewCustom metadataDataverse_Mapping.DVMapping_281NewCustom metadataDataverse_Mapping.DVMapping_282NewCustom metadataDataverse_Mapping.DVMapping_283NewCustom metadataDataverse_Mapping.DVMapping_284NewCustom metadataDataverse_Mapping.DVMapping_285NewCustom metadataDataverse_Mapping.DVMapping_286NewCustom metadataDataverse_Mapping.DVMapping_287NewCustom metadataDataverse_Mapping.DVMapping_288NewCustom metadataDataverse_Mapping.DVMapping_289NewCustom metadataDataverse_Mapping.DVMapping_29NewCustom metadataDataverse_Mapping.DVMapping_290NewCustom metadataDataverse_Mapping.DVMapping_291NewCustom metadataDataverse_Mapping.DVMapping_292NewCustom metadataDataverse_Mapping.DVMapping_293NewCustom metadataDataverse_Mapping.DVMapping_294NewCustom metadataDataverse_Mapping.DVMapping_295NewCustom metadataDataverse_Mapping.DVMapping_296NewCustom metadataDataverse_Mapping.DVMapping_297NewCustom metadataDataverse_Mapping.DVMapping_298NewCustom metadataDataverse_Mapping.DVMapping_299NewCustom metadataDataverse_Mapping.DVMapping_3NewCustom metadataDataverse_Mapping.DVMapping_30NewCustom metadataDataverse_Mapping.DVMapping_300NewCustom metadataDataverse_Mapping.DVMapping_301NewCustom metadataDataverse_Mapping.DVMapping_302NewCustom metadataDataverse_Mapping.DVMapping_303NewCustom metadataDataverse_Mapping.DVMapping_304NewCustom metadataDataverse_Mapping.DVMapping_305NewCustom metadataDataverse_Mapping.DVMapping_306NewCustom metadataDataverse_Mapping.DVMapping_307NewCustom metadataDataverse_Mapping.DVMapping_308NewCustom metadataDataverse_Mapping.DVMapping_309NewCustom metadataDataverse_Mapping.DVMapping_31NewCustom metadataDataverse_Mapping.DVMapping_310NewCustom metadataDataverse_Mapping.DVMapping_311NewCustom metadataDataverse_Mapping.DVMapping_312NewCustom metadataDataverse_Mapping.DVMapping_313NewCustom metadataDataverse_Mapping.DVMapping_314NewCustom metadataDataverse_Mapping.DVMapping_315NewCustom metadataDataverse_Mapping.DVMapping_316NewCustom metadataDataverse_Mapping.DVMapping_317NewCustom metadataDataverse_Mapping.DVMapping_318NewCustom metadataDataverse_Mapping.DVMapping_319NewCustom metadataDataverse_Mapping.DVMapping_32NewCustom metadataDataverse_Mapping.DVMapping_320NewCustom metadataDataverse_Mapping.DVMapping_321NewCustom metadataDataverse_Mapping.DVMapping_322NewCustom metadataDataverse_Mapping.DVMapping_323NewCustom metadataDataverse_Mapping.DVMapping_324NewCustom metadataDataverse_Mapping.DVMapping_325NewCustom metadataDataverse_Mapping.DVMapping_326NewCustom metadataDataverse_Mapping.DVMapping_327NewCustom metadataDataverse_Mapping.DVMapping_328NewCustom metadataDataverse_Mapping.DVMapping_329NewCustom metadataDataverse_Mapping.DVMapping_33NewCustom metadataDataverse_Mapping.DVMapping_330NewCustom metadataDataverse_Mapping.DVMapping_331NewCustom metadataDataverse_Mapping.DVMapping_332NewCustom metadataDataverse_Mapping.DVMapping_333NewCustom metadataDataverse_Mapping.DVMapping_334NewCustom metadataDataverse_Mapping.DVMapping_335NewCustom metadataDataverse_Mapping.DVMapping_336NewCustom metadataDataverse_Mapping.DVMapping_337NewCustom metadataDataverse_Mapping.DVMapping_338NewCustom metadataDataverse_Mapping.DVMapping_339NewCustom metadataDataverse_Mapping.DVMapping_34NewCustom metadataDataverse_Mapping.DVMapping_340NewCustom metadataDataverse_Mapping.DVMapping_341NewCustom metadataDataverse_Mapping.DVMapping_342NewCustom metadataDataverse_Mapping.DVMapping_343NewCustom metadataDataverse_Mapping.DVMapping_35NewCustom metadataDataverse_Mapping.DVMapping_36NewCustom metadataDataverse_Mapping.DVMapping_37NewCustom metadataDataverse_Mapping.DVMapping_38NewCustom metadataDataverse_Mapping.DVMapping_39NewCustom metadataDataverse_Mapping.DVMapping_4NewCustom metadataDataverse_Mapping.DVMapping_40NewCustom metadataDataverse_Mapping.DVMapping_41NewCustom metadataDataverse_Mapping.DVMapping_42NewCustom metadataDataverse_Mapping.DVMapping_43NewCustom metadataDataverse_Mapping.DVMapping_44NewCustom metadataDataverse_Mapping.DVMapping_45NewCustom metadataDataverse_Mapping.DVMapping_46NewCustom metadataDataverse_Mapping.DVMapping_47NewCustom metadataDataverse_Mapping.DVMapping_48NewCustom metadataDataverse_Mapping.DVMapping_49NewCustom metadataDataverse_Mapping.DVMapping_5NewCustom metadataDataverse_Mapping.DVMapping_50NewCustom metadataDataverse_Mapping.DVMapping_51NewCustom metadataDataverse_Mapping.DVMapping_52NewCustom metadataDataverse_Mapping.DVMapping_53NewCustom metadataDataverse_Mapping.DVMapping_54NewCustom metadataDataverse_Mapping.DVMapping_55NewCustom metadataDataverse_Mapping.DVMapping_56NewCustom metadataDataverse_Mapping.DVMapping_57NewCustom metadataDataverse_Mapping.DVMapping_58NewCustom metadataDataverse_Mapping.DVMapping_59NewCustom metadataDataverse_Mapping.DVMapping_6NewCustom metadataDataverse_Mapping.DVMapping_60NewCustom metadataDataverse_Mapping.DVMapping_61NewCustom metadataDataverse_Mapping.DVMapping_62NewCustom metadataDataverse_Mapping.DVMapping_63NewCustom metadataDataverse_Mapping.DVMapping_64NewCustom metadataDataverse_Mapping.DVMapping_65NewCustom metadataDataverse_Mapping.DVMapping_66NewCustom metadataDataverse_Mapping.DVMapping_67NewCustom metadataDataverse_Mapping.DVMapping_68NewCustom metadataDataverse_Mapping.DVMapping_69NewCustom metadataDataverse_Mapping.DVMapping_7NewCustom metadataDataverse_Mapping.DVMapping_70NewCustom metadataDataverse_Mapping.DVMapping_71NewCustom metadataDataverse_Mapping.DVMapping_72NewCustom metadataDataverse_Mapping.DVMapping_73NewCustom metadataDataverse_Mapping.DVMapping_74NewCustom metadataDataverse_Mapping.DVMapping_75NewCustom metadataDataverse_Mapping.DVMapping_76NewCustom metadataDataverse_Mapping.DVMapping_77NewCustom metadataDataverse_Mapping.DVMapping_78NewCustom metadataDataverse_Mapping.DVMapping_79NewCustom metadataDataverse_Mapping.DVMapping_8NewCustom metadataDataverse_Mapping.DVMapping_80NewCustom metadataDataverse_Mapping.DVMapping_81NewCustom metadataDataverse_Mapping.DVMapping_82NewCustom metadataDataverse_Mapping.DVMapping_83NewCustom metadataDataverse_Mapping.DVMapping_84NewCustom metadataDataverse_Mapping.DVMapping_85NewCustom metadataDataverse_Mapping.DVMapping_86NewCustom metadataDataverse_Mapping.DVMapping_87NewCustom metadataDataverse_Mapping.DVMapping_88NewCustom metadataDataverse_Mapping.DVMapping_89NewCustom metadataDataverse_Mapping.DVMapping_9NewCustom metadataDataverse_Mapping.DVMapping_90NewCustom metadataDataverse_Mapping.DVMapping_91NewCustom metadataDataverse_Mapping.DVMapping_92NewCustom metadataDataverse_Mapping.DVMapping_93NewCustom metadataDataverse_Mapping.DVMapping_94NewCustom metadataDataverse_Mapping.DVMapping_95NewCustom metadataDataverse_Mapping.DVMapping_96NewCustom metadataDataverse_Mapping.DVMapping_97NewCustom metadataDataverse_Mapping.DVMapping_98NewCustom metadataDataverse_Mapping.DVMapping_99
    Then :check_mark: Successfully merged PR #100 from gs-pipeline/SF-593/Make-Dataverse-field-identifiers-available-in-Salesforce-for-integration-Account-Party_-_QA into QA
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # AUTO-POPULATION: Dataverse_Field__c from Source to Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-005 @smoke @p1 @auto-populate
  Scenario: Verify Dataverse_Field__c auto-populates from Source to Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Source created via API with:
      | field   | value    |
      | Dataverse_Field__c | EU       |
    And I have a test Account created via API for the Source
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should display "EU"
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-006 @p1 @read-only
  Scenario: Verify Dataverse_Field__c is NOT editable on Account after creation
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Source created via API with Dataverse_Field__c "UK"
    And I have a test Account created via API for the Source
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "Dataverse_Field__c" field should not be editable
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-007 @p1 @visibility
  Scenario: Verify Dataverse_Field__c field is visible on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Source created via API with Dataverse_Field__c "US"
    And I have a test Account created via API for the Source
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should be visible
    And the "Dataverse_Field__c" field should display "US"
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-008 @p2 @exact-match
  Scenario: Verify Dataverse_Field__c value matches exactly from Source
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Source created via API with Dataverse_Field__c "APAC"
    And I have a test Account created via API for the Source
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should display "APAC"
    And the Dataverse_Field__c value should match exactly what was on the Source
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # GENERAL SCENARIOS: Dataverse_Field__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-009 @smoke @p1
  Scenario: Verify Dataverse_Field__c field is visible on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should be visible
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-010 @p1 @edit
  Scenario: Verify Dataverse_Field__c field can be edited on Account
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    And I set the "Dataverse_Field__c" field to "Test Value"
    And I save the record
    Then the Account should be saved successfully
    And the "Dataverse_Field__c" field should display "Test Value"
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # FIELD VISIBILITY: 1 field(s) on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-011 @smoke @p1 @admin
  Scenario: Verify "Dataverse_Field__c" is visible for admin users
    Given I am logged in as a "Accelerant - System administrator" user
    When I navigate to the Account object list
    And I click New to create a Account
    Then the "Dataverse_Field__c" field should be visible
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-012 @p2 @edit-form
  Scenario: Verify "Dataverse_Field__c" is visible on Account edit form
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    Then the "Dataverse_Field__c" field should be visible
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # PICKLIST VALUES: identifiers_available_in_Salesforce__c on Account
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-013 @p1 @picklist-options
  Scenario: Verify all identifiers_available_in_Salesforce__c picklist options are available
    Given I am logged in as a "Accelerant - System administrator" user
    And I have an existing Account record
    When I navigate to the Account record
    And I click Edit on the Account
    And I click on the "identifiers_available_in_Salesforce__c" picklist
    Then I should see all expected picklist values
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # NEGATIVE / BOUNDARY SCENARIOS
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-014 @p2 @negative @blank-value
  Scenario: Verify behavior when Dataverse_Field__c is blank
    Given I am logged in as a "Accelerant - System administrator" user
    And I have a test Account created via API without "Dataverse_Field__c"
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should be visible
    And the "Dataverse_Field__c" field should be blank or empty
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-015 @p2 @negative @permissions
  Scenario: Verify restricted user cannot modify Dataverse_Field__c
    Given I am logged in as a read-only user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the Edit button should not be visible
    And I take a screenshot as evidence

  @SF-593 @SF-593-UI-016 @p2 @negative @standard-user
  Scenario: Verify standard user has restricted access to Dataverse_Field__c
    Given I am logged in as a standard user
    And I have a test Account created via API
    When I navigate to the Account record
    Then the "Dataverse_Field__c" field should not be visible or should be read-only
    And I take a screenshot as evidence

  # ══════════════════════════════════════════════════════════════════════════
  # UI DATA CREATION (V3.0 Requirement)
  # ══════════════════════════════════════════════════════════════════════════

  @SF-593 @SF-593-UI-017 @p2 @ui-data-creation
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
  # Total Requirements: 4
  # Covered Requirements: 0
  # Coverage: 0%

  # ⚠️  UNCOVERED REQUIREMENTS (4):
  #   REQ-1: Verify "identifiers available in Salesforce" behavior on Account
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-2: the Account-to-Party field → I query Salesforce to resolve the Da
  #     → Should be tested via BOTH | Priority: p1
  #   REQ-3: I am processing a Salesforce Account that is eligible to be sent 
  #     → Should be tested via BOTH | Priority: p2
  #   REQ-4: I am processing an Account with an integrated field value that re
  #     → Should be tested via BOTH | Priority: p2


  # ══════════════════════════════════════════════════════════════════════════
  # V3.0 STEP DEFINITION ANALYSIS
  # ══════════════════════════════════════════════════════════════════════════
  # Total Steps Analyzed: 107
  # Existing Steps Used: 107
  # Missing Steps: 0

  # ✅ All steps use existing step definitions!

  # Step Reuse Statistics:
  #   - Common Steps Used: 107/107 (100%)
  #   - Feature-Specific Steps Used: 0
