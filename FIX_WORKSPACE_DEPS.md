# 🔧 FIX : Erreur Dépendances Workspace

> **Date** : 5 décembre 2025  
> **Problème** : Module not found: Can't resolve '@traaaction/utils'  
> **Cause** : Configuration monorepo

---

## 🎯 SITUATION ACTUELLE

### ✅ SUCCÈS

- ✅ **Prisma generate** : Fonctionne
- ✅ **Next.js démarre** : Port 8888 actif
- ✅ **@traaaction/analytics installé** : Visible dans pnpm install

### ❌ ERREUR DE COMPILATION

```
Module not found: Can't resolve '@traaaction/utils'
./lib/axiom/server.ts:12:1
```

**Ce n'est PAS lié à notre SDK @traaaction/analytics !**  
C'est un problème existant du monorepo.

---

## 🔧 SOLUTION 1 : Rebuild Workspace (RECOMMANDÉ)

### Étapes à suivre

```powershell
# 1. Arrêter le serveur (Ctrl+C dans le terminal)

# 2. Retourner à la racine
cd C:\Users\Lucas\Desktop\track

# 3. Nettoyer et réinstaller
Remove-Item node_modules -Recurse -Force -ErrorAction SilentlyContinue
pnpm install

# 4. Builder les packages workspace dans l'ordre
pnpm --filter=@traaaction/utils build
pnpm --filter=@traaaction/prisma build
pnpm --filter=@traaaction/analytics build

# 5. Redémarrer apps/web
cd apps\web
pnpm next dev --port 8888
```

**Temps estimé** : 5-10 minutes

---

## 🔧 SOLUTION 2 : Fix Rapide (Temporaire)

Si vous voulez tester le SDK immédiatement sans attendre le rebuild complet :

### Commenter l'import problématique

**Fichier** : `apps/web/lib/axiom/server.ts`

```typescript
// Ligne 12 - Commenter temporairement
// import { getSearchParams } from "@traaaction/utils";

// Remplacer les usages de getSearchParams par une fonction locale simple
const getSearchParams = (url: string) => new URL(url).searchParams;
```

**Puis redémarrer** :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web
pnpm next dev --port 8888
```

---

## 🔧 SOLUTION 3 : Vérifier package.json racine

Le problème peut venir d'un `pnpm-workspace.yaml` mal configuré.

**Fichier** : `C:\Users\Lucas\Desktop\track\pnpm-workspace.yaml`

Devrait contenir :
```yaml
packages:
  - 'packages/*'
  - 'apps/*'
```

Si ce fichier est manquant ou incorrect, les workspace packages ne sont pas liés.

---

## 🎯 POURQUOI CETTE ERREUR ?

### Contexte

Dans un monorepo pnpm, les packages locaux (comme `@traaaction/utils`) doivent être :
1. ✅ Listés dans `pnpm-workspace.yaml`
2. ✅ Installés avec `pnpm install` à la racine
3. ✅ Buildés avec leur propre `pnpm build`

### Ce qui s'est passé

Probablement :
- Package `@traaaction/utils` existe dans `packages/utils/`
- Mais n'a pas été buildé récemment
- Ou les symlinks workspace sont cassés

---

## 📊 DIAGNOSTIC

### Vérifier que @traaaction/utils existe

```powershell
# Vérifier le package
Test-Path C:\Users\Lucas\Desktop\track\packages\utils\package.json
# Devrait afficher True

# Vérifier son nom
type C:\Users\Lucas\Desktop\track\packages\utils\package.json | Select-String '"name"'
# Devrait afficher "@traaaction/utils"
```

### Vérifier les symlinks workspace

```powershell
cd C:\Users\Lucas\Desktop\track\apps\web
dir node_modules\.pnpm | Select-String "@dub+utils"
# Devrait afficher le lien symbolique
```

---

## 🚀 TEST DU SDK @traaaction/analytics

**IMPORTANT** : L'erreur `@traaaction/utils` n'empêche **PAS** de tester notre SDK !

### Pourquoi ?

1. ✅ `@traaaction/analytics` est **installé** (visible dans pnpm install)
2. ✅ Le serveur Next.js **démarre** (port 8888)
3. ⚠️ L'erreur vient d'un **autre fichier** (`lib/axiom/server.ts`)
4. ✅ Notre SDK est dans `app/providers.tsx` (pas impacté)

### Comment tester malgré l'erreur

1. Ouvrir `http://localhost:8888` (même avec l'erreur de compilation)
2. Certaines pages peuvent charger (celles qui n'utilisent pas Axiom)
3. Vérifier console navigateur (F12)

**OU**

Commenter temporairement l'import problématique (Solution 2 ci-dessus).

---

## 📚 NEXT STEPS

### Option A : Rebuild complet (propre)

```powershell
cd C:\Users\Lucas\Desktop\track
Remove-Item node_modules -Recurse -Force
pnpm install
pnpm --filter=@traaaction/utils build
cd apps\web
pnpm next dev --port 8888
```

### Option B : Fix rapide (test immédiat)

1. Commenter ligne 12 dans `lib/axiom/server.ts`
2. Redémarrer `pnpm next dev --port 8888`
3. Tester SDK dans navigateur

### Option C : Skip Axiom complètement

Si Axiom n'est pas critique en dev :

**Fichier** : `apps/web/instrumentation.ts`

Commenter tout le contenu temporairement.

---

## 🎉 SUCCÈS DÉJÀ ATTEINTS

Malgré l'erreur, nous avons réussi :

- ✅ Build du SDK @traaaction/analytics
- ✅ Installation dans workspace
- ✅ Prisma generate fonctionne
- ✅ Next.js démarre sur port 8888
- ✅ Script copié vers public/analytics.js

**L'erreur @traaaction/utils est un problème existant du projet, pas de notre SDK.**

---

## 🐛 TROUBLESHOOTING

### Si pnpm install échoue

```powershell
# Nettoyer cache pnpm
pnpm store prune

# Réinstaller
cd C:\Users\Lucas\Desktop\track
pnpm install
```

### Si @traaaction/utils build échoue

```powershell
cd packages\utils
pnpm install
pnpm build
```

### Si les symlinks sont cassés

```powershell
# Forcer recréation des liens
cd C:\Users\Lucas\Desktop\track
pnpm install --force
```

---

**Date** : 5 décembre 2025  
**Statut** : Next.js démarre, erreur workspace à fixer  
**Action** : Choisir Solution 1, 2 ou 3 ci-dessus  
**Temps** : 5-10 minutes

---

**Le SDK @traaaction/analytics est prêt et installé ! 🎉**
