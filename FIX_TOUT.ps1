# ============================================================================
#                    SCRIPT FIX COMPLET - Traaaction
# ============================================================================
# Ce script rebuild tout le nécessaire avant déploiement Vercel
# Durée estimée: 3-5 minutes
# ============================================================================

$ErrorActionPreference = "Stop"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FIX COMPLET TRAAACTION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================================
# ÉTAPE 1: Rebuild SDK @traaaction/analytics (30 sec)
# ============================================================================

Write-Host "[1/4] 📦 Rebuild SDK @traaaction/analytics..." -ForegroundColor Yellow
Write-Host "      (avec support publishableKey)" -ForegroundColor Gray
Write-Host ""

Set-Location "$ROOT\packages\analytics"

# Clean avant rebuild
if (Test-Path "dist") {
    Remove-Item -Recurse -Force dist
    Write-Host "      ✓ Dossier dist/ nettoyé" -ForegroundColor Green
}

# Build
Write-Host "      → pnpm build..." -ForegroundColor Gray
pnpm build

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERREUR: Build analytics échoué" -ForegroundColor Red
    exit 1
}

# Vérifier fichiers générés
$files = @(
    "dist\index.js",
    "dist\index.mjs", 
    "dist\script.js",
    "dist\react.js"
)

Write-Host ""
Write-Host "      Vérification fichiers générés:" -ForegroundColor Gray
foreach ($file in $files) {
    if (Test-Path $file) {
        $size = (Get-Item $file).Length
        $sizeKB = [math]::Round($size / 1KB, 1)
        Write-Host "      ✓ $file ($sizeKB KB)" -ForegroundColor Green
    } else {
        Write-Host "      ✗ $file MANQUANT" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "      ✅ SDK @traaaction/analytics rebuilt avec succès" -ForegroundColor Green
Write-Host ""

# ============================================================================
# ÉTAPE 2: Copier script.js vers public/ (5 sec)
# ============================================================================

Write-Host "[2/4] 📋 Copie script.js vers apps/web/public/..." -ForegroundColor Yellow
Write-Host ""

$source = "$ROOT\packages\analytics\dist\script.js"
$dest = "$ROOT\apps\web\public\analytics.js"

if (Test-Path $source) {
    Copy-Item $source $dest -Force
    $size = (Get-Item $dest).Length
    $sizeKB = [math]::Round($size / 1KB, 1)
    Write-Host "      ✓ Copié: analytics.js ($sizeKB KB)" -ForegroundColor Green
} else {
    Write-Host "      ✗ ERREUR: script.js non trouvé" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "      ✅ SDK prêt pour déploiement" -ForegroundColor Green
Write-Host ""

# ============================================================================
# ÉTAPE 3: Rebuild @traaaction/utils (1 min)
# ============================================================================

Write-Host "[3/4] 🛠️  Rebuild @traaaction/utils..." -ForegroundColor Yellow
Write-Host "      (fix erreur Module not found)" -ForegroundColor Gray
Write-Host ""

Set-Location "$ROOT\packages\utils"

# Clean avant rebuild
if (Test-Path "dist") {
    Remove-Item -Recurse -Force dist
    Write-Host "      ✓ Dossier dist/ nettoyé" -ForegroundColor Green
}

# Build
Write-Host "      → pnpm build..." -ForegroundColor Gray
pnpm build

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERREUR: Build utils échoué" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "      ✅ @traaaction/utils rebuilt avec succès" -ForegroundColor Green
Write-Host ""

# ============================================================================
# ÉTAPE 4: Rebuild @traaaction/ui (1 min)
# ============================================================================

Write-Host "[4/4] 🎨 Rebuild @traaaction/ui..." -ForegroundColor Yellow
Write-Host ""

Set-Location "$ROOT\packages\ui"

# Clean avant rebuild
if (Test-Path "dist") {
    Remove-Item -Recurse -Force dist
    Write-Host "      ✓ Dossier dist/ nettoyé" -ForegroundColor Green
}

# Build
Write-Host "      → pnpm build..." -ForegroundColor Gray
pnpm build

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "ERREUR: Build ui échoué" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "      ✅ @traaaction/ui rebuilt avec succès" -ForegroundColor Green
Write-Host ""

# ============================================================================
# RÉSUMÉ
# ============================================================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ BUILD COMPLET TERMINÉ" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Packages rebuilt:" -ForegroundColor White
Write-Host "  ✓ @traaaction/analytics (avec publishableKey)" -ForegroundColor Green
Write-Host "  ✓ @traaaction/utils" -ForegroundColor Green
Write-Host "  ✓ @traaaction/ui" -ForegroundColor Green
Write-Host "  ✓ analytics.js copié vers public/" -ForegroundColor Green
Write-Host ""

Write-Host "📋 PROCHAINES ÉTAPES:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Tester Next.js en local:" -ForegroundColor White
Write-Host "   cd apps\web" -ForegroundColor Gray
Write-Host "   pnpm dev" -ForegroundColor Gray
Write-Host "   → http://localhost:8888" -ForegroundColor Cyan
Write-Host ""

Write-Host "2. Si Next.js démarre OK, tester le SDK:" -ForegroundColor White
Write-Host "   → Ouvrir DevTools (F12)" -ForegroundColor Gray
Write-Host "   → Chercher '[Traaaction]' dans console" -ForegroundColor Gray
Write-Host ""

Write-Host "3. Une fois testé, prêt pour Vercel:" -ForegroundColor White
Write-Host "   vercel" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Retour au root
Set-Location $ROOT

Write-Host "Script terminé avec succès !" -ForegroundColor Green
Write-Host ""
