# 🔍 AUDIT COMPLET - Dépendances à Dub

**Date** : 5 décembre 2025  
**Objectif** : ZÉRO dépendance à Dub pour tracking/links/SDK  
**Statut** : ❌ **NON COMPLÉTÉ** - Beaucoup de travail reste

---

## 📊 STATISTIQUES

| Type | Nombre | Fichiers |
|------|--------|----------|
| **Références `@dub/`** | **3,153** | **1,792** |
| **Références `dub_pk_`** | **3** | **3** |
| **Références `dub.co`** | **270+** | **270** |

---

## 🚨 PROBLÈMES CRITIQUES

### 1. Packages @dub/* Partout

**Dans `apps/web/package.json`** :
```json
"@traaaction/email": "workspace:*",
"@traaaction/embed-react": "workspace:*",
"@traaaction/prisma": "workspace:*",
"@traaaction/tailwind-config": "workspace:*",
"@traaaction/ui": "workspace:*",
"@traaaction/utils": "workspace:*",
```

**Impact** : Le projet dépend de 6 packages Dub internes

---

### 2. `dub_pk_` Hardcodé

**Fichiers concernés** :
1. `apps/web/lib/auth/publishable-key.ts` (ligne 59)
   ```typescript
   if (!publishableKey.startsWith("dub_pk_")) {
   ```

2. `apps/web/app/app.dub.co/(dashboard)/[slug]/settings/analytics/publishable-key-form.tsx`

3. `apps/web/app/api/workspaces/[idOrSlug]/route.ts`

**Impact** : Le système n'accepte QUE les clés `dub_pk_`, pas `traaaction_pk_`

---

### 3. Domaines `dub.co` Hardcodés

**270 fichiers** contiennent des références à :
- `app.dub.co`
- `partners.dub.co`
- `admin.dub.co`
- `dub.co`

**Exemples** :
- `apps/web/app/app.dub.co/` (routes Next.js)
- `apps/web/app/partners.dub.co/` (routes Next.js)
- `apps/web/app/admin.dub.co/` (routes Next.js)

**Impact** : Les routes Next.js sont liées aux domaines Dub

---

### 4. Imports @dub/* Partout

**3,153 occurrences** dans le code :
```typescript
import { prisma } from "@traaaction/prisma";
import { getSearchParams } from "@traaaction/utils";
import { Button } from "@traaaction/ui";
// etc.
```

**Impact** : Impossible de déployer sans ces packages

---

## 🎯 PLAN D'ACTION COMPLET

### PHASE 1 : Renommer Packages (CRITIQUE)

#### 1.1 Renommer @traaaction/utils → @traaaction/utils

**Fichiers à modifier** :
- `packages/utils/package.json` : `name: "@traaaction/utils"`
- Tous les imports dans `apps/web` : `@traaaction/utils` → `@traaaction/utils`

**Commande** :
```powershell
# Find & Replace dans tous les fichiers
Get-ChildItem -Recurse -Include *.ts,*.tsx | ForEach-Object {
    (Get-Content $_.FullName) -replace '@traaaction/utils', '@traaaction/utils' | Set-Content $_.FullName
}
```

**Estimation** : 500+ fichiers à modifier

---

#### 1.2 Renommer @traaaction/prisma → @traaaction/prisma

**Fichiers à modifier** :
- `packages/prisma/package.json`
- Tous les imports : `@traaaction/prisma` → `@traaaction/prisma`

**Estimation** : 200+ fichiers

---

#### 1.3 Renommer @traaaction/ui → @traaaction/ui

**Fichiers à modifier** :
- `packages/ui/package.json`
- Tous les imports : `@traaaction/ui` → `@traaaction/ui`

**Estimation** : 1,000+ fichiers

---

#### 1.4 Renommer @traaaction/email → @traaaction/email

**Fichiers à modifier** :
- `packages/email/package.json`
- Tous les imports : `@traaaction/email` → `@traaaction/email`

**Estimation** : 50+ fichiers

---

#### 1.5 Renommer @traaaction/embed-react → @traaaction/embed-react

**Fichiers à modifier** :
- `packages/embed-react/package.json`
- Tous les imports : `@traaaction/embed-react` → `@traaaction/embed-react`

**Estimation** : 20+ fichiers

---

#### 1.6 Renommer @traaaction/tailwind-config → @traaaction/tailwind-config

**Fichiers à modifier** :
- `packages/tailwind-config/package.json`
- Tous les imports

**Estimation** : 10+ fichiers

---

### PHASE 2 : Fixer publishableKey (CRITIQUE)

#### 2.1 Modifier `publishable-key.ts`

**Fichier** : `apps/web/lib/auth/publishable-key.ts`

**Changement** :
```typescript
// AVANT
if (!publishableKey.startsWith("dub_pk_")) {

// APRÈS
if (!publishableKey.startsWith("dub_pk_") && !publishableKey.startsWith("traaaction_pk_")) {
```

**OU mieux** : Variable d'environnement
```typescript
const PUBLISHABLE_KEY_PREFIX = process.env.PUBLISHABLE_KEY_PREFIX || "traaaction_pk_";
if (!publishableKey.startsWith(PUBLISHABLE_KEY_PREFIX) && !publishableKey.startsWith("dub_pk_")) {
```

---

#### 2.2 Modifier UI Form

**Fichier** : `apps/web/app/app.dub.co/(dashboard)/[slug]/settings/analytics/publishable-key-form.tsx`

**Changement** : Accepter `traaaction_pk_` en plus de `dub_pk_`

---

#### 2.3 Modifier API Route

**Fichier** : `apps/web/app/api/workspaces/[idOrSlug]/route.ts`

**Changement** : Même logique que 2.1

---

### PHASE 3 : Renommer Routes Next.js (CRITIQUE)

#### 3.1 Routes `app.dub.co` → `app.traaaction.com`

**Dossier** : `apps/web/app/app.dub.co/`

**Action** : Renommer en `apps/web/app/app.traaaction.com/`

**Impact** : Toutes les routes du dashboard

**Estimation** : 100+ fichiers

---

#### 3.2 Routes `partners.dub.co` → `partners.traaaction.com`

**Dossier** : `apps/web/app/partners.dub.co/`

**Action** : Renommer en `apps/web/app/partners.traaaction.com/`

**Impact** : Toutes les routes partenaires/étudiants

**Estimation** : 50+ fichiers

---

#### 3.3 Routes `admin.dub.co` → `admin.traaaction.com`

**Dossier** : `apps/web/app/admin.dub.co/`

**Action** : Renommer en `apps/web/app/admin.traaaction.com/`

**Estimation** : 20+ fichiers

---

### PHASE 4 : Nettoyer Références Textuelles

#### 4.1 Find & Replace `dub.co` → `traaaction.com`

**Commande** :
```powershell
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.md,*.json | ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    $newContent = $content -replace 'dub\.co', 'traaaction.com'
    if ($content -ne $newContent) {
        Set-Content -Path $_.FullName -Value $newContent -NoNewline
    }
}
```

**Attention** : Vérifier chaque remplacement (peut casser des URLs externes)

**Estimation** : 270 fichiers

---

#### 4.2 Find & Replace `Dub` → `Traaaction` (dans UI)

**Fichiers** : Composants React, textes utilisateur

**Attention** : Ne pas remplacer dans :
- Noms de variables
- Commentaires techniques
- Imports de packages

**Estimation** : 500+ fichiers

---

## 📋 CHECKLIST COMPLÈTE

### Packages
- [ ] Renommer @traaaction/utils → @traaaction/utils
- [ ] Renommer @traaaction/prisma → @traaaction/prisma
- [ ] Renommer @traaaction/ui → @traaaction/ui
- [ ] Renommer @traaaction/email → @traaaction/email
- [ ] Renommer @traaaction/embed-react → @traaaction/embed-react
- [ ] Renommer @traaaction/tailwind-config → @traaaction/tailwind-config
- [ ] Mettre à jour apps/web/package.json
- [ ] Mettre à jour pnpm-workspace.yaml

### publishableKey
- [ ] Fixer lib/auth/publishable-key.ts
- [ ] Fixer UI form publishable-key-form.tsx
- [ ] Fixer API route workspaces/[idOrSlug]/route.ts
- [ ] Tester génération clé traaaction_pk_

### Routes Next.js
- [ ] Renommer app.dub.co → app.traaaction.com
- [ ] Renommer partners.dub.co → partners.traaaction.com
- [ ] Renommer admin.dub.co → admin.traaaction.com
- [ ] Mettre à jour middleware.ts (hostnames)
- [ ] Mettre à jour next.config.js

### Références Textuelles
- [ ] Remplacer dub.co → traaaction.com (270 fichiers)
- [ ] Remplacer "Dub" → "Traaaction" dans UI (500 fichiers)
- [ ] Vérifier guides/ (documentation)
- [ ] Vérifier emails templates

### Tests
- [ ] Build complet : `pnpm build`
- [ ] Test Next.js : `pnpm dev`
- [ ] Test création lien
- [ ] Test tracking lead
- [ ] Test tracking sale
- [ ] Test SDK standalone

---

## ⏱️ ESTIMATION TEMPS

| Phase | Fichiers | Temps |
|-------|----------|-------|
| **Phase 1** : Packages | 1,800+ | 4-6h |
| **Phase 2** : publishableKey | 3 | 30min |
| **Phase 3** : Routes | 170+ | 2-3h |
| **Phase 4** : Textes | 770+ | 3-4h |
| **Tests** | - | 2-3h |
| **TOTAL** | **2,743+** | **12-17h** |

---

## 🎯 PRIORITÉS

### 🔴 CRITIQUE (Bloquant pour déploiement)
1. ✅ SDK @traaaction/analytics (FAIT)
2. ⏳ Renommer packages @dub/* → @traaaction/*
3. ⏳ Fixer publishableKey (accepter traaaction_pk_)
4. ⏳ Renommer routes Next.js

### 🟡 IMPORTANT (Fonctionnel mais pas propre)
5. ⏳ Remplacer références textuelles dub.co
6. ⏳ Remplacer "Dub" → "Traaaction" dans UI

### 🟢 OPTIONNEL (Cosmétique)
7. ⏳ Nettoyer commentaires
8. ⏳ Mettre à jour documentation

---

## 🚀 ACTION IMMÉDIATE

**Pour que le tracking/links/SDK soit opérationnel SANS dépendance Dub** :

1. **Renommer les 6 packages** (Phase 1)
2. **Fixer publishableKey** (Phase 2)
3. **Tester** (build + dev)

**Le reste peut attendre** (routes, textes UI).

---

## 💡 RECOMMANDATION

**Option A : Fix Minimal (4-6h)**
- Renommer packages
- Fixer publishableKey
- Tester tracking
- ✅ **Tracking fonctionne sans dépendance Dub**

**Option B : Fix Complet (12-17h)**
- Tout renommer
- Routes + textes
- ✅ **100% indépendant**

**Mon conseil** : **Option A d'abord**, puis Option B progressivement.

---

**Status** : ❌ **NON PRÊT POUR VERCEL**  
**Raison** : 1,800+ fichiers avec dépendances @dub/*  
**Action** : Phase 1 (renommer packages) = PRIORITÉ #1

