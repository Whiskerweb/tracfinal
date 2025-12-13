# ============================================================================
#                    DÉPLOIEMENT TINYBIRD VIA CLI (tb push)
# ============================================================================
# Ce script déploie toutes les datasources traaaction_* via tb push
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Tokens Tinybird
$WORKSPACE_ADMIN_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$TINYBIRD_API_URL = "https://api.eu.tinybird.co"  # EU region (gcp-europe-west2)

# Configurer les variables d'environnement pour la CLI
$env:TB_TOKEN = $WORKSPACE_ADMIN_TOKEN
$env:TB_HOST = $TINYBIRD_API_URL

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT TINYBIRD VIA CLI" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "API URL: $TINYBIRD_API_URL" -ForegroundColor Gray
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
    exit 1
}

Write-Host "✅ CLI Tinybird détectée" -ForegroundColor Green
Write-Host ""

# ============================================================================
# ÉTAPE 1 : Créer le token traaaction_tinybird_token
# ============================================================================

Write-Host "ÉTAPE 1 : Création du token traaaction_tinybird_token..." -ForegroundColor Yellow
Write-Host ""

try {
    Write-Host "  → Création du token..." -ForegroundColor Cyan
    $tokenResult = & tb token create static traaaction_tinybird_token --scope datasources:write,datasources:read 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Token créé avec succès" -ForegroundColor Green
    } else {
        $output = $tokenResult -join "`n"
        if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "409") {
            Write-Host "    ⚠️  Token déjà existant, ignoré" -ForegroundColor Yellow
        } else {
            Write-Host "    ⚠️  Erreur (peut-être déjà existant): $output" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "    ⚠️  Erreur lors de la création du token: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "    (On continue quand même...)" -ForegroundColor Gray
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Déployer toutes les datasources traaaction_* avec tb push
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
    
    # Utiliser tb push pour déployer
    try {
        $result = & tb push $dsFile 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Déployée avec succès" -ForegroundColor Green
            $deployed++
        } else {
            # Vérifier si c'est une erreur "déjà existante"
            $output = $result -join "`n"
            if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "name already" -or $output -match "409") {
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

# ============================================================================
# ÉTAPE 3 : Vérifier que toutes les datasources sont créées
# ============================================================================

Write-Host "ÉTAPE 3 : Vérification des datasources..." -ForegroundColor Yellow
Write-Host ""

try {
    $listResult = & tb datasource ls 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        $output = $listResult -join "`n"
        
        # Compter les datasources traaaction_* et dub_*
        $traaactionCount = ([regex]::Matches($output, "traaaction_")).Count
        $dubCount = ([regex]::Matches($output, "dub_")).Count
        
        Write-Host "  → Datasources traaaction_* trouvées: $traaactionCount" -ForegroundColor $(if ($traaactionCount -ge 14) { "Green" } else { "Yellow" })
        Write-Host "  → Datasources dub_* restantes: $dubCount" -ForegroundColor $(if ($dubCount -eq 0) { "Green" } else { "Yellow" })
        
        if ($traaactionCount -ge 14) {
            Write-Host "    ✅ Toutes les datasources traaaction_* sont déployées" -ForegroundColor Green
        } else {
            Write-Host "    ⚠️  Certaines datasources manquent ($traaactionCount/14)" -ForegroundColor Yellow
        }
        
        # Extraire et afficher la liste des datasources traaaction_*
        $lines = $output -split "`n"
        $traaactionList = $lines | Where-Object { $_ -match "traaaction_" }
        if ($traaactionList.Count -gt 0) {
            Write-Host ""
            Write-Host "  Datasources traaaction_* déployées:" -ForegroundColor Cyan
            foreach ($line in $traaactionList) {
                $name = ($line -split '\s+')[0]
                Write-Host "    - $name" -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "  ⚠️  Impossible de lister les datasources" -ForegroundColor Yellow
        Write-Host "  Sortie: $($listResult -join '`n')" -ForegroundColor Gray
    }
} catch {
    Write-Host "  ⚠️  Erreur lors de la vérification: $($_.Exception.Message)" -ForegroundColor Yellow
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
    Write-Host "  4. Une fois tout vérifié, supprimer les datasources dub_* avec:" -ForegroundColor Gray
    Write-Host "     tb datasource rm <nom_datasource>" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Pour supprimer le token dub_tinybird_token:" -ForegroundColor Gray
    Write-Host "    tb token rm dub_tinybird_token" -ForegroundColor Gray
    Write-Host ""
}

Set-Location $ROOT


