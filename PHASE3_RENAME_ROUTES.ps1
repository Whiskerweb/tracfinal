# ============================================================================
#                    PHASE 3: RENOMMER ROUTES NEXT.JS
# ============================================================================
# Renommer app.dub.co → app.traaaction.com
# Renommer partners.dub.co → partners.traaaction.com
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PHASE 3: RENOMMER ROUTES" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# ÉTAPE 1: Renommer les dossiers
# ============================================================================

Write-Host "ÉTAPE 1: Renommer les dossiers..." -ForegroundColor Yellow
Write-Host ""

# 1. app.dub.co → app.traaaction.com
$appDubPath = "apps\web\app\app.dub.co"
$appTraaactionPath = "apps\web\app\app.traaaction.com"

if (Test-Path $appDubPath) {
    Write-Host "  → Renommer: $appDubPath → $appTraaactionPath" -ForegroundColor Gray
    try {
        Rename-Item -Path $appDubPath -NewName "app.traaaction.com" -ErrorAction Stop
        Write-Host "    ✅ Succès" -ForegroundColor Green
    } catch {
        Write-Host "    ⚠️  Erreur: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  Dossier introuvable: $appDubPath" -ForegroundColor Yellow
}

# 2. (ee)/app.dub.co → (ee)/app.traaaction.com
$eeAppDubPath = "apps\web\app\(ee)\app.dub.co"
$eeAppTraaactionPath = "apps\web\app\(ee)\app.traaaction.com"

if (Test-Path $eeAppDubPath) {
    Write-Host "  → Renommer: $eeAppDubPath → $eeAppTraaactionPath" -ForegroundColor Gray
    try {
        Rename-Item -Path $eeAppDubPath -NewName "app.traaaction.com" -ErrorAction Stop
        Write-Host "    ✅ Succès" -ForegroundColor Green
    } catch {
        Write-Host "    ⚠️  Erreur: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  Dossier introuvable: $eeAppDubPath" -ForegroundColor Yellow
}

# 3. partners.dub.co → partners.traaaction.com
$partnersDubPath = "apps\web\app\(ee)\partners.dub.co"
$partnersTraaactionPath = "apps\web\app\(ee)\partners.traaaction.com"

if (Test-Path $partnersDubPath) {
    Write-Host "  → Renommer: $partnersDubPath → $partnersTraaactionPath" -ForegroundColor Gray
    try {
        Rename-Item -Path $partnersDubPath -NewName "partners.traaaction.com" -ErrorAction Stop
        Write-Host "    ✅ Succès" -ForegroundColor Green
    } catch {
        Write-Host "    ⚠️  Erreur: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  Dossier introuvable: $partnersDubPath" -ForegroundColor Yellow
}

# 4. admin.dub.co → admin.traaaction.com
$adminDubPath = "apps\web\app\(ee)\admin.dub.co"
$adminTraaactionPath = "apps\web\app\(ee)\admin.traaaction.com"

if (Test-Path $adminDubPath) {
    Write-Host "  → Renommer: $adminDubPath → $adminTraaactionPath" -ForegroundColor Gray
    try {
        Rename-Item -Path $adminDubPath -NewName "admin.traaaction.com" -ErrorAction Stop
        Write-Host "    ✅ Succès" -ForegroundColor Green
    } catch {
        Write-Host "    ⚠️  Erreur: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  Dossier introuvable: $adminDubPath" -ForegroundColor Yellow
}

Write-Host ""

# ============================================================================
# ÉTAPE 2: Remplacer références dans le code
# ============================================================================

Write-Host "ÉTAPE 2: Remplacer références dans le code..." -ForegroundColor Yellow
Write-Host ""

$files = Get-ChildItem -Recurse -Path "apps\web" -Include *.ts,*.tsx,*.js,*.jsx,*.json |
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' }

$count = 0
$total = $files.Count

foreach ($file in $files) {
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $original = $content
        
        # Remplacements
        $content = $content -replace 'app\.dub\.co', 'app.traaaction.com'
        $content = $content -replace 'partners\.dub\.co', 'partners.traaaction.com'
        $content = $content -replace 'admin\.dub\.co', 'admin.traaaction.com'
        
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
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RÉSULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichiers modifiés: $count/$total" -ForegroundColor Green
Write-Host ""

# Vérification finale
$remaining = Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx","apps\web\**\*.js" -Pattern 'app\.dub\.co|partners\.dub\.co|admin\.dub\.co' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git|pnpm-lock|PHASE|LOG' } |
  Measure-Object

if ($remaining.Count -eq 0) {
    Write-Host "✅ SUCCÈS: Aucune référence app.dub.co, partners.dub.co ou admin.dub.co restante !" -ForegroundColor Green
} else {
    Write-Host "⚠️  ATTENTION: $($remaining.Count) références restantes" -ForegroundColor Yellow
}

Write-Host ""

Set-Location $ROOT
