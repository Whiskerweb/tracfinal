# 🔄 PHASE 3 - RENOMMER ROUTES NEXT.JS

**Date** : 5 décembre 2025  
**Phase** : Renommer routes `app.dub.co` → `app.traaaction.com` et `partners.dub.co` → `partners.traaaction.com`  
**Status** : 🔄 **EN COURS**

---

## 📋 DOSSIERS À RENOMMER

### 1. app.dub.co → app.traaaction.com

**Dossiers** :
- `apps/web/app/app.dub.co/` → `apps/web/app/app.traaaction.com/`
- `apps/web/app/(ee)/app.dub.co/` → `apps/web/app/(ee)/app.traaaction.com/`

**Fichiers** : ~390 fichiers

---

### 2. partners.dub.co → partners.traaaction.com

**Dossiers** :
- `apps/web/app/(ee)/partners.dub.co/` → `apps/web/app/(ee)/partners.traaaction.com/`

**Fichiers** : ~92 fichiers

---

## ⚠️ ATTENTION

**Next.js utilise les noms de dossiers comme routes** :
- `app/app.dub.co/` = route `app.dub.co`
- `app/app.traaaction.com/` = route `app.traaaction.com`

**IMPORTANT** : Après renommage, il faudra aussi :
1. Mettre à jour le middleware pour reconnaître les nouveaux domaines
2. Mettre à jour les variables d'environnement
3. Mettre à jour les références dans le code

---

## 🎯 ÉTAPES

### ÉTAPE 1 : Renommer les dossiers

**Option A : PowerShell (Recommandé)**
```powershell
# Renommer app.dub.co
Rename-Item -Path "apps\web\app\app.dub.co" -NewName "app.traaaction.com"
Rename-Item -Path "apps\web\app\(ee)\app.dub.co" -NewName "app.traaaction.com"

# Renommer partners.dub.co
Rename-Item -Path "apps\web\app\(ee)\partners.dub.co" -NewName "partners.traaaction.com"
```

**Option B : Explorateur Windows**
- Renommer manuellement dans l'explorateur

---

### ÉTAPE 2 : Remplacer références dans le code

**Rechercher et remplacer** :
- `app.dub.co` → `app.traaaction.com`
- `partners.dub.co` → `partners.traaaction.com`

**Fichiers à vérifier** :
- `apps/web/lib/middleware/app.ts`
- `apps/web/lib/middleware/partners.ts`
- `apps/web/next.config.js`
- Tous les fichiers avec références

---

## ✅ VÉRIFICATION

Après renommage, vérifier :
```powershell
# Doit retourner 0
Select-String -Path "**/*.ts","**/*.tsx","**/*.js" -Pattern "app\.dub\.co|partners\.dub\.co" | 
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git' } |
  Measure-Object
```

---

**Status** : 🔄 **EN COURS**  
**Prochaine étape** : Exécuter les renommages
