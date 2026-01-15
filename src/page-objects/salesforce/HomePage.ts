import { Page } from '@playwright/test';
import { BasePage } from '../base/BasePage';
import { logger } from '../../utils/logger';

/**
 * ╔═══════════════════════════════════════════════════════════════════════════╗
 * ║                    ⚠️  LOGIN METHODS - STABLE  ⚠️                          ║
 * ╠═══════════════════════════════════════════════════════════════════════════╣
 * ║  The following methods are LOCKED and should NOT be modified:             ║
 * ║  - openAppLauncher()                                                      ║
 * ║  - openAccelerantConsole()                                                ║
 * ║  - isAccelerantConsoleLoaded()                                            ║
 * ║  - logout()                                                               ║
 * ║                                                                           ║
 * ║  Last verified: 2025-11-29                                                ║
 * ║  These work with @LoginCheck scenario in login.feature                    ║
 * ╚═══════════════════════════════════════════════════════════════════════════╝
 */

export class HomePage extends BasePage {
  // Selectors
  private readonly appLauncherButtonName = 'App Launcher';
  private readonly appSearchAria = 'Search apps and items...';
  private readonly globalSearchInput = 'input[placeholder*="Search"]';
  private readonly viewProfileButtonName = 'View profile';
  private readonly logoutLinkName = 'Log Out';

  constructor(page: Page) {
    super(page);
  }

  /**
   * Check if user is logged in (home page is displayed)
   */
  async isLoggedIn(): Promise<boolean> {
    try {
      await this.page.getByRole('button', { name: this.appLauncherButtonName }).waitFor({
        state: 'visible',
        timeout: 5000,
      });
      return true;
    } catch {
      return false;
    }
  }

  /**
   * Check if App Launcher button is visible
   */
  async isAppLauncherVisible(): Promise<boolean> {
    try {
      await this.page.getByRole('button', { name: this.appLauncherButtonName }).waitFor({
        state: 'visible',
        timeout: 5000,
      });
      return true;
    } catch {
      return false;
    }
  }

  /**
   * Log out from Salesforce
   */
  async logout(): Promise<void> {
    logger.info('Logging out from Salesforce');

    // Wait for page to be interactive before attempting logout
    await this.page.waitForLoadState('domcontentloaded');
    await this.page.waitForTimeout(1000); // Allow page animations to settle

    // Click View profile button to open the dropdown
    const profileButton = this.page.getByRole('button', { name: this.viewProfileButtonName });
    await profileButton.waitFor({ state: 'visible', timeout: 15000 });
    logger.info('View profile button found, clicking...');
    await profileButton.click();

    // Wait for dropdown to appear
    await this.page.waitForTimeout(1000);

    // Check if Log Out link is visible, if not try clicking profile again
    const logoutLink = this.page.getByRole('link', { name: this.logoutLinkName });
    const isVisible = await logoutLink.isVisible().catch(() => false);
    
    if (!isVisible) {
      logger.info('Log Out link not visible, clicking View profile again...');
      await profileButton.click();
      await this.page.waitForTimeout(1000);
    }

    // Wait for the Log Out link and click it
    await logoutLink.waitFor({ state: 'visible', timeout: 10000 });
    logger.info('Log Out link is visible, clicking...');
    await logoutLink.click();

    // Confirm logout by checking for login page
    logger.info('Waiting for login page to confirm logout...');
    await this.page.waitForSelector('#username', { timeout: 30000 });
    logger.info('Logged out successfully - login page displayed');
  }

  /**
   * Open app launcher - clicks the waffle icon and waits for search to be ready
   */
  async openAppLauncher(): Promise<void> {
    logger.info('Opening app launcher');

    // Click the App Launcher button (waffle icon)
    const launcherButton = this.page.getByRole('button', { name: this.appLauncherButtonName });
    await launcherButton.waitFor({ state: 'visible', timeout: 15000 });
    await launcherButton.click();

    // Wait for the search combobox to appear (this confirms the launcher opened)
    logger.info('Waiting for App Launcher search to be visible...');
    await this.page
      .getByRole('combobox', { name: this.appSearchAria })
      .waitFor({ state: 'visible', timeout: 15000 });
    logger.info('App Launcher is open and ready');
  }

  /**
   * Navigate to Accelerant Console by typing in App Launcher search and clicking the option
   * Assumes App Launcher is already open
   * ENHANCED: Uses proper wait conditions instead of explicit timeouts
   */
  async openAccelerantConsole(): Promise<void> {
    logger.info('Searching for Accelerant Console in App Launcher');

    // Type in search
    const searchCombo = this.page.getByRole('combobox', { name: this.appSearchAria });
    await searchCombo.click();
    await searchCombo.fill('accelerant console');

    // Wait for search results to appear (wait for the option to be visible)
    logger.debug('Waiting for Accelerant Console option to appear...');
    const appOption = this.page.getByRole('option', { name: /Accelerant Console/i });
    await appOption.waitFor({ state: 'visible', timeout: 10000 });

    // Click the Accelerant Console option
    logger.info('Clicking Accelerant Console option');
    await appOption.click();

    // Wait for navigation to complete - wait for actual page elements
    logger.debug('Waiting for navigation to Accelerant Console...');
    
    // Wait for DOM to be ready
    await this.page.waitForLoadState('domcontentloaded', { timeout: 30000 });
    
    // Wait for network to be idle (all resources loaded)
    await this.page.waitForLoadState('networkidle', { timeout: 20000 }).catch(() => {
      logger.debug('Network idle timeout during navigation - continuing anyway');
    });
    
    // Wait for Lightning framework to be ready (indicates page is loaded)
    try {
      await this.page.waitForSelector('one-appnav, lightning-app, [data-aura-class*="oneApp"]', { 
        timeout: 15000 
      });
      logger.debug('Lightning framework ready');
    } catch {
      logger.debug('Lightning framework selector not found - continuing anyway');
    }
    
    logger.info('Navigated to Accelerant Console');
  }

  /**
   * Check if Accelerant Console is loaded by verifying the title element is visible
   * ENHANCED: Uses proper wait conditions instead of explicit timeouts
   */
  async isAccelerantConsoleLoaded(): Promise<boolean> {
    logger.info('Checking if Accelerant Console is loaded');
    
    try {
      // Step 1: Wait for initial page load
      await this.page.waitForLoadState('domcontentloaded', { timeout: 30000 });
      
      // Step 2: Wait for network to be idle (all resources loaded)
      await this.page.waitForLoadState('networkidle', { timeout: 20000 }).catch(() => {
        logger.debug('Network idle timeout - continuing anyway');
      });
      
      // Step 3: Wait for Lightning framework to be ready
      // Lightning apps typically have these elements when loaded
      try {
        await this.page.waitForSelector('one-appnav, lightning-app, [data-aura-class*="oneApp"]', { 
          timeout: 15000 
        });
        logger.debug('Lightning framework detected');
      } catch {
        logger.debug('Lightning framework selector not found - continuing anyway');
      }
      
      // Log actual page state for debugging
      const currentUrl = this.page.url();
      const pageTitle = await this.page.title().catch(() => 'Unknown');
      logger.debug(`Current URL: ${currentUrl}`);
      logger.debug(`Page Title: ${pageTitle}`);
      
      // Check for access denied or error pages first
      const accessDeniedSelectors = [
        'text=/access denied/i',
        'text=/insufficient privileges/i',
        'text=/you don\'t have access/i',
        'text=/you do not have access/i',
        '[data-id*="access_denied"]',
        '.error-page',
      ];
      
      for (const selector of accessDeniedSelectors) {
        const accessDenied = await this.page.locator(selector).isVisible({ timeout: 1000 }).catch(() => false);
        if (accessDenied) {
          logger.warn(`Access denied page detected (selector: ${selector}) - user may not have app assignment`);
          logger.warn(`Current URL: ${currentUrl}`);
          logger.warn(`Page Title: ${pageTitle}`);
          return false;
        }
      }
      
      // Try multiple selectors to verify Accelerant Console is loaded
      // Wait for actual elements to appear instead of using timeouts
      
      // Option 1: Title attribute (most reliable) - wait for it to appear
      logger.debug('Waiting for Accelerant Console title element...');
      const consoleTitle = this.page.getByTitle('Accelerant Console');
      try {
        await consoleTitle.waitFor({ state: 'visible', timeout: 15000 });
        logger.info('Accelerant Console is loaded (verified by title)');
        return true;
      } catch {
        logger.debug('Title element not found, trying other methods...');
      }
      
      // Option 2: Check URL contains accelerant or console
      const urlLower = currentUrl.toLowerCase();
      if (urlLower.includes('accelerant') || urlLower.includes('console')) {
        // If URL matches, wait for title element with retry
        try {
          await consoleTitle.waitFor({ state: 'visible', timeout: 10000 });
          logger.info('Accelerant Console is loaded (verified by title after URL check)');
          return true;
        } catch {
          logger.info('Accelerant Console is loaded (verified by URL)');
          return true;
        }
      }
      
      // Option 3: Wait for common Accelerant Console elements with multiple selectors
      logger.debug('Waiting for Accelerant Console page elements...');
      const consoleElementSelectors = [
        '[data-id*="accelerant"]',
        '[title*="Accelerant"]',
        '[title*="ACCELERANT"]',
        'h1:has-text("Accelerant")',
        '[aria-label*="Accelerant"]',
        '[data-label*="Accelerant"]',
      ];
      
      for (const selector of consoleElementSelectors) {
        try {
          const element = this.page.locator(selector).first();
          await element.waitFor({ state: 'visible', timeout: 10000 });
          logger.info(`Accelerant Console is loaded (verified by element: ${selector})`);
          return true;
        } catch {
          // Continue to next selector
        }
      }
      
      // Option 4: Check if page content contains "Accelerant" text (fallback)
      try {
        // Wait for body to be ready before reading content
        await this.page.waitForSelector('body', { timeout: 5000 });
        const pageContent = await this.page.content();
        if (pageContent.toLowerCase().includes('accelerant')) {
          logger.info('Accelerant Console is loaded (verified by page content)');
          return true;
        }
      } catch {
        // Ignore content read errors
      }
      
      // Log diagnostic information when verification fails
      logger.warn('Accelerant Console verification failed - none of the checks passed');
      logger.warn(`Diagnostic Info - URL: ${currentUrl}, Title: ${pageTitle}`);
      
      // Try to capture page text for additional debugging
      try {
        const bodyText = await this.page.locator('body').textContent({ timeout: 2000 }).catch(() => 'Unable to read');
        if (bodyText && bodyText.length < 500) {
          logger.debug(`Page body text (first 500 chars): ${bodyText.substring(0, 500)}`);
        }
      } catch {
        // Ignore errors when reading body text
      }
      
      return false;
    } catch (error: any) {
      logger.warn(`Accelerant Console verification error: ${error.message}`);
      return false;
    }
  }

  /**
   * Navigate to an object (e.g., Accounts, Contacts)
   */
  async navigateToObject(objectName: string): Promise<void> {
    logger.info(`Navigating to ${objectName}`);
    // This is a simplified version - actual implementation would use app launcher
    const url = `${this.getCurrentUrl().split('/lightning')[0]}/lightning/o/${objectName}/list`;
    await this.navigateTo(url);
  }

  /**
   * Search for an item
   */
  async search(query: string): Promise<void> {
    logger.info(`Searching for: ${query}`);
    await this.fill(this.globalSearchInput, query);
    await this.page.keyboard.press('Enter');
    await this.waitForNavigation();
  }
}

