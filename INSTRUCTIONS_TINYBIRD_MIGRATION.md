# 🔄 INSTRUCTIONS MIGRATION TINYBIRD

**Date** : 5 décembre 2025  
**Status** : ⚠️ **ACTION REQUISE**

---

## 🎯 PROBLÈME

Dans votre dashboard Tinybird, vous avez uniquement des datasources avec le préfixe `dub_*` (créées il y a 8 jours), mais le code utilise maintenant `traaaction_*`.

**Datasources existantes (dub_*)** :
- `dub_links_metadata_latest`
- `dub_sale_events`
- `dub_lead_events_mv`
- `dub_sale_events_mv`
- `dub_conversion_events_log`
- `dub_import_error_logs`
- `dub_click_events_id`
- `dub_first_sale_mv`

**Datasources nécessaires (traaaction_*)** :
- `traaaction_click_events` ✅ (fichier créé)
- `traaaction_lead_events` ✅ (fichier créé)
- `traaaction_sale_events` ✅ (fichier créé)

---

## ✅ SOLUTION : 2 OPTIONS

### Option A : Script Automatique (RECOMMANDÉ)

**1. Configurer les variables d'environnement** :

```powershell
# Dans PowerShell
$env:TINYBIRD_API_KEY = "votre-clé-api-tinybird"
$env:TINYBIRD_API_URL = "https://api.tinybird.co"  # ou https://api.eu.tinybird.co pour EU
```

**2. Exécuter le script de déploiement** :

```powershell
cd C:\Users\Lucas\Desktop\track
powershell -ExecutionPolicy Bypass -File scripts\deploy-tinybird-datasources.ps1
```

**Ce que fait le script** :
- Lit les fichiers `.datasource` dans `packages/tinybird/datasources/`
- Les déploie dans votre instance Tinybird via l'API
- Crée les datasources `traaaction_*`

---

### Option B : Déploiement Manuel (Si le script ne fonctionne pas)

**1. Ouvrir le dashboard Tinybird** :
- Aller sur https://ui.tinybird.co (ou https://ui.eu.tinybird.co pour EU)
- Se connecter à votre projet "traaaction"

**2. Pour chaque datasource** :

#### `traaaction_click_events`

1. Cliquer "New Data Source"
2. Nom : `traaaction_click_events`
3. Coller le contenu de `packages/tinybird/datasources/traaaction_click_events.datasource`
4. Cliquer "Create"

#### `traaaction_lead_events`

1. Cliquer "New Data Source"
2. Nom : `traaaction_lead_events`
3. Coller le contenu de `packages/tinybird/datasources/traaaction_lead_events.datasource`
4. Cliquer "Create"

#### `traaaction_sale_events`

1. Cliquer "New Data Source"
2. Nom : `traaaction_sale_events`
3. Coller le contenu de `packages/tinybird/datasources/traaaction_sale_events.datasource`
4. Cliquer "Create"

---

## 🔍 VÉRIFICATION

### 1. Vérifier dans Tinybird

Dans votre dashboard Tinybird :
- Aller dans "Data sources"
- Vérifier que vous avez :
  - ✅ `traaaction_click_events`
  - ✅ `traaaction_lead_events`
  - ✅ `traaaction_sale_events`

### 2. Tester les Endpoints

**Tester `/api/track/lead`** :
```bash
curl -X POST http://localhost:8888/api/track/lead \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "clickId": "test123",
    "eventName": "signup",
    "customerExternalId": "customer123"
  }'
```

**Vérifier dans Tinybird** :
- Aller dans `traaaction_lead_events`
- Vérifier qu'un nouvel événement apparaît

---

## 📋 CHECKLIST

- [ ] Variables d'environnement Tinybird configurées
- [ ] Script de déploiement exécuté (ou déploiement manuel)
- [ ] Datasources `traaaction_*` créées dans Tinybird
- [ ] Test des endpoints track/lead et track/sale
- [ ] Vérification dans Tinybird que les événements arrivent

---

## ⚠️ NOTES IMPORTANTES

1. **Les anciennes datasources `dub_*` peuvent être supprimées** une fois la migration terminée et testée
2. **Le code est déjà prêt** : Il utilise `traaaction_*` partout
3. **Aucune modification de code nécessaire** : Seulement la création des datasources dans Tinybird

---

## 🎯 PROCHAINES ÉTAPES

1. **Exécuter le script de déploiement** ou faire le déploiement manuel
2. **Tester les endpoints** track/lead et track/sale
3. **Vérifier dans Tinybird** que les événements arrivent dans les nouvelles datasources
4. **Supprimer les anciennes datasources** `dub_*` (une fois tout testé)

---

**Status** : ⚠️ **ACTION REQUISE DANS TINYBIRD**  
**Temps estimé** : 10-15 minutes
