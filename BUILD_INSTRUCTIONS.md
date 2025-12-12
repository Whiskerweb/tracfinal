# 🛠️ INSTRUCTIONS DE BUILD - À EXÉCUTER MANUELLEMENT

> **IMPORTANT** : Les commandes automatiques ne retournent pas de sortie dans cet environnement.  
> **ACTION** : Exécuter ces commandes **MANUELLEMENT** dans PowerShell ou CMD.

---

## ✅ ÉTAPE 1 : Ouvrir PowerShell

1. Appuyer sur `Windows + R`
2. Taper `powershell`
3. Appuyer sur `Entrée`

---

## ✅ ÉTAPE 2 : Naviguer vers le projet

```powershell
cd C:\Users\Lucas\Desktop\track
```

**Vérification** :
```powershell
# Vérifier que vous êtes au bon endroit
pwd
# Devrait afficher: C:\Users\Lucas\Desktop\track
```

---

## ✅ ÉTAPE 3 : Builder le package analytics

### 3.1 Aller dans le dossier du package

```powershell
cd packages\analytics
```

### 3.2 Installer les dépendances

```powershell
pnpm install
```

**Attendu** :
```
Progress: resolved 123, reused 120, downloaded 3, added 123, done
+ tsup 8.0.1
+ typescript 5.3.3
+ @types/react 18.3.11
+ react 18.3.1
```

**Si erreur "pnpm n'est pas reconnu"** :
```powershell
npm install -g pnpm
```

### 3.3 Builder le package

```powershell
pnpm build
```

**Attendu** :
```
CLI Building entry: src/index.ts
CLI Building entry: src/react.tsx
CLI Building entry: src/script.ts
CLI Build success in XXXms
```

### 3.4 Vérifier les fichiers générés

```powershell
dir dist
```

**Fichiers attendus** :
```
dist/
├── index.js        (ESM)
├── index.cjs       (CommonJS)
├── index.d.ts      (Types)
├── react.js        (React ESM)
├── react.cjs       (React CommonJS)
├── react.d.ts      (React Types)
└── script.js       (Standalone minifié)
```

**Vérifier la taille du script** :
```powershell
(Get-Item dist\script.js).Length / 1KB
# Devrait être < 50 KB
```

---

## ✅ ÉTAPE 4 : Copier le script standalone

### 4.1 Aller dans apps/web

```powershell
cd ..\..\apps\web
```

### 4.2 Copier le script

```powershell
copy ..\..\packages\analytics\dist\script.js public\analytics.js
```

**Vérification** :
```powershell
Test-Path public\analytics.js
# Devrait afficher: True
```

---

## ✅ ÉTAPE 5 : Installer les dépendances web app

```powershell
pnpm install
```

**Attendu** :
```
Progress: resolved XXX, reused XXX, downloaded X, added X, done
+ @traaaction/analytics link:../../packages/analytics
```

---

## ✅ ÉTAPE 6 : Démarrer le serveur de dev

```powershell
pnpm dev
```

**Attendu** :
```
▲ Next.js 15.5.4
- Local:        http://localhost:8888
- Network:      http://192.168.x.x:8888

✓ Ready in 5.6s
```

---

## 🧪 ÉTAPE 7 : TESTER

### 7.1 Ouvrir le navigateur

Aller sur : `http://localhost:8888`

### 7.2 Ouvrir la console (F12)

**Logs attendus** :
```
[Traaaction] Analytics initialized { apiHost: "/_proxy/traaaction", ... }
```

### 7.3 Tester le tracker

Dans la console navigateur :

```javascript
// Vérifier que le tracker existe
console.log(window.traaaction);
// Devrait afficher : TraaactionTracker { config: {...}, ... }

// Tester trackLead
await window.traaaction.trackLead({
  eventName: 'Test Event',
  customerExternalId: 'test_user_123',
  customerEmail: 'test@example.com',
});
// Devrait afficher : [Traaaction] Tracking lead: { ... }
// Devrait afficher : [Traaaction] Event tracked successfully
```

### 7.4 Vérifier les logs serveur

Dans le terminal PowerShell où `pnpm dev` tourne :

Chercher :
```
[Traaaction] Lead event received { workspace: "...", ... }
```

---

## 🐛 TROUBLESHOOTING

### Problème : "pnpm n'est pas reconnu"

**Solution** :
```powershell
npm install -g pnpm
```

Puis redémarrer PowerShell.

### Problème : "Cannot find module 'tsup'"

**Solution** :
```powershell
cd C:\Users\Lucas\Desktop\track\packages\analytics
Remove-Item node_modules -Recurse -Force
pnpm install
pnpm build
```

### Problème : Build échoue avec erreur TypeScript

**Solution** :
```powershell
# Vérifier TypeScript
pnpm tsc --version

# Si erreur, nettoyer et réinstaller
Remove-Item node_modules -Recurse -Force
Remove-Item dist -Recurse -Force
pnpm install
pnpm build
```

### Problème : Script standalone ne charge pas

**Vérifier que le fichier existe** :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web
Test-Path public\analytics.js
```

**Si False, copier à nouveau** :
```powershell
copy ..\..\packages\analytics\dist\script.js public\analytics.js -Force
```

### Problème : "Module not found: @traaaction/analytics"

**Solution** :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web
Remove-Item node_modules -Recurse -Force
Remove-Item .next -Recurse -Force
pnpm install
pnpm dev
```

---

## ✅ CHECKLIST FINALE

Avant de considérer que c'est terminé :

- [ ] `packages/analytics/node_modules/` existe
- [ ] `packages/analytics/dist/` existe avec 7 fichiers
- [ ] `packages/analytics/dist/script.js` < 50 KB
- [ ] `apps/web/node_modules/@traaaction/` existe
- [ ] `apps/web/public/analytics.js` existe
- [ ] `pnpm dev` démarre sans erreurs
- [ ] Console navigateur : "[Traaaction] Analytics initialized"
- [ ] `window.traaaction` existe
- [ ] `trackLead()` fonctionne
- [ ] Logs serveur : "[Traaaction] Lead event received"

---

## 🎯 SI TOUT FONCTIONNE

**Félicitations ! 🎉**

Le SDK @traaaction/analytics est opérationnel !

**Prochaines étapes** :

1. **Commit les changements** (voir COMMIT_MESSAGE.txt)
2. **Tests approfondis** (voir GUIDE_INTEGRATION_ANALYTICS.md)
3. **Déploiement** (configuration production)

---

**Temps estimé total** : 15-20 minutes  
**Difficulté** : Facile (commandes simples)

**Status** : ⏳ PRÊT À EXÉCUTER MANUELLEMENT
