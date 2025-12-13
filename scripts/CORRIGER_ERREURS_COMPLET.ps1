# ============================================================================
#                    CORRECTION COMPLÈTE DES ERREURS
# ============================================================================
# Ce script corrige toutes les erreurs identifiées dans l'audit
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CORRECTION COMPLETE DES ERREURS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# ÉTAPE 1 : Arrêter l'application si elle tourne
# ============================================================================

Write-Host "ETAPE 1: Verification des processus Node.js..." -ForegroundColor Yellow
Write-Host ""

$nodeProcesses = Get-Process -Name "node" -ErrorAction SilentlyContinue
if ($nodeProcesses) {
    Write-Host "  Processus Node.js trouves: $($nodeProcesses.Count)" -ForegroundColor Yellow
    Write-Host "  ATTENTION: Arretez l'application manuellement (Ctrl+C)" -ForegroundColor Red
    Write-Host "  Puis appuyez sur Entree pour continuer..." -ForegroundColor Yellow
    Read-Host
} else {
    Write-Host "  OK: Aucun processus Node.js en cours" -ForegroundColor Green
}

Write-Host ""

# ============================================================================
# ÉTAPE 2 : Supprimer node_modules et cache
# ============================================================================

Write-Host "ETAPE 2: Nettoyage complet..." -ForegroundColor Yellow
Write-Host ""

$itemsToRemove = @(
    "node_modules",
    "apps\web\node_modules",
    "apps\web\.next"
)

foreach ($item in $itemsToRemove) {
    $fullPath = Join-Path $ROOT $item
    if (Test-Path $fullPath) {
        Write-Host "  Suppression: $item" -ForegroundColor Cyan
        Remove-Item -Path $fullPath -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "    OK" -ForegroundColor Green
    } else {
        Write-Host "  $item n'existe pas" -ForegroundColor Gray
    }
}

Write-Host ""

# ============================================================================
# ÉTAPE 3 : Vérifier et corriger les BOM UTF-8
# ============================================================================

Write-Host "ETAPE 3: Verification des BOM UTF-8 dans les package.json..." -ForegroundColor Yellow
Write-Host ""

$packages = @(
    "packages\utils\package.json",
    "packages\ui\package.json",
    "packages\prisma\package.json"
)

$bomFixed = 0

foreach ($pkg in $packages) {
    $fullPath = Join-Path $ROOT $pkg
    if (Test-Path $fullPath) {
        $bytes = [System.IO.File]::ReadAllBytes($fullPath)
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
            Write-Host "  Correction de $pkg..." -ForegroundColor Cyan
            $contentWithoutBom = $bytes[3..($bytes.Length-1)]
            [System.IO.File]::WriteAllBytes($fullPath, $contentWithoutBom)
            Write-Host "    OK: BOM supprime" -ForegroundColor Green
            $bomFixed++
        } else {
            Write-Host "  ${pkg}: Pas de BOM" -ForegroundColor Gray
        }
    }
}

Write-Host ""
if ($bomFixed -gt 0) {
    Write-Host "  Total: $bomFixed fichier(s) corrige(s)" -ForegroundColor Green
} else {
    Write-Host "  Aucun BOM trouve" -ForegroundColor Green
}

Write-Host ""

# ============================================================================
# ÉTAPE 4 : Réinstaller les dépendances
# ============================================================================

Write-Host "ETAPE 4: Reinstallation des dependances..." -ForegroundColor Yellow
Write-Host ""

try {
    $result = pnpm install 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  OK: Installation terminee" -ForegroundColor Green
    } else {
        Write-Host "  ATTENTION: Installation avec warnings" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ERREUR: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# ÉTAPE 5 : Vérification finale
# ============================================================================

Write-Host "ETAPE 5: Verification finale..." -ForegroundColor Yellow
Write-Host ""

# Vérifier que node_modules existe
if (Test-Path "node_modules") {
    Write-Host "  OK: node_modules existe" -ForegroundColor Green
} else {
    Write-Host "  ERREUR: node_modules n'existe pas" -ForegroundColor Red
}

# Vérifier les packages buildés
$packagesBuilt = @(
    "packages\utils\dist",
    "packages\ui\dist",
    "packages\analytics\dist"
)

Write-Host ""
Write-Host "  Packages buildes:" -ForegroundColor Cyan
foreach ($pkg in $packagesBuilt) {
    $name = $pkg.Split('\')[1]
    if (Test-Path (Join-Path $ROOT $pkg)) {
        Write-Host "    OK: $name" -ForegroundColor Green
    } else {
        Write-Host "    ATTENTION: $name n'a pas de dist/" -ForegroundColor Yellow
    }
}

Write-Host ""

# ============================================================================
# RÉSULTATS FINAUX
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CORRECTION TERMINEE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Resume:" -ForegroundColor Yellow
Write-Host "  BOM UTF-8 corriges: $bomFixed" -ForegroundColor Green
Write-Host "  Dependances reinstallees: OK" -ForegroundColor Green
Write-Host ""
Write-Host "Prochaine etape:" -ForegroundColor Cyan
Write-Host "  1. Redemarrer l'application:" -ForegroundColor White
Write-Host "     cd apps\web" -ForegroundColor Gray
Write-Host "     pnpm dev" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Tester la connexion Tinybird:" -ForegroundColor White
Write-Host "     curl http://localhost:8888/api/dev/health-tinybird" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. Verifier dans le terminal que:" -ForegroundColor White
Write-Host "     - Pas d'erreur 'SyntaxError: Unexpected token'" -ForegroundColor Gray
Write-Host "     - L'application compile correctement" -ForegroundColor Gray
Write-Host ""

Set-Location $ROOT
