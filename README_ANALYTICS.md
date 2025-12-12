# 📊 Traaaction Analytics SDK - Vue d'Ensemble

> **Package** : @traaaction/analytics  
> **Version** : 0.1.0  
> **Statut** : ✅ Créé et prêt pour build  
> **Date** : 5 décembre 2025

---

## 🎯 Qu'est-ce que c'est ?

**@traaaction/analytics** est le SDK client officiel de Traaaction pour tracker les conversions (leads, sales) de manière 100% indépendante de Dub.co.

### Pourquoi ce SDK ?

**AVANT** :
- Utilisation de `@dub/analytics` (package NPM externe)
- Données envoyées vers `api.dub.co`
- Dépendance totale à l'infrastructure Dub

**MAINTENANT** :
- Package `@traaaction/analytics` propriétaire
- Données envoyées vers `api.traaaction.com`
- Indépendance totale, contrôle complet

---

## 📦 Ce qui a été créé

### Package Principal

```
packages/analytics/
├── package.json         → Configuration NPM
├── tsconfig.json        → Configuration TypeScript
├── tsup.config.ts       → Configuration build (ESM + CJS + IIFE)
├── README.md            → Documentation du package
└── src/
    ├── index.ts         → Export principal
    ├── config.ts        → Configuration (API host, domains, cookies)
    ├── tracker.ts       → Logique de tracking (leads, sales, page views)
    ├── utils.ts         → Utilitaires (cookies, DOM, etc.)
    ├── react.tsx        → Component React <Analytics />
    └── script.ts        → Script standalone pour HTML/JS
```

### Documentation

```
docs/
├── PLAN_INDEPENDANCE_TRACKING.md       → Plan d'action détaillé (400+ lignes)
├── GUIDE_INTEGRATION_ANALYTICS.md      → Guide complet (500+ lignes)
├── IMPLEMENTATION_INDEPENDANCE_TRACKING.md → Récapitulatif technique
├── NEXT_STEPS.md                       → Étapes d'exécution précises
└── SUMMARY_SESSION_5DEC.md             → Résumé de session
```

---

## 🚀 Utilisation

### React / Next.js

```tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics />
      </body>
    </html>
  );
}
```

### HTML / JavaScript

```html
<script src="https://app.traaaction.com/analytics.js"></script>
<script>
  // Track un lead
  window.traaaction.trackLead({
    eventName: 'Sign Up',
    customerExternalId: 'user_123',
    customerEmail: 'user@example.com',
  });

  // Track une sale
  window.traaaction.trackSale({
    eventName: 'Purchase',
    customerExternalId: 'user_123',
    amount: 99.99,
    currency: 'USD',
  });
</script>
```

---

## ⚙️ Configuration

### Variables d'Environnement

```bash
# API host (production)
NEXT_PUBLIC_API_HOST="https://api.traaaction.com"

# Domaine de tracking
NEXT_PUBLIC_TRACKING_DOMAIN="traaaction.com"
NEXT_PUBLIC_APP_SHORT_DOMAIN="traaaction.com"

# Domaine principal
NEXT_PUBLIC_APP_DOMAIN="traaaction.com"
```

### Props Component React

```tsx
<Analytics
  apiHost="https://api.traaaction.com"
  domainsConfig={{
    refer: "traaaction.com",
    outbound: ["app.example.com"],
  }}
  cookieOptions={{
    domain: ".traaaction.com",
    expiresInDays: 90,
  }}
  attributionModel="last-click"
  queryParam="via"
/>
```

---

## 🔑 Fonctionnalités

### Tracking Automatique

✅ **Capture de référence**
- Détecte `?via=code` dans l'URL
- Stocke dans cookie `traaaction_ref`

✅ **Page views**
- Automatique si `dub_id` présent
- Envoie à `/api/track/visit`

✅ **Cross-domain**
- Ajoute `dub_id` aux liens outbound
- Tracking multi-domaines

### Tracking Manuel

✅ **trackLead(data)**
```typescript
await window.traaaction.trackLead({
  eventName: string;
  customerExternalId: string;
  customerEmail?: string;
  customerName?: string;
  metadata?: Record<string, any>;
});
```

✅ **trackSale(data)**
```typescript
await window.traaaction.trackSale({
  eventName: string;
  customerExternalId: string;
  amount: number;
  currency?: string;
  paymentProcessor?: string;
  metadata?: Record<string, any>;
});
```

---

## 📋 Prochaines Étapes

### 1. Build le package (10 min)

```bash
cd packages/analytics
pnpm install
pnpm build
```

### 2. Intégrer dans l'app (10 min)

```bash
cd ../../apps/web
pnpm install
cp ../../packages/analytics/dist/script.js public/analytics.js
```

### 3. Tester en local (15 min)

```bash
pnpm dev
# Ouvrir http://localhost:8888
# Console : "[Traaaction] Analytics initialized"
```

### 4. Valider le tracking (15 min)

```javascript
// Console navigateur
await window.traaaction.trackLead({
  eventName: 'Test',
  customerExternalId: 'test_123',
});
// ✅ Vérifier logs serveur
```

---

## 📚 Documentation Complète

**Pour tout savoir sur le SDK** :

1. **[NEXT_STEPS.md](./NEXT_STEPS.md)** ⭐ **COMMENCER ICI**
   - Étapes précises d'installation
   - Commandes exactes à exécuter
   - Troubleshooting complet

2. **[GUIDE_INTEGRATION_ANALYTICS.md](./GUIDE_INTEGRATION_ANALYTICS.md)**
   - Guide d'utilisation complet
   - Exemples React/Next.js
   - Exemples HTML/JS
   - API Reference détaillée

3. **[PLAN_INDEPENDANCE_TRACKING.md](./PLAN_INDEPENDANCE_TRACKING.md)**
   - Architecture technique
   - Structure du package
   - Stratégie d'implémentation

4. **[IMPLEMENTATION_INDEPENDANCE_TRACKING.md](./IMPLEMENTATION_INDEPENDANCE_TRACKING.md)**
   - Récapitulatif des changements
   - Checklist de validation
   - Prochaines phases

5. **[packages/analytics/README.md](./packages/analytics/README.md)**
   - README du package
   - Quick start
   - Props & Options

---

## 🎯 Statut Actuel

| Composant | Statut | Action requise |
|-----------|--------|----------------|
| Package créé | ✅ | Aucune |
| Code source | ✅ | Aucune |
| Configuration | ✅ | Aucune |
| Documentation | ✅ | Aucune |
| **Build** | ⏳ | **`pnpm build` à exécuter** |
| **Tests** | ⏳ | **Tests locaux à faire** |
| Déploiement | ⏳ | Après tests |

---

## ✅ Checklist Rapide

- [ ] `cd packages/analytics && pnpm install`
- [ ] `pnpm build` → dist/ créé
- [ ] `cd ../../apps/web && pnpm install`
- [ ] `cp ../../packages/analytics/dist/script.js public/analytics.js`
- [ ] `pnpm dev` → Démarre sans erreurs
- [ ] Console : "[Traaaction] Analytics initialized"
- [ ] `window.traaaction` existe
- [ ] Test trackLead() → Succès
- [ ] Test trackSale() → Succès
- [ ] Logs serveur visibles

---

## 🆘 Besoin d'Aide ?

1. **Problème de build** → Voir [NEXT_STEPS.md](./NEXT_STEPS.md) section Troubleshooting
2. **Erreur d'intégration** → Voir [GUIDE_INTEGRATION_ANALYTICS.md](./GUIDE_INTEGRATION_ANALYTICS.md)
3. **Question technique** → Voir [PLAN_INDEPENDANCE_TRACKING.md](./PLAN_INDEPENDANCE_TRACKING.md)

---

## 🎉 Résumé

**Mission accomplie** : SDK analytics propriétaire créé !

**Ce qui change** :
- ❌ Fini la dépendance à @dub/analytics
- ✅ Package @traaaction/analytics propriétaire
- ✅ Infrastructure 100% autonome
- ✅ Contrôle total des données

**Prochaine étape** : Build et test (30-45 min)

**Voir** : [NEXT_STEPS.md](./NEXT_STEPS.md) pour les commandes exactes

---

**Créé le** : 5 décembre 2025  
**Par** : Assistant Cursor  
**Version** : 1.0.0

**Status** : ✅ READY TO BUILD
