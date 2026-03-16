# E2E Automation Framework

Modern, unified E2E automation framework with Playwright, Cucumber, and TypeScript for comprehensive testing across Salesforce, Dynamics 365, SQL Server, and the CLM ecosystem.

## 🎯 Overview

The **E2E Automation Framework** is a unified test automation platform that consolidates UI and API testing into a single, integrated solution. The framework provides comprehensive testing coverage across the CLM (Contract Lifecycle Management) ecosystem, automating critical phases of the QA lifecycle while maintaining human oversight and control at each stage.

### Key Features

- **🔄 Unified Testing Platform** - Single framework for UI + API testing across all CLM systems
- **🌐 Multi-System Coverage** - Tests span Salesforce, MuleSoft, RDM, CMT, SQL Server, and downstream systems
- **🤖 AI-Powered Test Generation** - Automatically generates BDD test cases from Jira work items
- **📊 Full Traceability** - Jira → Test Case → Execution → Evidence with Zephyr Scale integration
- **⚡ Scalable Architecture** - Handles projects with 1000+ test cases efficiently
- **🔗 Seamless Integration** - Jira, Zephyr Scale, Confluence, and Azure DevOps integration
- **📝 BDD/Gherkin** - Human-readable test scenarios with Cucumber
- **🎭 Page Object Model** - Maintainable and reusable test code
- **🔍 Interactive Debugging** - Playwright Inspector for step-by-step debugging
- **📈 Comprehensive Reporting** - HTML, JSON, Allure, and Cucumber reports

## 🏗️ Systems Supported

| System | Type | Testing Capability |
|--------|------|-------------------|
| **Salesforce CRM** | Core Platform | UI + API Testing |
| **Data Cloud** | Data Platform | API Integration Testing |
| **MuleSoft** | Integration Layer | API Contract Testing |
| **Operations Workflow** | Business Process | UI + API Testing |
| **RDM** | Reference Data Management | API Testing |
| **CMT** | Configuration Management | API Testing |
| **ODS** | Operational Data Store (SQL Server) | Data Validation Testing |
| **Dynamics 365** | CRM Platform | API Testing |
| **Blob/SharePoint** | Storage | File Upload/Download Testing |

## 🔄 QA Lifecycle Automation

The framework automates **five key phases** of the QA lifecycle, each controlled and reviewed by QA engineers:

1. **📋 Test Case Generation** - AI-powered generation from Jira work items
2. **✏️ Test Case Review** - QA reviews and refines generated test cases
3. **📤 Test Case Upload** - Automated upload to Zephyr Scale
4. **🔗 Test Case Linking** - Automatic linking to Jira work items
5. **▶️ Test Execution** - Run tests with comprehensive reporting and evidence storage

## 🛠️ Key Utilities

### Jira Integration

- **`npm run jira:generate`** - Generate BDD test cases from Jira work items
- **`npm run jira:find-missing`** - Find work items ready for QA that aren't in the tracking file

### Zephyr Scale Integration

- **`npm run zephyr:UploadTestCase`** - Upload test cases to Zephyr Scale
- **`npm run zephyr:UploadAndLink`** - Upload and link test cases in one workflow
- **`npm run zephyr:LinkToJira`** - Link existing test cases to Jira work items
- **`npm run zephyr:UploadResult`** - Upload test execution results to Zephyr

### Diagnostic Tools

- **`npm run diagnose:duplicates`** - Identify duplicate test cases in Zephyr
- **`npm run zephyr:RemoveDuplicates`** - Remove duplicate test cases

### Test Execution

- **`npm run test:all`** - Run all tests with environment selection
- **`npm run test:ui`** - Run UI tests only
- **`npm run test:api`** - Run API tests only
- **`npm run test:interactive`** - Run with Playwright Inspector for debugging

See [Jira Sync Utilities Documentation](https://accelins.atlassian.net/wiki/spaces/TM/pages/2798321834/Jira+Sync+Utilities) for complete utility reference.

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- Access to Salesforce, MuleSoft, and other system environments
- Jira/Zephyr API tokens
- Confluence API tokens (optional)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd E2EAutomation

# Install dependencies
npm install

# Configure environment
cp src/config/env/env.sample src/config/env/.env.qa
# Edit .env.qa with your credentials (or use Azure Key Vault - see docs/setup/TEAM_SECRETS_AND_ONBOARDING.md)
```

### Running Tests

```bash
# Run all tests
npm run test:all

# Run by system
npm run test:salesforce
npm run test:dynamics
npm run test:sqlserver

# Run by type
npm run test:ui
npm run test:api

# Run with tags
npm run test:tag:smoke
npm run test:tag:regression

# Interactive debugging
npm run test:interactive
```

### Complete Workflow Example

```bash
# 1. Generate test cases from Jira
npm run jira:generate -- SF-570

# 2. Review and refine generated feature files
# (Edit files in src/features/ui/SF/ and src/features/api/SF/)

# 3. Upload and link test cases to Zephyr
npm run zephyr:UploadAndLink -- --work-item SF-570

# 4. Run tests
npm run test:all -- --tags @SF-570

# 5. Upload results to Zephyr
npm run zephyr:UploadResult -- --cycle "Sprint-93-QA" --test-case SF-570-UI-001
```

## 📁 Repository Structure

```
E2EAutomation/
├── src/
│   ├── features/              # Test feature files (BDD/Gherkin)
│   │   ├── ui/SF/             # Salesforce UI tests
│   │   ├── api/SF/            # Salesforce API tests
│   │   ├── dynamics/          # Dynamics 365 tests
│   │   └── sqlserver/         # SQL Server tests
│   ├── step-definitions/     # Cucumber step definitions
│   ├── api-clients/          # API client libraries
│   │   ├── salesforce/       # Salesforce API client
│   │   ├── dynamics/         # Dynamics API client
│   │   └── sqlserver/        # SQL Server client
│   ├── page-objects/         # Page Object Model classes
│   │   └── salesforce/       # Salesforce page objects
│   ├── integrations/         # External integrations
│   │   ├── jira/             # Jira integration (test generation)
│   │   ├── zephyr/           # Zephyr Scale integration
│   │   └── confluence/       # Confluence integration
│   ├── sqlserver/            # SQL Server module
│   └── config/               # Configuration files
│       └── env/              # Environment-specific configs
├── data/                     # Data files
│   ├── excel/                # Excel files
│   └── test-data/            # Test data files
├── docs/                     # Documentation
│   ├── guides/               # User guides
│   ├── setup/                # Setup guides
│   ├── framework/            # Framework documentation
│   └── features/             # Feature documentation
├── scripts/                  # Utility scripts
│   ├── sqlserver/           # SQL Server utilities
│   └── utilities/           # General utilities
├── inputs/                   # Input files
│   └── jira-work-items.txt  # Work items tracking file
└── outputs/                  # Test outputs and reports
```

## ⚙️ Configuration

### Environment Configuration

Environment-specific configurations are stored in `src/config/env/`:

- `.env.dev` - Development environment
- `.env.qa` - QA environment
- `.env.uat` - UAT environment
- `.env.prod` - Production environment (read-only)

### Key Configuration Files

- **Test Data Config**: `src/config/testData.config.ts`
- **Playwright Config**: `src/config/playwright.config.ts`
- **Database Config**: `src/sqlserver/config/databases.json`

## 📚 Documentation

### Getting Started

- **Quick Start**: [docs/guides/QUICK_START.md](docs/guides/QUICK_START.md)
- **Getting Started Guide**: [docs/guides/GETTING_STARTED.md](docs/guides/GETTING_STARTED.md)
- **Setup Guides**: [docs/setup/](docs/setup/)

### Framework Documentation

- **Framework Summary**: [docs/framework/FRAMEWORK_SUMMARY.md](docs/framework/FRAMEWORK_SUMMARY.md)
- **Complete Workflow Guide**: [Confluence Documentation](https://accelins.atlassian.net/wiki/spaces/TM/pages/2692710418/QA+Automation+Framework+-+Complete+Workflow+Guide)
- **Jira Sync Utilities**: [Confluence Documentation](https://accelins.atlassian.net/wiki/spaces/TM/pages/2798321834/Jira+Sync+Utilities)

### Feature Documentation

- **Feature Guides**: [docs/features/](docs/features/)
- **Migration Guides**: [docs/migration/](docs/migration/)

## 🎯 Key Benefits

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
| **Scalable** | Handles projects with 1000+ test cases efficiently |

## 🔧 Technology Stack

- **Test Framework**: Playwright + Cucumber.js
- **Language**: TypeScript
- **BDD**: Gherkin/Cucumber
- **API Testing**: Axios, REST APIs
- **Database**: SQL Server client
- **Integrations**: Jira, Zephyr Scale, Confluence, Azure DevOps
- **Reporting**: HTML, JSON, Allure, Cucumber reports

## 🤝 Contributing

When contributing to this framework:

1. Follow the coding standards and structure guidelines
2. Keep all logic reusable across multiple applications
3. Never hard-code secrets, tokens, or passwords
4. Always load secrets from environment variables
5. Use configuration files for environment-specific values
6. Write clean, modular, maintainable code
7. Update documentation when adding new features

## 📝 License

[Add your license information here]

## 📞 Support

For issues, questions, or contributions, please refer to the documentation or contact the framework maintainers.

---

**Last Updated**: December 2024  
**Version**: 1.0.0

## Dashboard

[Jira QA Progress Dashboard](https://adukare.github.io/github_akhi/jira-dashboard-11401.html) — publicly viewable QA progress (by project, status, assignee). Refresh with `npm run jira:dashboard:publish`, then commit and push `docs/`.
