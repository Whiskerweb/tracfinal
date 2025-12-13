# 📊 RAPPORT DÉPLOIEMENT TINYBIRD

**Date** : 5 décembre 2025  
**Status** : ⚠️ **DÉPLOIEMENT MANUEL REQUIS**

---

## 🎯 SITUATION

**Problème SSL détecté** : La CLI Tinybird (`tb`) rencontre des erreurs SSL lors de la connexion à l'API EU (`api.eu.tinybird.co`).

**Solution** : Déploiement manuel via l'interface web Tinybird ou via CLI une fois le problème SSL résolu.

---

## ✅ FICHIERS PRÊTS

**14 fichiers `.datasource` créés** dans `packages/tinybird/datasources/` :

1. ✅ `traaaction_click_events.datasource`
2. ✅ `traaaction_lead_events.datasource`
3. ✅ `traaaction_sale_events.datasource`
4. ✅ `traaaction_click_events_mv.datasource`
5. ✅ `traaaction_lead_events_mv.datasource`
6. ✅ `traaaction_sale_events_mv.datasource`
7. ✅ `traaaction_click_events_id.datasource`
8. ✅ `traaaction_links_metadata.datasource`
9. ✅ `traaaction_links_metadata_latest.datasource`
10. ✅ `traaaction_conversion_events_log.datasource`
11. ✅ `traaaction_import_error_logs.datasource`
12. ✅ `traaaction_first_sale_mv.datasource`
13. ✅ `traaaction_webhook_events.datasource`
14. ✅ `traaaction_audit_logs.datasource`

---

## 📋 INFORMATIONS TINYBIRD

**Workspace Admin Token** :
```
p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4
```

**API URL** : `https://api.eu.tinybird.co` (EU region, gcp-europe-west2)

**UI URL** : `https://ui.eu.tinybird.co`

---

## 🚀 DÉPLOIEMENT MANUEL

### Option A : Via Tinybird UI (RECOMMANDÉ)

1. Aller sur https://ui.eu.tinybird.co
2. Se connecter avec votre compte
3. Pour chaque fichier dans `packages/tinybird/datasources/traaaction_*.datasource` :
   - Cliquer "New Data Source"
   - Coller le contenu du fichier
   - Cliquer "Create"

**Temps estimé** : 20-30 minutes pour 14 datasources

### Option B : Via CLI (Si SSL fonctionne)

```powershell
# Configurer
$env:TB_TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4"
$env:TB_HOST = "https://api.eu.tinybird.co"

# Déployer
cd C:\Users\Lucas\Desktop\track
tb push packages\tinybird\datasources\traaaction_click_events.datasource
tb push packages\tinybird\datasources\traaaction_lead_events.datasource
# ... etc pour les 14 fichiers
```

---

## 🔍 VÉRIFICATION

### Dans Tinybird UI

1. Aller dans "Data sources"
2. Vérifier que vous avez les 14 datasources `traaaction_*`
3. Vérifier qu'elles ont le même schéma que les `dub_*` correspondantes

### Tester les Endpoints

```bash
# Test track/lead
curl -X POST http://localhost:8888/api/track/lead \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"clickId": "test123", "eventName": "signup", "customerExternalId": "customer123"}'
```

Vérifier dans Tinybird que l'événement apparaît dans `traaaction_lead_events`.

---

## 🗑️ SUPPRESSION DUB_* (APRÈS VÉRIFICATION)

**⚠️ NE SUPPRIMER QUE APRÈS AVOIR VÉRIFIÉ QUE TOUT FONCTIONNE !**

### Via Tinybird UI

1. Aller dans "Data sources"
2. Pour chaque `dub_*` : Cliquer → Delete → Confirmer

### Via Script

```powershell
cd C:\Users\Lucas\Desktop\track
powershell -ExecutionPolicy Bypass -File scripts\DELETE_DUB_DATASOURCES.ps1
```

Le script demande confirmation avant de supprimer.

---

## 📋 CHECKLIST

- [ ] 14 datasources `traaaction_*` créées dans Tinybird
- [ ] Vérification dans Tinybird UI que toutes existent
- [ ] Test endpoint `/api/track/lead` fonctionne
- [ ] Test endpoint `/api/track/sale` fonctionne
- [ ] Vérification que les événements arrivent dans `traaaction_*`
- [ ] (Après vérification) Suppression des datasources `dub_*`
- [ ] (Après vérification) Suppression du token `dub_tinybird_token`

---

**Status** : ⚠️ **DÉPLOIEMENT MANUEL REQUIS**  
**Guide complet** : Voir `GUIDE_DEPLOIEMENT_TINYBIRD_MANUEL.md`


