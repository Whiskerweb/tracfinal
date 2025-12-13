# ============================================================================
#                    SCRIPT MAÎTRE - INDÉPENDANCE 100% DUB
# ============================================================================
# Ce script exécute toutes les phases pour éliminer les dépendances Dub
# Durée totale: 14-19h
# ============================================================================

$ErrorActionPreference = "Stop"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  INDÉPENDANCE 100% DUB → TRAAACTION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "⚠️  ATTENTION: Cette opération modifie ~2,743 fichiers" -ForegroundColor Red
Write-Host "   Un backup Git est recommandé avant de continuer" -ForegroundColor Yellow
Write-Host ""
Write-Host "Voulez-vous continuer ? (O/N)" -ForegroundColor Yellow
$response = Read-Host

if ($response -ne "O" -and $response -ne "o" -and $response -ne "Y" -and $response -ne "y") {
    Write-Host ""
    Write-Host "Opération annulée" -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉMARRAGE DES PHASES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# PHASE 1: Renommer Packages
# ============================================================================

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  PHASE 1: RENOMMER PACKAGES" -ForegroundColor Magenta
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

powershell -ExecutionPolicy Bypass -File "$ROOT\PHASE1_RENAME_PACKAGES.ps1"

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ ERREUR lors de la Phase 1" -ForegroundColor Red
    Write-Host "   Arrêt du processus" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "→ Rebuild packages..." -ForegroundColor Yellow
pnpm install
pnpm --filter "@traaaction/*" build

Write-Host ""
Write-Host "✅ Phase 1 terminée" -ForegroundColor Green
Write-Host ""
Write-Host "Appuyez sur une touche pour continuer vers Phase 2..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# ============================================================================
# PHASE 2: Fixer PublishableKey
# ============================================================================

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  PHASE 2: FIXER PUBLISHABLEKEY" -ForegroundColor Magenta
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

powershell -ExecutionPolicy Bypass -File "$ROOT\PHASE2_FIX_PUBLISHABLEKEY.ps1"

Write-Host ""
Write-Host "✅ Phase 2 terminée" -ForegroundColor Green
Write-Host ""
Write-Host "Appuyez sur une touche pour continuer vers Phase 3..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# ============================================================================
# PHASE 3: Renommer Routes
# ============================================================================

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  PHASE 3: RENOMMER ROUTES" -ForegroundColor Magenta
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

powershell -ExecutionPolicy Bypass -File "$ROOT\PHASE3_RENAME_ROUTES.ps1"

Write-Host ""
Write-Host "✅ Phase 3 terminée" -ForegroundColor Green
Write-Host ""
Write-Host "Appuyez sur une touche pour continuer vers Phase 4..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# ============================================================================
# PHASE 4: Remplacer Textes
# ============================================================================

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  PHASE 4: REMPLACER TEXTES" -ForegroundColor Magenta
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

powershell -ExecutionPolicy Bypass -File "$ROOT\PHASE4_REPLACE_TEXTS.ps1"

Write-Host ""
Write-Host "✅ Phase 4 terminée" -ForegroundColor Green
Write-Host ""

# ============================================================================
# PHASE 6: Tests
# ============================================================================

Write-Host ""
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  PHASE 6: TESTS" -ForegroundColor Magenta
Write-Host "════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

powershell -ExecutionPolicy Bypass -File "$ROOT\PHASE6_TESTS.ps1"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ TOUTES LES PHASES TERMINÉES" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 PROCHAINES ÉTAPES:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Tester Next.js:" -ForegroundColor White
Write-Host "   cd apps\web" -ForegroundColor Gray
Write-Host "   pnpm dev" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Tester fonctionnalités:" -ForegroundColor White
Write-Host "   - Création lien" -ForegroundColor Gray
Write-Host "   - Tracking lead" -ForegroundColor Gray
Write-Host "   - Tracking sale" -ForegroundColor Gray
Write-Host "   - Dashboards" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Si tout fonctionne, commit & push:" -ForegroundColor White
Write-Host "   git add -A" -ForegroundColor Gray
Write-Host "   git commit -m 'feat: 100% indépendance Dub → Traaaction'" -ForegroundColor Gray
Write-Host "   git push" -ForegroundColor Gray
Write-Host ""

Set-Location $ROOT
