# 🔄 GUIDE MIGRATION TINYBIRD : dub_* → traaaction_*

**Date** : 5 décembre 2025  
**Status** : ⚠️ **ACTION REQUISE**

---

## 🎯 OBJECTIF

Renommer toutes les datasources Tinybird de `dub_*` vers `traaaction_*` pour correspondre au code qui a déjà été modifié.

---

## 📊 SITUATION ACTUELLE

D'après votre dashboard Tinybird, vous avez les datasources suivantes (créées il y a 8 jours) :
- `dub_links_metadata_latest`
- `dub_sale_events`
- `dub_lead_events_mv`
- `dub_sale_events_mv`
- `dub_conversion_events_log`
- `dub_import_error_logs`
- `dub_click_events_id`
- `dub_first_sale_mv`

**Problème** : Le code utilise maintenant `traaaction_*` mais les datasources dans Tinybird sont encore `dub_*`.

---

## ✅ SOLUTION : 2 OPTIONS

### Option A : Script Automatique (RECOMMANDÉ)

**Utiliser le script PowerShell** : `scripts/migrate-tinybird-datasources.ps1`

**Prérequis** :
1. Variables d'environnement Tinybird configurées :
   ```powershell
   $env:TINYBIRD_API_KEY = "votre-clé-api"
   $env:TINYBIRD_API_URL = "https://api.tinybird.co"  # ou https://api.eu.tinybird.co
   ```

2. Ou créer `.env.local` dans `apps/web` :
   ```env
   TINYBIRD_API_KEY=votre-clé-api
   TINYBIRD_API_URL=https://api.tinybird.co
   ```

**Exécution** :
```powershell
cd C:\Users\Lucas\Desktop\track
powershell -ExecutionPolicy Bypass -File scripts\migrate-tinybird-datasources.ps1
```

**Ce que fait le script** :
1. Liste toutes les datasources `dub_*`
2. Récupère leurs schémas SQL
3. Crée de nouvelles datasources `traaaction_*` avec les mêmes schémas
4. Affiche un rapport de migration

---

### Option B : Migration Manuelle (Si le script ne fonctionne pas)

#### Étape 1 : Identifier les Datasources à Migrer

Dans votre dashboard Tinybird, notez toutes les datasources `dub_*` :
- `dub_click_events` → `traaaction_click_events`
- `dub_lead_events` → `traaaction_lead_events`
- `dub_sale_events` → `traaaction_sale_events`
- `dub_click_events_mv` → `traaaction_click_events_mv`
- `dub_lead_events_mv` → `traaaction_lead_events_mv`
- `dub_sale_events_mv` → `traaaction_sale_events_mv`
- `dub_click_events_id` → `traaaction_click_events_id`
- `dub_links_metadata_latest` → `traaaction_links_metadata_latest`
- `dub_conversion_events_log` → `traaaction_conversion_events_log`
- `dub_import_error_logs` → `traaaction_import_error_logs`
- `dub_first_sale_mv` → `traaaction_first_sale_mv`

#### Étape 2 : Créer les Nouvelles Datasources

Pour chaque datasource `dub_*` :

1. **Ouvrir la datasource** dans Tinybird
2. **Copier le schéma SQL** (onglet "Schema" ou "SQL")
3. **Créer une nouvelle datasource** :
   - Cliquer "New Data Source"
   - Nom : `traaaction_*` (remplacer `dub_` par `traaaction_`)
   - Coller le schéma SQL modifié (remplacer le nom de la table)
   - Cliquer "Create"

**Exemple pour `dub_click_events`** :

```sql
-- Ancien schéma (dub_click_events)
CREATE TABLE dub_click_events (
  timestamp String,
  click_id String,
  workspace_id String,
  link_id String,
  ...
) ENGINE = MergeTree
ORDER BY (timestamp, click_id);

-- Nouveau schéma (traaaction_click_events)
CREATE TABLE traaaction_click_events (
  timestamp String,
  click_id String,
  workspace_id String,
  link_id String,
  ...
) ENGINE = MergeTree
ORDER BY (timestamp, click_id);
```

#### Étape 3 : (Optionnel) Migrer les Données

Si vous avez des données dans les anciennes datasources :

```sql
-- Dans Tinybird SQL Editor
INSERT INTO traaaction_click_events
SELECT * FROM dub_click_events;

INSERT INTO traaaction_lead_events
SELECT * FROM dub_lead_events;

INSERT INTO traaaction_sale_events
SELECT * FROM dub_sale_events;
```

#### Étape 4 : Mettre à Jour les Pipes

Si vous avez des pipes qui utilisent les anciennes datasources, mettez-les à jour :

1. Ouvrir chaque pipe
2. Remplacer `dub_*` par `traaaction_*` dans les requêtes SQL
3. Sauvegarder

---

## 🔍 VÉRIFICATION

### Vérifier que les Nouvelles Datasources Existent

Dans Tinybird :
1. Aller dans "Data sources"
2. Vérifier que vous avez :
   - ✅ `traaaction_click_events`
   - ✅ `traaaction_lead_events`
   - ✅ `traaaction_sale_events`
   - ✅ Et toutes les autres `traaaction_*`

### Tester les Endpoints

1. **Tester `/api/track/lead`** :
   ```bash
   curl -X POST https://api.traaaction.com/api/track/lead \
     -H "Authorization: Bearer YOUR_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
       "clickId": "test123",
       "eventName": "signup",
       "customerExternalId": "customer123"
     }'
   ```

2. **Vérifier dans Tinybird** :
   - Aller dans `traaaction_lead_events`
   - Vérifier qu'un nouvel événement apparaît

---

## 📋 CHECKLIST

- [ ] Variables d'environnement Tinybird configurées
- [ ] Script de migration exécuté (ou migration manuelle)
- [ ] Nouvelles datasources `traaaction_*` créées
- [ ] (Optionnel) Données migrées depuis `dub_*`
- [ ] Pipes mis à jour (si nécessaire)
- [ ] Test des endpoints track/lead et track/sale
- [ ] Vérification dans Tinybird que les événements arrivent

---

## ⚠️ NOTES IMPORTANTES

1. **Les anciennes datasources `dub_*` peuvent être supprimées** une fois la migration terminée et testée
2. **Les pipes doivent être mis à jour** si ils référencent les anciennes datasources
3. **Le code est déjà prêt** : Il utilise `traaaction_*` partout
4. **Aucune modification de code nécessaire** : Seulement la création des datasources dans Tinybird

---

## 🎯 PROCHAINES ÉTAPES

1. **Exécuter le script de migration** ou faire la migration manuelle
2. **Tester les endpoints** track/lead et track/sale
3. **Vérifier dans Tinybird** que les événements arrivent dans les nouvelles datasources
4. **Supprimer les anciennes datasources** `dub_*` (une fois tout testé)

---

**Status** : ⚠️ **ACTION REQUISE DANS TINYBIRD**  
**Temps estimé** : 15-30 minutes
