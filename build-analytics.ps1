# Script PowerShell pour builder le package @traaaction/analytics
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "BUILD @traaaction/analytics" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

# 1. Aller dans le dossier du package
Set-Location "packages\analytics"
Write-Host "[1/5] Navigation vers packages/analytics..." -ForegroundColor Green
Write-Host "      Repertoire courant: $PWD" -ForegroundColor Gray
Write-Host ""

# 2. Installer les dépendances
Write-Host "[2/5] Installation des dependances..." -ForegroundColor Green
pnpm install
if ($LASTEXITCODE -ne 0) {
    Write-Host "      ERREUR: Installation echouee" -ForegroundColor Red
    exit 1
}
Write-Host "      Dependances installees avec succes" -ForegroundColor Gray
Write-Host ""

# 3. Builder le package
Write-Host "[3/5] Build du package..." -ForegroundColor Green
pnpm build
if ($LASTEXITCODE -ne 0) {
    Write-Host "      ERREUR: Build echoue" -ForegroundColor Red
    exit 1
}
Write-Host "      Build reussi" -ForegroundColor Gray
Write-Host ""

# 4. Vérifier les fichiers générés
Write-Host "[4/5] Verification des fichiers dist/..." -ForegroundColor Green
if (Test-Path "dist\index.js") {
    Write-Host "      - dist/index.js trouve" -ForegroundColor Gray
} else {
    Write-Host "      - dist/index.js MANQUANT" -ForegroundColor Red
}
if (Test-Path "dist\react.js") {
    Write-Host "      - dist/react.js trouve" -ForegroundColor Gray
} else {
    Write-Host "      - dist/react.js MANQUANT" -ForegroundColor Red
}
if (Test-Path "dist\script.js") {
    Write-Host "      - dist/script.js trouve" -ForegroundColor Gray
    $scriptSize = (Get-Item "dist\script.js").Length / 1KB
    Write-Host "      - Taille: $([math]::Round($scriptSize, 2)) KB" -ForegroundColor Gray
} else {
    Write-Host "      - dist/script.js MANQUANT" -ForegroundColor Red
}
Write-Host ""

# 5. Copier le script standalone
Write-Host "[5/5] Copie du script standalone..." -ForegroundColor Green
Set-Location "..\..\apps\web"
if (Test-Path "..\..\packages\analytics\dist\script.js") {
    Copy-Item "..\..\packages\analytics\dist\script.js" "public\analytics.js" -Force
    Write-Host "      Script copie vers apps/web/public/analytics.js" -ForegroundColor Gray
} else {
    Write-Host "      ERREUR: Impossible de copier le script" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Retour à la racine
Set-Location "..\..\"

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "BUILD TERMINE AVEC SUCCES" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Prochaine etape: pnpm dev (dans apps/web)" -ForegroundColor Yellow
