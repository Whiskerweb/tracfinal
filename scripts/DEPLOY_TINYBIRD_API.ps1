# ============================================================================
#                    DÉPLOIEMENT TINYBIRD VIA API
# ============================================================================
# Ce script déploie toutes les datasources traaaction_* via l'API Tinybird
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Tokens Tinybird
$WORKSPACE_ADMIN_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$TINYBIRD_API_URL = "https://api.eu.tinybird.co"  # EU region (gcp-europe-west2)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT TINYBIRD VIA API" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "API URL: $TINYBIRD_API_URL" -ForegroundColor Gray
Write-Host ""

Set-Location $ROOT

# Fonction pour appeler l'API Tinybird
function Invoke-TinybirdAPI {
    param(
        [string]$Method = "POST",
        [string]$Endpoint = "",
        [string]$Body = "",
        [string]$ContentType = "text/plain"
    )
    
    $headers = @{
        "Authorization" = "Bearer $WORKSPACE_ADMIN_TOKEN"
    }
    
    if ($ContentType) {
        $headers["Content-Type"] = $ContentType
    }
    
    $url = "$TINYBIRD_API_URL$Endpoint"
    
    try {
        if ($Body) {
            $response = Invoke-RestMethod -Uri $url -Method $Method -Headers $headers -Body $Body
        } else {
            $response = Invoke-RestMethod -Uri $url -Method $Method -Headers $headers
        }
        return @{ Success = $true; Data = $response }
    } catch {
        $errorDetails = $_.ErrorDetails.Message
        if (-not $errorDetails) {
            $errorDetails = $_.Exception.Message
        }
        return @{ Success = $false; Error = $errorDetails }
    }
}

# ============================================================================
# ÉTAPE 1 : Créer le token traaaction_tinybird_token
# ============================================================================

Write-Host "ÉTAPE 1 : Création du token traaaction_tinybird_token..." -ForegroundColor Yellow
Write-Host ""

# Créer le token statique via l'API
$tokenBody = @{
    name = "traaaction_tinybird_token"
    type = "static"
    scope = "datasources:write,datasources:read"
} | ConvertTo-Json

$tokenResult = Invoke-TinybirdAPI -Method "POST" -Endpoint "/v0/tokens" -Body $tokenBody -ContentType "application/json"

if ($tokenResult.Success) {
    Write-Host "  ✅ Token créé avec succès" -ForegroundColor Green
} else {
    $errorMsg = $tokenResult.Error
    if ($errorMsg -match "already exists" -or $errorMsg -match "duplicate" -or $errorMsg -match "409") {
        Write-Host "  ⚠️  Token déjà existant, ignoré" -ForegroundColor Yellow
    } else {
        Write-Host "  ⚠️  Erreur lors de la création du token: $errorMsg" -ForegroundColor Yellow
        Write-Host "  (On continue quand même...)" -ForegroundColor Gray
    }
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Déployer toutes les datasources traaaction_*
# ============================================================================

Write-Host "ÉTAPE 2 : Déploiement des datasources traaaction_*..." -ForegroundColor Yellow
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
    
    $content = Get-Content $dsFile -Raw -Encoding UTF8
    
    # Déployer via l'API Tinybird
    $result = Invoke-TinybirdAPI -Method "POST" -Endpoint "/v0/datasources" -Body $content
    
    if ($result.Success) {
        Write-Host "    ✅ Déployée avec succès" -ForegroundColor Green
        $deployed++
    } else {
        $errorMsg = $result.Error
        if ($errorMsg -match "already exists" -or $errorMsg -match "duplicate" -or $errorMsg -match "409") {
            Write-Host "    ⚠️  Déjà existante, ignorée" -ForegroundColor Yellow
            $skipped++
        } else {
            Write-Host "    ❌ Erreur lors du déploiement" -ForegroundColor Red
            Write-Host "    Détails: $errorMsg" -ForegroundColor Red
            $errors++
        }
    }
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Vérifier que toutes les datasources sont créées
# ============================================================================

Write-Host "ÉTAPE 3 : Vérification des datasources..." -ForegroundColor Yellow
Write-Host ""

$listResult = Invoke-TinybirdAPI -Method "GET" -Endpoint "/v0/datasources"

if ($listResult.Success) {
    $datasourcesList = $listResult.Data
    
    # Compter les datasources traaaction_* et dub_*
    $traaactionCount = 0
    $dubCount = 0
    
    if ($datasourcesList.datasources) {
        foreach ($ds in $datasourcesList.datasources) {
            if ($ds.name -like "traaaction_*") {
                $traaactionCount++
            }
            if ($ds.name -like "dub_*") {
                $dubCount++
            }
        }
    }
    
    Write-Host "  → Datasources traaaction_* trouvées: $traaactionCount" -ForegroundColor $(if ($traaactionCount -ge 14) { "Green" } else { "Yellow" })
    Write-Host "  → Datasources dub_* restantes: $dubCount" -ForegroundColor $(if ($dubCount -eq 0) { "Green" } else { "Yellow" })
    
    if ($traaactionCount -ge 14) {
        Write-Host "    ✅ Toutes les datasources traaaction_* sont déployées" -ForegroundColor Green
    } else {
        Write-Host "    ⚠️  Certaines datasources manquent ($traaactionCount/14)" -ForegroundColor Yellow
    }
    
    # Afficher la liste des datasources traaaction_*
    if ($traaactionCount -gt 0) {
        Write-Host ""
        Write-Host "  Datasources traaaction_* déployées:" -ForegroundColor Cyan
        foreach ($ds in $datasourcesList.datasources) {
            if ($ds.name -like "traaaction_*") {
                Write-Host "    - $($ds.name)" -ForegroundColor Gray
            }
        }
    }
} else {
    Write-Host "  ⚠️  Impossible de lister les datasources: $($listResult.Error)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# RÉSULTATS
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Déployées: $deployed" -ForegroundColor Green
Write-Host "Ignorées (déjà existantes): $skipped" -ForegroundColor Yellow
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($deployed -gt 0 -or $skipped -gt 0) {
    Write-Host "✅ Déploiement terminé !" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  PROCHAINES ÉTAPES:" -ForegroundColor Yellow
    Write-Host "  1. Vérifier dans Tinybird UI que toutes les datasources traaaction_* existent" -ForegroundColor Gray
    Write-Host "  2. Tester les endpoints track/lead et track/sale" -ForegroundColor Gray
    Write-Host "  3. Vérifier que les événements arrivent dans les nouvelles datasources" -ForegroundColor Gray
    Write-Host "  4. Une fois tout vérifié, supprimer les datasources dub_*" -ForegroundColor Gray
    Write-Host ""
}

Set-Location $ROOT


