# ============================================================================
#                    PHASE 6: TESTS COMPLETS
# ============================================================================
# Vérifier que tout fonctionne après les modifications
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"
$LOG = "$ROOT\PHASE6_TEST_RESULTS.txt"

if (Test-Path $LOG) { Remove-Item $LOG }

function Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] $Message"
    Add-Content -Path $LOG -Value $line
    Write-Host $Message
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 6: TESTS COMPLETS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

Log "========================================"
Log "PHASE 6: TESTS COMPLETS"
Log "========================================"
Log ""

# ============================================================================
# TEST 1: Vérifier packages package.json
# ============================================================================

Log "TEST 1: Vérifier packages package.json..."
$packages = @(
    "packages/utils/package.json",
    "packages/prisma/package.json",
    "packages/ui/package.json",
    "packages/email/package.json",
    "packages/embeds/react/package.json",
    "packages/embeds/core/package.json",
    "packages/tailwind-config/package.json"
)

$allOk = $true
foreach ($pkg in $packages) {
    if (Test-Path $pkg) {
        $content = Get-Content $pkg -Raw
        if ($content -match '@traaaction/') {
            Log "  ✅ $pkg - OK"
        } else {
            Log "  ❌ $pkg - PROBLÈME"
            $allOk = $false
        }
    } else {
        Log "  ⚠️  $pkg - INTROUVABLE"
        $allOk = $false
    }
}

Log ""

# ============================================================================
# TEST 2: Vérifier apps/web/package.json
# ============================================================================

Log "TEST 2: Vérifier apps/web/package.json..."
if (Test-Path "apps/web/package.json") {
    $content = Get-Content "apps/web/package.json" -Raw
    $dubCount = ($content | Select-String -Pattern '@dub/' -AllMatches).Matches.Count
    $traaactionCount = ($content | Select-String -Pattern '@traaaction/' -AllMatches).Matches.Count
    
    if ($dubCount -eq 0 -and $traaactionCount -gt 0) {
        Log "  ✅ apps/web/package.json - OK ($traaactionCount packages @traaaction/*)"
    } else {
        Log "  ❌ apps/web/package.json - PROBLÈME ($dubCount @dub/, $traaactionCount @traaaction/)"
        $allOk = $false
    }
} else {
    Log "  ⚠️  apps/web/package.json - INTROUVABLE"
    $allOk = $false
}

Log ""

# ============================================================================
# TEST 3: Vérifier publishableKey
# ============================================================================

Log "TEST 3: Vérifier publishableKey..."
$publishableKeyFiles = @(
    "apps/web/lib/auth/publishable-key.ts",
    "apps/web/app/app.traaaction.com/(dashboard)/[slug]/settings/analytics/publishable-key-form.tsx",
    "apps/web/app/api/workspaces/[idOrSlug]/route.ts"
)

foreach ($file in $publishableKeyFiles) {
    if (Test-Path $file) {
        $content = Get-Content $file -Raw
        $dubPk = ($content | Select-String -Pattern 'dub_pk_' -AllMatches).Matches.Count
        $traaactionPk = ($content | Select-String -Pattern 'traaaction_pk_' -AllMatches).Matches.Count
        
        if ($dubPk -eq 0 -and $traaactionPk -gt 0) {
            Log "  ✅ $file - OK"
        } else {
            Log "  ❌ $file - PROBLÈME ($dubPk dub_pk_, $traaactionPk traaaction_pk_)"
            $allOk = $false
        }
    } else {
        Log "  ⚠️  $file - INTROUVABLE"
        $allOk = $false
    }
}

Log ""

# ============================================================================
# TEST 4: Vérifier routes
# ============================================================================

Log "TEST 4: Vérifier routes..."
$routes = @(
    "apps/web/app/app.traaaction.com",
    "apps/web/app/(ee)/app.traaaction.com",
    "apps/web/app/(ee)/partners.traaaction.com",
    "apps/web/app/(ee)/admin.traaaction.com"
)

foreach ($route in $routes) {
    if (Test-Path $route) {
        Log "  ✅ $route - EXISTE"
    } else {
        Log "  ❌ $route - INTROUVABLE"
        $allOk = $false
    }
}

Log ""

# ============================================================================
# TEST 5: Vérifier références code
# ============================================================================

Log "TEST 5: Vérifier références code..."

$dubPackages = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern '@dub/' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|guides|tests' } |
  Measure-Object

$dubPk = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern 'dub_pk_' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

$dubApiError = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern 'DubApiError' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($dubPackages.Count -eq 0) {
    Log "  ✅ @dub/ packages: 0 occurrences"
} else {
    Log "  ⚠️  @dub/ packages: $($dubPackages.Count) occurrences restantes"
    $allOk = $false
}

if ($dubPk.Count -eq 0) {
    Log "  ✅ dub_pk_: 0 occurrences"
} else {
    Log "  ⚠️  dub_pk_: $($dubPk.Count) occurrences restantes"
    $allOk = $false
}

if ($dubApiError.Count -eq 0) {
    Log "  ✅ DubApiError: 0 occurrences"
} else {
    Log "  ⚠️  DubApiError: $($dubApiError.Count) occurrences restantes"
    $allOk = $false
}

Log ""

# ============================================================================
# RÉSULTATS
# ============================================================================

Log "========================================"
Log "RÉSULTATS"
Log "========================================"
Log ""

if ($allOk) {
    Log "✅ TOUS LES TESTS PASSÉS"
    Log ""
    Log "Prochaines étapes:"
    Log "  1. pnpm install"
    Log "  2. pnpm --filter '@traaaction/*' build"
    Log "  3. cd apps/web && pnpm build"
    Log "  4. Test manuel: pnpm dev"
} else {
    Log "⚠️  CERTAINS TESTS ONT ÉCHOUÉ"
    Log "   Vérifier les erreurs ci-dessus"
}

Log ""
Log "Log complet: $LOG"
Log ""

Set-Location $ROOT
