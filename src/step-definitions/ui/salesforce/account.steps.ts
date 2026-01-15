/**
 * Account Step Definitions
 * Generic account-related steps for UI tests
 * 
 * Uses Page Object Model pattern
 */

import { Given, When, Then } from '@cucumber/cucumber';
import { AutomationWorld } from '../../../hooks/world';
import { AccountPage } from '../../../page-objects/salesforce/AccountPage';
import { logger } from '../../../utils/logger';

/**
 * Helper to get AccountPage instance
 */
function getAccountPage(world: AutomationWorld): AccountPage {
  if (!world.page || world.page.isClosed()) {
    throw new Error('Page not initialized. Ensure browser is initialized in Before hook.');
  }
  return new AccountPage(world.page);
}

Given('I am on the Accounts page', async function (this: AutomationWorld) {
  const accountPage = getAccountPage(this);
  await accountPage.navigateToListView();
});

When('I create a new account with name {string}', async function (this: AutomationWorld, accountName: string) {
  const accountPage = getAccountPage(this);
  await accountPage.createAccount({ name: accountName });
  this.testContext.accountName = accountName;
});

When('I click the New button', async function (this: AutomationWorld) {
  const accountPage = getAccountPage(this);
  await accountPage.clickNew();
});

When('I enter account name {string}', async function (this: AutomationWorld, accountName: string) {
  const accountPage = getAccountPage(this);
  await accountPage.setTextField('Account Name', accountName);
  this.testContext.accountName = accountName;
});

// Removed: 'I enter account name ""' - covered by 'I enter account name {string}'

When('I click the Save button', async function (this: AutomationWorld) {
  const accountPage = getAccountPage(this);
  await accountPage.save();
});

// Move to common/ui-common.steps.ts for reuse - renamed to avoid conflict with API version
Then('the account should be created successfully via UI', async function (this: AutomationWorld) {
  const accountPage = getAccountPage(this);
  const isSuccess = await accountPage.isSuccessMessageVisible();

  if (!isSuccess) {
    // Check if we're on the account detail page (alternative success indicator)
    const accountName = await accountPage.getAccountName();
    if (!accountName || accountName.length === 0) {
      throw new Error('Account creation was not successful');
    }
  }
  logger.info('✅ Account created successfully');
});

Then('I should see the account name {string}', async function (this: AutomationWorld, expectedName: string) {
  const accountPage = getAccountPage(this);
  const actualName = await accountPage.getAccountName();

  if (!actualName.includes(expectedName)) {
    throw new Error(`Expected account name "${expectedName}" but got "${actualName}"`);
  }
  logger.info(`✅ Account name "${expectedName}" is displayed`);
});

Then('I should see an error message', async function (this: AutomationWorld) {
  const accountPage = getAccountPage(this);
  const hasError = await accountPage.hasValidationError();
  
  if (!hasError) {
    throw new Error('Error message not displayed');
  }
  logger.info('✅ Error message displayed');
});
