# ============================================================================
#                    TEST NEXT.JS - Après rebuild
# ============================================================================
# Ce script teste que Next.js démarre correctement
# ============================================================================

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TEST NEXT.JS - Traaaction" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Naviguer vers apps/web
Set-Location "C:\Users\Lucas\Desktop\track\apps\web"

# Définir NODE_OPTIONS
$env:NODE_OPTIONS = "--max-old-space-size=8192"

Write-Host "[1/2] 📦 Génération Prisma..." -ForegroundColor Yellow
Write-Host ""

pnpm prisma:generate

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "⚠️  AVERTISSEMENT: Prisma generate a échoué" -ForegroundColor Yellow
    Write-Host "Cela peut être normal si la DB n'est pas configurée" -ForegroundColor Gray
    Write-Host "Next.js peut quand même démarrer" -ForegroundColor Gray
    Write-Host ""
}

Write-Host ""
Write-Host "[2/2] 🚀 Démarrage Next.js..." -ForegroundColor Yellow
Write-Host ""
Write-Host "→ URL: http://localhost:8888" -ForegroundColor Cyan
Write-Host "→ Appuyez sur Ctrl+C pour arrêter" -ForegroundColor Gray
Write-Host ""
Write-Host "⚠️  CHECKLIST:" -ForegroundColor Yellow
Write-Host "   [ ] Next.js compile sans erreur" -ForegroundColor White
Write-Host "   [ ] http://localhost:8888 accessible" -ForegroundColor White
Write-Host "   [ ] Pas d'erreur '@traaaction/utils' dans console" -ForegroundColor White
Write-Host ""
Write-Host "Si ERREUR '@traaaction/utils', relancer FIX_TOUT.ps1" -ForegroundColor Gray
Write-Host ""

# Démarrer Next.js
pnpm next dev --port 8888
