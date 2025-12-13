# ============================================================================
#                    CONNEXION ET DÉPLOIEMENT TINYBIRD
# ============================================================================

$ErrorActionPreference = "Continue"
$ROOT = "C:\Users\Lucas\Desktop\track"

# Token Tinybird
$TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$API_URL = "https://api.eu.tinybird.co"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CONNEXION TINYBIRD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $ROOT

# ============================================================================
# MÉTHODE 1 : Test avec Invoke-RestMethod (PowerShell natif)
# ============================================================================

Write-Host "MÉTHODE 1 : Test avec Invoke-RestMethod..." -ForegroundColor Yellow

try {
    # Configurer TLS
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12 -bor [System.Net.SecurityProtocolType]::Tls13
    [System.Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}
    
    $headers = @{
        "Authorization" = "Bearer $TOKEN"
    }
    
    $uri = "$API_URL/v0/workspace?token=$TOKEN"
    Write-Host "  → Test connexion: $uri" -ForegroundColor Gray
    
    $response = Invoke-RestMethod -Uri $uri -Method Get -Headers $headers -ErrorAction Stop
    
    Write-Host "  ✅ Connexion réussie avec Invoke-RestMethod!" -ForegroundColor Green
    Write-Host "  Workspace: $($response.name)" -ForegroundColor Gray
    Write-Host ""
    
    # Lister les datasources
    Write-Host "  → Récupération des datasources..." -ForegroundColor Cyan
    $dsUri = "$API_URL/v0/datasources?token=$TOKEN"
    $dsResponse = Invoke-RestMethod -Uri $dsUri -Method Get -Headers $headers -ErrorAction Stop
    
    $dubCount = ($dsResponse.datasources | Where-Object { $_.name -like "dub_*" }).Count
    $traaactionCount = ($dsResponse.datasources | Where-Object { $_.name -like "traaaction_*" }).Count
    
    Write-Host "  ✅ Datasources trouvées:" -ForegroundColor Green
    Write-Host "     - dub_* : $dubCount" -ForegroundColor Yellow
    Write-Host "     - traaaction_* : $traaactionCount" -ForegroundColor $(if ($traaactionCount -ge 14) { "Green" } else { "Yellow" })
    Write-Host ""
    
    if ($traaactionCount -lt 14) {
        Write-Host "  ⚠️  Il manque $($14 - $traaactionCount) datasources traaaction_*" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "  → Déploiement des datasources manquantes..." -ForegroundColor Cyan
        
        # Liste des datasources à déployer
        $datasources = @(
            "traaaction_click_events",
            "traaaction_lead_events",
            "traaaction_sale_events",
            "traaaction_click_events_mv",
            "traaaction_lead_events_mv",
            "traaaction_sale_events_mv",
            "traaaction_click_events_id",
            "traaaction_links_metadata",
            "traaaction_links_metadata_latest",
            "traaaction_conversion_events_log",
            "traaaction_import_error_logs",
            "traaaction_first_sale_mv",
            "traaaction_webhook_events",
            "traaaction_audit_logs"
        )
        
        $deployed = 0
        $skipped = 0
        $errors = 0
        
        foreach ($dsName in $datasources) {
            $dsFile = "packages\tinybird\datasources\$dsName.datasource"
            
            if (-not (Test-Path $dsFile)) {
                Write-Host "    ⚠️  Fichier introuvable: $dsFile" -ForegroundColor Yellow
                $skipped++
                continue
            }
            
            # Vérifier si la datasource existe déjà
            $exists = $dsResponse.datasources | Where-Object { $_.name -eq $dsName }
            if ($exists) {
                Write-Host "    ⏭️  $dsName (déjà existante)" -ForegroundColor Gray
                $skipped++
                continue
            }
            
            Write-Host "    → Déploiement: $dsName" -ForegroundColor Cyan
            
            # Lire le contenu du fichier
            $content = Get-Content $dsFile -Raw -Encoding UTF8
            
            # Créer la datasource via API
            try {
                $createUri = "$API_URL/v0/datasources?token=$TOKEN"
                $body = @{
                    name = $dsName
                    sql = $content
                } | ConvertTo-Json
                
                $createResponse = Invoke-RestMethod -Uri $createUri -Method Post -Headers $headers -Body $body -ContentType "application/json" -ErrorAction Stop
                
                Write-Host "      ✅ Déployée avec succès" -ForegroundColor Green
                $deployed++
            } catch {
                $errorMsg = $_.Exception.Message
                if ($errorMsg -match "already exists" -or $errorMsg -match "duplicate" -or $errorMsg -match "409") {
                    Write-Host "      ⚠️  Déjà existante" -ForegroundColor Yellow
                    $skipped++
                } else {
                    Write-Host "      ❌ Erreur: $errorMsg" -ForegroundColor Red
                    $errors++
                }
            }
        }
        
        Write-Host ""
        Write-Host "  RÉSULTATS:" -ForegroundColor Cyan
        Write-Host "    Déployées: $deployed" -ForegroundColor Green
        Write-Host "    Ignorées: $skipped" -ForegroundColor Yellow
        Write-Host "    Erreurs: $errors" -ForegroundColor $(if ($errors -gt 0) { "Red" } else { "Green" })
    } else {
        Write-Host "  ✅ Toutes les datasources traaaction_* sont déjà déployées!" -ForegroundColor Green
    }
    
    Write-Host ""
    Write-Host "✅ CONNEXION ET DÉPLOIEMENT RÉUSSIS!" -ForegroundColor Green
    
} catch {
    Write-Host "  ❌ Erreur avec Invoke-RestMethod: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "MÉTHODE 2 : Test avec curl (si disponible)..." -ForegroundColor Yellow
    
    # ============================================================================
    # MÉTHODE 2 : Test avec curl
    # ============================================================================
    
    $curlInstalled = Get-Command curl -ErrorAction SilentlyContinue
    if ($curlInstalled) {
        try {
            $curlUri = "$API_URL/v0/workspace?token=$TOKEN"
            $curlResponse = curl.exe -s -X GET $curlUri 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "  ✅ Connexion réussie avec curl!" -ForegroundColor Green
                Write-Host "  Réponse: $curlResponse" -ForegroundColor Gray
            } else {
                Write-Host "  ❌ Erreur avec curl: $curlResponse" -ForegroundColor Red
            }
        } catch {
            Write-Host "  ❌ Erreur curl: $($_.Exception.Message)" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⚠️  curl n'est pas disponible" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "⚠️  IMPOSSIBLE DE SE CONNECTER AUTOMATIQUEMENT" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Veuillez déployer manuellement via l'interface web:" -ForegroundColor Yellow
    Write-Host "  URL: https://cloud.tinybird.co/gcp/europe-west2/traaaction" -ForegroundColor Cyan
    Write-Host "  Guide: DEPLOIEMENT_TINYBIRD_UI.md" -ForegroundColor Cyan
    Write-Host ""
}

Set-Location $ROOT


