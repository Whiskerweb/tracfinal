# Script de rebuild du package analytics après fix process.env
# Usage: powershell -ExecutionPolicy Bypass -File REBUILD_ANALYTICS.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Rebuild @traaaction/analytics" -ForegroundColor Cyan
Write-Host "  (Fix process.env pour browser)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Naviguer vers le package
Write-Host "[1/3] Navigation vers packages/analytics..." -ForegroundColor Yellow
Set-Location "C:\Users\Lucas\Desktop\track\packages\analytics"

# 2. Rebuild
Write-Host "[2/3] Build du package..." -ForegroundColor Yellow
pnpm build

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERREUR: Build echoue" -ForegroundColor Red
    exit 1
}

# 3. Copier vers public/
Write-Host "[3/3] Copie vers apps/web/public..." -ForegroundColor Yellow
$source = "C:\Users\Lucas\Desktop\track\packages\analytics\dist\script.js"
$dest = "C:\Users\Lucas\Desktop\track\apps\web\public\analytics.js"

if (Test-Path $source) {
    Copy-Item $source $dest -Force
    $size = (Get-Item $dest).Length
    Write-Host ""
    Write-Host "SUCCESS: analytics.js copie ($size bytes)" -ForegroundColor Green
    Write-Host ""
    Write-Host "NEXT STEP:" -ForegroundColor Cyan
    Write-Host "1. cd C:\Users\Lucas\Desktop\track\apps\web\public" -ForegroundColor White
    Write-Host "2. npx serve -p 3000" -ForegroundColor White
    Write-Host "3. Ouvrir http://localhost:3000/test-analytics.html" -ForegroundColor White
} else {
    Write-Host ""
    Write-Host "ERREUR: dist/script.js non trouve" -ForegroundColor Red
    exit 1
}
