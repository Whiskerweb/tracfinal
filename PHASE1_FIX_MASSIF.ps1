# ============================================================================
#                    PHASE 1 FIX MASSIF - Remplacement Complet
# ============================================================================
# Script robuste pour remplacer TOUS les @dub/ par @traaaction/
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"
$LOG = "$ROOT\PHASE1_FIX_LOG.txt"

if (Test-Path $LOG) { Remove-Item $LOG }

function Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "HH:mm:ss"
    $line = "[$timestamp] $Message"
    Add-Content -Path $LOG -Value $line
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 1 FIX MASSIF" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Remplacement massif @dub/* → @traaaction/*" -ForegroundColor Yellow
Write-Host ""

Set-Location $ROOT

# Liste des remplacements
$replacements = @{
    '@traaaction/utils' = '@traaaction/utils'
    '@traaaction/prisma' = '@traaaction/prisma'
    '@traaaction/ui' = '@traaaction/ui'
    '@traaaction/email' = '@traaaction/email'
    '@traaaction/embed-react' = '@traaaction/embed-react'
    '@traaaction/embed-core' = '@traaaction/embed-core'
    '@traaaction/tailwind-config' = '@traaaction/tailwind-config'
}

$totalFiles = 0
$totalReplacements = 0

# Parcourir tous les fichiers TypeScript/TSX/JSON
$files = Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json,*.mjs,*.cjs |
  Where-Object { 
    $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|\.turbo|PHASE|LOG|test-analytics\.html'
  }

Write-Host "Fichiers à traiter: $($files.Count)" -ForegroundColor Gray
Write-Host ""

foreach ($file in $files) {
    try {
        $content = Get-Content $file.FullName -Raw -ErrorAction SilentlyContinue
        
        if (-not $content) { continue }
        
        $originalContent = $content
        $fileReplacements = 0
        
        # Appliquer tous les remplacements
        foreach ($old in $replacements.Keys) {
            $new = $replacements[$old]
            if ($content -match [regex]::Escape($old)) {
                $content = $content -replace [regex]::Escape($old), $new
                $count = ([regex]::Matches($originalContent, [regex]::Escape($old))).Count
                $fileReplacements += $count
                $totalReplacements += $count
            }
        }
        
        # Si des modifications ont été faites, sauvegarder
        if ($content -ne $originalContent) {
            Set-Content -Path $file.FullName -Value $content -NoNewline -Encoding UTF8
            $totalFiles++
            Log "$fileReplacements remplacements dans: $($file.FullName)"
            
            if ($totalFiles % 100 -eq 0) {
                Write-Host "  → $totalFiles fichiers modifiés ($totalReplacements remplacements)..." -ForegroundColor Gray
            }
        }
    } catch {
        Log "ERREUR sur $($file.FullName): $_"
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichiers modifiés: $totalFiles" -ForegroundColor Green
Write-Host "Total remplacements: $totalReplacements" -ForegroundColor Green
Write-Host ""

# Vérification finale
Write-Host "Vérification finale..." -ForegroundColor Yellow
$remaining = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx","packages\**\*.ts","packages\**\*.tsx" -Pattern '@dub/' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune occurrence @dub/ restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) occurrences @dub/ restantes" -ForegroundColor Yellow
    Write-Host "      Vérifier le log: $LOG" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Log complet: $LOG" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT


