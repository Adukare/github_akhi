# Simple credential cleanup script for single developer
# This will rewrite git history to remove exposed credentials

Write-Host "=== Cleaning Credentials from Git History ===" -ForegroundColor Cyan
Write-Host ""

# Check if git-filter-repo is available
$hasFilterRepo = $false
try {
    git filter-repo --version 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $hasFilterRepo = $true
        Write-Host "✓ git-filter-repo found" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ git-filter-repo not found" -ForegroundColor Yellow
}

if ($hasFilterRepo) {
    Write-Host ""
    Write-Host "Using git-filter-repo (fastest method)..." -ForegroundColor Cyan
    Write-Host ""
    
    # Create replacements file
    $replacements = @"
ravi\.vazhenkhat@accelins\.com\.qa==>`${SF_USERNAME}
RaviSF@123==>`${SF_PASSWORD}
497520==>`${SF_VERIFICATION_CODE}
"@
    $replacements | Out-File -FilePath "credentials-replacements.txt" -Encoding utf8 -NoNewline
    
    Write-Host "Running git-filter-repo..." -ForegroundColor Yellow
    git filter-repo --replace-text credentials-replacements.txt --force
    
    Remove-Item credentials-replacements.txt -ErrorAction SilentlyContinue
    
    Write-Host ""
    Write-Host "✓ History rewritten!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Installing git-filter-repo..." -ForegroundColor Yellow
    pip install git-filter-repo
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Installed successfully" -ForegroundColor Green
        Write-Host ""
        Write-Host "Re-running cleanup..." -ForegroundColor Cyan
        & $PSCommandPath
        exit
    } else {
        Write-Host ""
        Write-Host "Could not install git-filter-repo. Using alternative method..." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Please download BFG Repo-Cleaner from:" -ForegroundColor Yellow
        Write-Host "https://rtyley.github.io/bfg-repo-cleaner/" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Then run:" -ForegroundColor Yellow
        Write-Host "  java -jar bfg.jar --replace-text scripts/utilities/credentials-replacements.txt .git" -ForegroundColor White
        exit 1
    }
}

Write-Host ""
Write-Host "=== Next Steps ===" -ForegroundColor Green
Write-Host "1. Verify credentials are removed:" -ForegroundColor White
Write-Host "   git log --all -p | Select-String -Pattern 'ravi.vazhenkhat|RaviSF@123|497520'" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Force push to remote:" -ForegroundColor White
Write-Host "   git push --force --all" -ForegroundColor Yellow
Write-Host ""
Write-Host "3. Clean up local refs:" -ForegroundColor White
Write-Host "   git for-each-ref --format='delete %(refname)' refs/original | git update-ref --stdin" -ForegroundColor Gray
Write-Host "   git reflog expire --expire=now --all" -ForegroundColor Gray
Write-Host "   git gc --prune=now --aggressive" -ForegroundColor Gray
Write-Host ""
Write-Host "4. IMPORTANT: Rotate the exposed credentials!" -ForegroundColor Red

