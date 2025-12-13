# ============================================================================
#                    EXÉCUTER QUICKSTART TINYBIRD
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  QUICKSTART TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Configurer le host
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"

Write-Host "Host: $env:TB_HOST" -ForegroundColor Gray
Write-Host ""

# Demander le token admin
Write-Host "ETAPE 1: Authentification" -ForegroundColor Yellow
Write-Host ""
Write-Host "Recuperez le token admin du workspace 'traaaction':" -ForegroundColor Cyan
Write-Host "  1. Allez sur https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Gray
Write-Host "  2. Settings -> Tokens" -ForegroundColor Gray
Write-Host "  3. Copiez le token Admin" -ForegroundColor Gray
Write-Host ""

$token = Read-Host "Collez le token admin ici"

if ([string]::IsNullOrWhiteSpace($token)) {
    Write-Host ""
    Write-Host "ERREUR: Token requis pour continuer" -ForegroundColor Red
    exit 1
}

$env:TB_TOKEN = $token
Write-Host "  Token configure" -ForegroundColor Green
Write-Host ""

# Test de connexion
Write-Host "  Test de connexion..." -ForegroundColor Cyan
$workspace = & tb workspace 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  Connexion reussie!" -ForegroundColor Green
} else {
    Write-Host "  ERREUR: $($workspace -join '`n')" -ForegroundColor Red
    exit 1
}
Write-Host ""

# ETAPE 2: Déployer les datasources
Write-Host "ETAPE 2: Deploiement des datasources traaaction_*" -ForegroundColor Yellow
Write-Host ""

$datasources = @(
    "packages\tinybird\datasources\traaaction_click_events.datasource",
    "packages\tinybird\datasources\traaaction_lead_events.datasource",
    "packages\tinybird\datasources\traaaction_sale_events.datasource",
    "packages\tinybird\datasources\traaaction_click_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_lead_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_sale_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_click_events_id.datasource",
    "packages\tinybird\datasources\traaaction_links_metadata.datasource",
    "packages\tinybird\datasources\traaaction_links_metadata_latest.datasource",
    "packages\tinybird\datasources\traaaction_conversion_events_log.datasource",
    "packages\tinybird\datasources\traaaction_import_error_logs.datasource",
    "packages\tinybird\datasources\traaaction_first_sale_mv.datasource",
    "packages\tinybird\datasources\traaaction_webhook_events.datasource",
    "packages\tinybird\datasources\traaaction_audit_logs.datasource"
)

$deployed = 0
$errors = 0

foreach ($dsFile in $datasources) {
    if (-not (Test-Path $dsFile)) {
        Write-Host "  Fichier introuvable: $dsFile" -ForegroundColor Yellow
        $errors++
        continue
    }
    
    $dsName = [System.IO.Path]::GetFileNameWithoutExtension($dsFile)
    Write-Host "  Deploiement: $dsName" -ForegroundColor Cyan
    
    $result = & tb push $dsFile 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    OK" -ForegroundColor Green
        $deployed++
    } else {
        $output = $result -join "`n"
        if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "409") {
            Write-Host "    Deja existante" -ForegroundColor Yellow
            $deployed++
        } else {
            Write-Host "    ERREUR: $output" -ForegroundColor Red
            $errors++
        }
    }
}

Write-Host ""
Write-Host "  Resultats: $deployed deployees, $errors erreurs" -ForegroundColor $(if ($errors -eq 0) { "Green" } else { "Yellow" })
Write-Host ""

# ETAPE 3: Build
Write-Host "ETAPE 3: Build du projet" -ForegroundColor Yellow
Write-Host ""

$buildResult = & tb build 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  Build reussi!" -ForegroundColor Green
} else {
    Write-Host "  Avertissement: $($buildResult -join '`n')" -ForegroundColor Yellow
}
Write-Host ""

# ETAPE 4: Deploy
Write-Host "ETAPE 4: Deploiement en production" -ForegroundColor Yellow
Write-Host ""

$deployResult = & tb --cloud deploy 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  Deploiement reussi!" -ForegroundColor Green
} else {
    Write-Host "  Avertissement: $($deployResult -join '`n')" -ForegroundColor Yellow
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TERMINE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

