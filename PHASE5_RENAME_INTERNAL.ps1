# ============================================================================
#                    PHASE 5: RENOMMER CODE INTERNE
# ============================================================================
# DubApiError → TraaactionApiError
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 5: RENOMMER CODE INTERNE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# Remplacer DubApiError → TraaactionApiError
# ============================================================================

Write-Host "Remplacement DubApiError → TraaactionApiError..." -ForegroundColor Yellow
Write-Host ""

$files = Get-ChildItem -Recurse -Path "apps\web","packages" -Include *.ts,*.tsx |
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics|analytics\src' }

$count = 0
$total = $files.Count

foreach ($file in $files) {
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacements
        $content = $content -replace 'DubApiError', 'TraaactionApiError'
        
        if ($content -ne $original) {
            [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
            $count++
            
            if ($count % 10 -eq 0) {
                Write-Host "  → $count fichiers modifiés..." -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "  ⚠️  Erreur sur: $($file.FullName)" -ForegroundColor Yellow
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
$remaining = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern 'DubApiError' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune occurrence DubApiError restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) occurrences DubApiError restantes" -ForegroundColor Yellow
}

Write-Host ""

Set-Location $ROOT
