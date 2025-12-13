# ============================================================================
#                    SUPPRIMER FICHIERS DUB_* DE TINYBIRD
# ============================================================================
# Ce script supprime tous les fichiers dub_*.datasource et dub_*.pipe
# pour ne garder que les fichiers traaaction_*
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SUPPRESSION FICHIERS DUB_*" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# ÉTAPE 1 : Supprimer les fichiers dub_*.datasource
# ============================================================================

Write-Host "ETAPE 1: Suppression des fichiers dub_*.datasource..." -ForegroundColor Yellow
Write-Host ""

$datasourcesDir = "packages\tinybird\datasources"
$dubDatasources = Get-ChildItem -Path $datasourcesDir -Filter "dub_*.datasource" -ErrorAction SilentlyContinue

if ($dubDatasources) {
    Write-Host "  Fichiers trouves: $($dubDatasources.Count)" -ForegroundColor Cyan
    
    $deleted = 0
    foreach ($file in $dubDatasources) {
        Write-Host "    Suppression: $($file.Name)" -ForegroundColor Gray
        try {
            Remove-Item $file.FullName -Force -ErrorAction Stop
            $deleted++
        } catch {
            Write-Host "      ERREUR: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host "  $deleted fichiers supprimes" -ForegroundColor Green
} else {
    Write-Host "  Aucun fichier dub_*.datasource trouve" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Supprimer les fichiers dub_*.pipe
# ============================================================================

Write-Host "ETAPE 2: Suppression des fichiers dub_*.pipe..." -ForegroundColor Yellow
Write-Host ""

$pipesDir = "packages\tinybird\pipes"
$dubPipes = Get-ChildItem -Path $pipesDir -Filter "dub_*.pipe" -ErrorAction SilentlyContinue

if ($dubPipes) {
    Write-Host "  Fichiers trouves: $($dubPipes.Count)" -ForegroundColor Cyan
    
    $deleted = 0
    foreach ($file in $dubPipes) {
        Write-Host "    Suppression: $($file.Name)" -ForegroundColor Gray
        try {
            Remove-Item $file.FullName -Force -ErrorAction Stop
            $deleted++
        } catch {
            Write-Host "      ERREUR: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Write-Host "  $deleted fichiers supprimes" -ForegroundColor Green
} else {
    Write-Host "  Aucun fichier dub_*.pipe trouve" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Vérification
# ============================================================================

Write-Host "ETAPE 3: Verification..." -ForegroundColor Yellow
Write-Host ""

$remainingDub = @()
$remainingDub += Get-ChildItem -Path $datasourcesDir -Filter "dub_*.datasource" -ErrorAction SilentlyContinue
$remainingDub += Get-ChildItem -Path $pipesDir -Filter "dub_*.pipe" -ErrorAction SilentlyContinue

if ($remainingDub.Count -eq 0) {
    Write-Host "  OK: Aucun fichier dub_* restant" -ForegroundColor Green
} else {
    Write-Host "  ATTENTION: $($remainingDub.Count) fichiers dub_* restants:" -ForegroundColor Yellow
    foreach ($file in $remainingDub) {
        Write-Host "    - $($file.Name)" -ForegroundColor Gray
    }
}

Write-Host ""

# Compter les fichiers traaaction_*
$traaactionDatasources = Get-ChildItem -Path $datasourcesDir -Filter "traaaction_*.datasource" -ErrorAction SilentlyContinue
$traaactionPipes = Get-ChildItem -Path $pipesDir -Filter "traaaction_*.pipe" -ErrorAction SilentlyContinue

Write-Host "  Fichiers traaaction_* restants:" -ForegroundColor Cyan
Write-Host "    - Datasources: $($traaactionDatasources.Count)" -ForegroundColor Gray
Write-Host "    - Pipes: $($traaactionPipes.Count)" -ForegroundColor Gray
Write-Host ""

# ============================================================================
# RÉSULTATS
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TERMINE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Vous pouvez maintenant executer:" -ForegroundColor Yellow
Write-Host "  tb build" -ForegroundColor White
Write-Host "  tb --cloud deploy" -ForegroundColor White
Write-Host ""
Write-Host "Seuls les fichiers traaaction_* seront deployes." -ForegroundColor Green
Write-Host ""

Set-Location $ROOT

