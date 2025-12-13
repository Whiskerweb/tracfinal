# 🚀 DÉPLOIEMENT TINYBIRD - GUIDE FINAL

**Date** : 5 décembre 2025  
**Status** : ⚠️ **DÉPLOIEMENT MANUEL VIA UI**

---

## 🎯 OBJECTIF

Créer toutes les datasources `traaaction_*` dans Tinybird pour remplacer les `dub_*`.

---

## ✅ CE QUI EST PRÊT

**14 fichiers `.datasource` créés** dans `packages/tinybird/datasources/` :

✅ Tous les fichiers `traaaction_*.datasource` sont prêts à être déployés.

---

## 🚀 DÉPLOIEMENT VIA L'INTERFACE WEB TINYBIRD

### Étape 1 : Ouvrir Tinybird

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Se connecter avec votre compte
3. Vous devriez voir votre workspace "traaaction"

### Étape 2 : Créer les Datasources

Pour **chaque fichier** dans `packages/tinybird/datasources/traaaction_*.datasource` :

1. Cliquer sur **"Data sources"** dans le menu de gauche
2. Cliquer sur **"New Data Source"** (bouton en haut à droite)
3. **Copier le contenu complet** du fichier `.datasource` depuis VS Code
4. **Coller dans l'éditeur** Tinybird
5. Cliquer sur **"Create"** ou **"Deploy"**

**Fichiers à déployer (dans l'ordre)** :

1. `traaaction_click_events.datasource`
2. `traaaction_lead_events.datasource`
3. `traaaction_sale_events.datasource`
4. `traaaction_click_events_mv.datasource`
5. `traaaction_lead_events_mv.datasource`
6. `traaaction_sale_events_mv.datasource`
7. `traaaction_click_events_id.datasource`
8. `traaaction_links_metadata.datasource`
9. `traaaction_links_metadata_latest.datasource`
10. `traaaction_conversion_events_log.datasource`
11. `traaaction_import_error_logs.datasource`
12. `traaaction_first_sale_mv.datasource`
13. `traaaction_webhook_events.datasource`
14. `traaaction_audit_logs.datasource`

**Temps estimé** : 2-3 minutes par datasource = **30-40 minutes total**

---

## 📋 CONTENU DES FICHIERS

### 1. traaaction_click_events.datasource

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `alias_link_id` Nullable(String) `json:$.alias_link_id`,
    `url` String `json:$.url`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `user_id` Nullable(Int64) `json:$.user_id`,
    `identity_hash` Nullable(String) `json:$.identity_hash`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `continent` LowCardinality(String) `json:$.continent`,
    `vercel_region` Nullable(String) `json:$.vercel_region`,
    `trigger` String `json:$.trigger`,
    `workspace_id` Nullable(String) `json:$.workspace_id`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id, click_id"
```

### 2. traaaction_lead_events.datasource

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `event_id` String `json:$.event_id`,
    `event_name` String `json:$.event_name`,
    `customer_id` String `json:$.customer_id`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `url` String `json:$.url`,
    `continent` LowCardinality(String) `json:$.continent`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `metadata` String `json:$.metadata`,
    `trigger` String `json:$.trigger`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`,
    `workspace_id` Nullable(String) `json:$.workspace_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id, customer_id"
```

### 3. traaaction_sale_events.datasource

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `event_id` String `json:$.event_id`,
    `event_name` String `json:$.event_name`,
    `customer_id` String `json:$.customer_id`,
    `payment_processor` LowCardinality(String) `json:$.payment_processor`,
    `invoice_id` String `json:$.invoice_id`,
    `amount` UInt32 `json:$.amount`,
    `currency` LowCardinality(String) `json:$.currency`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `url` String `json:$.url`,
    `continent` LowCardinality(String) `json:$.continent`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `metadata` String `json:$.metadata`,
    `trigger` String `json:$.trigger`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`,
    `workspace_id` Nullable(String) `json:$.workspace_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id"
```

**Note** : Pour les 11 autres fichiers, ouvrez-les dans VS Code et copiez leur contenu.

---

## 🔍 VÉRIFICATION

### Dans Tinybird UI

1. Aller dans **"Data sources"**
2. Vérifier que vous avez **14 datasources** `traaaction_*`
3. Comparer les schémas avec les `dub_*` correspondantes pour vérifier qu'ils sont identiques

### Tester les Endpoints

Une fois les datasources créées, tester :

```bash
# Test track/lead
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

## 🗑️ SUPPRESSION DUB_* (APRÈS VÉRIFICATION)

**⚠️ ATTENTION** : Ne supprimer QUE après avoir vérifié que tout fonctionne avec `traaaction_*` !

### Via Tinybird UI

1. Aller dans **"Data sources"**
2. Pour chaque datasource `dub_*` :
   - Cliquer sur la datasource
   - Cliquer sur **"Delete"** ou **"Remove"** (icône poubelle)
   - Confirmer la suppression

**Datasources à supprimer** :
- `dub_click_events`
- `dub_lead_events`
- `dub_sale_events`
- `dub_click_events_mv`
- `dub_lead_events_mv`
- `dub_sale_events_mv`
- `dub_click_events_id`
- `dub_links_metadata`
- `dub_links_metadata_latest`
- `dub_conversion_events_log`
- `dub_import_error_logs`
- `dub_first_sale_mv`
- `dub_webhook_events`
- `dub_audit_logs`

### Supprimer le token dub_tinybird_token

Dans Tinybird UI :
1. Aller dans **"Settings"** → **"Tokens"**
2. Trouver `dub_tinybird_token`
3. Cliquer sur **"Delete"** ou **"Remove"**

---

## 📋 CHECKLIST COMPLÈTE

### Déploiement
- [ ] 14 datasources `traaaction_*` créées dans Tinybird UI
- [ ] Vérification dans Tinybird UI que toutes existent
- [ ] Vérification que les schémas sont identiques aux `dub_*`

### Tests
- [ ] Test endpoint `/api/track/lead` fonctionne
- [ ] Test endpoint `/api/track/sale` fonctionne
- [ ] Vérification dans Tinybird que les événements arrivent dans `traaaction_*`

### Nettoyage (APRÈS VÉRIFICATION)
- [ ] Suppression des 14 datasources `dub_*` dans Tinybird UI
- [ ] Suppression du token `dub_tinybird_token` dans Tinybird UI

---

## ⚠️ NOTES IMPORTANTES

1. **Ne supprimez PAS les datasources `dub_*` avant d'avoir vérifié que tout fonctionne**
2. **Le code est déjà prêt** : Il utilise `traaaction_*` partout
3. **Les fichiers sont prêts** : Tous dans `packages/tinybird/datasources/`
4. **Problème SSL** : La CLI rencontre des erreurs SSL, donc le déploiement manuel via UI est recommandé

---

## 🎯 ORDRE D'EXÉCUTION

1. ✅ **Créer les 14 datasources `traaaction_*`** dans Tinybird UI
2. ✅ **Vérifier dans Tinybird UI** que toutes existent
3. ✅ **Tester les endpoints** track/lead et track/sale
4. ✅ **Vérifier que les événements arrivent** dans les nouvelles datasources
5. ✅ **Supprimer les datasources `dub_*`** dans Tinybird UI (une fois tout vérifié)
6. ✅ **Supprimer le token `dub_tinybird_token`** dans Tinybird UI

---

**Status** : ⚠️ **DÉPLOIEMENT MANUEL REQUIS VIA TINYBIRD UI**  
**URL** : https://cloud.tinybird.co/gcp/europe-west2/traaaction  
**Temps estimé** : 30-40 minutes


