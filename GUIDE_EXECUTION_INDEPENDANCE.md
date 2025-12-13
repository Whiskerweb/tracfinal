# 🚀 GUIDE D'EXÉCUTION - Indépendance 100% Dub

**Date** : 5 décembre 2025  
**Objectif** : Éliminer TOUTES les dépendances à Dub  
**Durée estimée** : 14-19h (ou 3 jours progressifs)

---

## 📋 PRÉREQUIS

### Avant de commencer

1. **Backup Git** (RECOMMANDÉ)
   ```bash
   git add -A
   git commit -m "backup: avant indépendance Dub"
   git push
   ```

2. **Vérifier environnement**
   - Node.js installé
   - pnpm installé
   - Connexion internet (pour pnpm install)

3. **Lire le plan complet**
   - `PLAN_INDEPENDANCE_100_PERCENT.md` (plan détaillé)

---

## 🎯 DEUX OPTIONS D'EXÉCUTION

### Option A : Script Automatique (RECOMMANDÉ)

**Script** : `EXECUTER_INDEPENDANCE_COMPLETE.ps1`

**Avantages** :
- ✅ Automatise toutes les phases
- ✅ Pauses entre chaque phase
- ✅ Logs détaillés
- ✅ Vérifications automatiques

**Commande** :
```powershell
cd C:\Users\Lucas\Desktop\track
powershell -ExecutionPolicy Bypass -File EXECUTER_INDEPENDANCE_COMPLETE.ps1
```

**Durée** : 14-19h (avec pauses)

---

### Option B : Phases Manuelles (Plus de contrôle)

**Exécuter chaque phase individuellement** :

```powershell
# Phase 1: Packages (4-6h)
powershell -ExecutionPolicy Bypass -File PHASE1_RENAME_PACKAGES.ps1
pnpm install
pnpm --filter "@traaaction/*" build

# Phase 2: PublishableKey (30min)
powershell -ExecutionPolicy Bypass -File PHASE2_FIX_PUBLISHABLEKEY.ps1

# Phase 3: Routes (2-3h)
powershell -ExecutionPolicy Bypass -File PHASE3_RENAME_ROUTES.ps1

# Phase 4: Textes (3-4h)
powershell -ExecutionPolicy Bypass -File PHASE4_REPLACE_TEXTS.ps1

# Phase 6: Tests (2-3h)
powershell -ExecutionPolicy Bypass -File PHASE6_TESTS.ps1
```

**Avantages** :
- ✅ Contrôle total
- ✅ Peut s'arrêter entre chaque phase
- ✅ Peut tester après chaque phase

---

## 📊 DÉTAIL DES PHASES

### 🔴 PHASE 1 : Renommer Packages (CRITIQUE)

**Script** : `PHASE1_RENAME_PACKAGES.ps1`  
**Durée** : 4-6h  
**Fichiers** : ~1,800 fichiers

**Ce qui est fait** :
- Renomme 6 packages @dub/* → @traaaction/*
- Met à jour tous les imports
- Met à jour package.json

**Après Phase 1** :
```powershell
# Rebuild obligatoire
pnpm install
pnpm --filter "@traaaction/*" build
```

**Vérification** :
```powershell
# Doit retourner 0
Select-String -Path "**/*.ts","**/*.tsx" -Pattern "@dub/" | Measure-Object
```

---

### 🔴 PHASE 2 : Fixer PublishableKey (CRITIQUE)

**Script** : `PHASE2_FIX_PUBLISHABLEKEY.ps1`  
**Durée** : 30min  
**Fichiers** : 3 fichiers

**Ce qui est fait** :
- Modifie `publishable-key.ts` pour accepter `traaaction_pk_`
- Rejette `dub_pk_` (ou warning si migration progressive)
- Met à jour UI form

**Après Phase 2** :
- Tester génération clé dans dashboard
- Vérifier que `traaaction_pk_xxx` est généré

---

### 🔴 PHASE 3 : Renommer Routes (CRITIQUE)

**Script** : `PHASE3_RENAME_ROUTES.ps1`  
**Durée** : 2-3h  
**Fichiers** : ~170 fichiers

**Ce qui est fait** :
- Renomme `app.dub.co/` → `app.traaaction.com/`
- Renomme `partners.dub.co/` → `partners.traaaction.com/`
- Renomme `admin.dub.co/` → `admin.traaaction.com/`
- Met à jour middleware.ts

**⚠️ ATTENTION** :
- Les dossiers Next.js peuvent nécessiter un renommage manuel
- Vérifier que les routes fonctionnent après

---

### 🟡 PHASE 4 : Remplacer Textes (IMPORTANT)

**Script** : `PHASE4_REPLACE_TEXTS.ps1`  
**Durée** : 3-4h  
**Fichiers** : ~770 fichiers

**Ce qui est fait** :
- Remplace `dub.co` → `traaaction.com`
- Remplace "Dub" → "Traaaction" dans UI
- Met à jour guides et documentation

**⚠️ ATTENTION** :
- Ne remplace pas les URLs externes (ex: liens vers docs Dub)
- Vérifier manuellement quelques fichiers modifiés

---

### ✅ PHASE 6 : Tests (CRITIQUE)

**Script** : `PHASE6_TESTS.ps1`  
**Durée** : 2-3h  
**Fichiers** : Tests automatiques

**Ce qui est fait** :
- Vérifie 0 occurrence @dub/
- Vérifie 0 occurrence dub_pk_
- Vérifie routes renommées
- Test build packages
- Test package.json
- Test publishable-key.ts

**Après Phase 6** :
- Tester Next.js manuellement
- Tester création lien
- Tester tracking lead/sale

---

## 🎯 ORDRE D'EXÉCUTION RECOMMANDÉ

### Jour 1 (6-8h)

```
1. Backup Git
2. Phase 1: Packages (4-6h)
3. pnpm install + build
4. Phase 2: PublishableKey (30min)
5. Phase 6: Tests partiels (1h)
```

**Résultat** : Packages renommés, publishableKey fixé

---

### Jour 2 (4-6h)

```
1. Phase 3: Routes (2-3h)
2. Tester routes fonctionnent
3. Phase 4: Textes (commencer, 2h)
```

**Résultat** : Routes renommées, textes partiellement remplacés

---

### Jour 3 (4-5h)

```
1. Phase 4: Textes (finir, 2h)
2. Phase 6: Tests complets (2-3h)
3. Tests fonctionnels (création lien, tracking)
```

**Résultat** : 100% indépendant et testé

---

## ✅ CHECKLIST DE VALIDATION

### Après chaque phase

- [ ] Script exécuté sans erreur
- [ ] Logs vérifiés
- [ ] Fichiers modifiés comme attendu
- [ ] Pas de régression

### Après toutes les phases

- [ ] `Select-String "@dub/"` → 0 résultat
- [ ] `Select-String "dub_pk_"` → 0 résultat
- [ ] `Select-String "dub\.co"` → 0 résultat (sauf URLs externes)
- [ ] Build réussit
- [ ] Next.js démarre
- [ ] Création lien fonctionne
- [ ] Tracking lead fonctionne
- [ ] Tracking sale fonctionne
- [ ] Dashboards affichent données
- [ ] Tinybird reçoit événements

---

## 🚨 EN CAS DE PROBLÈME

### Erreur lors du build

```powershell
# Nettoyer et réessayer
Remove-Item -Recurse -Force node_modules, .next, dist, .turbo
pnpm install
pnpm --filter "@traaaction/*" build
```

### Erreur "Module not found"

```powershell
# Vérifier que le package est bien renommé
Get-Content packages/utils/package.json | Select-String "name"

# Rebuild le package spécifique
cd packages/utils
pnpm build
```

### Routes ne fonctionnent pas

```powershell
# Vérifier que les dossiers sont renommés
dir apps\web\app\ | Select-String "traaaction"

# Vérifier middleware.ts
Get-Content apps\web\middleware.ts | Select-String "traaaction"
```

### Rollback si nécessaire

```bash
# Revenir au commit précédent
git reset --hard HEAD~1

# OU restaurer un fichier spécifique
git checkout HEAD -- apps/web/lib/auth/publishable-key.ts
```

---

## 📊 PROGRESSION

**Phase 1** : ⏳ En attente  
**Phase 2** : ⏳ En attente  
**Phase 3** : ⏳ En attente  
**Phase 4** : ⏳ En attente  
**Phase 6** : ⏳ En attente  

**Total** : 0/5 phases complétées

---

## 🎯 RÉSULTAT FINAL ATTENDU

**Quand tout est terminé** :

- ✅ 0 occurrence `@dub/`
- ✅ 0 occurrence `dub_pk_`
- ✅ 0 occurrence `dub.co` (sauf URLs externes)
- ✅ Routes `app.traaaction.com`, `partners.traaaction.com`
- ✅ PublishableKey uniquement `traaaction_pk_`
- ✅ Système 100% fonctionnel
- ✅ Short links + tracking opérationnels
- ✅ Dashboards leads/sales visibles
- ✅ API Traaaction avec Tinybird (tes comptes)

---

**Status** : 📋 **PRÊT POUR EXÉCUTION**  
**Commande** : `powershell -ExecutionPolicy Bypass -File EXECUTER_INDEPENDANCE_COMPLETE.ps1`

**Veux-tu que je commence maintenant ?** 🚀
