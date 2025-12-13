# 🔐 AUTHENTIFICATION TINYBIRD - GUIDE

**Date** : 5 décembre 2025  
**Workspace** : traaaction (gcp/europe-west2)

---

## 🎯 DEUX MÉTHODES D'AUTHENTIFICATION

### MÉTHODE 1 : Via navigateur (tb login) ✅ RECOMMANDÉ

```powershell
# Configurer le host
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"

# Lancer l'authentification
tb login --host https://api.europe-west2.gcp.tinybird.co
```

**Ce qui va se passer** :
1. Un navigateur va s'ouvrir automatiquement
2. Vous devrez vous connecter à votre compte Tinybird
3. Autoriser l'accès pour la CLI
4. La CLI sera automatiquement authentifiée

**Si le navigateur ne s'ouvre pas** :
- Copiez l'URL affichée dans le terminal
- Ouvrez-la manuellement dans votre navigateur
- Connectez-vous et autorisez l'accès

---

### MÉTHODE 2 : Via token admin (direct)

Si vous avez déjà le token admin du workspace :

```powershell
# Configurer le host et le token
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN_ICI"

# Vérifier la connexion
tb workspace
```

**Pour récupérer le token admin** :
1. Aller sur https://cloud.tinybird.co/gcp/europe-west2/traaaction
2. Settings → Tokens
3. Copier le token Admin

---

## ❌ ERREUR : "tb datasource create"

**Ne pas utiliser** `tb datasource create` car :
- ❌ C'est pour créer une datasource **localement** (nécessite Docker)
- ❌ C'est une commande **interactive** pour créer une nouvelle datasource
- ❌ Vous avez déjà les fichiers `.datasource` prêts à déployer

**Utiliser à la place** `tb push` pour déployer vos fichiers existants :

```powershell
# Déployer une datasource existante
tb push packages\tinybird\datasources\traaaction_click_events.datasource
```

---

## ✅ BONNE MÉTHODE : Déployer les datasources existantes

### Étape 1 : Authentification

**Option A : Via navigateur (recommandé)**
```powershell
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
tb login --host https://api.europe-west2.gcp.tinybird.co
# Suivre les instructions dans le navigateur
```

**Option B : Via token**
```powershell
$env:TB_HOST = "https://api.europe-west2.gcp.tinybird.co"
$env:TB_TOKEN = "VOTRE_TOKEN_ADMIN"
tb workspace  # Vérifier la connexion
```

### Étape 2 : Déployer les datasources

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

### Étape 3 : Build et Deploy

```powershell
# Build du projet
tb build

# Déploiement en production
tb --cloud deploy
```

---

## 📋 RÉSUMÉ

| Commande | Usage | Nécessite Docker ? |
|----------|-------|-------------------|
| `tb login` | Authentification via navigateur | ❌ Non |
| `tb datasource create` | Créer une datasource localement | ✅ Oui (Tinybird Local) |
| `tb push <file>` | Déployer un fichier vers le cloud | ❌ Non |
| `tb build` | Compiler le projet | ❌ Non |
| `tb --cloud deploy` | Déployer vers le cloud | ❌ Non |

---

**Status** : ✅ **UTILISER `tb push` POUR DÉPLOYER LES DATASOURCES EXISTANTES**

