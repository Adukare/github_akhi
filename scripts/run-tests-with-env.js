#!/usr/bin/env node

/**
 * Run tests with environment selection
 * Prompts for environment, loads config, then runs tests
 */

const { spawn } = require('child_process');
const { promptEnvironment } = require('./select-environment');
const path = require('path');
const fs = require('fs');

async function runTests() {
  try {
    // Check if ENV is already set (e.g., from command line)
    let env = process.env.ENV;
    
    // If not set, prompt for environment
    if (!env) {
      env = await promptEnvironment();
    } else {
      env = env.toLowerCase();
      console.log(`[OK] Using environment from ENV variable: ${env.toUpperCase()}\n`);
    }
    
    // Set environment variable
    process.env.ENV = env;
    
    // Load environment-specific .env file
    const envFile = path.join(__dirname, '../src/config/env', `.env.${env}`);
    if (fs.existsSync(envFile)) {
      console.log(`[LOAD] Loading environment variables from: src/config/env/.env.${env}`);
      // Load dotenv
      require('dotenv').config({ path: envFile, override: true });
    } else {
      console.log(`[WARN] Environment file not found: ${envFile}`);
      console.log(`   Using default .env file if available\n`);
    }
    
    // Get test command from arguments
    let testCommand = process.argv.slice(2);
    
    // Build cucumber command
    const cucumberArgs = ['cucumber-js'];
    
    // Remove duplicate --tags arguments and collect all tag values
    const tagValues = [];
    const featurePaths = [];
    const otherArgs = [];
    let hasTagsFlag = false;
    
    // First pass: collect all tag values and feature paths
    for (let i = 0; i < testCommand.length; i++) {
      const arg = testCommand[i];
      
      // Handle --tags flag
      if (arg === '--tags' || arg === '--tag') {
        hasTagsFlag = true;
        // If next argument exists and is a tag value (starts with @), collect it
        if (i + 1 < testCommand.length) {
          const nextArg = testCommand[i + 1];
          // Check if next argument is a tag (starts with @) or is quoted tag
          if (nextArg && (nextArg.startsWith('@') || (nextArg.startsWith("'@") && nextArg.endsWith("'")) || (nextArg.startsWith('"@') && nextArg.endsWith('"')))) {
            // Remove quotes if present
            const tagValue = nextArg.replace(/^['"]|['"]$/g, '');
            tagValues.push(tagValue);
            i++; // Skip the tag value since we collected it
          }
        }
        // Skip --tags flags (don't add to otherArgs)
        continue;
      } 
      // Collect standalone tag values (arguments starting with @)
      else if (arg.startsWith('@')) {
        // Remove quotes if present
        const tagValue = arg.replace(/^['"]|['"]$/g, '');
        tagValues.push(tagValue);
        hasTagsFlag = true;
      }
      // Collect feature file paths
      else if (arg.endsWith('.feature')) {
        featurePaths.push(arg);
      }
      // Collect other arguments (like --config) to preserve them
      else if (arg !== '--config') {
        // Skip arguments that are just tag values in quotes
        if (!arg.match(/^['"]@.*['"]$/)) {
          otherArgs.push(arg);
        }
      }
    }
    
    // Check if specific feature file paths are provided (not directories)
    const hasSpecificFeatureFiles = featurePaths.length > 0 && featurePaths.some(path => path.endsWith('.feature'));
    
    // If no arguments, run all tests
    if (testCommand.length === 0) {
      // Run all features
      cucumberArgs.push('src/features');
    } else {
      // Add feature file paths first
      if (featurePaths.length > 0) {
        cucumberArgs.push(...featurePaths);
      } else if (!hasTagsFlag && tagValues.length === 0) {
        // No tags and no feature paths - run all features
        cucumberArgs.push('src/features');
      }
      
      // Add tags if we have any
      if (tagValues.length > 0) {
        // Combine multiple tags with 'or'
        const combinedTags = tagValues.join(' or ');
        cucumberArgs.push('--tags', combinedTags);
      } else if (hasTagsFlag) {
        // --tags was specified but no tag values - this is an error case
        console.warn('[WARN] --tags specified but no tag values provided');
      }
      
      // Add other arguments (like --config) after tags
      if (otherArgs.length > 0) {
        cucumberArgs.push(...otherArgs);
      }
    }
    
    // Use different config file based on whether specific feature files are provided
    // When specific .feature files are provided, use config without paths to avoid overriding
    // When no specific files (or directories), use full config with paths
    if (hasSpecificFeatureFiles) {
      // Specific feature file(s) provided - use config without paths
      cucumberArgs.push('--config', 'cucumber.config.no-paths.js');
    } else {
      // No specific files or directories - use full config with paths
      cucumberArgs.push('--config', 'cucumber.config.js');
    }
    
    console.log(`[RUN] Running tests with environment: ${env.toUpperCase()}`);
    console.log(`[CMD] Command: npx ${cucumberArgs.join(' ')}\n`);
    
    // Run cucumber
    // On Windows, use shell: true with properly escaped command to resolve npx.cmd/npx.ps1
    // Escape arguments properly to avoid security warnings
    const isWindows = process.platform === 'win32';
    
    let cucumber;
    if (isWindows) {
      // On Windows, construct command string and use shell: true
      // Properly escape each argument
      const escapedArgs = cucumberArgs.map(arg => {
        // If argument contains spaces or special chars, wrap in quotes and escape internal quotes
        if (arg.includes(' ') || arg.includes('"') || arg.includes("'")) {
          return `"${arg.replace(/"/g, '\\"')}"`;
      }
      return arg;
      }).join(' ');
    
      const command = `npx ${escapedArgs}`;
      cucumber = spawn(command, [], {
      stdio: 'inherit',
      shell: true,
      env: {
        ...process.env,
        ENV: env,
      },
      });
    } else {
      // On Unix-like systems, use npx directly
      cucumber = spawn('npx', cucumberArgs, {
        stdio: 'inherit',
        shell: false,
        env: {
          ...process.env,
          ENV: env,
        },
      });
    }
    
    cucumber.on('error', (error) => {
      console.error(`[ERROR] Failed to start test process: ${error.message}`);
      if (error.code === 'ENOENT') {
        console.error(`[ERROR] npx not found. Make sure Node.js and npm are installed and in your PATH.`);
      }
      process.exit(1);
    });
    
    cucumber.on('close', (code) => {
      process.exit(code || 0);
    });
    
  } catch (error) {
    console.error(`[ERROR] Error: ${error.message}`);
    process.exit(1);
  }
}

// Run if called directly
if (require.main === module) {
  runTests();
}

module.exports = { runTests };
