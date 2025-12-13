# ============================================================================
#                    PHASE 1 FINAL FIX - Approche Directe
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 1 FINAL FIX" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Trouver tous les fichiers avec @dub/
$filesWithDub = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx","packages\**\*.ts","packages\**\*.tsx" -Pattern '@dub/' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics|analytics\src' } |
  Select-Object -ExpandProperty Path -Unique

Write-Host "Fichiers à traiter: $($filesWithDub.Count)" -ForegroundColor Yellow
Write-Host ""

$count = 0
$total = $filesWithDub.Count

foreach ($filePath in $filesWithDub) {
    try {
        $content = [System.IO.File]::ReadAllText($filePath, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacements
        $content = $content -replace '@traaaction/utils', '@traaaction/utils'
        $content = $content -replace '@traaaction/prisma', '@traaaction/prisma'
        $content = $content -replace '@traaaction/ui', '@traaaction/ui'
        $content = $content -replace '@traaaction/email', '@traaaction/email'
        $content = $content -replace '@traaaction/embed-react', '@traaaction/embed-react'
        $content = $content -replace '@traaaction/embed-core', '@traaaction/embed-core'
        $content = $content -replace '@traaaction/tailwind-config', '@traaaction/tailwind-config'
        
        if ($content -ne $original) {
            [System.IO.File]::WriteAllText($filePath, $content, [System.Text.Encoding]::UTF8)
            $count++
            
            if ($count % 50 -eq 0) {
                Write-Host "  → $count/$total fichiers modifiés..." -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "  ⚠️  Erreur sur: $filePath" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichiers modifiés: $count/$total" -ForegroundColor Green
Write-Host ""

# Vérification finale
$remaining = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx","packages\**\*.ts","packages\**\*.tsx" -Pattern '@dub/' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics|analytics\src' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune occurrence @dub/ restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) occurrences @dub/ restantes" -ForegroundColor Yellow
    Write-Host "      (Peut être des commentaires ou strings)" -ForegroundColor Gray
}

Write-Host ""

Set-Location $ROOT


