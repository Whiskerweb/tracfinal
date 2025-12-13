# ============================================================================
#                    CRÉER NOUVEAU WORKSPACE TINYBIRD
# ============================================================================
# Ce script guide la création d'un nouveau workspace Tinybird
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CRÉATION NOUVEAU WORKSPACE TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

Write-Host "📋 INSTRUCTIONS POUR CRÉER UN NOUVEAU WORKSPACE:" -ForegroundColor Yellow
Write-Host ""
Write-Host "ÉTAPE 1 : Créer le workspace via l'interface web" -ForegroundColor Cyan
Write-Host "  1. Aller sur https://cloud.tinybird.co" -ForegroundColor Gray
Write-Host "  2. Se connecter avec votre compte" -ForegroundColor Gray
Write-Host "  3. Cliquer sur 'Create Workspace' ou 'New Workspace'" -ForegroundColor Gray
Write-Host "  4. Nom : traaaction (ou traaaction-analytics)" -ForegroundColor Gray
Write-Host "  5. Région : EU (Europe) → gcp-europe-west2" -ForegroundColor Gray
Write-Host "  6. Cliquer sur 'Create'" -ForegroundColor Gray
Write-Host ""

Write-Host "ÉTAPE 2 : Récupérer le nouveau token admin" -ForegroundColor Cyan
Write-Host "  1. Dans le nouveau workspace, aller dans 'Settings' → 'Tokens'" -ForegroundColor Gray
Write-Host "  2. Trouver le token Admin (ou créer un nouveau token admin)" -ForegroundColor Gray
Write-Host "  3. Copier le token complet" -ForegroundColor Gray
Write-Host ""

Write-Host "ÉTAPE 3 : Configurer la CLI avec le nouveau token" -ForegroundColor Cyan
Write-Host "  Tapez dans le terminal :" -ForegroundColor Gray
Write-Host "    `$env:TB_TOKEN = 'VOTRE_NOUVEAU_TOKEN_ADMIN'" -ForegroundColor White
Write-Host "    `$env:TB_HOST = 'https://api.eu.tinybird.co'" -ForegroundColor White
Write-Host "    tb workspace" -ForegroundColor White
Write-Host ""

Write-Host "ÉTAPE 4 : Déployer les datasources traaaction_*" -ForegroundColor Cyan
Write-Host "  Option A : Via l'interface web (RECOMMANDÉ si CLI ne fonctionne pas)" -ForegroundColor Gray
Write-Host "    - Aller sur https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Gray
Write-Host "    - Utiliser CONTENU_DATASOURCES_TINYBIRD.md pour copier-coller" -ForegroundColor Gray
Write-Host ""
Write-Host "  Option B : Via CLI (si SSL fonctionne)" -ForegroundColor Gray
Write-Host "    - Voir GUIDE_NOUVEAU_WORKSPACE_TINYBIRD.md pour les commandes" -ForegroundColor Gray
Write-Host ""

Write-Host "ÉTAPE 5 : Mettre à jour les variables d'environnement" -ForegroundColor Cyan
Write-Host "  Dans apps/web/.env.local, mettre à jour :" -ForegroundColor Gray
Write-Host "    TINYBIRD_API_KEY=VOTRE_NOUVEAU_TOKEN_ADMIN" -ForegroundColor White
Write-Host "    TINYBIRD_API_URL=https://api.eu.tinybird.co" -ForegroundColor White
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  VÉRIFICATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Après avoir créé le workspace et récupéré le token, tapez :" -ForegroundColor Yellow
Write-Host ""
Write-Host "  `$env:TB_TOKEN = 'VOTRE_NOUVEAU_TOKEN'" -ForegroundColor White
Write-Host "  `$env:TB_HOST = 'https://api.eu.tinybird.co'" -ForegroundColor White
Write-Host "  tb workspace" -ForegroundColor White
Write-Host "  tb datasource ls" -ForegroundColor White
Write-Host ""

Write-Host "Si la CLI ne fonctionne pas (problème SSL), utilisez l'interface web :" -ForegroundColor Yellow
Write-Host "  https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT


