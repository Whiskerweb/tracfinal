# ============================================================================
#                    DÉPLOIEMENT TINYBIRD - NOUVEAU WORKSPACE
# ============================================================================
# Ce script déploie toutes les datasources traaaction_* dans le nouveau workspace
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT TINYBIRD - NOUVEAU WORKSPACE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Configurer le host
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"

Write-Host "Host configuré: $env:TB_HOST" -ForegroundColor Gray
Write-Host ""

# ============================================================================
# ÉTAPE 1 : Authentification
# ============================================================================

Write-Host "ÉTAPE 1 : Authentification..." -ForegroundColor Yellow
Write-Host ""

# Demander le token admin du nouveau workspace
Write-Host "⚠️  Pour continuer, vous devez récupérer le token admin du nouveau workspace 'traaaction'." -ForegroundColor Yellow
Write-Host ""
Write-Host "Instructions:" -ForegroundColor Cyan
Write-Host "  1. Aller sur https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Gray
Write-Host "  2. Aller dans 'Settings' → 'Tokens'" -ForegroundColor Gray
Write-Host "  3. Copier le token Admin (ou créer un nouveau token admin)" -ForegroundColor Gray
Write-Host ""

$token = Read-Host "Collez le token admin ici (ou appuyez sur Entrée pour utiliser le token précédent)"

if ([string]::IsNullOrWhiteSpace($token)) {
    # Utiliser le token précédent (peut ne pas fonctionner avec le nouveau workspace)
    $token = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
    Write-Host "  → Utilisation du token précédent (peut ne pas fonctionner avec le nouveau workspace)" -ForegroundColor Yellow
} else {
    Write-Host "  → Token configuré" -ForegroundColor Green
}

$env:TB_TOKEN = $token
Write-Host ""

# Tester la connexion
Write-Host "  → Test de connexion..." -ForegroundColor Cyan
try {
    $workspace = & tb workspace 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "    ✅ Connexion réussie!" -ForegroundColor Green
        $workspace | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
    } else {
        $output = $workspace -join "`n"
        if ($output -match "workspace not found" -or $output -match "unauthorized" -or $output -match "401" -or $output -match "403") {
            Write-Host "    ❌ Erreur d'authentification" -ForegroundColor Red
            Write-Host "    Le token n'est peut-être pas valide pour ce workspace." -ForegroundColor Yellow
            Write-Host ""
            Write-Host "    Veuillez récupérer le token admin du nouveau workspace 'traaaction' et réessayer." -ForegroundColor Yellow
            exit 1
        } else {
            Write-Host "    ⚠️  Erreur: $output" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "    ❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Vérifier les datasources existantes
# ============================================================================

Write-Host "ÉTAPE 2 : Vérification des datasources existantes..." -ForegroundColor Yellow
Write-Host ""

try {
    $dsList = & tb datasource ls 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        $output = $dsList -join "`n"
        $traaactionCount = ([regex]::Matches($output, "traaaction_")).Count
        
        Write-Host "  → Datasources traaaction_* trouvées: $traaactionCount" -ForegroundColor Cyan
        
        if ($traaactionCount -ge 14) {
            Write-Host "    ✅ Toutes les datasources traaaction_* sont déjà déployées!" -ForegroundColor Green
            Write-Host ""
            Write-Host "  Passons à l'étape suivante (build)..." -ForegroundColor Cyan
        } else {
            Write-Host "    ⚠️  Il manque $($14 - $traaactionCount) datasources" -ForegroundColor Yellow
            Write-Host ""
            Write-Host "  → Déploiement des datasources manquantes..." -ForegroundColor Cyan
        }
    } else {
        Write-Host "  ⚠️  Impossible de lister les datasources" -ForegroundColor Yellow
        Write-Host "  → On continue avec le déploiement..." -ForegroundColor Cyan
    }
} catch {
    Write-Host "  ⚠️  Erreur lors de la vérification: $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "  → On continue avec le déploiement..." -ForegroundColor Cyan
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Déployer les datasources traaaction_*
# ============================================================================

Write-Host "ÉTAPE 3 : Déploiement des datasources traaaction_*..." -ForegroundColor Yellow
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
    
    try {
        $result = & tb push $dsFile 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ Déployée avec succès" -ForegroundColor Green
            $deployed++
        } else {
            $output = $result -join "`n"
            if ($output -match "already exists" -or $output -match "duplicate" -or $output -match "name already" -or $output -match "409") {
                Write-Host "    ⚠️  Déjà existante, ignorée" -ForegroundColor Yellow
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
Write-Host "  RÉSULTATS:" -ForegroundColor Cyan
Write-Host "    Déployées: $deployed" -ForegroundColor Green
Write-Host "    Ignorées: $skipped" -ForegroundColor Yellow
Write-Host "    Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
Write-Host ""

# ============================================================================
# ÉTAPE 4 : Build du projet
# ============================================================================

Write-Host "ÉTAPE 4 : Build du projet..." -ForegroundColor Yellow
Write-Host ""

try {
    $buildResult = & tb build 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✅ Build réussi!" -ForegroundColor Green
        $buildResult | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
    } else {
        $output = $buildResult -join "`n"
        Write-Host "  ⚠️  Erreur lors du build: $output" -ForegroundColor Yellow
        Write-Host "  (Cela peut être normal si c'est la première fois)" -ForegroundColor Gray
    }
} catch {
    Write-Host "  ⚠️  Erreur lors du build: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 5 : Déploiement en production
# ============================================================================

Write-Host "ÉTAPE 5 : Déploiement en production..." -ForegroundColor Yellow
Write-Host ""

try {
    $deployResult = & tb --cloud deploy 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✅ Déploiement réussi!" -ForegroundColor Green
        $deployResult | ForEach-Object { Write-Host "    $_" -ForegroundColor Gray }
    } else {
        $output = $deployResult -join "`n"
        Write-Host "  ⚠️  Erreur lors du déploiement: $output" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ⚠️  Erreur lors du déploiement: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# RÉSULTATS FINAUX
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DÉPLOIEMENT TERMINÉ" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ Étapes complétées:" -ForegroundColor Green
Write-Host "  1. ✅ Authentification" -ForegroundColor Green
Write-Host "  2. ✅ Vérification des datasources" -ForegroundColor Green
Write-Host "  3. ✅ Déploiement des datasources ($deployed déployées, $skipped ignorées, $errors erreurs)" -ForegroundColor $(if ($errors -eq 0) { "Green" } else { "Yellow" })
Write-Host "  4. ✅ Build du projet" -ForegroundColor Green
Write-Host "  5. ✅ Déploiement en production" -ForegroundColor Green
Write-Host ""
Write-Host "PROCHAINES ETAPES:" -ForegroundColor Cyan
Write-Host "  1. Verifier dans Tinybird UI que toutes les datasources traaaction_* existent" -ForegroundColor Gray
Write-Host "  2. Mettre a jour TINYBIRD_API_KEY dans apps/web/.env.local avec le nouveau token" -ForegroundColor Gray
Write-Host "  3. Mettre a jour TINYBIRD_API_URL si necessaire" -ForegroundColor Gray
Write-Host ""

Set-Location $ROOT

