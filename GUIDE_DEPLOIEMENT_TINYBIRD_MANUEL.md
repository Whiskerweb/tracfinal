# 🚀 GUIDE DÉPLOIEMENT TINYBIRD - MANUEL

**Date** : 5 décembre 2025  
**Status** : ⚠️ **DÉPLOIEMENT MANUEL REQUIS**

---

## 🎯 OBJECTIF

Créer toutes les datasources `traaaction_*` dans Tinybird pour remplacer les `dub_*`.

---

## 📊 DATASOURCES À CRÉER

**14 datasources** à créer (fichiers déjà créés dans `packages/tinybird/datasources/`) :

1. `traaaction_click_events`
2. `traaaction_lead_events`
3. `traaaction_sale_events`
4. `traaaction_click_events_mv`
5. `traaaction_lead_events_mv`
6. `traaaction_sale_events_mv`
7. `traaaction_click_events_id`
8. `traaaction_links_metadata`
9. `traaaction_links_metadata_latest`
10. `traaaction_conversion_events_log`
11. `traaaction_import_error_logs`
12. `traaaction_first_sale_mv`
13. `traaaction_webhook_events`
14. `traaaction_audit_logs`

---

## ✅ MÉTHODE 1 : VIA L'INTERFACE WEB TINYBIRD (RECOMMANDÉ)

### Étape 1 : Ouvrir Tinybird UI

1. Aller sur https://ui.eu.tinybird.co (EU region)
2. Se connecter avec votre compte
3. Sélectionner le workspace "traaaction"

### Étape 2 : Pour chaque datasource

**Exemple avec `traaaction_click_events`** :

1. Cliquer sur **"Data sources"** dans le menu de gauche
2. Cliquer sur **"New Data Source"**
3. **Option A** : Coller le contenu du fichier
   - Ouvrir `packages/tinybird/datasources/traaaction_click_events.datasource`
   - Copier TOUT le contenu
   - Coller dans l'éditeur Tinybird
   - Cliquer **"Create"**

4. **Option B** : Utiliser l'import de fichier
   - Cliquer sur **"Import from file"**
   - Sélectionner `packages/tinybird/datasources/traaaction_click_events.datasource`
   - Cliquer **"Create"**

### Étape 3 : Répéter pour les 14 datasources

Répéter l'étape 2 pour chaque fichier dans `packages/tinybird/datasources/traaaction_*.datasource`.

---

## ✅ MÉTHODE 2 : VIA LA CLI (Si SSL fonctionne)

### Étape 1 : Configurer la CLI

```powershell
# Configurer le token et l'host
$env:TB_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$env:TB_HOST = "https://api.eu.tinybird.co"
```

### Étape 2 : Déployer chaque datasource

```powershell
cd C:\Users\Lucas\Desktop\track

# Déployer toutes les datasources une par une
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

### Étape 3 : Vérifier

```powershell
tb datasource ls
```

Vous devriez voir les 14 datasources `traaaction_*`.

---

## 🔍 VÉRIFICATION

### Dans Tinybird UI

1. Aller dans **"Data sources"**
2. Vérifier que vous avez les 14 datasources `traaaction_*` :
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

### Tester les Endpoints

Une fois les datasources créées, tester :

```bash
# Tester track/lead
curl -X POST http://localhost:8888/api/track/lead \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "clickId": "test123",
    "eventName": "signup",
    "customerExternalId": "customer123"
  }'
```

Puis vérifier dans Tinybird UI que l'événement apparaît dans `traaaction_lead_events`.

---

## 🗑️ SUPPRESSION DES ANCIENNES DATASOURCES DUB_*

**⚠️ ATTENTION** : Ne supprimer QUE après avoir vérifié que tout fonctionne avec `traaaction_*` !

### Via Tinybird UI

1. Aller dans **"Data sources"**
2. Pour chaque datasource `dub_*` :
   - Cliquer sur la datasource
   - Cliquer sur **"Delete"** ou **"Remove"**
   - Confirmer la suppression

### Via CLI

```powershell
# Configurer le token
$env:TB_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$env:TB_HOST = "https://api.eu.tinybird.co"

# Supprimer chaque datasource dub_*
tb datasource rm dub_click_events
tb datasource rm dub_lead_events
tb datasource rm dub_sale_events
tb datasource rm dub_click_events_mv
tb datasource rm dub_lead_events_mv
tb datasource rm dub_sale_events_mv
tb datasource rm dub_click_events_id
tb datasource rm dub_links_metadata
tb datasource rm dub_links_metadata_latest
tb datasource rm dub_conversion_events_log
tb datasource rm dub_import_error_logs
tb datasource rm dub_first_sale_mv
tb datasource rm dub_webhook_events
tb datasource rm dub_audit_logs
```

### Supprimer le token dub_tinybird_token

```powershell
tb token rm dub_tinybird_token
```

---

## 📋 CHECKLIST COMPLÈTE

### Déploiement
- [ ] 14 datasources `traaaction_*` créées dans Tinybird
- [ ] Token `traaaction_tinybird_token` créé (optionnel, peut être créé automatiquement)
- [ ] Vérification dans Tinybird UI que toutes les datasources existent

### Tests
- [ ] Test endpoint `/api/track/lead` fonctionne
- [ ] Test endpoint `/api/track/sale` fonctionne
- [ ] Vérification dans Tinybird que les événements arrivent dans `traaaction_*`

### Nettoyage (APRÈS VÉRIFICATION)
- [ ] Suppression des 14 datasources `dub_*`
- [ ] Suppression du token `dub_tinybird_token`

---

## ⚠️ NOTES IMPORTANTES

1. **Ne supprimez PAS les datasources `dub_*` avant d'avoir vérifié que tout fonctionne avec `traaaction_*`**
2. **Le code est déjà prêt** : Il utilise `traaaction_*` partout
3. **Les fichiers `.datasource` sont prêts** : Tous dans `packages/tinybird/datasources/`

---

## 🎯 ORDRE D'EXÉCUTION

1. ✅ **Créer les 14 datasources `traaaction_*`** (via UI ou CLI)
2. ✅ **Vérifier dans Tinybird UI** que toutes existent
3. ✅ **Tester les endpoints** track/lead et track/sale
4. ✅ **Vérifier que les événements arrivent** dans les nouvelles datasources
5. ✅ **Supprimer les datasources `dub_*`** (une fois tout vérifié)
6. ✅ **Supprimer le token `dub_tinybird_token`**

---

**Status** : ⚠️ **DÉPLOIEMENT MANUEL REQUIS**  
**Temps estimé** : 20-30 minutes


