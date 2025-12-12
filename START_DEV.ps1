# Script de démarrage pour Windows PowerShell
# Usage: powershell -ExecutionPolicy Bypass -File START_DEV.ps1

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Démarrage Traaaction Dev Server" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Naviguer vers apps/web
Set-Location "C:\Users\Lucas\Desktop\track\apps\web"

# Définir NODE_OPTIONS pour PowerShell
$env:NODE_OPTIONS = "--max-old-space-size=8192 --no-warnings"

Write-Host "[1/2] Génération Prisma..." -ForegroundColor Yellow
pnpm prisma:generate

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERREUR: Prisma generate a échoué" -ForegroundColor Red
    Write-Host "Vérifier que la database est accessible" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "[2/2] Démarrage Next.js..." -ForegroundColor Yellow
Write-Host "URL: http://localhost:8888" -ForegroundColor Green
Write-Host ""

pnpm next dev --port 8888
