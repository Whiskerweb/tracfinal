# ============================================================================
#                    NETTOYER WORKSPACE TINYBIRD
# ============================================================================
# Ce script supprime toutes les datasources dub_* et le token dub_tinybird_token
# ⚠️ ATTENTION : Cette opération est DÉFINITIVE !
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Token Tinybird Admin
$TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$API_URL = "https://api.eu.tinybird.co"

Write-Host ""
Write-Host "========================================" -ForegroundColor Red
Write-Host "  NETTOYAGE WORKSPACE TINYBIRD" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "⚠️  ATTENTION : Cette opération est DÉFINITIVE !" -ForegroundColor Yellow
Write-Host "   Toutes les datasources dub_* seront supprimées." -ForegroundColor Yellow
Write-Host ""

# Demander confirmation
$confirmation = Read-Host "Voulez-vous continuer ? (oui/non)"
if ($confirmation -ne "oui" -and $confirmation -ne "o") {
    Write-Host ""
    Write-Host "❌ Opération annulée." -ForegroundColor Red
    exit 0
}

Write-Host ""
Set-Location $ROOT

# Configurer les variables d'environnement pour la CLI
$env:TB_TOKEN = $TOKEN
$env:TB_HOST = $API_URL

# ============================================================================
# ÉTAPE 1 : Lister les datasources existantes
# ============================================================================

Write-Host "ÉTAPE 1 : Liste des datasources existantes..." -ForegroundColor Yellow
Write-Host ""

try {
    $listResult = & tb datasource ls 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        $output = $listResult -join "`n"
        
        # Extraire les noms des datasources
        $lines = $output -split "`n"
        $dubDatasources = $lines | Where-Object { $_ -match "dub_" } | ForEach-Object {
            ($_ -split '\s+')[0]
        }
        
        Write-Host "  → Datasources dub_* trouvées: $($dubDatasources.Count)" -ForegroundColor Cyan
        if ($dubDatasources.Count -gt 0) {
            Write-Host ""
            Write-Host "  Liste:" -ForegroundColor Gray
            foreach ($ds in $dubDatasources) {
                Write-Host "    - $ds" -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "  ⚠️  Impossible de lister les datasources via CLI" -ForegroundColor Yellow
        Write-Host "  (Problème SSL probable)" -ForegroundColor Gray
        Write-Host ""
        Write-Host "  → Utilisation de la liste manuelle..." -ForegroundColor Cyan
        
        # Liste manuelle des datasources dub_* connues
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
        
        Write-Host "  → 14 datasources dub_* à supprimer" -ForegroundColor Cyan
    }
} catch {
    Write-Host "  ⚠️  Erreur lors de la liste: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "  → Utilisation de la liste manuelle..." -ForegroundColor Cyan
    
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
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Supprimer les datasources dub_*
# ============================================================================

Write-Host "ÉTAPE 2 : Suppression des datasources dub_*..." -ForegroundColor Yellow
Write-Host ""

$deleted = 0
$skipped = 0
$errors = 0

foreach ($dsName in $dubDatasources) {
    Write-Host "  → Suppression: $dsName" -ForegroundColor Cyan
    
    try {
        $result = & tb datasource drop $dsName --yes 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Supprimée avec succès" -ForegroundColor Green
            $deleted++
        } else {
            $output = $result -join "`n"
            if ($output -match "not found" -or $output -match "does not exist" -or $output -match "404") {
                Write-Host "    ⚠️  N'existe pas, ignorée" -ForegroundColor Yellow
                $skipped++
            } else {
                Write-Host "    ❌ Erreur: $output" -ForegroundColor Red
                $errors++
            }
        }
    } catch {
        Write-Host "    ❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
        $errors++
    }
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Supprimer le token dub_tinybird_token
# ============================================================================

Write-Host "ÉTAPE 3 : Suppression du token dub_tinybird_token..." -ForegroundColor Yellow
Write-Host ""

try {
    $result = & tb token rm dub_tinybird_token 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✅ Token supprimé avec succès" -ForegroundColor Green
    } else {
        $output = $result -join "`n"
        if ($output -match "not found" -or $output -match "does not exist" -or $output -match "404") {
            Write-Host "  ⚠️  Token n'existe pas, ignoré" -ForegroundColor Yellow
        } else {
            Write-Host "  ⚠️  Erreur (peut-être déjà supprimé): $output" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ⚠️  Erreur lors de la suppression du token: $($_.Exception.Message)" -ForegroundColor Yellow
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
Write-Host "Ignorées (n'existent pas): $skipped" -ForegroundColor Yellow
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($errors -gt 0) {
    Write-Host "⚠️  Certaines suppressions ont échoué." -ForegroundColor Yellow
    Write-Host "   Vérifiez dans Tinybird UI et supprimez manuellement si nécessaire." -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "✅ Nettoyage terminé !" -ForegroundColor Green
Write-Host ""
Write-Host "📋 PROCHAINES ÉTAPES:" -ForegroundColor Cyan
Write-Host "  1. Vérifier dans Tinybird UI que toutes les datasources dub_* sont supprimées" -ForegroundColor Gray
Write-Host "  2. Déployer les datasources traaaction_* (voir GUIDE_NOUVEAU_WORKSPACE_TINYBIRD.md)" -ForegroundColor Gray
Write-Host ""

Set-Location $ROOT


