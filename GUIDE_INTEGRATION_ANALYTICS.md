# 📘 Guide d'Intégration - Traaaction Analytics

> **Version** : 0.1.0  
> **Date** : 5 décembre 2025  
> **Package** : @traaaction/analytics

---

## 🎯 Vue d'Ensemble

**@traaaction/analytics** est le SDK client officiel pour tracker les conversions (leads, sales) sur la plateforme Traaaction. Ce package est 100% indépendant de Dub et envoie les données vers l'infrastructure Traaaction.

### Fonctionnalités

✅ **Tracking automatique**
- Capture des paramètres de référence (`?via=code`)
- Tracking des visites de page
- Persistance des clics (cookies)
- Cross-domain tracking

✅ **Tracking manuel**
- Track lead conversions
- Track sale conversions
- Métadonnées personnalisées

✅ **Multi-plateforme**
- React / Next.js (Component)
- Vanilla JavaScript (Script tag)
- TypeScript support complet

---

## 🚀 Installation

### Option 1 : NPM Package (React/Next.js)

```bash
# Si le package est publié sur NPM
npm install @traaaction/analytics

# Dans le monorepo Traaaction
pnpm add @traaaction/analytics --workspace
```

### Option 2 : Script Standalone (HTML/JS)

```html
<script src="https://app.traaaction.com/analytics.js"></script>
```

Ou depuis un CDN :

```html
<script src="https://assets.traaaction.com/analytics.js"></script>
```

---

## 📦 Utilisation - React / Next.js

### Next.js 15 (App Router)

```tsx
// app/layout.tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body>
        {children}
        {/* Ajouter à la fin du body */}
        <Analytics />
      </body>
    </html>
  );
}
```

### Configuration Personnalisée

```tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics
          apiHost={
            process.env.NEXT_PUBLIC_VERCEL_ENV === "production"
              ? "https://api.traaaction.com"
              : "/_proxy/traaaction"
          }
          cookieOptions={{
            domain: ".traaaction.com",
            expiresInDays: 90,
          }}
          domainsConfig={{
            refer: "traaaction.com",
            outbound: ["app.example.com"], // Pour cross-domain tracking
          }}
          attributionModel="last-click"
          queryParam="via"
        />
      </body>
    </html>
  );
}
```

### Utilisation Programmatique

```tsx
import { useEffect } from 'react';

function MyComponent() {
  useEffect(() => {
    // Le tracker est exposé globalement après initialization
    if (window.traaaction) {
      // Track un lead
      window.traaaction.trackLead({
        eventName: 'Newsletter Signup',
        customerExternalId: 'user_123',
        customerEmail: 'user@example.com',
      });
    }
  }, []);

  return <div>Mon composant</div>;
}
```

---

## 🌐 Utilisation - HTML / JavaScript

### Chargement du Script

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My App</title>
</head>
<body>
  <h1>Welcome to My App</h1>
  
  <!-- Charger le script Traaaction -->
  <script src="https://app.traaaction.com/analytics.js"></script>
  
  <script>
    // Le tracker est disponible sur window.traaaction
    console.log('Traaaction loaded:', window.traaaction);
  </script>
</body>
</html>
```

### Configuration Personnalisée (Optionnel)

```html
<script>
  // Définir la config AVANT de charger le script
  window.__TRAAACTION_CONFIG__ = {
    apiHost: 'https://api.traaaction.com',
    domainsConfig: {
      refer: 'traaaction.com',
    },
    cookieOptions: {
      domain: '.example.com',
      expiresInDays: 90,
    },
    queryParam: 'ref', // Utiliser ?ref= au lieu de ?via=
  };
</script>
<script src="https://app.traaaction.com/analytics.js"></script>
```

### Tracking d'un Lead

```html
<button id="signup-button">Sign Up</button>

<script>
  document.getElementById('signup-button').addEventListener('click', async () => {
    const email = document.getElementById('email').value;
    
    try {
      const result = await window.traaaction.trackLead({
        eventName: 'Sign Up',
        customerExternalId: 'user_' + Date.now(),
        customerEmail: email,
        customerName: 'John Doe',
      });
      
      console.log('Lead tracked:', result);
      alert('Thank you for signing up!');
    } catch (error) {
      console.error('Failed to track lead:', error);
    }
  });
</script>
```

### Tracking d'une Sale

```html
<button id="purchase-button">Purchase Now</button>

<script>
  document.getElementById('purchase-button').addEventListener('click', async () => {
    try {
      const result = await window.traaaction.trackSale({
        eventName: 'Purchase',
        customerExternalId: 'user_123',
        amount: 99.99,
        currency: 'USD',
        customerEmail: 'user@example.com',
        paymentProcessor: 'stripe',
        metadata: {
          productId: 'prod_abc123',
          planName: 'Pro Plan',
        },
      });
      
      console.log('Sale tracked:', result);
      alert('Purchase successful!');
    } catch (error) {
      console.error('Failed to track sale:', error);
    }
  });
</script>
```

---

## 📋 API Reference

### `trackLead(data)`

Track une conversion lead (inscription, téléchargement, etc.)

```typescript
window.traaaction.trackLead({
  eventName: string;              // REQUIS: Nom de l'événement
  customerExternalId: string;     // REQUIS: ID unique du client
  customerName?: string;          // Nom du client
  customerEmail?: string;         // Email du client
  customerAvatar?: string;        // URL de l'avatar
  eventQuantity?: number;         // Quantité (défaut: 1)
  metadata?: Record<string, any>; // Métadonnées personnalisées
});
```

**Exemple** :

```javascript
await window.traaaction.trackLead({
  eventName: 'Free Trial Started',
  customerExternalId: 'user_456',
  customerEmail: 'jane@example.com',
  customerName: 'Jane Smith',
  eventQuantity: 1,
  metadata: {
    source: 'landing_page',
    plan: 'trial',
  },
});
```

### `trackSale(data)`

Track une conversion sale (achat, paiement)

```typescript
window.traaaction.trackSale({
  eventName: string;              // REQUIS: Nom de l'événement
  customerExternalId: string;     // REQUIS: ID unique du client
  amount: number;                 // REQUIS: Montant de la vente
  currency?: string;              // Code devise (défaut: "USD")
  customerName?: string;          // Nom du client
  customerEmail?: string;         // Email du client
  customerAvatar?: string;        // URL de l'avatar
  paymentProcessor?: string;      // Processeur de paiement (stripe, paypal, etc.)
  invoiceId?: string;             // ID de facture
  metadata?: Record<string, any>; // Métadonnées personnalisées
});
```

**Exemple** :

```javascript
await window.traaaction.trackSale({
  eventName: 'Subscription Purchase',
  customerExternalId: 'user_456',
  amount: 49.99,
  currency: 'EUR',
  customerEmail: 'jane@example.com',
  customerName: 'Jane Smith',
  paymentProcessor: 'stripe',
  invoiceId: 'inv_abc123',
  metadata: {
    plan: 'pro',
    billingCycle: 'monthly',
  },
});
```

### `getClickId()`

Récupère l'ID du clic actuel (si disponible)

```javascript
const clickId = window.traaaction.getClickId();
console.log('Click ID:', clickId);
```

### `getReferralCode()`

Récupère le code de parrainage actuel (si disponible)

```javascript
const refCode = window.traaaction.getReferralCode();
console.log('Referral code:', refCode);
```

---

## ⚙️ Configuration

### Props / Options

| Prop | Type | Défaut | Description |
|------|------|--------|-------------|
| `apiHost` | `string` | `"https://api.traaaction.com"` | URL de l'API Traaaction |
| `domainsConfig` | `object` | `{ refer: "traaaction.com" }` | Configuration des domaines |
| `domainsConfig.refer` | `string` | `"traaaction.com"` | Domaine court pour tracking référence |
| `domainsConfig.site` | `string` | `undefined` | Domaine pour tracking visites |
| `domainsConfig.outbound` | `string[]` | `[]` | Domaines pour cross-domain tracking |
| `cookieOptions` | `object` | `{ expiresInDays: 90, path: "/" }` | Configuration des cookies |
| `cookieOptions.domain` | `string` | `undefined` | Domaine du cookie (ex: ".traaaction.com") |
| `cookieOptions.expires` | `Date` | `undefined` | Date d'expiration |
| `cookieOptions.expiresInDays` | `number` | `90` | Jours avant expiration |
| `cookieOptions.path` | `string` | `"/"` | Chemin du cookie |
| `attributionModel` | `"first-click" \| "last-click"` | `"last-click"` | Modèle d'attribution |
| `queryParam` | `string` | `"via"` | Paramètre URL pour référence (ex: `?via=john`) |

---

## 🔐 Variables d'Environnement

```bash
# API host (production)
NEXT_PUBLIC_API_HOST="https://api.traaaction.com"

# Domaine court pour tracking
NEXT_PUBLIC_TRACKING_DOMAIN="traaaction.com"
NEXT_PUBLIC_APP_SHORT_DOMAIN="traaaction.com"

# Domaine principal (utilisé pour construire API host si non spécifié)
NEXT_PUBLIC_APP_DOMAIN="traaaction.com"

# Environnement Vercel
NEXT_PUBLIC_VERCEL_ENV="production" # ou "preview" ou "development"
```

---

## 🎨 Exemples Complets

### E-commerce (Shopify-like)

```html
<!DOCTYPE html>
<html>
<head>
  <title>My Store</title>
</head>
<body>
  <div id="product">
    <h1>Amazing Product</h1>
    <p>Price: $99.99</p>
    <button onclick="addToCart()">Add to Cart</button>
    <button onclick="checkout()">Buy Now</button>
  </div>

  <script src="https://app.traaaction.com/analytics.js"></script>
  
  <script>
    function addToCart() {
      // Track lead: ajout au panier
      window.traaaction.trackLead({
        eventName: 'Add to Cart',
        customerExternalId: getUserId(),
        metadata: {
          productId: 'prod_123',
          price: 99.99,
        },
      });
      
      alert('Product added to cart!');
    }

    function checkout() {
      // Track sale: achat confirmé
      window.traaaction.trackSale({
        eventName: 'Purchase',
        customerExternalId: getUserId(),
        amount: 99.99,
        currency: 'USD',
        customerEmail: getUserEmail(),
        metadata: {
          productId: 'prod_123',
          productName: 'Amazing Product',
        },
      });
      
      window.location.href = '/thank-you';
    }

    function getUserId() {
      // Récupérer l'ID utilisateur depuis votre système
      return localStorage.getItem('userId') || 'guest_' + Date.now();
    }

    function getUserEmail() {
      return localStorage.getItem('userEmail');
    }
  </script>
</body>
</html>
```

### SaaS Application (Next.js)

```tsx
// app/layout.tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics
          apiHost={process.env.NEXT_PUBLIC_API_HOST}
          domainsConfig={{
            refer: process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN,
            outbound: ['app.myapp.com', 'dashboard.myapp.com'],
          }}
        />
      </body>
    </html>
  );
}

// app/signup/page.tsx
'use client';

import { useState } from 'react';

export default function SignupPage() {
  const [email, setEmail] = useState('');

  const handleSignup = async (e: React.FormEvent) => {
    e.preventDefault();
    
    // Créer l'utilisateur dans votre DB
    const user = await createUser({ email });
    
    // Track le lead
    if (window.traaaction) {
      await window.traaaction.trackLead({
        eventName: 'Account Created',
        customerExternalId: user.id,
        customerEmail: user.email,
        customerName: user.name,
      });
    }
    
    // Rediriger vers dashboard
    window.location.href = '/dashboard';
  };

  return (
    <form onSubmit={handleSignup}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        placeholder="Your email"
      />
      <button type="submit">Sign Up</button>
    </form>
  );
}

// app/checkout/success/page.tsx
'use client';

import { useEffect } from 'react';
import { useSearchParams } from 'next/navigation';

export default function CheckoutSuccess() {
  const searchParams = useSearchParams();
  
  useEffect(() => {
    const sessionId = searchParams.get('session_id');
    
    if (sessionId && window.traaaction) {
      // Récupérer les détails de la session depuis votre backend
      fetch(`/api/checkout/session/${sessionId}`)
        .then(res => res.json())
        .then(session => {
          // Track la sale
          window.traaaction.trackSale({
            eventName: 'Subscription Purchase',
            customerExternalId: session.userId,
            amount: session.amount / 100, // Stripe retourne en centimes
            currency: session.currency,
            customerEmail: session.email,
            paymentProcessor: 'stripe',
            invoiceId: session.invoiceId,
            metadata: {
              plan: session.planId,
              interval: session.interval,
            },
          });
        });
    }
  }, [searchParams]);

  return <div>Thank you for your purchase!</div>;
}
```

---

## 🐛 Debugging

### Activer les Logs

Les logs sont automatiquement activés en développement. Vérifiez la console :

```
[Traaaction] Analytics initialized { apiHost: "...", referDomain: "..." }
[Traaaction] Referral captured: john
[Traaaction] Tracking lead: { eventName: "...", ... }
[Traaaction] Event tracked successfully: { ... }
```

### Vérifier les Cookies

Ouvrez DevTools > Application > Cookies et vérifiez :

- `dub_id` - ID du clic
- `traaaction_ref` - Code de référence
- `traaaction_click_id` - ID de clic (si différent de dub_id)

### Tester en Local

```bash
# Démarrer l'app Traaaction
cd apps/web
pnpm dev

# Le script est accessible à :
# http://localhost:8888/analytics.js
```

---

## 📊 Flux de Tracking

```
1. Utilisateur clique sur lien → ?via=john&dub_id=abc123
2. Script Traaaction détecte paramètres → Stocke dans cookies
3. Utilisateur navigue → Page view trackée automatiquement
4. Utilisateur s'inscrit → trackLead() appelé
5. Utilisateur achète → trackSale() appelé
6. Données envoyées → api.traaaction.com/track/*
7. Stockées dans → Tinybird
8. Visibles dans → Dashboard Traaaction
```

---

## 🆘 Troubleshooting

### Le script ne charge pas

**Vérifier** :
- URL du script correcte
- CORS configuré si domaine externe
- Pas de bloqueur de pub actif

**Solution** :
```html
<!-- Tester avec console -->
<script>
  const script = document.createElement('script');
  script.src = 'https://app.traaaction.com/analytics.js';
  script.onerror = (e) => console.error('Failed to load:', e);
  script.onload = () => console.log('Loaded successfully');
  document.head.appendChild(script);
</script>
```

### Les événements ne sont pas trackés

**Vérifier** :
- `window.traaaction` existe
- Clé API publique valide
- Domaine dans allowed hostnames du workspace

**Solution** :
```javascript
if (!window.traaaction) {
  console.error('Traaaction not loaded');
} else {
  console.log('Click ID:', window.traaaction.getClickId());
  console.log('Referral:', window.traaaction.getReferralCode());
}
```

### CORS Errors

**Erreur** :
```
Access to fetch at 'https://api.traaaction.com/track/lead/client' 
from origin 'https://example.com' has been blocked by CORS policy
```

**Solution** :
Ajouter `example.com` dans les allowed hostnames de votre workspace Traaaction.

---

## 📚 Ressources

- [Documentation complète](https://docs.traaaction.com)
- [API Reference](https://docs.traaaction.com/api)
- [Exemples](https://github.com/traaaction/examples)
- [Support](mailto:support@traaaction.com)

---

## 📄 License

AGPL-3.0-or-later

---

**Dernière mise à jour** : 5 décembre 2025
