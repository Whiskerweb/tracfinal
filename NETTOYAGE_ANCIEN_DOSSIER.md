# ⚠️ NETTOYAGE REQUIS - ANCIEN DOSSIER app.dub.co

**Date** : 5 décembre 2025  
**Status** : ⚠️ **ACTION REQUISE**

---

## ⚠️ PROBLÈME DÉTECTÉ

Il existe encore un **ancien dossier** `apps/web/app/app.dub.co/` avec **396 fichiers**.

Ce dossier devrait avoir été renommé en `app.traaaction.com` mais il semble qu'il existe en parallèle.

---

## 🎯 SOLUTION

### Option A : Supprimer l'ancien dossier (RECOMMANDÉ)

Si le dossier `app.traaaction.com` contient tous les fichiers nécessaires, supprimer l'ancien :

```powershell
Remove-Item -Path "apps\web\app\app.dub.co" -Recurse -Force
```

### Option B : Vérifier les différences

Si tu veux être sûr, comparer les deux dossiers avant suppression.

---

## ✅ VÉRIFICATION

Après nettoyage, vérifier :

```powershell
# Doit retourner 0
Get-ChildItem -Path "apps\web\app" -Directory | Where-Object { $_.Name -like "*dub*" } | Measure-Object
```

---

**Status** : ⚠️ **NETTOYAGE MANUEL REQUIS**  
**Action** : Supprimer ou renommer le dossier `app.dub.co` restant
