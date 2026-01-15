# Simple credential cleanup using Python script
Write-Host "=== Cleaning Credentials from Git History ===" -ForegroundColor Cyan
Write-Host ""

# Make sure the script exists
if (-not (Test-Path "scripts/utilities/fix-creds-in-history.py")) {
    Write-Host "ERROR: Script not found!" -ForegroundColor Red
    exit 1
}

Write-Host "Running git filter-branch..." -ForegroundColor Yellow
Write-Host "This will rewrite all commits. This may take a few minutes..." -ForegroundColor Gray
Write-Host ""

# Use the Python script we committed
$env:FILTER_BRANCH_SQUELCH_WARNING=1
git filter-branch --force --tree-filter "if [ -f recorded-account-creation.js ]; then python -c \"import os,re,sys;f='recorded-account-creation.js';c=open(f,'r',encoding='utf-8').read() if os.path.exists(f) else '';c=re.sub(r'ravi\.vazhenkhat@accelins\.com\.qa','`${SF_USERNAME}',c);c=re.sub(r'RaviSF@123','`${SF_PASSWORD}',c);c=re.sub(r'497520','`${SF_VERIFICATION_CODE}',c);open(f,'w',encoding='utf-8').write(c) if c else None\" 2>/dev/null; fi" --prune-empty --tag-name-filter cat -- --all

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=== SUCCESS! ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Cleaning up refs..." -ForegroundColor Yellow
    git for-each-ref --format="delete %(refname)" refs/original | git update-ref --stdin
    git reflog expire --expire=now --all
    git gc --prune=now --aggressive
    
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Verify: git log --all -p | Select-String -Pattern 'ravi.vazhenkhat|RaviSF@123|497520'" -ForegroundColor White
    Write-Host "   (Should return nothing)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. Force push: git push --force --all" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "3. IMPORTANT: Rotate the exposed credentials!" -ForegroundColor Red
} else {
    Write-Host ""
    Write-Host "ERROR: Filter-branch failed" -ForegroundColor Red
}

