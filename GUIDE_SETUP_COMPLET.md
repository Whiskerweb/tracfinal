# 🚀 GUIDE SETUP COMPLET - Traaaction

> **Guide pratique** : Configuration du SDK pour une startup  
> **Temps estimé** : 15 minutes  
> **Niveau** : Débutant

---

## 📋 Prérequis

- ✅ Compte créé sur `app.traaaction.com`
- ✅ Site web accessible (ex: `techcorp.com`)
- ✅ Accès aux fichiers HTML de votre site

---

## ÉTAPE 1 : Configuration Dashboard (5 min)

### 1.1 Accéder aux Settings

```
https://app.traaaction.com/settings
```

### 1.2 Configurer les Domaines Autorisés

**Navigation** : Settings > Analytics > Allowed Hostnames

**Ajouter vos domaines** :
```
techcorp.com
www.techcorp.com
app.techcorp.com
```

**⚠️ Important** : Sans cela, le SDK sera bloqué par CORS !

### 1.3 Générer votre Publishable Key

**Navigation** : Settings > API Keys > Generate Publishable Key

**Résultat** :
```
traaaction_pk_live_abc123xyz456...
```

**⚠️ Copiez cette clé** - Vous en aurez besoin à l'étape 2

---

## ÉTAPE 2 : Installation SDK (5 min)

### 2.1 Ajouter le Script dans `<head>`

**Fichier** : Votre `index.html` ou layout principal

```html
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title>TechCorp - Votre SaaS</title>
  
  <!-- ========================================
       TRAAACTION ANALYTICS SDK
       ======================================== -->
  
  <!-- 1. Charger le SDK -->
  <script src="https://app.traaaction.com/analytics.js"></script>
  
  <!-- 2. Configurer le SDK -->
  <script>
    window.__TRAAACTION_CONFIG__ = {
      // ⚠️ REMPLACEZ par votre clé
      publishableKey: 'traaaction_pk_live_abc123xyz456...',
      
      // API host (ne pas modifier)
      apiHost: 'https://api.traaaction.com',
      
      // Modèle d'attribution
      attributionModel: 'last-click',
      
      // Paramètre URL pour tracking (via=XXX)
      queryParam: 'via',
      
      // Configuration des cookies
      cookieOptions: {
        domain: '.techcorp.com', // ⚠️ REMPLACEZ par votre domaine
        expiresInDays: 30 // Durée du cookie = 30 jours
      },
      
      // Domaine des liens courts
      domainsConfig: {
        refer: 'traaaction.com'
      }
    };
  </script>
  
  <!-- Reste de votre <head> -->
</head>
<body>
  <!-- Votre contenu -->
</body>
</html>
```

### 2.2 Vérifier Installation

**Ouvrir votre site** : `https://techcorp.com`

**Ouvrir DevTools** : F12 → Console

**Vous devriez voir** :
```
[Traaaction] Analytics initialized
```

**Si vous ne voyez pas ce message** :
- Vérifier que le script se charge (onglet Network)
- Vérifier la console pour erreurs
- Vérifier que publishableKey est correct

---

## ÉTAPE 3 : Tracker les Leads (3 min)

### 3.1 Quand un utilisateur s'inscrit

**Fichier** : Page de confirmation d'inscription

```html
<script>
  // Fonction appelée après inscription réussie
  async function handleSignupSuccess(userData) {
    // Track le lead
    await window.traaaction.trackLead({
      // Nom de l'événement (libre)
      eventName: 'Sign Up',
      
      // ⚠️ ID unique de l'utilisateur dans VOTRE système
      customerExternalId: userData.id,
      
      // Email de l'utilisateur
      customerEmail: userData.email,
      
      // Nom (optionnel)
      customerName: userData.name,
      
      // Avatar (optionnel)
      customerAvatar: userData.avatarUrl,
      
      // Métadonnées additionnelles (optionnel)
      metadata: {
        plan: 'free',
        source: 'organic',
        utm_campaign: 'summer2025'
      }
    });
    
    console.log('✅ Lead tracked for:', userData.email);
  }
</script>
```

### 3.2 Exemples d'intégration

#### A. Avec formulaire HTML classique

```html
<form id="signup-form" onsubmit="return handleSignup(event)">
  <input type="email" name="email" required>
  <input type="password" name="password" required>
  <button type="submit">S'inscrire</button>
</form>

<script>
  async function handleSignup(event) {
    event.preventDefault();
    
    // Votre logique d'inscription
    const formData = new FormData(event.target);
    const response = await fetch('/api/signup', {
      method: 'POST',
      body: formData
    });
    
    if (response.ok) {
      const user = await response.json();
      
      // ✅ TRACKER LE LEAD
      await window.traaaction.trackLead({
        eventName: 'Sign Up',
        customerExternalId: user.id,
        customerEmail: user.email
      });
      
      // Redirect vers dashboard
      window.location.href = '/dashboard';
    }
  }
</script>
```

#### B. Avec React/Next.js

```tsx
'use client';

import { useState } from 'react';

export default function SignupForm() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  
  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    // Votre logique d'inscription
    const response = await fetch('/api/signup', {
      method: 'POST',
      body: JSON.stringify({ email, password })
    });
    
    if (response.ok) {
      const user = await response.json();
      
      // ✅ TRACKER LE LEAD
      // @ts-ignore
      await window.traaaction?.trackLead({
        eventName: 'Sign Up',
        customerExternalId: user.id,
        customerEmail: user.email,
        customerName: user.name
      });
      
      router.push('/dashboard');
    }
  };
  
  return (
    <form onSubmit={handleSubmit}>
      {/* Vos inputs */}
    </form>
  );
}
```

---

## ÉTAPE 4 : Tracker les Ventes (2 min)

### 4.1 Quand un utilisateur achète

**Fichier** : Page de confirmation paiement

```html
<script>
  // Fonction appelée après paiement réussi
  async function handlePaymentSuccess(orderData) {
    // Track la vente
    await window.traaaction.trackSale({
      // Nom de l'événement
      eventName: 'Purchase',
      
      // ⚠️ MÊME ID que pour le lead
      customerExternalId: orderData.userId,
      
      // Email
      customerEmail: orderData.email,
      
      // ⚠️ Montant en nombre décimal
      amount: orderData.amount, // Ex: 99.99
      
      // ⚠️ Code devise ISO
      currency: orderData.currency, // Ex: 'EUR', 'USD'
      
      // ID de facture (optionnel mais recommandé)
      invoiceId: orderData.invoiceId,
      
      // Processeur de paiement (optionnel)
      paymentProcessor: 'stripe',
      
      // Métadonnées (optionnel)
      metadata: {
        plan: 'pro',
        billingCycle: 'monthly'
      }
    });
    
    console.log('✅ Sale tracked:', orderData.amount, orderData.currency);
  }
</script>
```

### 4.2 Exemple avec Stripe

```html
<script>
  // Après succès Stripe Checkout
  stripe.redirectToCheckout({ sessionId: 'cs_xxx' })
    .then(async (result) => {
      if (!result.error) {
        // Récupérer les infos de commande
        const order = await fetch('/api/orders/latest').then(r => r.json());
        
        // ✅ TRACKER LA VENTE
        await window.traaaction.trackSale({
          eventName: 'Purchase',
          customerExternalId: order.userId,
          customerEmail: order.email,
          amount: order.total,
          currency: order.currency,
          invoiceId: order.invoiceId,
          paymentProcessor: 'stripe'
        });
      }
    });
</script>
```

---

## ÉTAPE 5 : Créer un Programme (Dashboard)

### 5.1 Créer le Programme

**Navigation** : `https://app.traaaction.com/programs/new`

**Remplir le formulaire** :

| Champ | Valeur | Description |
|-------|--------|-------------|
| Nom | TechCorp Ambassador | Nom public du programme |
| Slug | techcorp-ambassadors | URL-friendly |
| Description | Gagne de l'argent... | Pitch pour étudiants |
| **Commission Lead** | 5.00 EUR | Par inscription |
| **Commission Sale** | 10% | Pourcentage vente |
| Cookie Duration | 30 jours | Fenêtre d'attribution |
| Payout Minimum | 50.00 EUR | Paiement minimum |

### 5.2 Inviter des Étudiants

**Option A** : Email individuel
```
Settings > Invitations > Ajouter email
```

**Option B** : Lien public
```
https://app.traaaction.com/programs/techcorp-ambassadors/join
```

**Option C** : Import CSV
```csv
email,firstName,lastName
marie@edu.fr,Marie,Dupont
jean@edu.fr,Jean,Martin
```

---

## ÉTAPE 6 : Tester le Parcours Complet

### 6.1 Test End-to-End

**Scénario** :

1. ✅ **Étudiant partage son lien**
   ```
   https://traaaction.com/r/MARIE123
   ```

2. ✅ **Vous cliquez sur le lien**
   - Redirigé vers: `https://techcorp.com?via=MARIE123`
   - Cookie `traaaction_ref` créé (30 jours)

3. ✅ **Vous vous inscrivez**
   - Événement `trackLead()` appelé
   - Console : `[Traaaction] Tracking lead: {...}`

4. ✅ **Vérifier Attribution**
   - Dashboard Startup : Analytics > Recent Leads
   - Devrait afficher : Lead de Marie (+5€)

5. ✅ **Vous achetez**
   - Événement `trackSale()` appelé
   - Dashboard : Sale de Marie (+10% de 99.99€ = 10€)

### 6.2 Console de Debug

**Ouvrir DevTools (F12) > Console**

**Commandes utiles** :

```javascript
// Vérifier que le tracker existe
console.log(window.traaaction);
// → TraaactionTracker { config: {...}, ... }

// Vérifier config
console.log(window.traaaction.config);
// → { apiHost: "https://api.traaaction.com", publishableKey: "...", ... }

// Vérifier cookies
document.cookie.split(';').forEach(c => console.log(c.trim()));
// → traaaction_ref=MARIE123
// → dub_id=click_abc123

// Voir le click ID
console.log(window.traaaction.getClickId());
// → "click_abc123" ou null

// Voir le referral code
console.log(window.traaaction.getReferralCode());
// → "MARIE123" ou null

// Tester manuellement un lead
await window.traaaction.trackLead({
  eventName: 'Test Lead',
  customerExternalId: 'test_' + Date.now(),
  customerEmail: 'test@example.com'
});
// → [Traaaction] Tracking lead: {...}
// → [Traaaction] Event tracked successfully: {...}
```

---

## ÉTAPE 7 : Monitoring & Analytics

### 7.1 Dashboard Startup

**URL** : `https://app.traaaction.com/analytics`

**Métriques disponibles** :
- Total clicks
- Conversion rate (clicks → leads)
- Conversion rate (leads → sales)
- Revenue total
- Commissions pending/paid
- Top étudiants performants

### 7.2 Dashboard Étudiant

**URL** : `https://partners.traaaction.com` (donner ce lien aux étudiants)

**Vue étudiant** :
- Lien personnel : `traaaction.com/r/XXX`
- Clics en temps réel
- Leads générés
- Commissions earned
- Prochain payout

---

## Troubleshooting

### Problème : Script ne se charge pas

**Symptôme** : `window.traaaction is undefined`

**Solutions** :
1. Vérifier URL : `https://app.traaaction.com/analytics.js`
2. Vérifier Network tab (F12) : script chargé ?
3. Vérifier console : erreurs CORS ?
4. Vérifier config : `window.__TRAAACTION_CONFIG__` défini ?

### Problème : Erreur 403 Forbidden

**Symptôme** : `Request origin not in allowed hostnames`

**Solution** :
1. Dashboard > Settings > Analytics
2. Ajouter votre domaine dans "Allowed Hostnames"
3. Sauvegarder
4. Retester

### Problème : Erreur 401 Unauthorized

**Symptôme** : `Invalid publishable key`

**Solutions** :
1. Vérifier publishableKey dans config
2. Copier-coller depuis Dashboard > API Keys
3. Format : `traaaction_pk_live_...` ou `dub_pk_...`

### Problème : Events pas trackés

**Symptôme** : Aucun lead/sale dans dashboard

**Diagnostic** :
1. Ouvrir console (F12)
2. Chercher `[Traaaction]` logs
3. Si erreur "Failed to fetch" :
   - Vérifier publishableKey
   - Vérifier allowed hostnames
   - Vérifier CORS
4. Si pas de logs du tout :
   - Vérifier que `trackLead()`/`trackSale()` est bien appelé
   - Vérifier async/await

### Problème : Attribution ne fonctionne pas

**Symptôme** : Leads trackés mais pas attribués à l'étudiant

**Checklist** :
1. ✅ User a cliqué sur lien étudiant (`traaaction.com/r/XXX`) ?
2. ✅ Cookie `traaaction_ref` créé ? (vérifier dans Application tab)
3. ✅ SDK configuré avec même domaine que cookie ?
   ```javascript
   cookieOptions: {
     domain: '.techcorp.com' // ⚠️ Doit correspondre !
   }
   ```
4. ✅ trackLead() appelé avec le bon `customerExternalId` ?

---

## Checklist Finale

### Configuration

- [ ] Domaines autorisés ajoutés (Settings > Analytics)
- [ ] Publishable Key générée (Settings > API Keys)
- [ ] SDK installé dans `<head>`
- [ ] Config `window.__TRAAACTION_CONFIG__` complétée
- [ ] Console affiche `[Traaaction] Analytics initialized`

### Tracking

- [ ] `trackLead()` implémenté sur page inscription
- [ ] `trackSale()` implémenté sur page paiement
- [ ] Test manuel dans console fonctionne
- [ ] Events visibles dans dashboard

### Programme

- [ ] Programme créé (Settings > Programs)
- [ ] Commissions configurées (lead + sale)
- [ ] Premier étudiant invité
- [ ] Lien étudiant testé

### Tests

- [ ] Clic sur lien étudiant → Cookie créé
- [ ] Inscription → Lead tracké et attribué
- [ ] Achat → Sale trackée et attribuée
- [ ] Dashboard startup affiche analytics
- [ ] Dashboard étudiant affiche earnings

---

## Variables d'Environnement (Production)

**Fichier** : `.env` ou Vercel/Netlify variables

```bash
# API
NEXT_PUBLIC_API_HOST=https://api.traaaction.com
NEXT_PUBLIC_APP_DOMAIN=traaaction.com

# Database
DATABASE_URL=mysql://user:pass@host:3306/db

# Tinybird
TINYBIRD_API_KEY=p.xxx
TINYBIRD_WORKSPACE=traaaction

# Redis
UPSTASH_REDIS_REST_URL=https://xxx.upstash.io
UPSTASH_REDIS_REST_TOKEN=xxx

# Stripe
STRIPE_SECRET_KEY=sk_live_xxx
STRIPE_WEBHOOK_SECRET=whsec_xxx

# Email
RESEND_API_KEY=re_xxx
```

---

## Support

**Questions** : support@traaaction.com  
**Documentation** : https://docs.traaaction.com  
**Dashboard** : https://app.traaaction.com

---

**🎉 Félicitations ! Votre tracking Traaaction est opérationnel !**
