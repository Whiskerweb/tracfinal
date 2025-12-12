# ============================================================================
#                    PUSH VERS GITHUB - Whiskerweb/traction
# ============================================================================

$ErrorActionPreference = "Stop"
$REPO_URL = "https://github.com/Whiskerweb/traction.git"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PUSH VERS GITHUB" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Repository: $REPO_URL" -ForegroundColor Yellow
Write-Host ""

Set-Location $ROOT

# ============================================================================
# ÉTAPE 1: Vérifier/Configurer Remote
# ============================================================================

Write-Host "[1/4] 🔗 Configuration remote..." -ForegroundColor Yellow

$currentRemote = git remote get-url origin 2>&1

if ($LASTEXITCODE -eq 0 -and $currentRemote -match "Whiskerweb/traction") {
    Write-Host "      ✅ Remote déjà configuré correctement" -ForegroundColor Green
} else {
    Write-Host "      → Configuration du remote..." -ForegroundColor Gray
    
    # Supprimer l'ancien remote s'il existe
    git remote remove origin 2>$null
    
    # Ajouter le bon remote
    git remote add origin $REPO_URL
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "      ✅ Remote configuré: $REPO_URL" -ForegroundColor Green
    } else {
        Write-Host "      ❌ ERREUR: Impossible de configurer le remote" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# ============================================================================
# ÉTAPE 2: Vérifier branche
# ============================================================================

Write-Host "[2/4] 🌿 Vérification branche..." -ForegroundColor Yellow

$branch = git branch --show-current

if ($branch) {
    Write-Host "      ✅ Branche actuelle: $branch" -ForegroundColor Green
} else {
    Write-Host "      ⚠️  Aucune branche détectée, utilisation de 'main'" -ForegroundColor Yellow
    $branch = "main"
    git checkout -b main 2>$null
}

Write-Host ""

# ============================================================================
# ÉTAPE 3: Ajouter et Commit
# ============================================================================

Write-Host "[3/4] 📦 Ajout et commit des fichiers..." -ForegroundColor Yellow

# Ajouter tous les fichiers
git add -A

# Vérifier s'il y a des changements
$status = git status --porcelain

if ($status) {
    Write-Host "      → Fichiers modifiés détectés" -ForegroundColor Gray
    
    $commitMessage = @"
feat: SDK @traaaction/analytics complet + audit dépendances Dub

- ✅ Création package @traaaction/analytics (SDK tracking indépendant)
- ✅ Support publishableKey pour authentication workspace
- ✅ Fix process.env pour compatibilité browser
- ✅ Script standalone analytics.js pour hébergement autonome
- ✅ Documentation complète (PARCOURS_CLIENT_COMPLET.md, GUIDE_SETUP_COMPLET.md)
- ✅ Audit complet dépendances Dub (AUDIT_COMPLET_DEPENDANCES_DUB.md)
- ✅ Build scripts et guides de test
- ⚠️ TODO: Renommer packages @dub/* → @traaaction/* (Phase 1)
- ⚠️ TODO: Fixer publishableKey pour accepter traaaction_pk_ (Phase 2)
- ⚠️ TODO: Renommer routes Next.js app.dub.co → app.traaaction.com (Phase 3)
"@
    
    git commit -m $commitMessage
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "      ✅ Commit créé avec succès" -ForegroundColor Green
    } else {
        Write-Host "      ⚠️  Aucun changement à commiter (déjà à jour?)" -ForegroundColor Yellow
    }
} else {
    Write-Host "      ℹ️  Aucun changement détecté (déjà commité?)" -ForegroundColor Cyan
}

Write-Host ""

# ============================================================================
# ÉTAPE 4: Push vers GitHub
# ============================================================================

Write-Host "[4/4] 🚀 Push vers GitHub..." -ForegroundColor Yellow
Write-Host "      → Repository: $REPO_URL" -ForegroundColor Gray
Write-Host "      → Branche: $branch" -ForegroundColor Gray
Write-Host ""

# Push avec set-upstream si première fois
git push -u origin $branch

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  ✅ PUSH RÉUSSI !" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Repository: $REPO_URL" -ForegroundColor White
    Write-Host "Branche: $branch" -ForegroundColor White
    Write-Host ""
    Write-Host "Vérifier sur GitHub:" -ForegroundColor Yellow
    Write-Host "  https://github.com/Whiskerweb/traction" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "  ❌ ERREUR LORS DU PUSH" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Vérifier:" -ForegroundColor Yellow
    Write-Host "  1. Authentification GitHub (credentials)" -ForegroundColor White
    Write-Host "  2. Permissions sur le repository" -ForegroundColor White
    Write-Host "  3. Connexion internet" -ForegroundColor White
    Write-Host ""
    Write-Host "Pour push manuel:" -ForegroundColor Yellow
    Write-Host "  git push -u origin $branch" -ForegroundColor Gray
    Write-Host ""
    exit 1
}

Set-Location $ROOT
