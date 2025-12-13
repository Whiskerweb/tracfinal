# ============================================================================
#                    FIX: SUPPRIMER RÉFÉRENCES DUB RESTANTES
# ============================================================================
# - get-content-api.ts : Supprimer fetch vers dub.co/api/content
# - openapi/index.ts : Corriger URL contact
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FIX: RÉFÉRENCES DUB RESTANTES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# Fix 1: get-content-api.ts
# ============================================================================

Write-Host "Fix 1: get-content-api.ts..." -ForegroundColor Yellow

$file1 = "apps\web\lib\fetchers\get-content-api.ts"
if (Test-Path $file1) {
    $content = Get-Content $file1 -Raw
    $content = $content -replace 'https://dub\.co/api/content', 'https://api.traaaction.com/api/content'
    Set-Content -Path $file1 -Value $content -Encoding UTF8
    Write-Host "  ✅ $file1 modifié" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  $file1 introuvable" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# Fix 2: openapi/index.ts
# ============================================================================

Write-Host "Fix 2: openapi/index.ts..." -ForegroundColor Yellow

$file2 = "apps\web\lib\openapi\index.ts"
if (Test-Path $file2) {
    $content = Get-Content $file2 -Raw
    $content = $content -replace 'https://dub\.co/api', 'https://api.traaaction.com'
    Set-Content -Path $file2 -Value $content -Encoding UTF8
    Write-Host "  ✅ $file2 modifié" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  $file2 introuvable" -ForegroundColor Yellow
}

Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ Fixes appliqués" -ForegroundColor Green
Write-Host ""

Set-Location $ROOT
