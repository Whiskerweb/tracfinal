# 📋 PHASE 1 - INSTRUCTIONS VS CODE

**Méthode** : VS Code Find & Replace (RECOMMANDÉ)  
**Temps** : 5-10 minutes  
**Fiabilité** : 100%

---

## 🎯 ÉTAPES

### 1. Ouvrir VS Code
- Ouvrir le projet dans VS Code

### 2. Ouvrir Find & Replace
- `Ctrl+Shift+H` (ou `Cmd+Shift+H` sur Mac)
- Ou : Menu `Edit` → `Replace in Files`

### 3. Configurer les filtres

**Files to include** :
```
apps/web/**/*.{ts,tsx} packages/**/*.{ts,tsx}
```

**Files to exclude** :
```
node_modules,dist,.next,.git,pnpm-lock,.turbo,PHASE,LOG,test-analytics
```

### 4. Effectuer les 7 remplacements

#### Remplacement 1
- **Find** : `@traaaction/utils`
- **Replace** : `@traaaction/utils`
- Cliquer **"Replace All"** (ou `Ctrl+Alt+Enter`)

#### Remplacement 2
- **Find** : `@traaaction/prisma`
- **Replace** : `@traaaction/prisma`
- Cliquer **"Replace All"**

#### Remplacement 3
- **Find** : `@traaaction/ui`
- **Replace** : `@traaaction/ui`
- Cliquer **"Replace All"**

#### Remplacement 4
- **Find** : `@traaaction/email`
- **Replace** : `@traaaction/email`
- Cliquer **"Replace All"**

#### Remplacement 5
- **Find** : `@traaaction/embed-react`
- **Replace** : `@traaaction/embed-react`
- Cliquer **"Replace All"**

#### Remplacement 6
- **Find** : `@traaaction/embed-core`
- **Replace** : `@traaaction/embed-core`
- Cliquer **"Replace All"**

#### Remplacement 7
- **Find** : `@traaaction/tailwind-config`
- **Replace** : `@traaaction/tailwind-config`
- Cliquer **"Replace All"**

---

## ✅ VÉRIFICATION

Après les remplacements, vérifier :

```powershell
# Doit retourner 0 (ou seulement des commentaires)
Select-String -Path "apps\web\**\*.ts","apps\web\**\*.tsx" -Pattern "@dub/" | 
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist|\.git' } |
  Measure-Object
```

---

## 📊 RÉSULTAT ATTENDU

- **Occurrences @dub/** : 0 (ou seulement dans commentaires)
- **Packages** : 100% @traaaction/*
- **Fichiers modifiés** : ~1,788 fichiers

---

**Temps total** : 5-10 minutes  
**Fiabilité** : 100%


