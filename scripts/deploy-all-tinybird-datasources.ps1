# ============================================================================
#                    DÉPLOIEMENT COMPLET DATASOURCES TINYBIRD
# ============================================================================
# Ce script déploie TOUTES les datasources traaaction_* dans Tinybird
# en utilisant la CLI Tinybird (tb)
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT DATASOURCES TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Vérifier que la CLI Tinybird est installée
$tbInstalled = Get-Command tb -ErrorAction SilentlyContinue
if (-not $tbInstalled) {
    Write-Host "❌ ERREUR: CLI Tinybird (tb) n'est pas installée" -ForegroundColor Red
    Write-Host ""
    Write-Host "Installez-la avec :" -ForegroundColor Yellow
    Write-Host "  npm install -g @tinybird/cli" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Ou via pip :" -ForegroundColor Yellow
    Write-Host "  pip install tinybird-cli" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host "✅ CLI Tinybird détectée" -ForegroundColor Green
Write-Host ""

# Liste complète des datasources à déployer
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
$skipped = 0
$errors = 0

foreach ($dsFile in $datasources) {
    if (-not (Test-Path $dsFile)) {
        Write-Host "  ⚠️  Fichier introuvable: $dsFile" -ForegroundColor Yellow
        $skipped++
        continue
    }
    
    $dsName = [System.IO.Path]::GetFileNameWithoutExtension($dsFile)
    Write-Host "  → Déploiement: $dsName" -ForegroundColor Cyan
    
    # Utiliser la CLI Tinybird pour créer la datasource
    try {
        $result = & tb datasource create --file $dsFile 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Déployée avec succès" -ForegroundColor Green
            $deployed++
        } else {
            # Vérifier si c'est une erreur "déjà existante"
            $output = $result -join "`n"
            if ($output -match "already exists" -or $output -match "duplicate") {
                Write-Host "    ⚠️  Déjà existante, ignorée" -ForegroundColor Yellow
                $skipped++
            } else {
                Write-Host "    ❌ Erreur lors du déploiement" -ForegroundColor Red
                Write-Host "    Détails: $output" -ForegroundColor Red
                $errors++
            }
        }
    } catch {
        Write-Host "    ❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
        $errors++
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Déployées: $deployed" -ForegroundColor Green
Write-Host "Ignorées (déjà existantes): $skipped" -ForegroundColor Yellow
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($deployed -gt 0) {
    Write-Host "✅ Déploiement terminé !" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  Vérifiez dans votre dashboard Tinybird que les datasources sont créées." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Prochaines étapes :" -ForegroundColor Cyan
    Write-Host "  1. Vérifier dans Tinybird UI que toutes les datasources traaaction_* existent" -ForegroundColor Gray
    Write-Host "  2. Tester les endpoints track/lead et track/sale" -ForegroundColor Gray
    Write-Host "  3. Vérifier que les événements arrivent dans les nouvelles datasources" -ForegroundColor Gray
    Write-Host ""
}

Set-Location $ROOT
