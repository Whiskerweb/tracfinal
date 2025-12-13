# 🚀 GUIDE : METTRE À JOUR TINYBIRD

**Date** : 5 décembre 2025  
**Objectif** : Déployer tous les changements (datasources et pipes traaaction_*) vers Tinybird

---

## 🎯 SITUATION ACTUELLE

✅ **Localement** :
- ✅ Fichiers `dub_*` supprimés
- ✅ Références `dub_*` remplacées par `traaaction_*` dans les pipes
- ✅ 14 datasources `traaaction_*.datasource` prêtes
- ✅ 19 pipes mis à jour

⚠️ **Dans Tinybird** :
- Des datasources `dub_*` peuvent encore exister
- Les pipes peuvent encore référencer `dub_*`
- Il faut déployer les changements et nettoyer

---

## 🚀 MÉTHODE 1 : Script automatique (RECOMMANDÉ)

### Exécuter le script de déploiement complet

```powershell
cd C:\Users\Lucas\Desktop\track

# S'assurer d'être authentifié
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"  # Si nécessaire

# Exécuter le script
powershell -ExecutionPolicy Bypass -File scripts\DEPLOYER_TINYBIRD_COMPLET.ps1
```

**Ce que fait le script** :
1. ✅ Vérifie l'authentification
2. ✅ Liste les datasources existantes
3. ✅ Déploie toutes les datasources `traaaction_*`
4. ✅ Déploie tous les pipes mis à jour
5. ✅ Supprime les datasources `dub_*` existantes dans Tinybird

---

## 🚀 MÉTHODE 2 : Commandes manuelles

### Étape 1 : Authentification

```powershell
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"

# Option A : Via navigateur
tb login --host https://api.europe-west2.gcp.tinybird.co

# Option B : Via token
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"
tb workspace  # Vérifier la connexion
```

### Étape 2 : Déployer les datasources traaaction_*

```powershell
cd C:\Users\Lucas\Desktop\track

# Déployer toutes les datasources traaaction_*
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

**Alternative** : Déployer toutes en une fois avec un script :

```powershell
$datasources = Get-ChildItem -Path "packages\tinybird\datasources" -Filter "traaaction_*.datasource"
foreach ($ds in $datasources) {
    Write-Host "Deploiement: $($ds.Name)"
    tb push $ds.FullName
}
```

### Étape 3 : Déployer tous les pipes

```powershell
# Déployer tous les pipes
$pipes = Get-ChildItem -Path "packages\tinybird\pipes" -Filter "*.pipe"
foreach ($pipe in $pipes) {
    Write-Host "Deploiement: $($pipe.Name)"
    tb push $pipe.FullName
}
```

### Étape 4 : Supprimer les datasources dub_* dans Tinybird

```powershell
# Supprimer toutes les datasources dub_*
tb datasource drop dub_click_events --yes
tb datasource drop dub_lead_events --yes
tb datasource drop dub_sale_events --yes
tb datasource drop dub_click_events_mv --yes
tb datasource drop dub_lead_events_mv --yes
tb datasource drop dub_sale_events_mv --yes
tb datasource drop dub_click_events_id --yes
tb datasource drop dub_links_metadata --yes
tb datasource drop dub_links_metadata_latest --yes
tb datasource drop dub_conversion_events_log --yes
tb datasource drop dub_import_error_logs --yes
tb datasource drop dub_first_sale_mv --yes
tb datasource drop dub_webhook_events --yes
tb datasource drop dub_audit_logs --yes
```

---

## ✅ VÉRIFICATION

### Via CLI

```powershell
# Lister les datasources
tb datasource ls

# Vous devriez voir uniquement les datasources traaaction_*
```

### Via Tinybird UI

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Aller dans **"Data sources"**
3. Vérifier que :
   - ✅ **14 datasources** `traaaction_*` existent
   - ✅ **Aucune datasource** `dub_*` n'existe plus
4. Aller dans **"Pipes"**
5. Vérifier que tous les pipes utilisent `traaaction_*` (pas `dub_*`)

---

## 📋 CHECKLIST

- [ ] Authentification réussie (`tb workspace` fonctionne)
- [ ] 14 datasources `traaaction_*` déployées
- [ ] 19 pipes déployés
- [ ] Datasources `dub_*` supprimées dans Tinybird
- [ ] Vérification dans Tinybird UI que tout est correct

---

## ⚠️ NOTES IMPORTANTES

1. **L'ordre est important** : Déployer d'abord les datasources, puis les pipes
2. **Les pipes dépendent des datasources** : Si une datasource n'existe pas, le pipe échouera
3. **Suppression des `dub_*`** : Ne supprimer QUE après avoir vérifié que tout fonctionne avec `traaaction_*`

---

## 🎯 RÉSUMÉ DES COMMANDES

```powershell
# 1. Configurer
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"  # Si nécessaire

# 2. Vérifier
tb workspace

# 3. Déployer (script automatique)
powershell -ExecutionPolicy Bypass -File scripts\DEPLOYER_TINYBIRD_COMPLET.ps1

# OU déployer manuellement
tb push packages\tinybird\datasources\traaaction_*.datasource
tb push packages\tinybird\pipes\*.pipe

# 4. Nettoyer
tb datasource drop dub_* --yes
```

---

**Status** : ⚠️ **PRÊT POUR DÉPLOIEMENT**  
**Prochaine étape** : Exécuter le script `DEPLOYER_TINYBIRD_COMPLET.ps1` ou les commandes manuelles

