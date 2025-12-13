# 🚀 INSTRUCTIONS DÉPLOIEMENT TINYBIRD

**Date** : 5 décembre 2025  
**Status** : ⚠️ **ACTION REQUISE**

---

## 🎯 OBJECTIF

Déployer toutes les datasources `traaaction_*` dans votre instance Tinybird pour remplacer les `dub_*`.

---

## 📊 DATASOURCES À DÉPLOYER

**14 datasources** à créer :

1. ✅ `traaaction_click_events` (fichier créé)
2. ✅ `traaaction_lead_events` (fichier créé)
3. ✅ `traaaction_sale_events` (fichier créé)
4. ✅ `traaaction_click_events_mv` (fichier créé)
5. ✅ `traaaction_lead_events_mv` (fichier créé)
6. ✅ `traaaction_sale_events_mv` (fichier créé)
7. ✅ `traaaction_click_events_id` (fichier créé)
8. ✅ `traaaction_links_metadata` (fichier créé)
9. ✅ `traaaction_links_metadata_latest` (fichier créé)
10. ✅ `traaaction_conversion_events_log` (fichier créé)
11. ✅ `traaaction_import_error_logs` (fichier créé)
12. ✅ `traaaction_first_sale_mv` (fichier créé)
13. ✅ `traaaction_webhook_events` (fichier créé)
14. ✅ `traaaction_audit_logs` (fichier créé)

---

## ✅ SOLUTION : 2 OPTIONS

### Option A : Script Automatique (RECOMMANDÉ)

**Prérequis** :
1. **Installer la CLI Tinybird** :
   ```powershell
   npm install -g @tinybird/cli
   # OU
   pip install tinybird-cli
   ```

2. **Se connecter à Tinybird** :
   ```powershell
   tb auth
   ```
   Suivez les instructions pour vous authentifier.

**Exécuter le script** :
```powershell
cd C:\Users\Lucas\Desktop\track
powershell -ExecutionPolicy Bypass -File scripts\deploy-all-tinybird-datasources.ps1
```

**Ce que fait le script** :
- Utilise la CLI `tb datasource create --file` pour chaque fichier `.datasource`
- Déploie les 14 datasources `traaaction_*`
- Affiche un rapport de déploiement

---

### Option B : Déploiement Manuel (Si le script ne fonctionne pas)

**Pour chaque datasource** :

1. **Ouvrir le fichier** dans `packages/tinybird/datasources/`
   - Exemple : `traaaction_click_events.datasource`

2. **Copier le contenu complet**

3. **Dans le terminal** :
   ```powershell
   cd C:\Users\Lucas\Desktop\track
   tb datasource create --file packages\tinybird\datasources\traaaction_click_events.datasource
   ```

4. **Répéter pour chaque datasource** :
   ```powershell
   tb datasource create --file packages\tinybird\datasources\traaaction_lead_events.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_sale_events.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_click_events_mv.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_lead_events_mv.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_sale_events_mv.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_click_events_id.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_links_metadata.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_links_metadata_latest.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_conversion_events_log.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_import_error_logs.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_first_sale_mv.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_webhook_events.datasource
   tb datasource create --file packages\tinybird\datasources\traaaction_audit_logs.datasource
   ```

---

## 🔍 VÉRIFICATION

### 1. Vérifier dans Tinybird UI

Dans votre dashboard Tinybird :
- Aller dans "Data sources"
- Vérifier que vous avez les 14 datasources `traaaction_*` :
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

- [ ] CLI Tinybird installée (`tb --version`)
- [ ] Authentifié à Tinybird (`tb auth`)
- [ ] Script de déploiement exécuté (ou déploiement manuel)
- [ ] 14 datasources `traaaction_*` créées dans Tinybird
- [ ] Test des endpoints track/lead et track/sale
- [ ] Vérification dans Tinybird que les événements arrivent

---

## ⚠️ NOTES IMPORTANTES

1. **Les anciennes datasources `dub_*` peuvent être supprimées** une fois la migration terminée et testée
2. **Le code est déjà prêt** : Il utilise `traaaction_*` partout
3. **Aucune modification de code nécessaire** : Seulement la création des datasources dans Tinybird

---

## 🎯 PROCHAINES ÉTAPES

1. **Installer la CLI Tinybird** (`npm install -g @tinybird/cli` ou `pip install tinybird-cli`)
2. **S'authentifier** (`tb auth`)
3. **Exécuter le script de déploiement** ou faire le déploiement manuel
4. **Vérifier dans Tinybird UI** que toutes les datasources sont créées
5. **Tester les endpoints** track/lead et track/sale
6. **Vérifier dans Tinybird** que les événements arrivent dans les nouvelles datasources
7. **Supprimer les anciennes datasources** `dub_*` (une fois tout testé)

---

**Status** : ⚠️ **ACTION REQUISE DANS TINYBIRD**  
**Temps estimé** : 15-20 minutes
