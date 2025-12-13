# ============================================================================
#                    MIGRATION TINYBIRD : dub_* → traaaction_*
# ============================================================================
# Ce script utilise l'API Tinybird pour :
# 1. Lister les datasources existantes (dub_*)
# 2. Récupérer leurs schémas
# 3. Créer de nouvelles datasources (traaaction_*)
# 4. (Optionnel) Migrer les données
# ============================================================================

$ErrorActionPreference = "Continue"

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
    Write-Host "Ou créez un fichier .env.local dans apps/web avec :" -ForegroundColor Yellow
    Write-Host "  TINYBIRD_API_KEY=votre-clé-api" -ForegroundColor Yellow
    Write-Host "  TINYBIRD_API_URL=https://api.tinybird.co" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MIGRATION TINYBIRD DATASOURCES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "API URL: $TINYBIRD_API_URL" -ForegroundColor Gray
Write-Host ""

# ============================================================================
# Fonction pour appeler l'API Tinybird
# ============================================================================

function Invoke-TinybirdAPI {
    param(
        [string]$Method = "GET",
        [string]$Endpoint = "",
        [hashtable]$Body = $null
    )
    
    $headers = @{
        "Authorization" = "Bearer $TINYBIRD_API_KEY"
        "Content-Type" = "application/json"
    }
    
    $url = "$TINYBIRD_API_URL$Endpoint"
    
    try {
        if ($Body) {
            $jsonBody = $Body | ConvertTo-Json -Depth 10
            $response = Invoke-RestMethod -Uri $url -Method $Method -Headers $headers -Body $jsonBody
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

# ============================================================================
# Étape 1: Lister les datasources existantes
# ============================================================================

Write-Host "Étape 1: Liste des datasources existantes..." -ForegroundColor Yellow
Write-Host ""

$datasources = Invoke-TinybirdAPI -Endpoint "/v0/datasources"

if (-not $datasources) {
    Write-Host "❌ Impossible de récupérer les datasources" -ForegroundColor Red
    exit 1
}

$dubDatasources = $datasources.datasources | Where-Object { $_.name -like "dub_*" }

if ($dubDatasources.Count -eq 0) {
    Write-Host "⚠️  Aucune datasource 'dub_*' trouvée" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Datasources existantes:" -ForegroundColor Gray
    foreach ($ds in $datasources.datasources) {
        Write-Host "  - $($ds.name)" -ForegroundColor Gray
    }
    exit 0
}

Write-Host "✅ $($dubDatasources.Count) datasources 'dub_*' trouvées:" -ForegroundColor Green
foreach ($ds in $dubDatasources) {
    Write-Host "  - $($ds.name)" -ForegroundColor Gray
}
Write-Host ""

# ============================================================================
# Étape 2: Récupérer les schémas et créer les nouvelles datasources
# ============================================================================

Write-Host "Étape 2: Création des nouvelles datasources 'traaaction_*'..." -ForegroundColor Yellow
Write-Host ""

$mappings = @{
    "dub_click_events" = "traaaction_click_events"
    "dub_lead_events" = "traaaction_lead_events"
    "dub_sale_events" = "traaaction_sale_events"
    "dub_click_events_mv" = "traaaction_click_events_mv"
    "dub_lead_events_mv" = "traaaction_lead_events_mv"
    "dub_sale_events_mv" = "traaaction_sale_events_mv"
    "dub_click_events_id" = "traaaction_click_events_id"
    "dub_links_metadata_latest" = "traaaction_links_metadata_latest"
    "dub_conversion_events_log" = "traaaction_conversion_events_log"
    "dub_import_error_logs" = "traaaction_import_error_logs"
    "dub_first_sale_mv" = "traaaction_first_sale_mv"
}

$created = 0
$skipped = 0
$errors = 0

foreach ($dubDs in $dubDatasources) {
    $oldName = $dubDs.name
    $newName = $mappings[$oldName]
    
    if (-not $newName) {
        # Générer un nom automatique si pas dans le mapping
        $newName = $oldName -replace "^dub_", "traaaction_"
    }
    
    Write-Host "  → $oldName → $newName" -ForegroundColor Cyan
    
    # Vérifier si la nouvelle datasource existe déjà
    $existing = $datasources.datasources | Where-Object { $_.name -eq $newName }
    if ($existing) {
        Write-Host "    ⚠️  Déjà existante, ignorée" -ForegroundColor Yellow
        $skipped++
        continue
    }
    
    # Récupérer le schéma de l'ancienne datasource
    $schemaResponse = Invoke-TinybirdAPI -Endpoint "/v0/datasources/$oldName"
    
    if (-not $schemaResponse) {
        Write-Host "    ❌ Impossible de récupérer le schéma" -ForegroundColor Red
        $errors++
        continue
    }
    
    # Extraire le schéma SQL
    $sqlSchema = $schemaResponse.sql
    
    if (-not $sqlSchema) {
        Write-Host "    ❌ Schéma SQL non trouvé" -ForegroundColor Red
        $errors++
        continue
    }
    
    # Remplacer le nom dans le schéma SQL
    $newSqlSchema = $sqlSchema -replace "CREATE TABLE\s+`?$oldName`?", "CREATE TABLE `$newName`"
    $newSqlSchema = $newSqlSchema -replace "ENGINE\s*=\s*MergeTree", "ENGINE = MergeTree"
    
    # Créer la nouvelle datasource via l'API
    # Note: L'API Tinybird nécessite généralement de créer via SQL
    # On va utiliser l'endpoint /v0/sql pour exécuter le CREATE TABLE
    
    $createResponse = Invoke-TinybirdAPI -Method "POST" -Endpoint "/v0/sql" -Body @{
        q = $newSqlSchema
    }
    
    if ($createResponse) {
        Write-Host "    ✅ Créée avec succès" -ForegroundColor Green
        $created++
    } else {
        Write-Host "    ❌ Erreur lors de la création" -ForegroundColor Red
        $errors++
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Créées: $created" -ForegroundColor Green
Write-Host "Ignorées (déjà existantes): $skipped" -ForegroundColor Yellow
Write-Host "Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

if ($created -gt 0) {
    Write-Host "✅ Migration terminée !" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  PROCHAINES ÉTAPES:" -ForegroundColor Yellow
    Write-Host "  1. Vérifier que les nouvelles datasources sont créées dans Tinybird" -ForegroundColor Yellow
    Write-Host "  2. (Optionnel) Migrer les données depuis les anciennes datasources" -ForegroundColor Yellow
    Write-Host "  3. Tester les endpoints track/lead et track/sale" -ForegroundColor Yellow
    Write-Host ""
}
