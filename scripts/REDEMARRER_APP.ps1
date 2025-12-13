# ============================================================================
#                    REDÉMARRER L'APPLICATION
# ============================================================================
# Ce script arrête le processus sur le port 8888 et redémarre l'application
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"
$APP_DIR = "$ROOT\apps\web"
$PORT = 8888

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  REDEMARRAGE DE L'APPLICATION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# Étape 1 : Trouver et arrêter le processus sur le port 8888
Write-Host "ETAPE 1: Recherche du processus sur le port $PORT..." -ForegroundColor Yellow
Write-Host ""

$processes = Get-NetTCPConnection -LocalPort $PORT -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique

if ($processes) {
    foreach ($processId in $processes) {
        $proc = Get-Process -Id $processId -ErrorAction SilentlyContinue
        if ($proc) {
            Write-Host "  Processus trouve: PID $processId ($($proc.ProcessName))" -ForegroundColor Cyan
            Write-Host "  Arret du processus..." -ForegroundColor Yellow
            
            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
                Write-Host "  OK: Processus arrete" -ForegroundColor Green
            } catch {
                Write-Host "  ERREUR: Impossible d'arreter le processus: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
    
    # Attendre un peu pour que le port soit libéré
    Write-Host ""
    Write-Host "  Attente de la liberation du port..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
} else {
    Write-Host "  Aucun processus trouve sur le port $PORT" -ForegroundColor Green
}

Write-Host ""

# Étape 2 : Vérifier que le port est libre
Write-Host "ETAPE 2: Verification que le port est libre..." -ForegroundColor Yellow
Write-Host ""

$stillInUse = Get-NetTCPConnection -LocalPort $PORT -ErrorAction SilentlyContinue

if ($stillInUse) {
    Write-Host "  ATTENTION: Le port $PORT est toujours utilise" -ForegroundColor Yellow
    Write-Host "  Vous devrez peut-etre arreter manuellement le processus" -ForegroundColor Yellow
} else {
    Write-Host "  OK: Le port $PORT est libre" -ForegroundColor Green
}

Write-Host ""

# Étape 3 : Redémarrer l'application
Write-Host "ETAPE 3: Demarrage de l'application..." -ForegroundColor Yellow
Write-Host ""

Set-Location $APP_DIR

Write-Host "  Repertoire: $APP_DIR" -ForegroundColor Gray
Write-Host "  Commande: pnpm dev" -ForegroundColor Gray
Write-Host ""
Write-Host "  L'application va demarrer dans un nouveau terminal..." -ForegroundColor Cyan
Write-Host "  Attendez que le serveur soit pret avant de tester." -ForegroundColor Yellow
Write-Host ""

# Démarrer l'application en arrière-plan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$APP_DIR'; pnpm dev"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  REDEMARRAGE TERMINE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "L'application devrait demarrer dans un nouveau terminal." -ForegroundColor Green
Write-Host ""
Write-Host "Une fois que vous voyez 'Ready' dans le terminal, testez:" -ForegroundColor Yellow
Write-Host "  curl http://localhost:8888/api/dev/health-tinybird" -ForegroundColor White
Write-Host ""

Set-Location $ROOT

