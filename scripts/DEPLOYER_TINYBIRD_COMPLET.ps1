# ============================================================================
#                    DÉPLOIEMENT COMPLET TINYBIRD
# ============================================================================
# Ce script déploie toutes les datasources et pipes traaaction_* vers Tinybird
# et supprime les anciennes datasources dub_* si elles existent
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DEPLOIEMENT COMPLET TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Configurer le host
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"

Write-Host "Host: $env:TB_HOST" -ForegroundColor Gray
Write-Host ""

# ============================================================================
# ÉTAPE 1 : Vérifier l'authentification
# ============================================================================

Write-Host "ETAPE 1: Verification de l'authentification..." -ForegroundColor Yellow
Write-Host ""

try {
    $workspace = & tb workspace 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK: Authentifie" -ForegroundColor Green
        $workspace | Select-Object -First 3 | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
    } else {
        $output = $workspace -join "`n"
        if ($output -match "workspace not found" -or $output -match "unauthorized" -or $output -match "401" -or $output -match "403") {
            Write-Host "  ERREUR: Non authentifie" -ForegroundColor Red
            Write-Host ""
            Write-Host "  Authentifiez-vous avec:" -ForegroundColor Yellow
            Write-Host "    tb login --host https://api.europe-west2.gcp.tinybird.co" -ForegroundColor White
            Write-Host ""
            Write-Host "  OU configurez le token:" -ForegroundColor Yellow
            Write-Host "    `$env:TB_TOKEN = 'VOTRE_TOKEN_ADMIN'" -ForegroundColor White
            Write-Host ""
            exit 1
        } else {
            Write-Host "  ATTENTION: $output" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ERREUR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Lister les datasources existantes dans Tinybird
# ============================================================================

Write-Host "ETAPE 2: Liste des datasources existantes dans Tinybird..." -ForegroundColor Yellow
Write-Host ""

try {
    $dsList = & tb datasource ls 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        $output = $dsList -join "`n"
        $dubCount = ([regex]::Matches($output, "dub_")).Count
        $traaactionCount = ([regex]::Matches($output, "traaaction_")).Count
        
        Write-Host "  Datasources dub_*: $dubCount" -ForegroundColor $(if ($dubCount -eq 0) { "Green" } else { "Yellow" })
        Write-Host "  Datasources traaaction_*: $traaactionCount" -ForegroundColor $(if ($traaactionCount -ge 14) { "Green" } else { "Yellow" })
        
        if ($dubCount -gt 0) {
            Write-Host ""
            Write-Host "  ATTENTION: Des datasources dub_* existent encore dans Tinybird" -ForegroundColor Yellow
            Write-Host "  Elles seront supprimees apres le deploiement des traaaction_*" -ForegroundColor Gray
        }
    } else {
        Write-Host "  ATTENTION: Impossible de lister les datasources" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ATTENTION: Erreur lors de la liste: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Déployer toutes les datasources traaaction_*
# ============================================================================

Write-Host "ETAPE 3: Deploiement des datasources traaaction_*..." -ForegroundColor Yellow
Write-Host ""

$datasourcesDir = "packages\tinybird\datasources"
$datasources = Get-ChildItem -Path $datasourcesDir -Filter "traaaction_*.datasource" -ErrorAction SilentlyContinue

if (-not $datasources) {
    Write-Host "  ERREUR: Aucun fichier traaaction_*.datasource trouve" -ForegroundColor Red
    exit 1
}

Write-Host "  Fichiers trouves: $($datasources.Count)" -ForegroundColor Cyan
Write-Host ""

$deployed = 0
$skipped = 0
$errors = 0

foreach ($file in $datasources) {
    Write-Host "  Deploiement: $($file.Name)" -ForegroundColor Cyan
    
    try {
        $result = & tb push $file.FullName 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    OK" -ForegroundColor Green
            $deployed++
        } else {
            $output = $result -join "`n"
            if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "name already" -or $output -match "409") {
                Write-Host "    Deja existante" -ForegroundColor Yellow
                $skipped++
            } else {
                Write-Host "    ERREUR: $output" -ForegroundColor Red
                $errors++
            }
        }
    } catch {
        Write-Host "    ERREUR: $($_.Exception.Message)" -ForegroundColor Red
        $errors++
    }
}

Write-Host ""
Write-Host "  Resultats: $deployed deployees, $skipped ignorees, $errors erreurs" -ForegroundColor $(if ($errors -eq 0) { "Green" } else { "Yellow" })
Write-Host ""

# ============================================================================
# ÉTAPE 4 : Déployer tous les pipes
# ============================================================================

Write-Host "ETAPE 4: Deploiement des pipes..." -ForegroundColor Yellow
Write-Host ""

$pipesDir = "packages\tinybird\pipes"
$pipes = Get-ChildItem -Path $pipesDir -Filter "*.pipe" -ErrorAction SilentlyContinue

if ($pipes) {
    Write-Host "  Fichiers trouves: $($pipes.Count)" -ForegroundColor Cyan
    Write-Host ""
    
    $deployedPipes = 0
    $skippedPipes = 0
    $errorsPipes = 0
    
    foreach ($file in $pipes) {
        Write-Host "  Deploiement: $($file.Name)" -ForegroundColor Cyan
        
        try {
            $result = & tb push $file.FullName 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "    OK" -ForegroundColor Green
                $deployedPipes++
            } else {
                $output = $result -join "`n"
                if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "409") {
                    Write-Host "    Deja existant" -ForegroundColor Yellow
                    $skippedPipes++
                } else {
                    Write-Host "    ERREUR: $output" -ForegroundColor Red
                    $errorsPipes++
                }
            }
        } catch {
            Write-Host "    ERREUR: $($_.Exception.Message)" -ForegroundColor Red
            $errorsPipes++
        }
    }
    
    Write-Host ""
    Write-Host "  Resultats: $deployedPipes deployes, $skippedPipes ignores, $errorsPipes erreurs" -ForegroundColor $(if ($errorsPipes -eq 0) { "Green" } else { "Yellow" })
} else {
    Write-Host "  Aucun fichier .pipe trouve" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 5 : Supprimer les datasources dub_* (si elles existent)
# ============================================================================

Write-Host "ETAPE 5: Suppression des datasources dub_* (si elles existent)..." -ForegroundColor Yellow
Write-Host ""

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
$skippedDelete = 0
$errorsDelete = 0

foreach ($dsName in $dubDatasources) {
    Write-Host "  Suppression: $dsName" -ForegroundColor Cyan
    
    try {
        $result = & tb datasource drop $dsName --yes 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    Supprimee" -ForegroundColor Green
            $deleted++
        } else {
            $output = $result -join "`n"
            if ($output -match "not found" -or $output -match "does not exist" -or $output -match "404") {
                Write-Host "    N'existe pas" -ForegroundColor Gray
                $skippedDelete++
            } else {
                Write-Host "    ERREUR: $output" -ForegroundColor Red
                $errorsDelete++
            }
        }
    } catch {
        Write-Host "    ERREUR: $($_.Exception.Message)" -ForegroundColor Red
        $errorsDelete++
    }
}

Write-Host ""
Write-Host "  Resultats: $deleted supprimees, $skippedDelete ignorees, $errorsDelete erreurs" -ForegroundColor $(if ($errorsDelete -eq 0) { "Green" } else { "Yellow" })
Write-Host ""

# ============================================================================
# RÉSULTATS FINAUX
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DEPLOIEMENT TERMINE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Datasources:" -ForegroundColor Cyan
Write-Host "  Deployees: $deployed" -ForegroundColor Green
Write-Host "  Ignorees: $skipped" -ForegroundColor Yellow
Write-Host "  Erreurs: $errors" -ForegroundColor $(if ($errors -eq 0) { "Green" } else { "Red" })
Write-Host ""
Write-Host "Pipes:" -ForegroundColor Cyan
Write-Host "  Deployes: $deployedPipes" -ForegroundColor Green
Write-Host "  Ignores: $skippedPipes" -ForegroundColor Yellow
Write-Host "  Erreurs: $errorsPipes" -ForegroundColor $(if ($errorsPipes -eq 0) { "Green" } else { "Red" })
Write-Host ""
Write-Host "Nettoyage:" -ForegroundColor Cyan
Write-Host "  Supprimees: $deleted" -ForegroundColor Green
Write-Host "  Ignorees: $skippedDelete" -ForegroundColor Yellow
Write-Host "  Erreurs: $errorsDelete" -ForegroundColor $(if ($errorsDelete -eq 0) { "Green" } else { "Red" })
Write-Host ""

# Vérification finale
Write-Host "Verification finale..." -ForegroundColor Yellow
try {
    $finalList = & tb datasource ls 2>&1
    if ($LASTEXITCODE -eq 0) {
        $output = $finalList -join "`n"
        $finalDubCount = ([regex]::Matches($output, "dub_")).Count
        $finalTraaactionCount = ([regex]::Matches($output, "traaaction_")).Count
        
        Write-Host "  Datasources dub_* restantes: $finalDubCount" -ForegroundColor $(if ($finalDubCount -eq 0) { "Green" } else { "Yellow" })
        Write-Host "  Datasources traaaction_*: $finalTraaactionCount" -ForegroundColor $(if ($finalTraaactionCount -ge 14) { "Green" } else { "Yellow" })
    }
} catch {
    Write-Host "  Impossible de verifier" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Verifiez dans Tinybird UI:" -ForegroundColor Yellow
Write-Host "  https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

