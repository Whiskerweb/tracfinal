# ============================================================================
#                    PHASE 4: REMPLACER RÉFÉRENCES TEXTUELLES
# ============================================================================
# Remplacer dub.co → traaaction.com
# Remplacer "Dub" → "Traaaction" (dans UI uniquement)
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 4: REMPLACER RÉFÉRENCES TEXTUELLES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# ÉTAPE 1: Remplacer dub.co → traaaction.com
# ============================================================================

Write-Host "ÉTAPE 1: Remplacer dub.co → traaaction.com..." -ForegroundColor Yellow
Write-Host ""

$files = Get-ChildItem -Recurse -Path "apps\web","packages" -Include *.ts,*.tsx,*.js,*.jsx,*.json,*.md |
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics|analytics\src' }

$count = 0
$total = $files.Count

foreach ($file in $files) {
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacements dub.co → traaaction.com
        # Éviter les URLs externes (https://dub.co/docs, etc.)
        # Mais remplacer les domaines internes
        $content = $content -replace 'dub\.co', 'traaaction.com'
        
        # Cas spéciaux à éviter (URLs externes)
        $content = $content -replace 'https://traaaction\.com/docs', 'https://dub.co/docs'
        $content = $content -replace 'https://traaaction\.com/api', 'https://dub.co/api'
        
        if ($content -ne $original) {
            [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
            $count++
            
            if ($count % 50 -eq 0) {
                Write-Host "  → $count/$total fichiers modifiés..." -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "  ⚠️  Erreur sur: $($file.FullName)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Fichiers modifiés (dub.co): $count/$total" -ForegroundColor Green
Write-Host ""

# ============================================================================
# ÉTAPE 2: Remplacer "Dub" → "Traaaction" (dans UI uniquement)
# ============================================================================

Write-Host "ÉTAPE 2: Remplacer 'Dub' → 'Traaaction' (UI uniquement)..." -ForegroundColor Yellow
Write-Host ""

$uiFiles = Get-ChildItem -Recurse -Path "apps\web\ui","apps\web\app" -Include *.tsx,*.ts |
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' }

$uiCount = 0
$uiTotal = $uiFiles.Count

foreach ($file in $uiFiles) {
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacer "Dub" par "Traaaction" mais pas dans :
        # - Les imports (@dub/... déjà fait)
        # - Les noms de variables/fonctions (DubApiError, etc. - Phase 5)
        # - Les commentaires de code technique
        
        # Remplacer dans les strings et textes utilisateur
        $content = $content -replace '"Dub"', '"Traaaction"'
        $content = $content -replace "'Dub'", "'Traaaction'"
        $content = $content -replace '`Dub`', '`Traaaction`'
        
        # Remplacer dans les descriptions, tooltips, etc.
        $content = $content -replace 'Dub ', 'Traaaction '
        $content = $content -replace ' Dub', ' Traaaction'
        
        if ($content -ne $original) {
            [System.IO.File]::WriteAllText($file.FullName, $content, [System.Text.Encoding]::UTF8)
            $uiCount++
            
            if ($uiCount % 50 -eq 0) {
                Write-Host "  → $uiCount/$uiTotal fichiers modifiés..." -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "  ⚠️  Erreur sur: $($file.FullName)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Fichiers modifiés (Dub → Traaaction): $uiCount/$uiTotal" -ForegroundColor Green
Write-Host ""

# ============================================================================
# RÉSULTATS
# ============================================================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichiers modifiés (dub.co): $count" -ForegroundColor Green
Write-Host "Fichiers modifiés (Dub → Traaaction): $uiCount" -ForegroundColor Green
Write-Host ""

# Vérification finale
$remainingDub = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx","packages\**\*.ts" -Pattern 'dub\.co' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG|test-analytics|analytics\src|\.md' } |
  Measure-Object

if ($remainingDub.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune référence dub.co restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remainingDub.Count) références dub.co restantes" -ForegroundColor Yellow
    Write-Host "      (Peut être des URLs externes ou commentaires)" -ForegroundColor Gray
}

Write-Host ""

Set-Location $ROOT
