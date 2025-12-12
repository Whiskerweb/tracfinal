# 🚀 PROCHAINES ÉTAPES - À Exécuter Maintenant

> **Date** : 5 décembre 2025  
> **Temps estimé** : 30-45 minutes  
> **Prérequis** : Node.js, pnpm installés

---

## ⚡ PHASE 1 : BUILD DU PACKAGE (10 min)

### Étape 1.1 : Installation des dépendances

```bash
cd packages/analytics
pnpm install
```

**Vérification** :
- ✅ `node_modules/` créé
- ✅ Pas d'erreurs dans le terminal

### Étape 1.2 : Build du package

```bash
pnpm build
```

**Vérification** :
- ✅ `dist/` folder créé
- ✅ Contient 5 fichiers :
  - `index.js` (ESM)
  - `index.cjs` (CommonJS)
  - `index.d.ts` (Types)
  - `react.js` + `react.cjs` + `react.d.ts`
  - `script.js` (Standalone minifié)

**En cas d'erreur** :
```bash
# Nettoyer et réessayer
rm -rf node_modules dist
pnpm install
pnpm build
```

---

## 📦 PHASE 2 : INTÉGRATION WEB APP (10 min)

### Étape 2.1 : Installer le package dans l'app

```bash
cd ../../apps/web
pnpm install
```

**Vérification** :
- ✅ `@traaaction/analytics` dans `node_modules/@traaaction/`
- ✅ Pas d'erreurs "Cannot find module"

### Étape 2.2 : Copier le script standalone

```bash
# Windows
copy ..\..\packages\analytics\dist\script.js public\analytics.js

# macOS/Linux
cp ../../packages/analytics/dist/script.js public/analytics.js
```

**Vérification** :
- ✅ `public/analytics.js` existe
- ✅ Taille du fichier < 50KB

### Étape 2.3 : Build Next.js (optionnel)

```bash
pnpm build
```

**Vérification** :
- ✅ Build réussit sans erreurs
- ✅ Pas de warnings "Module not found"

---

## 🧪 PHASE 3 : TEST LOCAL (15 min)

### Étape 3.1 : Démarrer le serveur de dev

```bash
pnpm dev
```

**Attendez que** :
```
✓ Ready in 5s
✓ Compiled /middleware
○ Local: http://localhost:8888
```

### Étape 3.2 : Ouvrir l'app

Ouvrir dans le navigateur : `http://localhost:8888`

### Étape 3.3 : Vérifier la console (F12)

**Logs attendus** :
```
[Traaaction] Analytics initialized { apiHost: "/_proxy/traaaction", ... }
```

**Si absent** :
- Vérifier que `providers.tsx` a bien été modifié
- Vérifier qu'aucune erreur TypeScript dans la console

### Étape 3.4 : Tester window.traaaction

Dans la console du navigateur :

```javascript
// 1. Vérifier que le tracker existe
console.log(window.traaaction);
// Devrait afficher : TraaactionTracker { config: {...}, ... }

// 2. Tester trackLead
await window.traaaction.trackLead({
  eventName: 'Test Event',
  customerExternalId: 'test_user_123',
  customerEmail: 'test@example.com',
});
// Devrait afficher : [Traaaction] Tracking lead: { ... }
// Devrait afficher : [Traaaction] Event tracked successfully

// 3. Vérifier les utilitaires
console.log('Click ID:', window.traaaction.getClickId());
console.log('Referral:', window.traaaction.getReferralCode());
```

### Étape 3.5 : Vérifier les logs serveur

**Terminal où `pnpm dev` tourne** :

Chercher :
```
[Traaaction] Lead event received { workspace: "...", ... }
```

**Si présent** : ✅ L'API fonctionne !  
**Si absent** : Vérifier que la requête a bien été envoyée (Network tab)

### Étape 3.6 : Tester le script standalone

Créer un fichier test : `test-analytics.html`

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Test Traaaction Analytics</title>
</head>
<body>
  <h1>Test Traaaction Analytics</h1>
  <button onclick="testLead()">Test Lead</button>
  <button onclick="testSale()">Test Sale</button>

  <script src="http://localhost:8888/analytics.js"></script>
  
  <script>
    function testLead() {
      window.traaaction.trackLead({
        eventName: 'Test Lead',
        customerExternalId: 'test_' + Date.now(),
        customerEmail: 'test@example.com',
      }).then(result => {
        console.log('Lead tracked:', result);
        alert('Lead tracked successfully!');
      }).catch(error => {
        console.error('Failed:', error);
        alert('Error: ' + error.message);
      });
    }

    function testSale() {
      window.traaaction.trackSale({
        eventName: 'Test Sale',
        customerExternalId: 'test_' + Date.now(),
        amount: 99.99,
        currency: 'USD',
      }).then(result => {
        console.log('Sale tracked:', result);
        alert('Sale tracked successfully!');
      }).catch(error => {
        console.error('Failed:', error);
        alert('Error: ' + error.message);
      });
    }
  </script>
</body>
</html>
```

**Ouvrir** : `test-analytics.html` dans le navigateur

**Tester** :
1. Cliquer sur "Test Lead" → Alerte "Lead tracked successfully!"
2. Cliquer sur "Test Sale" → Alerte "Sale tracked successfully!"

---

## 🔍 PHASE 4 : VÉRIFICATIONS FINALES (10 min)

### Checklist Complète

**Build** :
- [ ] `packages/analytics/dist/` existe avec 5+ fichiers
- [ ] `packages/analytics/node_modules/` existe
- [ ] Script minifié < 50KB

**Installation** :
- [ ] `apps/web/node_modules/@traaaction/analytics/` existe
- [ ] `apps/web/public/analytics.js` existe

**Runtime** :
- [ ] `pnpm dev` démarre sans erreurs
- [ ] Console : "[Traaaction] Analytics initialized"
- [ ] `window.traaaction` défini
- [ ] `trackLead()` fonctionne
- [ ] `trackSale()` fonctionne

**API** :
- [ ] Logs serveur : "[Traaaction] Lead event received"
- [ ] Logs serveur : "[Traaaction] Sale event received"
- [ ] Pas d'erreurs CORS

**Script Standalone** :
- [ ] Accessible à `http://localhost:8888/analytics.js`
- [ ] Charge dans HTML basique
- [ ] `window.traaaction` exposé

---

## 🐛 TROUBLESHOOTING

### Problème : Build échoue avec "Cannot find module 'tsup'"

**Solution** :
```bash
cd packages/analytics
rm -rf node_modules
pnpm install
pnpm build
```

### Problème : "Module not found: Can't resolve '@traaaction/analytics/react'"

**Solution** :
```bash
cd apps/web
rm -rf node_modules .next
pnpm install
pnpm dev
```

### Problème : Script standalone 404

**Solution** :
```bash
# Vérifier que le fichier existe
ls apps/web/public/analytics.js

# Si manquant, copier depuis dist/
cp packages/analytics/dist/script.js apps/web/public/analytics.js

# Redémarrer le serveur
pnpm dev
```

### Problème : Events non trackés (CORS)

**Solution** :

1. Vérifier que l'origin est autorisé dans workspace settings
2. Ajouter le domaine dans "Allowed Hostnames"
3. Format : `localhost` ou `example.com` (sans https://)

### Problème : "Workspace not found"

**Solution** :

Vous devez être connecté et avoir un workspace créé.

1. Aller sur `http://localhost:8888`
2. Se connecter (magic link)
3. Créer un workspace
4. Réessayer le tracking

---

## 📊 TESTS DE VALIDATION

### Test 1 : Tracking Référence

```bash
# 1. Ouvrir avec paramètre de référence
http://localhost:8888?via=test123

# 2. Ouvrir DevTools → Application → Cookies
# 3. Vérifier cookie "traaaction_ref" = "test123"
```

### Test 2 : Lead Conversion

```javascript
// Console navigateur
await window.traaaction.trackLead({
  eventName: 'Newsletter Signup',
  customerExternalId: 'user_456',
  customerEmail: 'user@test.com',
  metadata: { source: 'landing_page' },
});

// Vérifier logs serveur
// ✅ [Traaaction] Lead event received
```

### Test 3 : Sale Conversion

```javascript
// Console navigateur
await window.traaaction.trackSale({
  eventName: 'Pro Plan Purchase',
  customerExternalId: 'user_456',
  amount: 99.99,
  currency: 'USD',
  paymentProcessor: 'stripe',
  metadata: { plan: 'pro' },
});

// Vérifier logs serveur
// ✅ [Traaaction] Sale event received
```

### Test 4 : Cross-Domain Tracking (Optionnel)

```javascript
// Configuration avec domaines outbound
<TraaactionAnalytics
  domainsConfig={{
    refer: 'traaaction.com',
    outbound: ['app.example.com'],
  }}
/>

// Vérifier que les liens vers app.example.com
// contiennent ?dub_id=xxx
```

---

## 🎯 SI TOUT FONCTIONNE

**Félicitations ! 🎉**

Vous avez :
- ✅ Créé le package @traaaction/analytics
- ✅ Intégré dans l'app web
- ✅ Testé en local
- ✅ Vérifié les logs

**Prochaines étapes** :

1. **Commit les changements**
```bash
git add .
git commit -m "feat: Add @traaaction/analytics package for independent tracking

- Created @traaaction/analytics package (SDK + React component)
- Replaced @dub/analytics with @traaaction/analytics
- Added logging to track endpoints
- Created comprehensive documentation (1000+ lines)
- Added standalone script for vanilla JS usage

This makes Traaaction 100% independent from Dub infrastructure."
```

2. **Push vers GitHub** (optionnel)
```bash
git push origin main
```

3. **Héberger le script** (voir IMPLEMENTATION_INDEPENDANCE_TRACKING.md)

4. **Configurer production** (voir variables d'env dans docs)

---

## 📚 DOCUMENTATION

**Pour aller plus loin, consulter** :

1. **[PLAN_INDEPENDANCE_TRACKING.md](./PLAN_INDEPENDANCE_TRACKING.md)**
   - Architecture détaillée
   - Structure du package
   - Configuration

2. **[GUIDE_INTEGRATION_ANALYTICS.md](./GUIDE_INTEGRATION_ANALYTICS.md)**
   - Guide d'utilisation complet
   - Exemples React/HTML
   - API Reference
   - Troubleshooting avancé

3. **[IMPLEMENTATION_INDEPENDANCE_TRACKING.md](./IMPLEMENTATION_INDEPENDANCE_TRACKING.md)**
   - Résumé des changements
   - Checklist de validation
   - Prochaines étapes

4. **[packages/analytics/README.md](./packages/analytics/README.md)**
   - README du package
   - Quick start
   - Props & Options

---

## 🆘 BESOIN D'AIDE ?

Si vous rencontrez un problème :

1. Vérifier les logs (console + terminal)
2. Consulter le troubleshooting ci-dessus
3. Lire GUIDE_INTEGRATION_ANALYTICS.md
4. Vérifier que toutes les dépendances sont installées

**Logs à vérifier** :

Console navigateur :
```
[Traaaction] Analytics initialized
[Traaaction] Tracking lead/sale
[Traaaction] Event tracked successfully
```

Terminal serveur :
```
[Traaaction] Lead event received
[Traaaction] Sale event received
```

---

**Bonne chance ! 🚀**

Si tout fonctionne, vous êtes prêt pour la production !
