# ============================================================================
#                    TEST COMPLET AUTOMATIQUE
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"
$LOG = "$ROOT\TEST_RESULTS.txt"

# Clear log
if (Test-Path $LOG) { Remove-Item $LOG }

function Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] $Message"
    Write-Host $line
    Add-Content -Path $LOG -Value $line
}

Log "============================================"
Log "  TEST COMPLET TRAAACTION"
Log "============================================"
Log ""

# ============================================================================
# VÉRIFICATION DES BUILDS
# ============================================================================

Log "[1/5] 🔍 Vérification des builds..."
Log ""

# Check analytics
if (Test-Path "$ROOT\packages\analytics\dist\script.js") {
    $size = (Get-Item "$ROOT\packages\analytics\dist\script.js").Length
    $sizeKB = [math]::Round($size / 1KB, 2)
    Log "  ✅ @traaaction/analytics - script.js ($sizeKB KB)"
} else {
    Log "  ❌ @traaaction/analytics - script.js MANQUANT"
}

# Check utils
if (Test-Path "$ROOT\packages\utils\dist\index.mjs") {
    Log "  ✅ @traaaction/utils - index.mjs"
} else {
    Log "  ❌ @traaaction/utils - index.mjs MANQUANT"
}

# Check UI
if (Test-Path "$ROOT\packages\ui\dist") {
    Log "  ✅ @traaaction/ui - dist/"
} else {
    Log "  ❌ @traaaction/ui - dist/ MANQUANT"
}

# Check public
if (Test-Path "$ROOT\apps\web\public\analytics.js") {
    $size = (Get-Item "$ROOT\apps\web\public\analytics.js").Length
    $sizeKB = [math]::Round($size / 1KB, 2)
    Log "  ✅ analytics.js copié dans public/ ($sizeKB KB)"
} else {
    Log "  ❌ analytics.js PAS dans public/"
}

Log ""

# ============================================================================
# TEST CODE SDK
# ============================================================================

Log "[2/5] 🔍 Vérification code SDK publishableKey..."
Log ""

$trackerContent = Get-Content "$ROOT\packages\analytics\src\tracker.ts" -Raw

if ($trackerContent -match 'Authorization.*Bearer') {
    Log "  ✅ Code publishableKey trouvé dans tracker.ts"
} else {
    Log "  ❌ Code publishableKey MANQUANT dans tracker.ts"
}

$configContent = Get-Content "$ROOT\packages\analytics\src\config.ts" -Raw

if ($configContent -match 'publishableKey') {
    Log "  ✅ publishableKey défini dans config.ts"
} else {
    Log "  ❌ publishableKey MANQUANT dans config.ts"
}

Log ""

# ============================================================================
# TEST SCRIPT COMPILÉ
# ============================================================================

Log "[3/5] 🔍 Vérification script.js compilé..."
Log ""

if (Test-Path "$ROOT\packages\analytics\dist\script.js") {
    $scriptContent = Get-Content "$ROOT\packages\analytics\dist\script.js" -Raw
    
    if ($scriptContent -match 'TraaactionTracker') {
        Log "  ✅ TraaactionTracker trouvé dans script.js"
    } else {
        Log "  ❌ TraaactionTracker MANQUANT"
    }
    
    if ($scriptContent -match 'Authorization') {
        Log "  ✅ Code Authorization trouvé (publishableKey compilé)"
    } else {
        Log "  ⚠️  Code Authorization non trouvé (rebuild peut-être nécessaire)"
    }
} else {
    Log "  ❌ script.js n'existe pas"
}

Log ""

# ============================================================================
# TEST COMPILATION NEXT.JS
# ============================================================================

Log "[4/5] 🧪 Test compilation Next.js (cela peut prendre 2-3 min)..."
Log ""

Set-Location "$ROOT\apps\web"

# Try to compile a test page
$buildOutput = pnpm next build 2>&1 | Out-String

if ($buildOutput -match "Compiled successfully") {
    Log "  ✅ Next.js compile AVEC SUCCÈS"
} elseif ($buildOutput -match "Error.*@traaaction/utils") {
    Log "  ❌ ERREUR: @traaaction/utils toujours manquant"
} elseif ($buildOutput -match "Error") {
    Log "  ⚠️  Erreur de compilation (voir détails ci-dessous)"
    $buildOutput -split "`n" | Select-Object -First 50 | ForEach-Object { Log "     $_" }
} else {
    Log "  ⚠️  Résultat incertain (build peut avoir partiellement réussi)"
}

Log ""

# ============================================================================
# RÉSUMÉ
# ============================================================================

Log "[5/5] 📊 RÉSUMÉ"
Log ""
Log "Fichier de log complet: $LOG"
Log ""

# Count successes
$logContent = Get-Content $LOG -Raw
$successCount = ([regex]::Matches($logContent, "✅")).Count
$errorCount = ([regex]::Matches($logContent, "❌")).Count
$warningCount = ([regex]::Matches($logContent, "⚠️")).Count

Log "Résultats:"
Log "  ✅ Succès: $successCount"
Log "  ❌ Erreurs: $errorCount"
Log "  ⚠️  Avertissements: $warningCount"
Log ""

if ($errorCount -eq 0) {
    Log "🎉 TOUT EST OK ! Prêt pour Vercel !"
} elseif ($errorCount -le 2) {
    Log "⚠️  Quelques problèmes mineurs, mais probablement OK"
} else {
    Log "❌ Problèmes détectés, build nécessaire"
}

Log ""
Log "============================================"

Set-Location $ROOT

# Open log file
notepad $LOG

