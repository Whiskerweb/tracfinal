# ============================================================================
#                    REMPLACER DUB_* PAR TRAAACTION_* DANS LES PIPES
# ============================================================================
# Ce script remplace toutes les références dub_* par traaaction_* dans les pipes
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  REMPLACEMENT DUB_* -> TRAAACTION_*" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

$pipesDir = "packages\tinybird\pipes"

# Liste des remplacements à faire
$replacements = @{
    "dub_click_events" = "traaaction_click_events"
    "dub_click_events_mv" = "traaaction_click_events_mv"
    "dub_click_events_id" = "traaaction_click_events_id"
    "dub_lead_events" = "traaaction_lead_events"
    "dub_lead_events_mv" = "traaaction_lead_events_mv"
    "dub_sale_events" = "traaaction_sale_events"
    "dub_sale_events_mv" = "traaaction_sale_events_mv"
    "dub_links_metadata" = "traaaction_links_metadata"
    "dub_links_metadata_latest" = "traaaction_links_metadata_latest"
    "dub_audit_logs" = "traaaction_audit_logs"
    "dub_webhook_events" = "traaaction_webhook_events"
    "dub_import_error_logs" = "traaaction_import_error_logs"
    "dub_conversion_events_log" = "traaaction_conversion_events_log"
    "dub_first_sale_mv" = "traaaction_first_sale_mv"
}

# Obtenir tous les fichiers .pipe
$pipeFiles = Get-ChildItem -Path $pipesDir -Filter "*.pipe" -ErrorAction SilentlyContinue

if (-not $pipeFiles) {
    Write-Host "Aucun fichier .pipe trouve dans $pipesDir" -ForegroundColor Yellow
    exit 0
}

Write-Host "Fichiers .pipe trouves: $($pipeFiles.Count)" -ForegroundColor Cyan
Write-Host ""

$totalReplacements = 0
$filesModified = 0

foreach ($file in $pipeFiles) {
    Write-Host "Traitement: $($file.Name)" -ForegroundColor Yellow
    
    $content = Get-Content $file.FullName -Raw -Encoding UTF8
    $originalContent = $content
    $fileReplacements = 0
    
    # Appliquer tous les remplacements
    foreach ($old in $replacements.Keys) {
        $new = $replacements[$old]
        $count = ([regex]::Matches($content, [regex]::Escape($old))).Count
        if ($count -gt 0) {
            $content = $content -replace [regex]::Escape($old), $new
            $fileReplacements += $count
            Write-Host "  $old -> $new ($count occurrences)" -ForegroundColor Gray
        }
    }
    
    # Sauvegarder si des changements ont été faits
    if ($content -ne $originalContent) {
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -NoNewline
        Write-Host "  OK: $fileReplacements remplacements effectues" -ForegroundColor Green
        $totalReplacements += $fileReplacements
        $filesModified++
    } else {
        Write-Host "  Aucun changement necessaire" -ForegroundColor Gray
    }
    
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  RESULTATS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Fichiers modifies: $filesModified" -ForegroundColor Green
Write-Host "Total remplacements: $totalReplacements" -ForegroundColor Green
Write-Host ""

# Vérification finale
Write-Host "Verification finale..." -ForegroundColor Yellow
$remainingDub = Select-String -Path "$pipesDir\*.pipe" -Pattern "dub_" -ErrorAction SilentlyContinue

if ($remainingDub) {
    Write-Host "ATTENTION: $($remainingDub.Count) references dub_* restantes:" -ForegroundColor Yellow
    $remainingDub | ForEach-Object {
        Write-Host "  - $($_.Filename):$($_.LineNumber) : $($_.Line.Trim())" -ForegroundColor Gray
    }
} else {
    Write-Host "OK: Aucune reference dub_* restante" -ForegroundColor Green
}

Write-Host ""
Write-Host "Vous pouvez maintenant executer:" -ForegroundColor Yellow
Write-Host "  tb --cloud deploy" -ForegroundColor White
Write-Host ""

Set-Location $ROOT

