# ============================================================================
#                    MISE À JOUR VARIABLES TINYBIRD
# ============================================================================
# Ce script met à jour TINYBIRD_API_KEY et TINYBIRD_API_URL dans .env.local
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"
$ENV_FILE = "$ROOT\apps\web\.env.local"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MISE A JOUR VARIABLES TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Token et URL
$TINYBIRD_API_KEY = "p.eyJ1IjogIjg3NzhmYTBjLWRkMWEtNDg0Yy1iMzYwLThiZDlmMGI3MzIyZCIsICJpZCI6ICJhMzFkYjEyMS0zZTUwLTRiODYtODQ3YS0yMmU0MjkzNzk4YjUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.lIWAP5Um4s73x85iNk_2tTLSfRm-6cUsTgF9vAcw4Xs"
$TINYBIRD_API_URL = "https://api.europe-west2.gcp.tinybird.co"

Write-Host "Configuration:" -ForegroundColor Yellow
Write-Host "  TINYBIRD_API_KEY: $($TINYBIRD_API_KEY.Substring(0, 20))..." -ForegroundColor Gray
Write-Host "  TINYBIRD_API_URL: $TINYBIRD_API_URL" -ForegroundColor Gray
Write-Host ""

# Vérifier si le fichier existe
if (-not (Test-Path $ENV_FILE)) {
    Write-Host "Creation du fichier .env.local..." -ForegroundColor Yellow
    New-Item -Path $ENV_FILE -ItemType File -Force | Out-Null
}

# Lire le contenu actuel
$content = Get-Content $ENV_FILE -Raw -ErrorAction SilentlyContinue
if (-not $content) {
    $content = ""
}

# Fonction pour mettre à jour ou ajouter une variable
function Update-EnvVariable {
    param(
        [string]$Name,
        [string]$Value,
        [string]$Content
    )
    
    $pattern = "^$Name=.*$"
    $newLine = "$Name=$Value"
    
    if ($Content -match "(?m)^$Name=.*$") {
        # Variable existe, la remplacer
        $Content = $Content -replace $pattern, $newLine
        Write-Host "  Mise a jour: $Name" -ForegroundColor Green
    } else {
        # Variable n'existe pas, l'ajouter
        if ($Content -and -not $Content.EndsWith("`n") -and -not $Content.EndsWith("`r`n")) {
            $Content += "`r`n"
        }
        $Content += "$newLine`r`n"
        Write-Host "  Ajout: $Name" -ForegroundColor Cyan
    }
    
    return $Content
}

# Mettre à jour les variables
Write-Host "Mise a jour des variables..." -ForegroundColor Yellow
$content = Update-EnvVariable -Name "TINYBIRD_API_KEY" -Value $TINYBIRD_API_KEY -Content $content
$content = Update-EnvVariable -Name "TINYBIRD_API_URL" -Value $TINYBIRD_API_URL -Content $content

# Écrire le fichier
Set-Content -Path $ENV_FILE -Value $content -NoNewline

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  MISE A JOUR TERMINEE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichier: $ENV_FILE" -ForegroundColor Gray
Write-Host ""
Write-Host "Variables configurees:" -ForegroundColor Green
Write-Host "  TINYBIRD_API_KEY" -ForegroundColor White
Write-Host "  TINYBIRD_API_URL" -ForegroundColor White
Write-Host ""
Write-Host "Prochaine etape:" -ForegroundColor Yellow
Write-Host "  1. Redemarrer l'application (pnpm dev)" -ForegroundColor White
Write-Host "  2. Tester: curl http://localhost:8888/api/dev/health-tinybird" -ForegroundColor White
Write-Host ""

Set-Location $ROOT

