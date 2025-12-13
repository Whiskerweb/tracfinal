# ============================================================================
#                    PHASE 1 : RENOMMER PACKAGES
# ============================================================================
# Objectif: Renommer tous les packages @dub/* → @traaaction/*
# Fichiers: ~1,800 fichiers
# Temps: 4-6h
# ============================================================================

$ErrorActionPreference = "Stop"
$ROOT = "C:\Users\Lucas\Desktop\track"
$LOG = "$ROOT\PHASE1_LOG.txt"

# Clear log
if (Test-Path $LOG) { Remove-Item $LOG }

function Log {
    param([string]$Message, [string]$Color = "White")
    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] $Message"
    Write-Host $line -ForegroundColor $Color
    Add-Content -Path $LOG -Value $line
}

Log "========================================" "Cyan"
Log "  PHASE 1: RENOMMER PACKAGES" "Cyan"
Log "========================================" "Cyan"
Log ""

Set-Location $ROOT

# ============================================================================
# PACKAGE 1: @traaaction/utils → @traaaction/utils
# ============================================================================

Log "[1/6] 📦 Renommer @traaaction/utils → @traaaction/utils..." "Yellow"

# 1.1 Renommer package.json
$utilsPackageJson = "$ROOT\packages\utils\package.json"
if (Test-Path $utilsPackageJson) {
    $content = Get-Content $utilsPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/utils"', '"name": "@traaaction/utils"'
    Set-Content -Path $utilsPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/utils/package.json modifié" "Green"
} else {
    Log "      ❌ packages/utils/package.json introuvable" "Red"
    exit 1
}

# 1.2 Find & Replace dans tous les fichiers
$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json,*.md | 
  Where-Object { 
    $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' -and
    $_.FullName -notlike "*\PHASE*.ps1" -and
    $_.FullName -notlike "*\LOG*.txt"
  } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/utils') {
      $newContent = $content -replace '@traaaction/utils', '@traaaction/utils'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
      if ($count % 50 -eq 0) {
        Log "      → $count fichiers modifiés..." "Gray"
      }
    }
  }

Log "      ✅ @traaaction/utils → @traaaction/utils ($count fichiers)" "Green"
Log ""

# ============================================================================
# PACKAGE 2: @traaaction/prisma → @traaaction/prisma
# ============================================================================

Log "[2/6] 📦 Renommer @traaaction/prisma → @traaaction/prisma..." "Yellow"

$prismaPackageJson = "$ROOT\packages\prisma\package.json"
if (Test-Path $prismaPackageJson) {
    $content = Get-Content $prismaPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/prisma"', '"name": "@traaaction/prisma"'
    Set-Content -Path $prismaPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/prisma/package.json modifié" "Green"
}

$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/prisma') {
      $newContent = $content -replace '@traaaction/prisma', '@traaaction/prisma'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
    }
  }

Log "      ✅ @traaaction/prisma → @traaaction/prisma ($count fichiers)" "Green"
Log ""

# ============================================================================
# PACKAGE 3: @traaaction/ui → @traaaction/ui
# ============================================================================

Log "[3/6] 📦 Renommer @traaaction/ui → @traaaction/ui..." "Yellow"

$uiPackageJson = "$ROOT\packages\ui\package.json"
if (Test-Path $uiPackageJson) {
    $content = Get-Content $uiPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/ui"', '"name": "@traaaction/ui"'
    Set-Content -Path $uiPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/ui/package.json modifié" "Green"
}

$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/ui') {
      $newContent = $content -replace '@traaaction/ui', '@traaaction/ui'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
    }
  }

Log "      ✅ @traaaction/ui → @traaaction/ui ($count fichiers)" "Green"
Log ""

# ============================================================================
# PACKAGE 4: @traaaction/email → @traaaction/email
# ============================================================================

Log "[4/6] 📦 Renommer @traaaction/email → @traaaction/email..." "Yellow"

$emailPackageJson = "$ROOT\packages\email\package.json"
if (Test-Path $emailPackageJson) {
    $content = Get-Content $emailPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/email"', '"name": "@traaaction/email"'
    Set-Content -Path $emailPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/email/package.json modifié" "Green"
}

$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/email') {
      $newContent = $content -replace '@traaaction/email', '@traaaction/email'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
    }
  }

Log "      ✅ @traaaction/email → @traaaction/email ($count fichiers)" "Green"
Log ""

# ============================================================================
# PACKAGE 5: @traaaction/embed-react → @traaaction/embed-react
# ============================================================================

Log "[5/6] 📦 Renommer @traaaction/embed-react → @traaaction/embed-react..." "Yellow"

$embedPackageJson = "$ROOT\packages\embed-react\package.json"
if (Test-Path $embedPackageJson) {
    $content = Get-Content $embedPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/embed-react"', '"name": "@traaaction/embed-react"'
    Set-Content -Path $embedPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/embed-react/package.json modifié" "Green"
}

$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/embed-react') {
      $newContent = $content -replace '@traaaction/embed-react', '@traaaction/embed-react'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
    }
  }

Log "      ✅ @traaaction/embed-react → @traaaction/embed-react ($count fichiers)" "Green"
Log ""

# ============================================================================
# PACKAGE 6: @traaaction/tailwind-config → @traaaction/tailwind-config
# ============================================================================

Log "[6/6] 📦 Renommer @traaaction/tailwind-config → @traaaction/tailwind-config..." "Yellow"

$tailwindPackageJson = "$ROOT\packages\tailwind-config\package.json"
if (Test-Path $tailwindPackageJson) {
    $content = Get-Content $tailwindPackageJson -Raw
    $newContent = $content -replace '"name":\s*"@traaaction/tailwind-config"', '"name": "@traaaction/tailwind-config"'
    Set-Content -Path $tailwindPackageJson -Value $newContent -NoNewline
    Log "      ✅ packages/tailwind-config/package.json modifié" "Green"
}

$count = 0
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -and $content -match '@traaaction/tailwind-config') {
      $newContent = $content -replace '@traaaction/tailwind-config', '@traaaction/tailwind-config'
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      $count++
    }
  }

Log "      ✅ @traaaction/tailwind-config → @traaaction/tailwind-config ($count fichiers)" "Green"
Log ""

# ============================================================================
# Mettre à jour apps/web/package.json
# ============================================================================

Log "[7/7] 📝 Mettre à jour apps/web/package.json..." "Yellow"

$webPackageJson = "$ROOT\apps\web\package.json"
if (Test-Path $webPackageJson) {
    $content = Get-Content $webPackageJson -Raw
    $newContent = $content -replace '"@dub/', '"@traaaction/'
    Set-Content -Path $webPackageJson -Value $newContent -NoNewline
    Log "      ✅ apps/web/package.json modifié" "Green"
} else {
    Log "      ❌ apps/web/package.json introuvable" "Red"
}

Log ""

# ============================================================================
# VÉRIFICATION FINALE
# ============================================================================

Log "========================================" "Cyan"
Log "  VÉRIFICATION FINALE" "Cyan"
Log "========================================" "Cyan"
Log ""

# Compter occurrences restantes
$remaining = Select-String -Path "**/*.ts","**/*.tsx","**/*.json" -Pattern "@dub/" -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Log "✅ SUCCÈS: Aucune occurrence @dub/ restante !" "Green"
} else {
    Log "⚠️  ATTENTION: $($remaining.Count) occurrences @dub/ restantes" "Yellow"
    Log "      Vérifier le fichier de log: $LOG" "Gray"
}

Log ""
Log "========================================" "Cyan"
Log "  ✅ PHASE 1 TERMINÉE" "Green"
Log "========================================" "Cyan"
Log ""
Log "📋 PROCHAINES ÉTAPES:" "Yellow"
Log "  1. pnpm install (réinstaller workspace)" "White"
Log "  2. pnpm --filter '@traaaction/*' build (rebuild packages)" "White"
Log "  3. Lancer PHASE2_FIX_PUBLISHABLEKEY.ps1" "White"
Log ""

Set-Location $ROOT
