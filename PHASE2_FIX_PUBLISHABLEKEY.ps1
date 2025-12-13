# ============================================================================
#                    PHASE 2 : FIXER PUBLISHABLEKEY
# ============================================================================
# Objectif: Accepter uniquement traaaction_pk_, rejeter dub_pk_
# Fichiers: 3 fichiers
# Temps: 30min
# ============================================================================

$ErrorActionPreference = "Stop"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 2: FIXER PUBLISHABLEKEY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# FICHIER 1: lib/auth/publishable-key.ts
# ============================================================================

Write-Host "[1/3] 🔑 Modifier lib/auth/publishable-key.ts..." -ForegroundColor Yellow

$file = "$ROOT\apps\web\lib\auth\publishable-key.ts"

if (Test-Path $file) {
    $content = Get-Content $file -Raw
    
    # Remplacer la vérification dub_pk_ par traaaction_pk_
    $oldPattern = 'if \(!publishableKey\.startsWith\("dub_pk_"\)\) \{'
    $newCode = @'
if (!publishableKey.startsWith("traaaction_pk_")) {
'@
    
    $newContent = $content -replace $oldPattern, $newCode
    
    # Aussi remplacer dans le message d'erreur
    $newContent = $newContent -replace 'Invalid or missing publishable key\.', 'Invalid publishable key. Expected format: traaaction_pk_xxx'
    
    Set-Content -Path $file -Value $newContent -NoNewline
    Write-Host "      ✅ $file modifié" -ForegroundColor Green
} else {
    Write-Host "      ❌ $file introuvable" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# FICHIER 2: UI Form publishable-key-form.tsx
# ============================================================================

Write-Host "[2/3] 🎨 Modifier UI form publishable-key-form.tsx..." -ForegroundColor Yellow

$file = "$ROOT\apps\web\app\app.dub.co\(dashboard)\[slug]\settings\analytics\publishable-key-form.tsx"

if (Test-Path $file) {
    $content = Get-Content $file -Raw
    
    # Remplacer les références à dub_pk_
    $newContent = $content -replace 'dub_pk_', 'traaaction_pk_'
    $newContent = $newContent -replace 'dub\.co', 'traaaction.com'
    
    Set-Content -Path $file -Value $newContent -NoNewline
    Write-Host "      ✅ $file modifié" -ForegroundColor Green
} else {
    Write-Host "      ⚠️  $file introuvable (sera modifié après Phase 3)" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# FICHIER 3: API route workspaces/[idOrSlug]/route.ts
# ============================================================================

Write-Host "[3/3] 🔌 Modifier API route workspaces..." -ForegroundColor Yellow

$file = "$ROOT\apps\web\app\api\workspaces\[idOrSlug]\route.ts"

if (Test-Path $file) {
    $content = Get-Content $file -Raw
    
    # Chercher et remplacer la vérification dub_pk_
    $newContent = $content -replace 'dub_pk_', 'traaaction_pk_'
    
    Set-Content -Path $file -Value $newContent -NoNewline
    Write-Host "      ✅ $file modifié" -ForegroundColor Green
} else {
    Write-Host "      ⚠️  $file introuvable" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# VÉRIFICATION
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  VÉRIFICATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$remaining = Select-String -Path "**/*.ts","**/*.tsx" -Pattern "dub_pk_" -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune occurrence dub_pk_ restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) occurrences dub_pk_ restantes" -ForegroundColor Yellow
    Write-Host "      Fichiers:" -ForegroundColor Gray
    Select-String -Path "**/*.ts","**/*.tsx" -Pattern "dub_pk_" -ErrorAction SilentlyContinue |
      Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git' } |
      Select-Object -First 10 -ExpandProperty Path |
      ForEach-Object { Write-Host "        - $_" -ForegroundColor Gray }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  ✅ PHASE 2 TERMINÉE" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 PROCHAINES ÉTAPES:" -ForegroundColor Yellow
Write-Host "  1. Tester génération traaaction_pk_ dans dashboard" -ForegroundColor White
Write-Host "  2. Lancer PHASE3_RENAME_ROUTES.ps1" -ForegroundColor White
Write-Host ""

Set-Location $ROOT
