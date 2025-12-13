# 🚀 QUICKSTART TINYBIRD - NOUVEAU WORKSPACE

**Date** : 5 décembre 2025  
**Workspace** : traaaction (gcp/europe-west2)

---

## ✅ ÉTAPE 1 : Installation CLI (DÉJÀ FAIT)

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://tinybird.co | iex"
```

✅ **CLI installée avec succès !**

---

## 🔐 ÉTAPE 2 : Authentification

**IMPORTANT** : Vous devez récupérer le token admin du nouveau workspace `traaaction`.

### 2.1 Récupérer le token admin

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Aller dans **"Settings"** → **"Tokens"**
3. Trouver le token **Admin** (ou créer un nouveau token admin)
4. **Copier le token complet**

### 2.2 Configurer le token dans le terminal

```powershell
# Configurer le host et le token
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN_ICI"

# Vérifier la connexion
tb workspace
```

Vous devriez voir les informations du workspace `traaaction`.

---

## 📦 ÉTAPE 3 : Déployer les datasources traaaction_*

Une fois authentifié, déployez toutes les datasources :

```powershell
cd C:\Users\Lucas\Desktop\track

# Déployer toutes les datasources
tb push packages\tinybird\datasources\traaaction_click_events.datasource
tb push packages\tinybird\datasources\traaaction_lead_events.datasource
tb push packages\tinybird\datasources\traaaction_sale_events.datasource
tb push packages\tinybird\datasources\traaaction_click_events_mv.datasource
tb push packages\tinybird\datasources\traaaction_lead_events_mv.datasource
tb push packages\tinybird\datasources\traaaction_sale_events_mv.datasource
tb push packages\tinybird\datasources\traaaction_click_events_id.datasource
tb push packages\tinybird\datasources\traaaction_links_metadata.datasource
tb push packages\tinybird\datasources\traaaction_links_metadata_latest.datasource
tb push packages\tinybird\datasources\traaaction_conversion_events_log.datasource
tb push packages\tinybird\datasources\traaaction_import_error_logs.datasource
tb push packages\tinybird\datasources\traaaction_first_sale_mv.datasource
tb push packages\tinybird\datasources\traaaction_webhook_events.datasource
tb push packages\tinybird\datasources\traaaction_audit_logs.datasource
```

**Alternative** : Utiliser un script PowerShell pour déployer toutes en une fois :

```powershell
# Script automatique
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN_ICI"

$datasources = @(
    "packages\tinybird\datasources\traaaction_click_events.datasource",
    "packages\tinybird\datasources\traaaction_lead_events.datasource",
    "packages\tinybird\datasources\traaaction_sale_events.datasource",
    "packages\tinybird\datasources\traaaction_click_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_lead_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_sale_events_mv.datasource",
    "packages\tinybird\datasources\traaaction_click_events_id.datasource",
    "packages\tinybird\datasources\traaaction_links_metadata.datasource",
    "packages\tinybird\datasources\traaaction_links_metadata_latest.datasource",
    "packages\tinybird\datasources\traaaction_conversion_events_log.datasource",
    "packages\tinybird\datasources\traaaction_import_error_logs.datasource",
    "packages\tinybird\datasources\traaaction_first_sale_mv.datasource",
    "packages\tinybird\datasources\traaaction_webhook_events.datasource",
    "packages\tinybird\datasources\traaaction_audit_logs.datasource"
)

foreach ($ds in $datasources) {
    Write-Host "Deploiement: $ds" -ForegroundColor Cyan
    tb push $ds
}
```

---

## 🔨 ÉTAPE 4 : Build du projet

```powershell
tb build
```

Cette commande compile et vérifie tous les fichiers du projet Tinybird.

---

## 🚀 ÉTAPE 5 : Déploiement en production

```powershell
tb --cloud deploy
```

Cette commande déploie tous les changements vers le cloud Tinybird.

---

## ✅ VÉRIFICATION

### Dans Tinybird UI

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Aller dans **"Data sources"**
3. Vérifier que vous avez **14 datasources** `traaaction_*` :
   - ✅ `traaaction_click_events`
   - ✅ `traaaction_lead_events`
   - ✅ `traaaction_sale_events`
   - ✅ `traaaction_click_events_mv`
   - ✅ `traaaction_lead_events_mv`
   - ✅ `traaaction_sale_events_mv`
   - ✅ `traaaction_click_events_id`
   - ✅ `traaaction_links_metadata`
   - ✅ `traaaction_links_metadata_latest`
   - ✅ `traaaction_conversion_events_log`
   - ✅ `traaaction_import_error_logs`
   - ✅ `traaaction_first_sale_mv`
   - ✅ `traaaction_webhook_events`
   - ✅ `traaaction_audit_logs`

### Via CLI

```powershell
tb datasource ls
```

Vous devriez voir les 14 datasources `traaaction_*`.

---

## 🔧 MISE À JOUR DES VARIABLES D'ENVIRONNEMENT

Dans `apps/web/.env.local`, mettre à jour :

```bash
TINYBIRD_API_KEY=VOTRE_TOKEN_ADMIN_ICI
TINYBIRD_API_URL=https://api.europe-west2.gcp.tinybird.co
```

**Note** : L'URL est différente de celle utilisée avant (`https://api.eu.tinybird.co`). Utilisez `https://api.europe-west2.gcp.tinybird.co` pour le nouveau workspace.

---

## 📋 RÉSUMÉ DES COMMANDES

```powershell
# 1. Configurer
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"

# 2. Vérifier
tb workspace

# 3. Déployer (une par une ou via script)
tb push packages\tinybird\datasources\traaaction_click_events.datasource
# ... etc

# 4. Build
tb build

# 5. Deploy
tb --cloud deploy
```

---

**Status** : ⚠️ **EN ATTENTE DU TOKEN ADMIN**  
**Prochaine étape** : Récupérer le token admin et exécuter les commandes ci-dessus

