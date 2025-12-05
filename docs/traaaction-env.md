# Configuration d'Environnement Traaaction

Ce document explique toutes les variables d'environnement nécessaires pour faire fonctionner Traaaction de manière indépendante.

---

## 📋 Vue d'ensemble

Traaaction nécessite plusieurs services externes pour fonctionner :
- **Base de données** : MySQL (PlanetScale, Railway, ou MySQL local)
- **Analytics** : Tinybird
- **Cache & Jobs** : Upstash Redis et QStash
- **Emails** : Resend ou SMTP
- **Storage** : S3-compatible (AWS S3, Cloudflare R2, etc.)
- **Auth** : NextAuth avec OAuth providers optionnels

---

## 🎯 Variables par Bloc

### 1. **Core App** - URLs et nom de l'application

| Variable | Requis | Description | Exemple |
|----------|--------|-------------|---------|
| `NEXT_PUBLIC_APP_NAME` | ✅ Oui | Nom de l'application affiché | `Traaaction` |
| `NEXT_PUBLIC_APP_DOMAIN` | ✅ Oui | Domaine principal (sans https://) | `traaaction.com` |
| `NEXT_PUBLIC_APP_SHORT_DOMAIN` | ✅ Oui | Domaine pour les shortlinks | `traaaction.com` |
| `NEXT_PUBLIC_PARTNERS_APP_DOMAIN` | ⚠️ Recommandé | Subdomain pour dashboard étudiants | `partners.traaaction.com` |
| `NEXT_PUBLIC_APP_ASSETS_BASE_URL` | ❌ Optionnel | CDN pour assets Traaaction | `https://cdn.traaaction.com` |
| `NEXTAUTH_URL` | ⚠️ Dev local | URL NextAuth (uniquement pour localhost) | `http://localhost:8888` |

**📝 Notes :**
- `NEXT_PUBLIC_APP_DOMAIN` est utilisé pour construire automatiquement :
  - `app.traaaction.com` → Dashboard principal startups
  - `api.traaaction.com` → API
  - `admin.traaaction.com` → Admin (si configuré)
- `NEXT_PUBLIC_PARTNERS_APP_DOMAIN` → Dashboard étudiants (par défaut : `partners.{NEXT_PUBLIC_APP_DOMAIN}`)
- `NEXT_PUBLIC_APP_ASSETS_BASE_URL` → CDN optionnel pour logos/assets Traaaction (fallback sur assets Dub si non défini)

---

## 🌐 Domaines Traaaction (App & Students)

Traaaction utilise plusieurs domaines pour séparer les espaces startup et étudiants :

### **Dashboard Startups**
- **Variable** : `NEXT_PUBLIC_APP_DOMAIN`
- **Exemples** :
  - Prod : `app.traaaction.com` (construit à partir de `NEXT_PUBLIC_APP_DOMAIN=traaaction.com`)
  - Dev : `localhost:8888`

### **Dashboard Étudiants**
- **Variable** : `NEXT_PUBLIC_PARTNERS_APP_DOMAIN`
- **Exemples** :
  - Prod : `partners.traaaction.com`
  - Dev : `localhost:8888` (le middleware route automatiquement)

### **Liens Courts**
- **Variable** : `NEXT_PUBLIC_APP_SHORT_DOMAIN`
- **Exemple** : `traaaction.com` ou `tra.co`
- Utilisé pour générer les shortlinks : `traaaction.com/abc123`

### **CDN Assets (optionnel)**
- **Variable** : `NEXT_PUBLIC_APP_ASSETS_BASE_URL`
- **Exemple** : `cdn.traaaction.com` ou `assets.traaaction.com`
- Si non défini, les assets Dub sont utilisés en fallback

---

## 🎨 Assets & Logos Traaaction

Vous pouvez remplacer tous les logos et assets Dub par vos propres assets Traaaction via des variables d'environnement. **Si elles ne sont pas définies, les assets Dub sont utilisés en fallback** (images ne casseront pas).

| Variable | Description | Exemple |
|----------|-------------|---------|
| `NEXT_PUBLIC_APP_LOGO_URL` | Logo principal (carré) | `https://cdn.traaaction.com/logo.png` |
| `NEXT_PUBLIC_APP_LOGO_SQUARE_URL` | Logo carré 32x32/64x64 | `https://cdn.traaaction.com/logo-square.png` |
| `NEXT_PUBLIC_APP_QR_LOGO_URL` | Logo pour QR codes | `https://cdn.traaaction.com/logo.png` |
| `NEXT_PUBLIC_APP_WORDMARK_URL` | Wordmark (logo + texte) | `https://cdn.traaaction.com/wordmark.png` |
| `NEXT_PUBLIC_APP_THUMBNAIL_URL` | Thumbnail OG (previews) | `https://cdn.traaaction.com/thumbnail.jpg` |
| `NEXT_PUBLIC_APP_TRUSTED_BADGE_URL` | Badge "trusted student" | `https://cdn.traaaction.com/icons/trusted-badge.svg` |

**📝 Notes :**
- Hébergez vos assets sur un CDN (Cloudflare, AWS S3, etc.)
- Formats recommandés :
  - Logo principal : PNG transparent, 512x512px
  - Logo carré : PNG transparent, 64x64px
  - Wordmark : PNG transparent, ~200x64px
  - Thumbnail : JPG/PNG, 1200x630px (format OG)
  - Badge : SVG vectoriel
- **Fallback automatique** : Si ces variables ne sont pas définies, les assets Dub continuent de fonctionner

---

### 2. **Auth** - Authentification

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `NEXTAUTH_SECRET` | ✅ Oui | Secret pour signer les tokens JWT | NextAuth |
| `GOOGLE_CLIENT_ID` | ❌ Optionnel | OAuth Google | Google Cloud Console |
| `GOOGLE_CLIENT_SECRET` | ❌ Optionnel | Secret OAuth Google | Google Cloud Console |
| `GITHUB_CLIENT_ID` | ❌ Optionnel | OAuth GitHub | GitHub Developer Settings |
| `GITHUB_CLIENT_SECRET` | ❌ Optionnel | Secret OAuth GitHub | GitHub Developer Settings |

**📝 Notes :**
- `NEXTAUTH_SECRET` : **OBLIGATOIRE** - Générez un secret aléatoire de 32 caractères
- Les OAuth providers sont optionnels mais recommandés pour une meilleure UX

**🔗 Guides de configuration :**
- NextAuth Secret : https://generate-secret.vercel.app/32
- Google OAuth : https://next-auth.js.org/providers/google
- GitHub OAuth : https://next-auth.js.org/providers/github

---

### 3. **Base de Données** - MySQL

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `DATABASE_URL` | ✅ Oui | URL de connexion MySQL | PlanetScale/Railway/MySQL |
| `PLANETSCALE_DATABASE_URL` | ⚠️ Si PlanetScale | URL HTTP PlanetScale (alternative) | PlanetScale |

**📝 Notes :**
- Format : `mysql://user:password@host:port/database`
- **PlanetScale** (recommandé) : https://planetscale.com/docs/tutorials/connect-nodejs-app
- **Railway** : https://railway.app (alternative facile)
- **MySQL local** : Pour le développement, vous pouvez utiliser MySQL local

**🚀 Pour démarrer rapidement :**
1. Créez une base de données sur PlanetScale ou Railway
2. Copiez l'URL de connexion dans `DATABASE_URL`
3. Exécutez `pnpm prisma:push` pour créer les tables

---

### 4. **Analytics** - Tinybird

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `TINYBIRD_API_KEY` | ✅ Oui | Clé API Tinybird | Tinybird |
| `TINYBIRD_API_URL` | ✅ Oui | URL de l'API Tinybird | Tinybird |

**📝 Notes :**
- **OBLIGATOIRE** pour que les analytics fonctionnent (tracking des clics, leads, ventes)
- Obtenez votre token : https://www.tinybird.co/docs/concepts/auth-tokens.html
- URL selon la région :
  - EU : `https://api.eu.tinybird.co`
  - US : `https://api.tinybird.co`

**🚀 Pour démarrer rapidement :**
1. Créez un compte sur https://tinybird.co
2. Créez un nouveau projet
3. Générez un token API avec les permissions `write` et `read`
4. Déployez les datasources et pipes depuis `packages/tinybird/`

---

### 5. **Cache & Jobs** - Upstash

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `UPSTASH_REDIS_REST_URL` | ✅ Oui | URL REST Redis | Upstash |
| `UPSTASH_REDIS_REST_TOKEN` | ✅ Oui | Token REST Redis | Upstash |
| `QSTASH_TOKEN` | ✅ Oui | Token QStash | Upstash |
| `QSTASH_CURRENT_SIGNING_KEY` | ✅ Oui | Clé de signature QStash actuelle | Upstash |
| `QSTASH_NEXT_SIGNING_KEY` | ✅ Oui | Clé de signature QStash suivante | Upstash |

**📝 Notes :**
- **OBLIGATOIRE** pour le cache et les tâches en arrière-plan
- Redis : Cache des liens, déduplication, sessions
- QStash : Queues pour webhooks, emails, imports, etc.

**🚀 Pour démarrer rapidement :**
1. Créez un compte sur https://upstash.com
2. Créez une instance Redis (gratuite jusqu'à 10K requêtes/jour)
3. Créez un projet QStash
4. Copiez les credentials dans votre `.env`

---

### 6. **Storage** - Stockage d'images

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `STORAGE_ACCESS_KEY_ID` | ⚠️ Recommandé | Clé d'accès storage | S3/R2 |
| `STORAGE_SECRET_ACCESS_KEY` | ⚠️ Recommandé | Secret d'accès storage | S3/R2 |
| `STORAGE_ENDPOINT` | ⚠️ Recommandé | Endpoint storage | S3/R2 |
| `STORAGE_BASE_URL` | ⚠️ Recommandé | URL CDN publique | Cloudflare CDN |
| `STORAGE_PUBLIC_BUCKET` | ⚠️ Recommandé | Bucket pour fichiers publics | - |
| `STORAGE_PRIVATE_BUCKET` | ⚠️ Recommandé | Bucket pour fichiers privés | - |

**📝 Notes :**
- **Recommandé pour la prod** - Pour stocker logos, avatars, images OG
- Compatible avec : AWS S3, Cloudflare R2, DigitalOcean Spaces
- **Optionnel en dev local** - L'app fonctionnera sans mais les images ne seront pas persistées

**🚀 Options recommandées :**
- **Cloudflare R2** : Gratuit jusqu'à 10GB, compatible S3
- **AWS S3** : Standard mais peut être coûteux
- **DigitalOcean Spaces** : $5/mois pour 250GB

---

### 7. **Emails** - Resend/SMTP

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `RESEND_API_KEY` | ⚠️ Prod | Clé API Resend | Resend |
| `SMTP_HOST` | ⚠️ Dev local | Serveur SMTP | MailHog/MailCatcher |
| `SMTP_PORT` | ⚠️ Dev local | Port SMTP | - |
| `SMTP_USER` | ⚠️ Dev local | Utilisateur SMTP | - |
| `SMTP_PASSWORD` | ⚠️ Dev local | Mot de passe SMTP | - |

**📝 Notes :**
- **Prod** : Utilisez Resend (100 emails/jour gratuit)
- **Dev local** : Utilisez MailHog ou MailCatcher pour capturer les emails

**🚀 Pour démarrer rapidement :**
- Dev : Installez MailHog (`brew install mailhog` sur Mac)
- Prod : Créez un compte sur https://resend.com et obtenez votre clé API

---

### 8. **Payments** - Stripe (Optionnel)

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY` | ❌ Optionnel | Clé publique Stripe | Stripe |
| `STRIPE_SECRET_KEY` | ❌ Optionnel | Clé secrète Stripe | Stripe |
| `STRIPE_WEBHOOK_SECRET` | ❌ Optionnel | Secret webhook Stripe | Stripe |

**📝 Notes :**
- **Optionnel** - Uniquement si vous voulez proposer des abonnements
- Si vous ne l'utilisez pas, vous pouvez retirer le dossier `lib/stripe` et les références

---

### 9. **Vercel Domains API** (Optionnel)

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `PROJECT_ID_VERCEL` | ❌ Optionnel | ID projet Vercel | Vercel |
| `TEAM_ID_VERCEL` | ❌ Optionnel | ID équipe Vercel | Vercel |
| `AUTH_BEARER_TOKEN` | ❌ Optionnel | Token d'authentification | Vercel |

**📝 Notes :**
- **Optionnel** - Permet d'ajouter/supprimer des domaines automatiquement
- Si vous ne l'utilisez pas, les utilisateurs devront configurer les domaines manuellement

---

### 10. **Edge Config** (Optionnel)

| Variable | Requis | Description | Service |
|----------|--------|-------------|---------|
| `EDGE_CONFIG` | ❌ Optionnel | Token Edge Config | Vercel |
| `EDGE_CONFIG_ID` | ❌ Optionnel | ID Edge Config | Vercel |

**📝 Notes :**
- **Optionnel** - Pour les fonctionnalités admin (ban users, rate limiting)
- Vous pouvez retirer les références si vous ne l'utilisez pas

---

## ✅ Checklist de Démarrage

### 🔴 **Indispensable pour démarrer en local**

Ces variables sont **absolument nécessaires** pour que l'application démarre :

- ✅ `NEXT_PUBLIC_APP_NAME`
- ✅ `NEXT_PUBLIC_APP_DOMAIN`
- ✅ `NEXT_PUBLIC_APP_SHORT_DOMAIN`
- ✅ `NEXTAUTH_SECRET`
- ✅ `DATABASE_URL`
- ✅ `TINYBIRD_API_KEY`
- ✅ `TINYBIRD_API_URL`
- ✅ `UPSTASH_REDIS_REST_URL`
- ✅ `UPSTASH_REDIS_REST_TOKEN`
- ✅ `QSTASH_TOKEN`
- ✅ `QSTASH_CURRENT_SIGNING_KEY`
- ✅ `QSTASH_NEXT_SIGNING_KEY`
- ⚠️ `RESEND_API_KEY` ou configuration SMTP (pour les emails de confirmation)

### 🟡 **Recommandé pour la production**

- 🟡 `STORAGE_*` (pour stocker les images)
- 🟡 `GOOGLE_CLIENT_ID` / `GITHUB_CLIENT_ID` (pour OAuth)
- 🟡 `PROJECT_ID_VERCEL` / `TEAM_ID_VERCEL` (pour les domaines automatiques)

### 🟢 **Optionnel / Nice-to-have**

- 🟢 `STRIPE_*` (si vous voulez des abonnements)
- 🟢 `EDGE_CONFIG_*` (pour les fonctionnalités admin avancées)
- 🟢 `UNSPLASH_ACCESS_KEY` (pour les images de preview)
- 🟢 Toutes les autres intégrations (Slack, PayPal, etc.)

---

## 🚀 Guide de Démarrage Rapide

### Étape 1 : Services de base

1. **Base de données** : Créez une base MySQL sur PlanetScale ou Railway
2. **Tinybird** : Créez un compte et un projet, générez un token API
3. **Upstash** : Créez Redis et QStash, copiez les credentials

### Étape 2 : Configuration locale

1. Copiez `.env.traaaction.template` vers `.env.local`
2. Remplissez les variables **indispensables** (voir checklist ci-dessus)
3. Pour le dev local, configurez MailHog pour les emails (ou laissez SMTP vide temporairement)

### Étape 3 : Initialisation

1. Exécutez `pnpm install`
2. Exécutez `pnpm prisma:push` pour créer les tables
3. Exécutez `pnpm dev` pour démarrer l'application

---

## 📚 Ressources

- **Template** : `apps/web/.env.traaaction.template`
- **PlanetScale** : https://planetscale.com
- **Tinybird** : https://tinybird.co
- **Upstash** : https://upstash.com
- **Resend** : https://resend.com
- **Cloudflare R2** : https://developers.cloudflare.com/r2/

---

## 🔒 Sécurité

⚠️ **IMPORTANT** :
- Ne commitez **JAMAIS** votre fichier `.env.local` dans Git
- Utilisez des secrets différents pour dev, staging et production
- Régénérez `NEXTAUTH_SECRET` pour chaque environnement
- Utilisez des comptes/services séparés pour chaque environnement

---

*Dernière mise à jour : $(date)*






