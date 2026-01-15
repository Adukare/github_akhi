# Simple PowerShell script to remove credentials from git history
# This uses git filter-branch with Windows-compatible commands
#
# WARNING: This rewrites history and requires coordination with team
# IMPORTANT: Rotate exposed credentials immediately!

param(
    [switch]$DryRun = $false
)

$ErrorActionPreference = "Stop"

Write-Host "=== Remove Credentials from Git History ===" -ForegroundColor Yellow
Write-Host ""

if (-not $DryRun) {
    Write-Host "WARNING: This will rewrite git history!" -ForegroundColor Red
    Write-Host "All team members will need to re-clone after this." -ForegroundColor Red
    Write-Host ""
    $confirm = Read-Host "Type 'yes' to continue"
    if ($confirm -ne "yes") {
        Write-Host "Aborted." -ForegroundColor Yellow
        exit 1
    }
}

# Create backup
$backupBranch = "backup-before-credential-removal-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Write-Host "Creating backup branch: $backupBranch" -ForegroundColor Cyan
git branch $backupBranch

# File to clean
$filePath = "recorded-account-creation.js"

Write-Host ""
Write-Host "Removing credentials from all commits in: $filePath" -ForegroundColor Cyan
Write-Host "This may take several minutes..." -ForegroundColor Gray
Write-Host ""

# Use git filter-branch to rewrite history
# For each commit, we'll replace the credentials
$filterScript = @"
`$content = git show `$GIT_COMMIT:`$filePath 2>`$null
if (`$content) {
    `$content = `$content -replace 'ravi\.vazhenkhat@accelins\.com\.qa', '`${SF_USERNAME}'
    `$content = `$content -replace 'RaviSF@123', '`${SF_PASSWORD}'
    `$content = `$content -replace '497520', '`${SF_VERIFICATION_CODE}'
    `$content | Out-File -FilePath `$filePath -Encoding utf8 -NoNewline
    git add `$filePath
}
"@

if ($DryRun) {
    Write-Host "DRY RUN: Would rewrite history" -ForegroundColor Yellow
    Write-Host "Filter script would be:" -ForegroundColor Gray
    Write-Host $filterScript
} else {
    # Export the file path for the filter
    $env:FILE_PATH = $filePath
    
    # Use git filter-branch with a PowerShell script
    git filter-branch --force --tree-filter @"
        if (Test-Path `$env:FILE_PATH) {
            `$content = Get-Content `$env:FILE_PATH -Raw
            `$content = `$content -replace 'ravi\.vazhenkhat@accelins\.com\.qa', '`${SF_USERNAME}'
            `$content = `$content -replace 'RaviSF@123', '`${SF_PASSWORD}'
            `$content = `$content -replace '497520', '`${SF_VERIFICATION_CODE}'
            `$content | Set-Content `$env:FILE_PATH -NoNewline
        }
"@ --prune-empty --tag-name-filter cat -- --all
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Cleaning up refs..." -ForegroundColor Cyan
        git for-each-ref --format="delete %(refname)" refs/original | git update-ref --stdin
        git reflog expire --expire=now --all
        git gc --prune=now --aggressive
        
        Write-Host ""
        Write-Host "=== SUCCESS ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Yellow
        Write-Host "1. Review: git log --all --oneline" -ForegroundColor White
        Write-Host "2. Verify: git show HEAD:$filePath | Select-String -Pattern 'ravi|RaviSF|497520'" -ForegroundColor White
        Write-Host "3. Force push: git push --force --all" -ForegroundColor Yellow
        Write-Host "4. Notify team to re-clone" -ForegroundColor Yellow
        Write-Host "5. ROTATE CREDENTIALS IMMEDIATELY" -ForegroundColor Red
    } else {
        Write-Host ""
        Write-Host "ERROR: Filter-branch failed. Restore from backup: git reset --hard $backupBranch" -ForegroundColor Red
    }
}

