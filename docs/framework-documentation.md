# E2E Automation Framework

## Executive Summary

The **E2E Automation Framework** is a unified test automation platform that consolidates UI and API testing into a single, integrated solution. The framework provides comprehensive testing coverage across the CLM (Contract Lifecycle Management) ecosystem, automating critical phases of the QA lifecycle while maintaining human oversight and control at each stage.

---

## Systems Integration Overview

The framework provides end-to-end testing capabilities across the CLM ecosystem. The diagram below illustrates the systems currently **in scope** for automation testing.

```
                          CLM ECOSYSTEM - AUTOMATION COVERAGE
================================================================================

    +-------------+                                      +----------------+
    | Salesforce  |------------------------------------>>|   Data Cloud   |
    |    CRM      |                                      +----------------+
    +------+------+
           |
           | (two-way)
           v
    +------------------------------------------------------------------+
    |                         MuleSoft                                  |
    |                   (Integration Layer)                             |
    +------------------------------------------------------------------+
            |                     |                     |
            | (two-way)           | (two-way)           | (two-way)
            v                     v                     v
    +------------------------------------------------------------------+
    |                       SOURCE SYSTEMS                              |
    |                                                                   |
    |   +--------------+      +--------------+      +--------------+    |
    |   |  Operations  |      |     RDM      |      |     CMT      |    |
    |   |   Workflow   |      | (Ref Data)   |      |  (Config)    |    |
    |   +--------------+      +--------------+      +--------------+    |
    |                                                                   |
    +------------+-----------------------------+-----------------------+
                 |                             |
                 |                             |  Fivetran
                 |                             v
                 |                                        +------------------+
                 |              +--------------------+    | Data Ingestion   |
                 |              |     Snowflake      |<<--|     Layer        |
                 |              |  (Data Product)    |    | (External Data)  |
                 |              +----------+---------+    +------------------+
                 |                         |
                 v                         v
    +------------------------------------------------------------------+
    |                      ODS/TDS (SQL Server)                         |
    |                   Operational Data Store                          |
    |   * Data Aggregation              * Business Rules                |
    |   * Data Transformation           * Cross-System Validation       |
    +----------------------------------+-------------------------------+
                                       |
                                       v
                    +----------------------------------+
                    |       Downstream Systems         |
                    |       (Blob/SharePoint)          |
                    +----------------------------------+

================================================================================
```

### Systems In Scope

| System | Type | Testing Coverage |
|--------|------|------------------|
| **Salesforce CRM** | Core Platform | UI + API Testing |
| **Data Cloud** | Data Platform | API Integration Testing |
| **MuleSoft** | Integration Layer | API Contract Testing |
| **Operations Workflow** | Business Process | UI + API Testing |
| **RDM** | Reference Data Management | API Testing |
| **CMT** | Configuration Management | API Testing |
| **ODS** | Operational Data Store (SQL Server) | Data Validation Testing (Phase 1) |
| **Blob/SP** | Storage (SharePoint/Blob) | File Upload/Download Testing |
| **Snowflake** | Data Warehouse | Data Validation Testing |

### Systems Out of Scope

| System | Type | Reason |
|--------|------|--------|
| TDS | Transaction Data Store | Future consideration |
| Tagetik | Financial Reporting | Separate validation process |
| MS Dynamics 365 GL | General Ledger Interface | Out of CLM scope |
| VIPR Local | Data Processing | Not in current roadmap |
| Launchpad | Portal | Future - Planned |
| Intrali | External Integration | Future - Planned |
| Duck Creek | Policy Admin | Future - Planned |
| Bordereaux Submission | Data Submission | Future - Planned |

---

## QA Lifecycle Automation

The framework automates **five key phases** of the QA lifecycle. Each phase is **initiated, controlled, and reviewed by QA engineers** to ensure quality and accuracy.

```
                       E2E AUTOMATION FRAMEWORK
========================================================================

  +--------------+     +--------------+     +--------------+
  |   PHASE 1    |     |   PHASE 2    |     |   PHASE 3    |
  |  Requirement | --> |  Test Case   | --> |  Test Data   |
  |   Analysis   |     |    Design    |     |    Setup     |
  +--------------+     +--------------+     +--------------+
         |                   |                    |
         v                   v                    v
  +------------------------------------------------------+
  |              QA REVIEW & APPROVAL                     |
  +------------------------------------------------------+
         |                   |                    |
         v                   v                    v
  +--------------+     +--------------+     +--------------+
  |   PHASE 4    |     |   PHASE 5    |     |   PHASE 6    |
  |    Test      | --> |   Evidence   | --> | Bug Creation |
  |  Execution   |     |  Generation  |     |  (Planned)   |
  +--------------+     +--------------+     +--------------+

========================================================================
```

---

## Phase 1: Requirement Analysis

**Objective:** Extract and analyze requirements from Jira work items to understand test scope.

| Aspect | Description |
|--------|-------------|
| **Input** | Jira Work Item ID (e.g., SF-520, CLM-1234) |
| **Process** | Connects to Jira API, extracts acceptance criteria, field definitions, and business rules |
| **Output** | Structured test requirements ready for test case design |
| **QA Control** | QA reviews extracted requirements for completeness and accuracy |

**Automation Command:**
```bash
npm run jira:generate -- --work-item SF-520
```

---

## Phase 2: Test Case Design

**Objective:** Generate comprehensive test cases from requirements in Gherkin (BDD) format.

| Aspect | Description |
|--------|-------------|
| **Input** | Analyzed requirements from Phase 1 |
| **Process** | Generates feature files with scenarios covering positive, negative, and edge cases |
| **Output** | Cucumber feature files (.feature) with tagged scenarios |
| **QA Control** | QA reviews and refines generated test cases before execution |

**Generated Test Types:**
- ✅ Data-driven scenarios (Scenario Outlines)
- ✅ End-to-end workflow tests
- ✅ Permission-based access tests
- ✅ Validation and error handling tests
- ✅ Search and filter tests
- ✅ Cross-system integration tests

**Step 1: Generate Test Cases**
```bash
# Generate UI test cases
npm run jira:generate -- --work-item SF-520 --type ui

# Generate API test cases
npm run jira:generate -- --work-item SF-520 --type api
```

**Step 2: QA Review**
- QA reviews generated feature files in `src/features/ui/` or `src/features/api/`
- Refines scenarios, adds edge cases, adjusts test data
- Approves test cases for Zephyr upload

**Step 3: Upload to Zephyr Scale**

After QA approval, test cases are uploaded to Zephyr Scale for test management and traceability.

```bash
# Upload all test cases for a work item
npm run zephyr:UploadTestCase -- --work-item SF-520

# Upload a specific test case
npm run zephyr:UploadTestCase -- --test-case SF-520-UI-001
```

**Zephyr Upload Process:**
```
┌─────────────────────────────────────────────────────────────────┐
│                    ZEPHYR SCALE SYNC                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Feature File (.feature)                                         │
│         │                                                        │
│         ▼                                                        │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  Parse Scenarios                                         │    │
│  │  • Extract tags (@SF-520-UI-001)                        │    │
│  │  • Extract scenario name                                 │    │
│  │  • Extract Gherkin steps                                 │    │
│  └─────────────────────────────────────────────────────────┘    │
│         │                                                        │
│         ▼                                                        │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  Check Existing in Zephyr                                │    │
│  │  • Search by test case ID                                │    │
│  │  • Update if exists, Create if new                       │    │
│  └─────────────────────────────────────────────────────────┘    │
│         │                                                        │
│         ▼                                                        │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  Zephyr Test Case                                        │    │
│  │  • Name: SF-520-UI-001 - Scenario Name                   │    │
│  │  • Labels: SF-520, UI, smoke, p1                         │    │
│  │  • Test Script: Gherkin steps (Step-by-Step format)      │    │
│  │  • Linked to Jira Work Item                              │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

| Upload Option | Command | Description |
|---------------|---------|-------------|
| **By Work Item** | `--work-item SF-520` | Uploads all test cases for the work item |
| **By Test Case** | `--test-case SF-520-UI-001` | Uploads a specific test case |
| **Dry Run** | `--dry-run` | Preview without uploading |

---

## Phase 3: Test Data Setup

**Objective:** Create and manage test data required for test execution across all integrated systems.

| Aspect | Description |
|--------|-------------|
| **Input** | Test scenario data requirements |
| **Process** | Creates records via API across Salesforce, RDM, and other systems |
| **Output** | Ready-to-use test data with unique identifiers |
| **QA Control** | QA defines data templates and validation rules |

**Features:**
- 🔄 Automatic test data creation before each scenario
- 🧹 Automatic cleanup after test completion
- 🔑 Unique identifiers to prevent data conflicts
- 📋 Comprehensive field population (24+ fields per Account)
- 🔗 Cross-system data synchronization

**Test Data Factory Capabilities:**
```
┌──────────────────────────────────────────────────────────────┐
│                    TEST DATA FACTORY                          │
├──────────────────────────────────────────────────────────────┤
│                                                               │
│  Salesforce        RDM              MuleSoft                  │
│  ┌─────────┐      ┌─────────┐      ┌─────────┐               │
│  │ Account │◄────▶│Reference│◄────▶│ Message │               │
│  │ Contact │      │  Data   │      │ Payload │               │
│  │Opportun.│      │         │      │         │               │
│  └─────────┘      └─────────┘      └─────────┘               │
│       │                │                │                     │
│       └────────────────┼────────────────┘                     │
│                        ▼                                      │
│              Data Consistency Validation                      │
│                                                               │
└──────────────────────────────────────────────────────────────┘
```

---

## Phase 4: Test Execution

**Objective:** Execute tests across UI and API layers with intelligent handling across all integrated systems.

| Aspect | Description |
|--------|-------------|
| **Input** | Feature files + Test data |
| **Process** | Playwright browser automation + REST API testing |
| **Output** | Pass/Fail results with detailed logs |
| **QA Control** | QA selects test scope, environment, and execution mode |

**Execution Modes:**
- 🖥️ **Headed Mode** - Visual browser for debugging
- 👻 **Headless Mode** - Fast CI/CD execution
- 🔍 **Debug Mode** - Step-by-step with Playwright Inspector

**Multi-System Test Architecture:**
```
                         TEST EXECUTION ENGINE
========================================================================

    +----------------+                    +----------------+
    |   UI Tests     |                    |   API Tests    |
    |  (Playwright)  |                    |   (REST/JWT)   |
    +-------+--------+                    +-------+--------+
            |                                     |
            +------------------+------------------+
                               |
                               v
    +------------------------------------------------------------------+
    |            Page Object Model (POM) + Field Registry               |
    +----------------------------------+-------------------------------+
                                       |
                                       v
    +------------------------------------------------------------------+
    |                      SYSTEMS UNDER TEST                           |
    +------------+------------+------------+------------+--------------+
    | Salesforce |  MuleSoft  |    RDM     |    CMT     |  Snowflake   |
    |    CRM     |   (APIs)   |   (APIs)   |   (APIs)   |    (Data)    |
    +------------+------------+------------+------------+--------------+
                               |
                               v
    +------------------------------------------------------------------+
    |                      ODS (SQL Server)                             |
    |                   Operational Data Store                          |
    |   * Data Aggregation              * Business Rules                |
    |   * Data Transformation           * Cross-System Validation       |
    +----------------------------------+-------------------------------+
                                       |
                                       v
    +------------------------------------------------------------------+
    |                   DOWNSTREAM VALIDATION                           |
    |                     Blob/SharePoint                               |
    +------------------------------------------------------------------+

========================================================================
```

**Automation Commands:**
```bash
# Run all tests for a work item
npm run test:all -- --tags @SF-520

# Run specific test case
npm run test:all -- --tags @SF-520-UI-001

# Run in specific environment
npm run test:all -- --tags @SF-520  # Prompts for environment selection
```

---

## Phase 5: Evidence Generation

**Objective:** Capture comprehensive evidence for audit, compliance, and debugging.

| Aspect | Description |
|--------|-------------|
| **Input** | Test execution results |
| **Process** | Screenshots, HTML reports, and structured JSON results |
| **Output** | Evidence stored in Confluence with Zephyr linking |
| **QA Control** | QA reviews evidence and approves test results |

**Evidence Types:**
- 📸 **Screenshots** - Captured at key verification points
- 📄 **HTML Reports** - Interactive test result summaries
- 📊 **JSON Reports** - Machine-readable results for CI/CD
- 🔗 **Zephyr Integration** - Test executions linked to test cycles

**Evidence Flow:**
```
Test Execution
      │
      ▼
┌─────────────────┐
│ Local Evidence  │
│ • Screenshots   │
│ • HTML Report   │
│ • JSON Results  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   Confluence    │
│ • Cycle Folder  │
│ • Test Pages    │
│ • Attachments   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Zephyr Scale   │
│ • Executions    │
│ • Evidence Link │
│ • Status Update │
└─────────────────┘
```

**Automation Commands:**
```bash
# Upload results to Zephyr with Confluence evidence
npm run zephyr:UploadResult -- --cycle "Sprint-93-QA" --test-case SF-520-UI-001
```

---

## Phase 6: Bug Creation (Planned)

**Objective:** Automatically create Jira bugs for failed test cases.

| Aspect | Description |
|--------|-------------|
| **Input** | Failed test execution with error details |
| **Process** | Extract failure info, screenshots, and create Jira bug |
| **Output** | Linked Jira bug with reproduction steps |
| **QA Control** | QA reviews and triages created bugs |

*This phase is planned for future implementation.*

---

## Test Tagging Strategy

The framework uses a structured tagging system for test organization and execution control.

### Tag Format

```
@{PROJECT}-{WORKITEM}-{TYPE}-{SEQUENCE}

Examples:
  @SF-520-UI-001    → Salesforce Work Item 520, UI Test, Scenario 1
  @SF-520-API-001   → Salesforce Work Item 520, API Test, Scenario 1
  @CLM-1234-UI-001  → CLM Work Item 1234, UI Test, Scenario 1
```

### Tag Categories

| Tag Type | Purpose | Examples |
|----------|---------|----------|
| **Work Item** | Links to Jira story | `@SF-520`, `@CLM-1234` |
| **Test Case ID** | Unique test identifier | `@SF-520-UI-001`, `@SF-520-API-002` |
| **Priority** | Execution priority | `@p1`, `@p2`, `@p3` |
| **Test Type** | Test category | `@smoke`, `@regression`, `@e2e` |
| **Feature** | Feature area | `@workflow`, `@validation`, `@permissions` |

### Execution by Tags

```bash
# Run by work item (all tests)
npm run test:all -- --tags @SF-520

# Run by test case ID
npm run test:all -- --tags @SF-520-UI-001

# Run by priority
npm run test:all -- --tags @p1

# Run smoke tests only
npm run test:all -- --tags @smoke

# Combine tags (AND logic)
npm run test:all -- --tags "@SF-520 and @smoke"

# Exclude tags
npm run test:all -- --tags "@SF-520 and not @wip"
```

---

## Technical Architecture

### Technology Stack

| Layer | Technology |
|-------|------------|
| **Test Runner** | Cucumber.js (BDD) |
| **Browser Automation** | Playwright |
| **API Testing** | Axios + JWT Authentication |
| **Language** | TypeScript |
| **Reporting** | HTML + JSON + Allure |
| **CI/CD Ready** | Headless execution support |

### Design Patterns

| Pattern | Purpose |
|---------|---------|
| **Page Object Model (POM)** | Encapsulates UI interactions per system |
| **Field Registry** | Centralized field locators for all systems |
| **Test Data Factory** | Manages test data lifecycle across systems |
| **Step Definitions** | Reusable Cucumber steps |
| **API Client Pattern** | Consistent API interactions per system |

### External Integration Points

```
┌───────────────────────────────────────────────────────────────────────────────┐
│                         INTEGRATION ARCHITECTURE                               │
├───────────────────────────────────────────────────────────────────────────────┤
│                                                                                │
│  ┌───────────────────────────────────────────────────────────────────────┐    │
│  │                      QA TOOLING INTEGRATIONS                          │    │
│  ├─────────────┬─────────────┬─────────────────────────────────────────┤    │
│  │    Jira     │   Zephyr    │            Confluence                    │    │
│  │  (Stories)  │   Scale     │            (Evidence)                    │    │
│  └──────┬──────┴──────┬──────┴─────────────────┬───────────────────────┘    │
│         │              │                        │                            │
│         └──────────────┼────────────────────────┘                            │
│                        │                                                      │
│                        ▼                                                      │
│         ┌──────────────────────────────────┐                                 │
│         │    E2E AUTOMATION FRAMEWORK      │                                 │
│         └──────────────────────────────────┘                                 │
│                        │                                                      │
│                        ▼                                                      │
│  ┌───────────────────────────────────────────────────────────────────────┐   │
│  │                    SYSTEMS UNDER TEST                                  │   │
│  ├───────────┬───────────┬───────────┬───────────┬───────────────────────┤   │
│  │ Salesforce│  MuleSoft │    RDM    │    CMT    │  Snowflake  │   ODS   │   │
│  │    CRM    │   (APIs)  │   (APIs)  │   (APIs)  │   (Data)    │  (SQL)  │   │
│  └───────────┴───────────┴───────────┴───────────┴─────────────┴─────────┘   │
│                                                                                │
└───────────────────────────────────────────────────────────────────────────────┘
```

---

## Framework Utilities & Tools

The framework includes a comprehensive set of utilities to support the entire QA lifecycle.

### 1. Test Data Factory

Automatically creates and manages test data via Salesforce API.

```bash
# Test data is created automatically before each scenario
# No manual data setup required
```

**Features:**
| Feature | Description |
|---------|-------------|
| **Auto-Creation** | Creates Accounts, Contacts, Opportunities before tests |
| **Full Field Population** | 24+ fields populated with realistic data |
| **Auto-Cleanup** | Removes test data after test completion |
| **Unique Identifiers** | Prevents data conflicts with timestamped names |
| **Cross-Object** | Maintains parent-child relationships |

---

### 2. Test Data Cleanup

Removes orphaned test data from failed or interrupted test runs.

```bash
# Clean up test accounts
npm run cleanup:accounts

# Clean up with custom parameters
npm run cleanup:test-data -- Account "Test Account%" 100
```

**Parameters:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Entity | Salesforce object type | Account |
| Pattern | Name pattern to match | Test Account% |
| Limit | Max records to delete | 100 |

---

### 3. On-Demand Test Data Creation

Create **persistent test data** that is NOT automatically cleaned up. Use this for manual testing, demo environments, or when you need sample records to remain in the QA org.

```bash
# Create accounts for all 16 Account Types
npm run test:feature src/features/ui/General/on-demand-test-data.feature -- --tags "@onDemand and @allTypes"

# Create accounts with all 7 Account Statuses
npm run test:feature src/features/ui/General/on-demand-test-data.feature -- --tags "@onDemand and @allStatuses"

# Create accounts for all Regions (US, UK, EU, CA, ROW)
npm run test:feature src/features/ui/General/on-demand-test-data.feature -- --tags "@onDemand and @allRegions"

# Create accounts for 15 different Countries
npm run test:feature src/features/ui/General/on-demand-test-data.feature -- --tags "@onDemand and @allCountries"

# Create everything (comprehensive data set)
npm run test:feature src/features/ui/General/on-demand-test-data.feature -- --tags "@onDemand"
```

**Available Tags:**

| Tag | Records Created | Data Diversity |
|-----|-----------------|----------------|
| `@allTypes` | 16 Accounts | Acquisition Company, Agency, Agency Branch, Distribution Partner, Group, Insurer, Insurer Branch, Legal Entity, Member, Non-Member MGA, Placing Broker, Reinsurance Broker, Reinsurer, Reinsurer Branch, Service Company, Third Party Administrator |
| `@allStatuses` | 7 Accounts | Prospect, Onboarding, Contracted, Active, Runoff, Offboarded, Invalid |
| `@allRegions` | 5 Accounts | US, UK, EU, CA, ROW |
| `@allCountries` | 15 Accounts | Germany, UK, France, Netherlands, Belgium, US, Canada, Australia, Singapore, Japan, Switzerland, Spain, Italy, Hong Kong, UAE |
| `@createLeads` | Sample Leads | Various lead sources and statuses |
| `@createContacts` | Sample Contacts | Various departments and titles |
| `@createOpportunities` | Sample Opportunities | Various stages and amounts |

**Key Features:**
- 🔒 Records are marked as **persistent** and will NOT be deleted by cleanup hooks
- 🌍 Automatically populates region-specific data (currency, phone format, address)
- 📝 Uses unique timestamps to avoid naming conflicts
- ✅ API-based creation for speed and reliability

---

### 4. Step Definition Validator

Validates that all Gherkin steps have matching step definitions.

```bash
# Validate all feature files
npm run validate:steps:all

# Validate specific feature file
npm run validate:steps -- --feature src/features/ui/SF/SF-520.feature
```

**Output:**
- ✅ Lists matched steps
- ❌ Reports missing step definitions
- 📝 Suggests step definition templates

---

### 5. Interactive Test Runner

Run tests with Playwright Inspector for debugging and locator selection.

```bash
# Run interactive test (opens Playwright Inspector)
npm run test:interactive

# Run specific feature interactively
npm run test:interactive:login
```

**Features:**
- 🔍 Visual debugging with step-through execution
- 🎯 Pick locators directly from the browser
- ⏸️ Pause and resume test execution
- 📸 Inspect DOM at any point

---

### 6. Playwright Recorder (Codegen)

Record interactions to generate selectors and test code.

```bash
# Record account creation flow
npm run record:account

# Record account field interactions
npm run record:account:fields
```

**Use Cases:**
- Discover correct selectors for new pages
- Generate code snippets for complex interactions
- Identify dynamic element patterns

---

### 7. Field Registry

Centralized repository for all Salesforce field locators.

```typescript
// Usage in step definitions
const registry = new FieldRegistry(page);
await registry.setValue('Account Status', 'Contracted');
const value = await registry.getValue('Account Status');
```

**Supported Field Types:**
| Type | Examples |
|------|----------|
| `text` | Account Name, Description |
| `combobox` | Account Status, Type, Industry |
| `dual-listbox` | Country (multi-select) |
| `lookup` | Parent Account, Owner |
| `checkbox` | Active, Do Not Call |
| `date` / `datetime` | Contract Start Date |
| `currency` / `number` | Annual Revenue, Employees |
| `phone` / `email` / `url` | Contact fields |

---

### 8. Report Generation

Multiple report formats for different audiences.

```bash
# Generate full HTML report
npm run report:full

# Generate report by work item
npm run report:full:work-item

# Generate Allure report
npm run report:allure
npm run report:allure:open
```

**Report Types:**
| Report | Format | Audience |
|--------|--------|----------|
| **HTML Report** | Interactive HTML | QA Team, Stakeholders |
| **JSON Report** | Machine-readable | CI/CD Integration |
| **Allure Report** | Rich visualization | Detailed Analysis |
| **Cucumber Report** | Standard format | BDD Traceability |

---

### 9. Jira Integration

Generate test cases from Jira work items.

```bash
# Generate UI and API tests from Jira story
npm run jira:generate -- --work-item SF-520

# Generate specific type
npm run jira:generate -- --work-item SF-520 --type ui
npm run jira:generate -- --work-item SF-520 --type api
```

**Process:**
1. Fetches work item details from Jira
2. Analyzes description, acceptance criteria, comments
3. Extracts field values and validation rules
4. Generates comprehensive Gherkin scenarios

---

### 10. Zephyr Scale Integration

Sync test cases and upload execution results.

```bash
# Upload test cases to Zephyr
npm run zephyr:UploadTestCase -- --work-item SF-520
npm run zephyr:UploadTestCase -- --test-case SF-520-UI-001

# Upload execution results
npm run zephyr:UploadResult -- --cycle "Sprint-93-QA" --test-case SF-520-UI-001
```

**Features:**
| Feature | Description |
|---------|-------------|
| **Test Case Sync** | Creates/updates test cases in Zephyr |
| **Test Script Upload** | Uploads Gherkin steps to Test Script tab |
| **Execution Results** | Maps Pass/Fail/Skipped to Zephyr statuses |
| **Test Cycle Management** | Creates or uses existing test cycles |

---

### 11. Confluence Evidence Storage

Upload test evidence to Confluence for audit trails. (Due to space limit in Zephyr Scale)

```bash
# Evidence is uploaded automatically when running zephyr:UploadResult
# Creates folder structure: Test Cycle → Test Case → Attachments
```

**Structure:**
```
📁 Test Evidence (Parent Folder)
└── 📁 Sprint-93-QA (Test Cycle Folder)
    ├── 📄 SF-520-UI-001 - Set Status to valid values
    │   ├── 📸 screenshot-1.png
    │   ├── 📸 screenshot-2.png
    │   └── 📊 test-report.html
    └── 📄 SF-520-UI-002 - Complete workflow
        └── 📸 evidence.png
```

---

### Utility Command Reference

| Command | Description |
|---------|-------------|
| `npm run test:all` | Run all tests with environment selection |
| `npm run test:ui` | Run UI tests only |
| `npm run test:api` | Run API tests only |
| `npm run test:interactive` | Run with Playwright Inspector |
| `npm run jira:generate` | Generate tests from Jira |
| `npm run zephyr:UploadTestCase` | Upload test cases to Zephyr |
| `npm run zephyr:UploadResult` | Upload results to Zephyr |
| `npm run validate:steps` | Validate step definitions |
| `npm run cleanup:accounts` | Clean up test data |
| `npm run report:full` | Generate full HTML report |
| `npm run report:allure` | Generate Allure report |
| `npm run record:account` | Record with Playwright Codegen |

---

## Environment Support

| Environment | Purpose | Configuration | Systems |
|-------------|---------|---------------|---------|
| **DEV** | Development testing | `.env.dev` | Salesforce DEV, MuleSoft DEV |
| **QA** | QA validation | `.env.qa` | Full QA ecosystem |
| **UAT** | User acceptance testing | `.env.uat` | Full UAT ecosystem |
| **PROD** | Production verification | `.env.prod` | Read-only validation |

---

## Key Benefits

| Benefit | Impact |
|---------|--------|
| **Unified Platform** | Single framework for UI + API testing across all CLM systems |
| **Multi-System Coverage** | Tests span Salesforce, MuleSoft, RDM, CMT, and downstream systems |
| **Faster Execution** | Parallel test execution capability |
| **Reduced Maintenance** | Centralized locators and reusable steps |
| **Full Traceability** | Jira → Test Case → Execution → Evidence |
| **QA Control** | Human oversight at every phase |
| **Audit Ready** | Comprehensive evidence in Confluence |
| **Data Integrity** | Cross-system data validation |

---

## Getting Started

### Prerequisites
- Node.js 18+
- Access to Salesforce, MuleSoft, and other system environments
- Jira/Zephyr API tokens
- Confluence API tokens

### Quick Start
```bash
# Install dependencies
npm install

# Run tests for a specific work item
npm run test:all -- --tags @SF-520

# Run tests by priority
npm run test:all -- --tags @p1

# Upload results to Zephyr
npm run zephyr:UploadResult -- --cycle "Sprint-93-QA"
```

---

## Roadmap

| Phase | Feature | Status |
|-------|---------|--------|
| ✅ | Salesforce CRM UI Testing | Complete |
| ✅ | Salesforce CRM API Testing | Complete |
| ✅ | MuleSoft Integration Testing | Complete |
| ✅ | Zephyr Scale Integration | Complete |
| ✅ | Confluence Evidence Storage | Complete |
| 🔄 | RDM/CMT API Testing | In Progress |
| 📋 | ODS Data Validation | Planned (Phase 1) |
| 📋 | Automatic Bug Creation | Planned |

### Out of Scope

| System | Reason |
|--------|--------|
| Tagetik | Financial system - separate validation process |
| MS Dynamics 365 GL | GL interface - out of CLM scope |
| TDS | Transaction Data Store - future consideration |
| VIPR Local | Data processing - not in current roadmap |

---

*Documentation maintained by QA Automation Team*  
*Last Updated: December 2024*
