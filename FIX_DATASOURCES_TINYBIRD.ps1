# ============================================================================
#                    FIX: RENOMMER DATASOURCES TINYBIRD
# ============================================================================
# dub_click_events → traaaction_click_events
# dub_lead_events → traaaction_lead_events
# dub_sale_events → traaaction_sale_events
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FIX: RENOMMER DATASOURCES TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# Remplacement des datasources
# ============================================================================

Write-Host "Remplacement des datasources Tinybird..." -ForegroundColor Yellow
Write-Host ""

$files = Get-ChildItem -Recurse -Path "apps\web" -Include *.ts,*.tsx |
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics' }

$count = 0
$total = $files.Count

foreach ($file in $files) {
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacements
        $content = $content -replace 'dub_click_events', 'traaaction_click_events'
        $content = $content -replace 'dub_lead_events', 'traaaction_lead_events'
        $content = $content -replace 'dub_sale_events', 'traaaction_sale_events'
        
        if ($content -ne $original) {
            [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
            $count++
            
            if ($count % 5 -eq 0) {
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
$remaining = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern 'dub_(click|lead|sale)_events' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune datasource dub_* restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) datasources dub_* restantes" -ForegroundColor Yellow
}

Write-Host ""

Set-Location $ROOT
