# ============================================================================
#                    SUPPRESSION DATASOURCES DUB_*
# ============================================================================
# ⚠️ ATTENTION : Ne lancer ce script QUE après avoir vérifié que
# toutes les datasources traaaction_* fonctionnent correctement !
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Tokens Tinybird
$WORKSPACE_ADMIN_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$TINYBIRD_API_URL = "https://api.eu.tinybird.co"

# Configurer les variables d'environnement pour la CLI
$env:TB_TOKEN = $WORKSPACE_ADMIN_TOKEN
$env:TB_HOST = $TINYBIRD_API_URL

Write-Host ""
Write-Host "========================================" -ForegroundColor Red
Write-Host "  SUPPRESSION DATASOURCES DUB_*" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "⚠️  ATTENTION : Cette opération est IRREVERSIBLE !" -ForegroundColor Yellow
Write-Host ""

# Demander confirmation
$confirmation = Read-Host "Êtes-vous sûr de vouloir supprimer toutes les datasources dub_* ? (tapez 'OUI' pour confirmer)"

if ($confirmation -ne "OUI") {
    Write-Host ""
    Write-Host "❌ Opération annulée" -ForegroundColor Red
    Write-Host ""
    exit 0
}

Write-Host ""
Write-Host "Suppression en cours..." -ForegroundColor Yellow
Write-Host ""

Set-Location $ROOT

# Liste des datasources dub_* à supprimer
$dubDatasources = @(
    "dub_click_events",
    "dub_lead_events",
    "dub_sale_events",
    "dub_click_events_mv",
    "dub_lead_events_mv",
    "dub_sale_events_mv",
    "dub_click_events_id",
    "dub_links_metadata",
    "dub_links_metadata_latest",
    "dub_conversion_events_log",
    "dub_import_error_logs",
    "dub_first_sale_mv",
    "dub_webhook_events",
    "dub_audit_logs"
)

$deleted = 0
$errors = 0

foreach ($dsName in $dubDatasources) {
    Write-Host "  → Suppression: $dsName" -ForegroundColor Cyan
    
    try {
        $result = & tb datasource rm $dsName 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Supprimée avec succès" -ForegroundColor Green
            $deleted++
        } else {
            $output = $result -join "`n"
            if ($output -match "not found" -or $output -match "404") {
                Write-Host "    ⚠️  Déjà supprimée, ignorée" -ForegroundColor Yellow
            } else {
                Write-Host "    ❌ Erreur lors de la suppression" -ForegroundColor Red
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

# Supprimer le token dub_tinybird_token
Write-Host "  → Suppression du token dub_tinybird_token" -ForegroundColor Cyan
try {
    $tokenResult = & tb token rm dub_tinybird_token 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Token supprimé avec succès" -ForegroundColor Green
    } else {
        $output = $tokenResult -join "`n"
        if ($output -match "not found" -or $output -match "404") {
            Write-Host "    ⚠️  Token déjà supprimé, ignoré" -ForegroundColor Yellow
        } else {
            Write-Host "    ⚠️  Erreur (peut-être déjà supprimé): $output" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "    ⚠️  Erreur lors de la suppression du token: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# RÉSULTATS
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Supprimées: $deleted" -ForegroundColor Green
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($deleted -gt 0) {
    Write-Host "✅ Suppression terminée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "Vérifiez dans Tinybird UI que les datasources dub_* ont bien été supprimées." -ForegroundColor Gray
    Write-Host ""
}

Set-Location $ROOT


