# ============================================================================
#                    DÉPLOIEMENT DATASOURCES TINYBIRD
# ============================================================================
# Ce script déploie les datasources traaaction_* dans Tinybird
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Vérifier les variables d'environnement
$TINYBIRD_API_KEY = $env:TINYBIRD_API_KEY
$TINYBIRD_API_URL = $env:TINYBIRD_API_URL

if (-not $TINYBIRD_API_KEY -or -not $TINYBIRD_API_URL) {
    Write-Host ""
    Write-Host "❌ ERREUR: Variables d'environnement Tinybird manquantes" -ForegroundColor Red
    Write-Host ""
    Write-Host "Définissez les variables suivantes :" -ForegroundColor Yellow
    Write-Host "  \$env:TINYBIRD_API_KEY = 'votre-clé-api'" -ForegroundColor Yellow
    Write-Host "  \$env:TINYBIRD_API_URL = 'https://api.tinybird.co' (ou https://api.eu.tinybird.co)" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT DATASOURCES TINYBIRD" -ForegroundColor Cyan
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
        [string]$Body = ""
    )
    
    $headers = @{
        "Authorization" = "Bearer $TINYBIRD_API_KEY"
    }
    
    $url = "$TINYBIRD_API_URL$Endpoint"
    
    try {
        if ($Body) {
            $response = Invoke-RestMethod -Uri $url -Method $Method -Headers $headers -Body $Body -ContentType "text/plain"
        } else {
            $response = Invoke-RestMethod -Uri $url -Method $Method -Headers $headers
        }
        return $response
    } catch {
        Write-Host "  ❌ Erreur API: $($_.Exception.Message)" -ForegroundColor Red
        if ($_.ErrorDetails.Message) {
            Write-Host "  Détails: $($_.ErrorDetails.Message)" -ForegroundColor Red
        }
        return $null
    }
}

# Liste des datasources à déployer
$datasources = @(
    "packages\tinybird\datasources\traaaction_click_events.datasource",
    "packages\tinybird\datasources\traaaction_lead_events.datasource",
    "packages\tinybird\datasources\traaaction_sale_events.datasource"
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
    $response = Invoke-TinybirdAPI -Endpoint "/v0/datasources" -Body $content
    
    if ($response) {
        Write-Host "    ✅ Déployée avec succès" -ForegroundColor Green
        $deployed++
    } else {
        Write-Host "    ❌ Erreur lors du déploiement" -ForegroundColor Red
        $errors++
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Déployées: $deployed" -ForegroundColor Green
Write-Host "Ignorées: $skipped" -ForegroundColor Yellow
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($deployed -gt 0) {
    Write-Host "✅ Déploiement terminé !" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  Vérifiez dans votre dashboard Tinybird que les datasources sont créées." -ForegroundColor Yellow
    Write-Host ""
}

Set-Location $ROOT
