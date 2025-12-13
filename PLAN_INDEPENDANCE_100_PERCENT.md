# 🎯 PLAN COMPLET - 100% INDÉPENDANCE DUB → TRAAACTION

**Date** : 5 décembre 2025  
**Objectif** : ZÉRO dépendance à Dub, 100% Traaaction  
**Statut** : 📋 **PLAN DÉTAILLÉ**

---

## 🎯 OBJECTIF FINAL

**Résultat attendu** :
- ✅ Tous les packages renommés `@traaaction/*`
- ✅ PublishableKey uniquement `traaaction_pk_` (plus de `dub_pk_`)
- ✅ Routes Next.js `app.traaaction.com`, `partners.traaaction.com`
- ✅ Aucune référence textuelle à "Dub" ou "dub.co"
- ✅ Système short links + tracking 100% fonctionnel
- ✅ API Traaaction avec Tinybird (tes comptes)
- ✅ Dashboards leads/sales opérationnels

---

## 📊 STATISTIQUES ACTUELLES

| Type | Nombre | Fichiers |
|------|--------|----------|
| **Références `@dub/`** | **3,153** | **1,792** |
| **Références `dub_pk_`** | **3** | **3** |
| **Références `dub.co`** | **270+** | **270** |
| **Routes `app.dub.co`** | **~100** | **~100** |
| **Routes `partners.dub.co`** | **~50** | **~50** |

**TOTAL** : **~2,743 fichiers** à modifier

---

## 🗺️ PLAN ÉTAPE PAR ÉTAPE

### 🔴 PHASE 1 : RENOMMER PACKAGES (CRITIQUE - 4-6h)

**Objectif** : Éliminer toutes les dépendances `@dub/*`

#### ÉTAPE 1.1 : Renommer @traaaction/utils → @traaaction/utils

**Fichiers à modifier** :
1. `packages/utils/package.json` (ligne `name`)
2. `pnpm-workspace.yaml` (si référencé)
3. **~500 fichiers** avec imports `@traaaction/utils`

**Actions** :
```powershell
# 1. Renommer package.json
# packages/utils/package.json
"name": "@traaaction/utils"

# 2. Find & Replace dans tous les fichiers
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.js,*.jsx,*.json | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    $newContent = $content -replace '@traaaction/utils', '@traaaction/utils'
    if ($content -ne $newContent) {
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      Write-Host "Modifié: $($_.FullName)"
    }
  }
```

**Vérification** :
```powershell
# Compter les occurrences restantes
Select-String -Path "**/*.ts","**/*.tsx" -Pattern "@traaaction/utils" | Measure-Object
# → Doit retourner 0
```

---

#### ÉTAPE 1.2 : Renommer @traaaction/prisma → @traaaction/prisma

**Fichiers à modifier** :
1. `packages/prisma/package.json`
2. **~200 fichiers** avec imports `@traaaction/prisma`

**Actions** : Même processus que 1.1

---

#### ÉTAPE 1.3 : Renommer @traaaction/ui → @traaaction/ui

**Fichiers à modifier** :
1. `packages/ui/package.json`
2. **~1,000 fichiers** avec imports `@traaaction/ui`

**Actions** : Même processus que 1.1

---

#### ÉTAPE 1.4 : Renommer @traaaction/email → @traaaction/email

**Fichiers à modifier** :
1. `packages/email/package.json`
2. **~50 fichiers** avec imports `@traaaction/email`

---

#### ÉTAPE 1.5 : Renommer @traaaction/embed-react → @traaaction/embed-react

**Fichiers à modifier** :
1. `packages/embed-react/package.json`
2. **~20 fichiers** avec imports `@traaaction/embed-react`

---

#### ÉTAPE 1.6 : Renommer @traaaction/tailwind-config → @traaaction/tailwind-config

**Fichiers à modifier** :
1. `packages/tailwind-config/package.json`
2. **~10 fichiers** avec imports

---

#### ÉTAPE 1.7 : Mettre à jour apps/web/package.json

**Fichier** : `apps/web/package.json`

**Changements** :
```json
{
  "dependencies": {
    "@traaaction/analytics": "workspace:*",
    "@traaaction/email": "workspace:*",
    "@traaaction/embed-react": "workspace:*",
    "@traaaction/prisma": "workspace:*",
    "@traaaction/tailwind-config": "workspace:*",
    "@traaaction/ui": "workspace:*",
    "@traaaction/utils": "workspace:*"
  }
}
```

---

#### ÉTAPE 1.8 : Rebuild tous les packages

```powershell
# Rebuild chaque package
cd packages/utils && pnpm build
cd ../prisma && pnpm build
cd ../ui && pnpm build
cd ../email && pnpm build
cd ../embed-react && pnpm build
cd ../tailwind-config && pnpm build
cd ../analytics && pnpm build

# Reinstall workspace
cd ../..
pnpm install
```

**Vérification** :
```powershell
# Vérifier qu'aucun @dub/ n'existe plus
Select-String -Path "**/*.ts","**/*.tsx","**/*.json" -Pattern "@dub/" | 
  Where-Object { $_.Path -notmatch 'node_modules|\.next|dist' } |
  Measure-Object
# → Doit retourner 0
```

---

### 🔴 PHASE 2 : FIXER PUBLISHABLEKEY (CRITIQUE - 30min)

**Objectif** : Accepter UNIQUEMENT `traaaction_pk_`, rejeter `dub_pk_`

#### ÉTAPE 2.1 : Modifier publishable-key.ts

**Fichier** : `apps/web/lib/auth/publishable-key.ts`

**Changement** :
```typescript
// AVANT (ligne 59)
if (!publishableKey.startsWith("dub_pk_")) {

// APRÈS
if (!publishableKey.startsWith("traaaction_pk_")) {
  throw new DubApiError({
    code: "bad_request",
    message: "Invalid publishable key. Expected format: traaaction_pk_xxx",
  });
}
```

**OU** (pour migration progressive) :
```typescript
// Accepter les deux temporairement, mais favoriser traaaction_pk_
const isValidKey = publishableKey.startsWith("traaaction_pk_") || 
                   publishableKey.startsWith("dub_pk_");

if (!isValidKey) {
  throw new DubApiError({
    code: "bad_request",
    message: "Invalid publishable key. Expected format: traaaction_pk_xxx or dub_pk_xxx",
  });
}

// Log warning si dub_pk_ (pour migration)
if (publishableKey.startsWith("dub_pk_")) {
  console.warn("[Traaaction] Deprecated: dub_pk_ detected. Please migrate to traaaction_pk_");
}
```

---

#### ÉTAPE 2.2 : Modifier UI Form

**Fichier** : `apps/web/app/app.dub.co/(dashboard)/[slug]/settings/analytics/publishable-key-form.tsx`

**Changements** :
- Accepter `traaaction_pk_` comme format valide
- Afficher format attendu : `traaaction_pk_xxx`
- Message d'aide : "Format: traaaction_pk_live_xxx"

---

#### ÉTAPE 2.3 : Modifier API Route

**Fichier** : `apps/web/app/api/workspaces/[idOrSlug]/route.ts`

**Changement** : Même logique que 2.1

---

#### ÉTAPE 2.4 : Script de Migration des Clés Existantes

**Créer** : `scripts/migrate-publishable-keys.ts`

```typescript
// Script pour migrer toutes les clés dub_pk_ → traaaction_pk_
import { prisma } from "@traaaction/prisma";

async function migratePublishableKeys() {
  const workspaces = await prisma.project.findMany({
    where: {
      publishableKey: {
        startsWith: "dub_pk_"
      }
    }
  });

  for (const workspace of workspaces) {
    const newKey = workspace.publishableKey.replace("dub_pk_", "traaaction_pk_");
    
    await prisma.project.update({
      where: { id: workspace.id },
      data: { publishableKey: newKey }
    });
    
    console.log(`Migrated ${workspace.slug}: ${workspace.publishableKey} → ${newKey}`);
  }
  
  console.log(`✅ Migrated ${workspaces.length} publishable keys`);
}

migratePublishableKeys();
```

---

### 🔴 PHASE 3 : RENOMMER ROUTES NEXT.JS (CRITIQUE - 2-3h)

**Objectif** : Routes Traaaction au lieu de Dub

#### ÉTAPE 3.1 : Renommer app.dub.co → app.traaaction.com

**Dossier** : `apps/web/app/app.dub.co/`

**Action** :
```powershell
# Renommer le dossier
Rename-Item -Path "apps\web\app\app.dub.co" -NewName "app.traaaction.com"

# OU manuellement dans l'explorateur Windows
```

**Fichiers impactés** : ~100 fichiers

**Vérification** :
- Toutes les routes doivent fonctionner avec `app.traaaction.com`
- Middleware doit reconnaître le nouveau domaine

---

#### ÉTAPE 3.2 : Renommer partners.dub.co → partners.traaaction.com

**Dossier** : `apps/web/app/partners.dub.co/`

**Action** : Même processus que 3.1

**Fichiers impactés** : ~50 fichiers

---

#### ÉTAPE 3.3 : Renommer admin.dub.co → admin.traaaction.com

**Dossier** : `apps/web/app/admin.dub.co/`

**Action** : Même processus que 3.1

**Fichiers impactés** : ~20 fichiers

---

#### ÉTAPE 3.4 : Mettre à jour middleware.ts

**Fichier** : `apps/web/middleware.ts`

**Changements** :
```typescript
// Chercher les constantes de domaines
import { APP_HOSTNAMES, PARTNERS_HOSTNAMES, ADMIN_HOSTNAMES } from "@traaaction/utils";

// Vérifier que les domaines sont bien configurés
// Si hardcodés, remplacer :
// 'app.dub.co' → 'app.traaaction.com'
// 'partners.dub.co' → 'partners.traaaction.com'
// 'admin.dub.co' → 'admin.traaaction.com'
```

---

#### ÉTAPE 3.5 : Mettre à jour next.config.js

**Fichier** : `apps/web/next.config.js`

**Vérifier** :
- Domaines configurés pour rewrites
- Images remotePatterns
- Headers CORS

---

#### ÉTAPE 3.6 : Mettre à jour packages/utils/src/constants/

**Fichiers** :
- `packages/utils/src/constants/dub-domains.ts` → `traaaction-domains.ts`

**Changements** :
```typescript
// AVANT
export const APP_HOSTNAMES = new Set(['app.dub.co']);

// APRÈS
export const APP_HOSTNAMES = new Set(['app.traaaction.com']);
export const PARTNERS_HOSTNAMES = new Set(['partners.traaaction.com']);
export const ADMIN_HOSTNAMES = new Set(['admin.traaaction.com']);
```

---

### 🟡 PHASE 4 : NETTOYER RÉFÉRENCES TEXTUELLES (IMPORTANT - 3-4h)

**Objectif** : Remplacer toutes les références visibles à Dub

#### ÉTAPE 4.1 : Remplacer dub.co → traaaction.com

**Fichiers** : ~270 fichiers

**Commande** :
```powershell
Get-ChildItem -Recurse -Include *.ts,*.tsx,*.md,*.json,*.js,*.jsx | 
  Where-Object { $_.FullName -notmatch 'node_modules|\.next|dist|\.git' } |
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    $newContent = $content -replace 'dub\.co', 'traaaction.com'
    if ($content -ne $newContent) {
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
      Write-Host "Modifié: $($_.FullName)"
    }
  }
```

**⚠️ ATTENTION** :
- Ne pas remplacer dans les URLs externes (ex: liens vers docs Dub)
- Vérifier les commentaires de code
- Vérifier les exemples de code

---

#### ÉTAPE 4.2 : Remplacer "Dub" → "Traaaction" (dans UI)

**Fichiers** : ~500 fichiers (composants React, textes utilisateur)

**Commande** :
```powershell
# Remplacer dans les fichiers UI uniquement
Get-ChildItem -Recurse -Path "apps\web\ui","apps\web\app" -Include *.tsx,*.ts | 
  ForEach-Object {
    $content = Get-Content $_.FullName -Raw
    # Remplacer "Dub" par "Traaaction" mais pas dans les imports/variables
    $newContent = $content -replace '\bDub\b', 'Traaaction'
    # Exclure les imports
    $newContent = $newContent -replace 'from "@traaaction', 'from "@dub'
    if ($content -ne $newContent) {
      Set-Content -Path $_.FullName -Value $newContent -NoNewline
    }
  }
```

**⚠️ ATTENTION** :
- Ne pas remplacer dans :
  - Noms de variables (`dubApiError` → garder)
  - Imports de packages
  - Commentaires techniques
  - Noms de fonctions (`withDubAuth` → garder ou renommer)

---

#### ÉTAPE 4.3 : Mettre à jour Guides Documentation

**Dossier** : `apps/web/guides/`

**Fichiers** :
- `manual-track-lead.md`
- `manual-track-sale.md`
- `rest-api.md`
- etc.

**Changements** :
- Remplacer exemples `dub.co` → `traaaction.com`
- Remplacer `dub_pk_` → `traaaction_pk_`
- Mettre à jour URLs d'API

---

#### ÉTAPE 4.4 : Mettre à jour Templates Email

**Dossier** : `packages/email/`

**Fichiers** : Templates React Email

**Changements** :
- Remplacer "Dub" → "Traaaction"
- Remplacer URLs `dub.co` → `traaaction.com`
- Mettre à jour logos/branding

---

#### ÉTAPE 4.5 : Mettre à jour Messages d'Erreur

**Fichier** : `apps/web/lib/api/errors.ts`

**Changements** :
- Messages d'erreur ne doivent plus mentionner "Dub"
- URLs d'aide pointent vers `traaaction.com`

---

### 🟢 PHASE 5 : NETTOYER CODE INTERNE (OPTIONNEL - 2h)

**Objectif** : Renommer variables/fonctions internes

#### ÉTAPE 5.1 : Renommer DubApiError → TraaactionApiError

**Fichier** : `apps/web/lib/api/errors.ts`

**Changements** :
```typescript
// AVANT
export class DubApiError extends Error {

// APRÈS
export class TraaactionApiError extends Error {
```

**Puis remplacer dans tous les fichiers** :
```powershell
Get-ChildItem -Recurse -Include *.ts,*.tsx | 
  ForEach-Object {
    (Get-Content $_.FullName) -replace 'DubApiError', 'TraaactionApiError' | 
    Set-Content $_.FullName
  }
```

---

#### ÉTAPE 5.2 : Renommer autres classes/fonctions

**Chercher** :
- `Dub*` → `Traaaction*`
- `dub*` → `traaaction*`

**Exemples** :
- `DubApiError` → `TraaactionApiError`
- `dubApiError` → `traaactionApiError`
- `withDubAuth` → `withTraaactionAuth`

---

### ✅ PHASE 6 : TESTS & VALIDATION (CRITIQUE - 2-3h)

#### ÉTAPE 6.1 : Build Complet

```powershell
# Nettoyer
Remove-Item -Recurse -Force node_modules, .next, dist, .turbo -ErrorAction SilentlyContinue

# Reinstall
pnpm install

# Build packages
pnpm --filter "@traaaction/*" build

# Build app
cd apps/web
pnpm build
```

**Vérification** :
- ✅ Build réussit sans erreurs
- ✅ Aucune référence `@dub/` dans les logs
- ✅ Aucune erreur TypeScript

---

#### ÉTAPE 6.2 : Test Next.js Dev

```powershell
cd apps/web
pnpm dev
```

**Vérifications** :
- ✅ Next.js démarre sur `localhost:8888`
- ✅ Pas d'erreur `Module not found: @dub/*`
- ✅ Dashboard accessible
- ✅ Routes fonctionnent

---

#### ÉTAPE 6.3 : Test Création Lien

**Actions** :
1. Créer un workspace
2. Générer publishableKey (doit être `traaaction_pk_xxx`)
3. Créer un lien court
4. Vérifier que le lien fonctionne
5. Vérifier redirection

**Vérifications** :
- ✅ Lien créé avec succès
- ✅ Redirection fonctionne
- ✅ Click tracké dans Tinybird

---

#### ÉTAPE 6.4 : Test Tracking Lead

**Actions** :
1. Installer SDK sur page test
2. Appeler `trackLead()`
3. Vérifier dans dashboard

**Vérifications** :
- ✅ Lead tracké avec succès
- ✅ Visible dans dashboard
- ✅ Attribué correctement
- ✅ Commission calculée

---

#### ÉTAPE 6.5 : Test Tracking Sale

**Actions** : Même processus que 6.4

**Vérifications** :
- ✅ Sale trackée avec succès
- ✅ Visible dans dashboard
- ✅ Commission calculée

---

#### ÉTAPE 6.6 : Test API Endpoints

**Endpoints à tester** :
- `POST /api/track/lead/client`
- `POST /api/track/sale/client`
- `GET /api/analytics/overview`
- `GET /api/links`

**Vérifications** :
- ✅ Endpoints répondent correctement
- ✅ PublishableKey `traaaction_pk_` accepté
- ✅ PublishableKey `dub_pk_` rejeté (ou warning)
- ✅ Données retournées correctes

---

#### ÉTAPE 6.7 : Vérifier Tinybird

**Vérifications** :
- ✅ Clicks enregistrés dans Tinybird
- ✅ Leads enregistrés dans Tinybird
- ✅ Sales enregistrées dans Tinybird
- ✅ Dashboards affichent les données

**Commandes** :
```bash
# Vérifier pipes Tinybird
curl "https://api.tinybird.co/v0/pipes/click_events.json" \
  -H "Authorization: Bearer $TINYBIRD_API_KEY"

curl "https://api.tinybird.co/v0/pipes/lead_events.json" \
  -H "Authorization: Bearer $TINYBIRD_API_KEY"
```

---

### 📋 CHECKLIST COMPLÈTE

#### Phase 1 : Packages
- [ ] Renommer @traaaction/utils → @traaaction/utils
- [ ] Renommer @traaaction/prisma → @traaaction/prisma
- [ ] Renommer @traaaction/ui → @traaaction/ui
- [ ] Renommer @traaaction/email → @traaaction/email
- [ ] Renommer @traaaction/embed-react → @traaaction/embed-react
- [ ] Renommer @traaaction/tailwind-config → @traaaction/tailwind-config
- [ ] Mettre à jour apps/web/package.json
- [ ] Mettre à jour pnpm-workspace.yaml
- [ ] Rebuild tous les packages
- [ ] Vérifier 0 occurrence @dub/

#### Phase 2 : PublishableKey
- [ ] Modifier lib/auth/publishable-key.ts
- [ ] Modifier UI form publishable-key-form.tsx
- [ ] Modifier API route workspaces/[idOrSlug]/route.ts
- [ ] Créer script migration clés
- [ ] Tester génération traaaction_pk_
- [ ] Tester rejet dub_pk_ (ou warning)

#### Phase 3 : Routes Next.js
- [ ] Renommer app.dub.co → app.traaaction.com
- [ ] Renommer partners.dub.co → partners.traaaction.com
- [ ] Renommer admin.dub.co → admin.traaaction.com
- [ ] Mettre à jour middleware.ts
- [ ] Mettre à jour next.config.js
- [ ] Mettre à jour constants/domains
- [ ] Tester routes fonctionnent

#### Phase 4 : Références Textuelles
- [ ] Remplacer dub.co → traaaction.com (270 fichiers)
- [ ] Remplacer "Dub" → "Traaaction" dans UI (500 fichiers)
- [ ] Mettre à jour guides/
- [ ] Mettre à jour templates email
- [ ] Mettre à jour messages d'erreur

#### Phase 5 : Code Interne (Optionnel)
- [ ] Renommer DubApiError → TraaactionApiError
- [ ] Renommer autres classes/fonctions
- [ ] Nettoyer commentaires

#### Phase 6 : Tests
- [ ] Build complet réussit
- [ ] Next.js démarre
- [ ] Test création lien
- [ ] Test tracking lead
- [ ] Test tracking sale
- [ ] Test API endpoints
- [ ] Vérifier Tinybird
- [ ] Vérifier dashboards

---

## ⏱️ ESTIMATION TEMPS

| Phase | Fichiers | Temps | Priorité |
|-------|----------|-------|----------|
| **Phase 1** : Packages | 1,800+ | 4-6h | 🔴 CRITIQUE |
| **Phase 2** : publishableKey | 3 | 30min | 🔴 CRITIQUE |
| **Phase 3** : Routes | 170+ | 2-3h | 🔴 CRITIQUE |
| **Phase 4** : Textes | 770+ | 3-4h | 🟡 IMPORTANT |
| **Phase 5** : Code Interne | 100+ | 2h | 🟢 OPTIONNEL |
| **Phase 6** : Tests | - | 2-3h | 🔴 CRITIQUE |
| **TOTAL** | **2,743+** | **14-19h** | |

---

## 🚀 ORDRE D'EXÉCUTION RECOMMANDÉ

### Option A : Approche Progressive (RECOMMANDÉ)

**Jour 1** (6-8h) :
1. Phase 1 : Renommer packages (4-6h)
2. Phase 2 : Fixer publishableKey (30min)
3. Phase 6.1-6.2 : Build & Test dev (1h)

**Jour 2** (4-6h) :
4. Phase 3 : Renommer routes (2-3h)
5. Phase 6.3-6.4 : Tests fonctionnels (1h)
6. Phase 4 : Textes (commencer, 2h)

**Jour 3** (4-5h) :
7. Phase 4 : Textes (finir, 2h)
8. Phase 6 : Tests complets (2-3h)

**Résultat** : Système 100% fonctionnel en 3 jours

---

### Option B : Approche Rapide (1 jour intensif)

**Tout faire en une session** :
- Phase 1-3 : 6-9h
- Phase 4 : 3-4h
- Phase 6 : 2-3h
- **Total** : 11-16h

**Risque** : Plus de bugs, plus de stress

---

## 🎯 PRIORITÉS ABSOLUES

### Pour que le système fonctionne :

1. ✅ **Phase 1** : Packages (BLOQUANT)
2. ✅ **Phase 2** : publishableKey (BLOQUANT)
3. ✅ **Phase 3** : Routes (BLOQUANT pour déploiement)
4. ✅ **Phase 6** : Tests (VALIDATION)

### Pour que ce soit propre :

5. ⏳ **Phase 4** : Textes (IMPORTANT)
6. ⏳ **Phase 5** : Code Interne (OPTIONNEL)

---

## 📝 SCRIPTS AUTOMATISATION

Je vais créer des scripts PowerShell pour automatiser chaque phase.

**Scripts à créer** :
- `PHASE1_RENAME_PACKAGES.ps1`
- `PHASE2_FIX_PUBLISHABLEKEY.ps1`
- `PHASE3_RENAME_ROUTES.ps1`
- `PHASE4_REPLACE_TEXTS.ps1`
- `PHASE6_TESTS.ps1`

---

## ✅ CRITÈRES DE SUCCÈS

**Le système est 100% indépendant quand** :

- [ ] `Select-String "@dub/"` retourne 0 résultat
- [ ] `Select-String "dub_pk_"` retourne 0 résultat
- [ ] `Select-String "dub\.co"` retourne 0 résultat (sauf commentaires)
- [ ] Build réussit sans erreurs
- [ ] Next.js démarre et fonctionne
- [ ] Création lien fonctionne
- [ ] Tracking lead fonctionne
- [ ] Tracking sale fonctionne
- [ ] Dashboards affichent les données
- [ ] Tinybird reçoit les événements

---

**Status** : 📋 **PLAN CRÉÉ**  
**Prochaine étape** : Exécuter Phase 1 (renommer packages)

**Veux-tu que je commence maintenant avec Phase 1 ?** 🚀
