# 📋 PHASE 3 - INSTRUCTIONS MANUELLES

**Date** : 5 décembre 2025  
**Status** : ⚠️ **RENOMMAGE DOSSIERS MANUEL REQUIS**

---

## ✅ CE QUI A ÉTÉ FAIT

- ✅ **34+ fichiers modifiés** : Toutes les références `app.dub.co`, `partners.dub.co` et `admin.dub.co` dans le code ont été remplacées par `app.traaaction.com`, `partners.traaaction.com` et `admin.traaaction.com`

---

## ⚠️ CE QUI RESTE À FAIRE

### RENOMMER LES DOSSIERS MANUELLEMENT

Les dossiers n'ont pas pu être renommés automatiquement (accès refusé - fichiers probablement ouverts).

**À faire** :

1. **Fermer VS Code et tous les processus** qui utilisent ces fichiers

2. **Renommer les dossiers** dans l'Explorateur Windows :

   **Dossier 1** :
   - Ancien : `apps\web\app\app.dub.co`
   - Nouveau : `apps\web\app\app.traaaction.com`

   **Dossier 2** :
   - Ancien : `apps\web\app\(ee)\app.dub.co`
   - Nouveau : `apps\web\app\(ee)\app.traaaction.com`

   **Dossier 3** :
   - Ancien : `apps\web\app\(ee)\partners.dub.co`
   - Nouveau : `apps\web\app\(ee)\partners.traaaction.com`

   **Dossier 4** :
   - Ancien : `apps\web\app\(ee)\admin.dub.co`
   - Nouveau : `apps\web\app\(ee)\admin.traaaction.com`

3. **OU utiliser PowerShell** (après avoir fermé VS Code) :
   ```powershell
   cd C:\Users\Lucas\Desktop\track
   
   Rename-Item -Path "apps\web\app\app.dub.co" -NewName "app.traaaction.com"
   Rename-Item -Path "apps\web\app\(ee)\app.dub.co" -NewName "app.traaaction.com"
   Rename-Item -Path "apps\web\app\(ee)\partners.dub.co" -NewName "partners.traaaction.com"
   Rename-Item -Path "apps\web\app\(ee)\admin.dub.co" -NewName "admin.traaaction.com"
   ```

---

## ✅ VÉRIFICATION

Après renommage, vérifier :

```powershell
# Doit retourner 0
Select-String -Path "**/*.ts","**/*.tsx" -Pattern "app\.dub\.co|partners\.dub\.co|admin\.dub\.co" | 
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git' } |
  Measure-Object
```

---

**Status** : ⚠️ **RENOMMAGE DOSSIERS MANUEL REQUIS**  
**Prochaine étape** : Renommer les dossiers manuellement, puis passer à Phase 4
