# Quick credential cleanup script
# Make sure you've downloaded bfg.jar to C:\Temp\bfg.jar first

Write-Host "=== Removing Credentials from Git History ===" -ForegroundColor Cyan
Write-Host ""

# Check if BFG exists
if (-not (Test-Path "C:\Temp\bfg.jar")) {
    Write-Host "ERROR: bfg.jar not found at C:\Temp\bfg.jar" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please download BFG from:" -ForegroundColor Yellow
    Write-Host "https://rtyley.github.io/bfg-repo-cleaner/" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Save it as: C:\Temp\bfg.jar" -ForegroundColor Yellow
    exit 1
}

# Create replacements file
Write-Host "Creating replacements file..." -ForegroundColor Yellow
@"
ravi.vazhenkhat@accelins.com.qa==>`${SF_USERNAME}
RaviSF@123==>`${SF_PASSWORD}
497520==>`${SF_VERIFICATION_CODE}
"@ | Out-File -FilePath "credentials-replacements.txt" -Encoding utf8 -NoNewline

Write-Host "Running BFG to clean history..." -ForegroundColor Yellow
Write-Host "(This may take a few minutes)" -ForegroundColor Gray
Write-Host ""

java -jar C:\Temp\bfg.jar --replace-text credentials-replacements.txt .

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Cleaning up git refs..." -ForegroundColor Yellow
    git reflog expire --expire=now --all
    git gc --prune=now --aggressive
    
    Write-Host ""
    Write-Host "=== SUCCESS! ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Verify: git log --all -p | Select-String -Pattern 'ravi.vazhenkhat|RaviSF@123|497520'" -ForegroundColor White
    Write-Host "   (Should return nothing)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. Force push: git push --force --all" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "3. Clean up: Remove-Item credentials-replacements.txt" -ForegroundColor White
    Write-Host ""
    Write-Host "4. IMPORTANT: Rotate the exposed credentials!" -ForegroundColor Red
} else {
    Write-Host ""
    Write-Host "ERROR: BFG failed. Check the error above." -ForegroundColor Red
}

