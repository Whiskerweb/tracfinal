# 🚀 GUIDE : NOUVEAU WORKSPACE TINYBIRD

**Date** : 5 décembre 2025  
**Objectif** : Créer un nouveau workspace Tinybird propre pour Traaaction

---

## 🎯 OPTION 1 : CRÉER UN NOUVEAU WORKSPACE (RECOMMANDÉ)

### Étape 1 : Créer le workspace via l'interface web

1. Aller sur **https://cloud.tinybird.co**
2. Se connecter avec votre compte
3. Cliquer sur **"Create Workspace"** ou **"New Workspace"**
4. Nom : `traaaction` (ou `traaaction-analytics`)
5. Région : **EU (Europe)** → `gcp-europe-west2`
6. Cliquer sur **"Create"**

### Étape 2 : Récupérer le nouveau token admin

1. Dans le nouveau workspace, aller dans **"Settings"** → **"Tokens"**
2. Trouver le token **Admin** (ou créer un nouveau token admin)
3. **Copier le token complet**

### Étape 3 : Mettre à jour la CLI (si SSL fonctionne)

```powershell
# Configurer le nouveau token
$env:TB_TOKEN = "VOTRE_NOUVEAU_TOKEN_ADMIN"
$env:TB_HOST = "https://api.eu.tinybird.co"

# Vérifier la connexion
tb workspace

# Lister les datasources (devrait être vide)
tb datasource ls
```

### Étape 4 : Déployer les datasources traaaction_*

**Méthode A : Via l'interface web (RECOMMANDÉ si CLI ne fonctionne pas)**

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Pour chaque fichier dans `packages/tinybird/datasources/traaaction_*.datasource` :
   - Cliquer **"Data sources"** → **"New Data Source"**
   - Ouvrir le fichier `.datasource` dans VS Code
   - Copier tout le contenu
   - Coller dans l'éditeur Tinybird
   - Cliquer **"Create"**

**Méthode B : Via CLI (si SSL fonctionne)**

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

### Étape 5 : Mettre à jour les variables d'environnement

Dans `apps/web/.env.local` (ou `.env`), mettre à jour :

```bash
TINYBIRD_API_KEY=VOTRE_NOUVEAU_TOKEN_ADMIN
TINYBIRD_API_URL=https://api.eu.tinybird.co
```

---

## 🗑️ OPTION 2 : NETTOYER LE WORKSPACE EXISTANT

### ⚠️ ATTENTION : Cette méthode supprime définitivement les données !

### Étape 1 : Lister les datasources existantes

```powershell
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"
$env:TB_HOST = "https://api.eu.tinybird.co"
tb datasource ls
```

### Étape 2 : Supprimer les datasources dub_*

**Méthode A : Via l'interface web (RECOMMANDÉ)**

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Aller dans **"Data sources"**
3. Pour chaque datasource `dub_*` :
   - Cliquer sur la datasource
   - Cliquer sur **"Delete"** ou **"Remove"**
   - Confirmer la suppression

**Méthode B : Via CLI (si SSL fonctionne)**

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

### Étape 3 : Supprimer le token dub_tinybird_token

**Via l'interface web** :
1. Aller dans **"Settings"** → **"Tokens"**
2. Trouver `dub_tinybird_token`
3. Cliquer sur **"Delete"**

**Via CLI** :
```powershell
tb token rm dub_tinybird_token
```

### Étape 4 : Déployer les datasources traaaction_*

Suivre les mêmes étapes que l'**Option 1, Étape 4**.

---

## 📋 CHECKLIST COMPLÈTE

### Option 1 (Nouveau Workspace)
- [ ] Workspace `traaaction` créé dans Tinybird UI
- [ ] Nouveau token admin récupéré
- [ ] Token configuré dans la CLI (si possible)
- [ ] 14 datasources `traaaction_*` déployées
- [ ] Variables d'environnement mises à jour
- [ ] Test de connexion réussi

### Option 2 (Nettoyage)
- [ ] Datasources `dub_*` supprimées (14 au total)
- [ ] Token `dub_tinybird_token` supprimé
- [ ] 14 datasources `traaaction_*` déployées
- [ ] Vérification dans Tinybird UI

---

## 🔍 VÉRIFICATION

### Dans Tinybird UI

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Aller dans **"Data sources"**
3. Vérifier que vous avez **14 datasources** `traaaction_*`
4. Vérifier qu'il n'y a **plus de datasources** `dub_*`

### Tester la connexion

```bash
# Tester l'endpoint de santé
curl http://localhost:8888/api/dev/health-tinybird
```

---

## ⚠️ NOTES IMPORTANTES

1. **Le problème SSL persiste** : La CLI peut ne pas fonctionner à cause des problèmes réseau
2. **Déploiement manuel recommandé** : Utiliser l'interface web est plus fiable
3. **Contenu prêt** : Tous les fichiers `.datasource` sont dans `packages/tinybird/datasources/`
4. **Guide de contenu** : Utiliser `CONTENU_DATASOURCES_TINYBIRD.md` pour copier-coller

---

## 🎯 RECOMMANDATION FINALE

**Option 1 (Nouveau Workspace)** est recommandée car :
- ✅ Environnement propre, sans données anciennes
- ✅ Pas de risque de mélanger les données
- ✅ Plus facile à gérer

**Déploiement via l'interface web** est recommandé car :
- ✅ Pas de problème SSL
- ✅ Interface visuelle pour vérifier
- ✅ Contrôle total sur chaque datasource

---

**Status** : ⚠️ **DÉPLOIEMENT MANUEL RECOMMANDÉ**  
**Temps estimé** : 30-40 minutes pour créer le workspace et déployer les datasources


