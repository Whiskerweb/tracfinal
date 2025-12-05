# ✅ Checklist de Configuration Traaaction

Suivez cette checklist pour configurer Traaaction de A à Z.

---

## 🎯 Vue d'Ensemble

- **Étapes totales** : 15
- **Temps estimé** : 4-6 heures (réparties sur 2-3 jours)
- **Coût initial** : 0€ (tout gratuit pour démarrer)

---

## Phase 1 : Préparation (30 min)

### ☐ 1.1 Décisions Stratégiques

Répondez à ces questions avant de commencer :

- [ ] **Database provider choisi** :
  - [ ] PlanetScale (recommandé par Dub)
  - [ ] Railway (plus simple)
  - [ ] MySQL local (dev seulement)
  - [ ] Autre : _______________

- [ ] **Région Tinybird** :
  - [ ] EU (Europe) → `https://api.eu.tinybird.co`
  - [ ] US (États-Unis) → `https://api.tinybird.co`

- [ ] **Storage provider** :
  - [ ] Cloudflare R2 (gratuit, recommandé)
  - [ ] AWS S3
  - [ ] Pas pour l'instant

- [ ] **OAuth providers** :
  - [ ] Google OAuth (recommandé)
  - [ ] GitHub OAuth (recommandé)
  - [ ] Aucun pour l'instant

- [ ] **Domaines** :
  - [ ] `traaaction.com` acheté ? Oui / Non
  - [ ] Registrar : _______________
  - [ ] Dashboard étudiants : `partners.traaaction.com` ou `students.traaaction.com` ?

### ☐ 1.2 Assets Visuels

- [ ] **Logo Traaaction** : Prêt / À créer
- [ ] **Couleurs de marque** : Définies / À définir
- [ ] **Favicon** : Prêt / À créer
- [ ] **Open Graph image** : Prête / À créer

---

## Phase 2 : Configuration Services (2-3h)

### ☐ 2.1 Base de Données MySQL

**Guide** : [Tutoriel PlanetScale](AUDIT_TRAAACTION.md#tutoriel-1--configurer-planetscale-recommandé)

- [ ] Compte créé sur PlanetScale/Railway
- [ ] Base de données `traaaction-db` créée
- [ ] URL de connexion obtenue
- [ ] Ajouté dans `.env.local` :
  ```bash
  DATABASE_URL="mysql://..."
  ```

**✅ Validation :**
```bash
# Tester la connexion
pnpm prisma:push
# Attendu : "Your database is now in sync with your Prisma schema."
```

### ☐ 2.2 Tinybird Analytics

**Guide** : [Tutoriel Tinybird](AUDIT_TRAAACTION.md#tutoriel-2--configurer-tinybird-analytics)

- [ ] Compte créé sur Tinybird
- [ ] Workspace `traaaction-analytics` créé
- [ ] Région choisie : EU / US
- [ ] Tinybird CLI installé : `pip install tinybird-cli`
- [ ] Authentifié : `tb auth`
- [ ] Datasources déployées :
  ```bash
  cd packages/tinybird
  tb push datasources/*.datasource
  ```
- [ ] Pipes déployées :
  ```bash
  tb push pipes/*.pipe
  ```
- [ ] Token API généré
- [ ] Ajouté dans `.env.local` :
  ```bash
  TINYBIRD_API_KEY=p.eyJ...
  TINYBIRD_API_URL=https://api.tinybird.co  # ou .eu.
  ```

**✅ Validation :**
```bash
# Tester l'ingestion
curl -X POST "${TINYBIRD_API_URL}/v0/events?name=dub_click_events" \
  -H "Authorization: Bearer ${TINYBIRD_API_KEY}" \
  -d '{"timestamp":"2024-12-03T10:00:00Z","click_id":"test123"}'
```

### ☐ 2.3 Upstash Redis

**Guide** : [Tutoriel Upstash](AUDIT_TRAAACTION.md#tutoriel-3--configurer-upstash-redis--qstash)

- [ ] Compte créé sur Upstash
- [ ] Database Redis `traaaction-redis` créée
- [ ] Région primaire choisie : _______________
- [ ] REST URL obtenue
- [ ] REST Token obtenu
- [ ] Ajouté dans `.env.local` :
  ```bash
  UPSTASH_REDIS_REST_URL=https://...
  UPSTASH_REDIS_REST_TOKEN=...
  ```

**✅ Validation :**
```bash
curl https://your-redis.upstash.io/set/test/hello \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### ☐ 2.4 Upstash QStash

- [ ] QStash activé dans Upstash
- [ ] Token obtenu
- [ ] Signing keys obtenus
- [ ] Ajouté dans `.env.local` :
  ```bash
  QSTASH_TOKEN=eyJ...
  QSTASH_CURRENT_SIGNING_KEY=sig_...
  QSTASH_NEXT_SIGNING_KEY=sig_...
  ```

### ☐ 2.5 Resend (Emails)

**Guide** : [Tutoriel Resend](AUDIT_TRAAACTION.md#tutoriel-4--configurer-resend-emails)

- [ ] Compte créé sur Resend
- [ ] Domaine ajouté : _______________
- [ ] Records DNS configurés (SPF, DKIM)
- [ ] Domaine vérifié ✅
- [ ] API Key générée
- [ ] Ajouté dans `.env.local` :
  ```bash
  RESEND_API_KEY=re_...
  ```

**✅ Validation :**
```bash
curl -X POST https://api.resend.com/emails \
  -H "Authorization: Bearer YOUR_KEY" \
  -d '{"from":"noreply@traaaction.com","to":"votre-email@test.com",...}'
```

### ☐ 2.6 NextAuth Secret

- [ ] Secret généré : https://generate-secret.vercel.app/32
- [ ] Ajouté dans `.env.local` :
  ```bash
  NEXTAUTH_SECRET=abc123...
  ```

---

## Phase 3 : Configuration Optionnelle (1-2h)

### ☐ 3.1 Google OAuth (Recommandé)

**Guide** : [Tutoriel Google OAuth](AUDIT_TRAAACTION.md#tutoriel-5--configurer-google-oauth)

- [ ] Projet Google Cloud créé
- [ ] OAuth consent screen configuré
- [ ] Client ID et Secret obtenus
- [ ] Redirect URIs configurés
- [ ] Ajouté dans `.env.local` :
  ```bash
  GOOGLE_CLIENT_ID=...
  GOOGLE_CLIENT_SECRET=...
  ```

### ☐ 3.2 GitHub OAuth (Recommandé)

**Guide** : [Tutoriel GitHub OAuth](AUDIT_TRAAACTION.md#tutoriel-6--configurer-github-oauth)

- [ ] OAuth App créée sur GitHub
- [ ] Client ID et Secret obtenus
- [ ] Callback URLs configurés
- [ ] Ajouté dans `.env.local` :
  ```bash
  GITHUB_CLIENT_ID=...
  GITHUB_CLIENT_SECRET=...
  ```

### ☐ 3.3 Cloudflare R2 Storage (Recommandé)

**Guide** : [Tutoriel R2](AUDIT_TRAAACTION.md#tutoriel-7--configurer-cloudflare-r2-storage)

- [ ] Compte Cloudflare créé
- [ ] R2 activé
- [ ] Buckets créés :
  - [ ] `traaaction-public`
  - [ ] `traaaction-private`
- [ ] Access keys générés
- [ ] Custom domain configuré (optionnel) : `cdn.traaaction.com`
- [ ] Ajouté dans `.env.local` :
  ```bash
  STORAGE_ACCESS_KEY_ID=...
  STORAGE_SECRET_ACCESS_KEY=...
  STORAGE_ENDPOINT=https://...
  STORAGE_BASE_URL=https://cdn.traaaction.com
  STORAGE_PUBLIC_BUCKET=traaaction-public
  STORAGE_PRIVATE_BUCKET=traaaction-private
  ```

---

## Phase 4 : Premier Démarrage (30 min)

### ☐ 4.1 Configuration Finale

- [ ] Fichier `.env.local` créé dans `apps/web/`
- [ ] Toutes les variables obligatoires remplies
- [ ] Vérification visuelle du fichier

### ☐ 4.2 Installation

```bash
cd /Users/lucasroncey/Desktop/traactiontrack/Base
pnpm install
```

- [ ] Installation réussie sans erreurs

### ☐ 4.3 Création des Tables

```bash
cd apps/web
pnpm prisma:generate
pnpm prisma:push
```

- [ ] Tables créées avec succès
- [ ] Message : "Your database is now in sync..."

### ☐ 4.4 Premier Démarrage

```bash
pnpm dev
```

- [ ] Serveur démarré sur port 8888
- [ ] Aucune erreur dans la console
- [ ] Accès à http://localhost:8888 ou http://app.localhost:8888

### ☐ 4.5 Vérifications de Base

- [ ] Page d'accueil charge correctement
- [ ] Page de login accessible
- [ ] Page de register accessible
- [ ] Pas d'erreurs dans la console du navigateur

---

## Phase 5 : Tests Fonctionnels (1-2h)

### ☐ 5.1 Création Workspace

- [ ] Créer un compte utilisateur
- [ ] Créer un workspace "Test Startup Inc."
- [ ] Workspace créé avec succès

### ☐ 5.2 Configuration Domaine

- [ ] Ajouter un domaine de test (ex: `test.traaaction.com` ou utiliser le domaine par défaut)
- [ ] Vérifier que le domaine apparaît dans la liste

### ☐ 5.3 Création Student Program

- [ ] Créer un "Student Program" dans le workspace
- [ ] Configurer les rewards
- [ ] Publier le program

### ☐ 5.4 Inscription Étudiant

- [ ] Se déconnecter du compte startup
- [ ] Accéder à `partners.localhost:8888` ou `partners.traaaction.com`
- [ ] Créer un compte étudiant
- [ ] S'inscrire au student program
- [ ] Vérifier l'inscription

### ☐ 5.5 Création de Shortlink

- [ ] En tant qu'étudiant, créer un shortlink
- [ ] Vérifier que le lien est créé
- [ ] Format : `traaaction.com/abc123` ou domaine configuré

### ☐ 5.6 Test de Redirection

- [ ] Cliquer sur le shortlink (ou curl)
- [ ] Vérifier la redirection vers l'URL cible
- [ ] Pas d'erreurs

### ☐ 5.7 Test de Tracking

- [ ] Vérifier que le clic est enregistré dans Tinybird
- [ ] Vérifier que le compteur s'incrémente dans la DB
- [ ] Vérifier les analytics dans le dashboard

### ☐ 5.8 Test Lead Tracking

- [ ] Créer un événement lead (via API ou SDK)
- [ ] Vérifier dans Tinybird
- [ ] Vérifier dans le dashboard analytics

### ☐ 5.9 Test Sale Tracking

- [ ] Créer un événement sale (via API ou SDK)
- [ ] Vérifier dans Tinybird
- [ ] Vérifier les commissions calculées

---

## Phase 6 : Branding Complet (2-3h)

### ☐ 6.1 Assets Visuels

- [ ] Logo Traaaction uploadé dans `apps/web/public/logo.png`
- [ ] Wordmark uploadé dans `apps/web/public/wordmark.png`
- [ ] Favicon remplacé dans `apps/web/public/favicon.ico`
- [ ] Open Graph image créée

### ☐ 6.2 Couleurs de Marque

- [ ] Couleurs définies :
  - Primaire : `#______`
  - Accent : `#______`
  - Succès : `#______`
  - Erreur : `#______`

- [ ] Couleurs intégrées dans `apps/web/tailwind.config.ts`

### ☐ 6.3 Rebranding UI Workspace

- [ ] Adapter les pages dans `app/app.dub.co/`
- [ ] Modifier les textes "Partner Program" → "Student Program"
- [ ] Adapter les modals et composants
- [ ] Vérifier la cohérence globale

### ☐ 6.4 Emails Templates

- [ ] Vérifier les templates dans `packages/email/`
- [ ] Adapter les textes si nécessaire
- [ ] Tester l'envoi d'emails

---

## Phase 7 : Configuration Domaines (1h)

### ☐ 7.1 DNS Configuration

**Guide** : [Tutoriel DNS](AUDIT_TRAAACTION.md#tutoriel-8--configurer-les-domaines-et-dns)

Records DNS à ajouter :

- [ ] `app.traaaction.com` → CNAME vers Vercel
- [ ] `api.traaaction.com` → CNAME vers Vercel
- [ ] `partners.traaaction.com` (ou `students.`) → CNAME vers Vercel
- [ ] `traaaction.com` (racine) → A record vers Vercel IP
- [ ] `cdn.traaaction.com` (si R2) → CNAME vers R2

### ☐ 7.2 Vercel Configuration

- [ ] Projet Vercel créé
- [ ] Repo GitHub connecté
- [ ] Domaines ajoutés dans Vercel
- [ ] Variables d'environnement prod configurées
- [ ] Build settings vérifiés

---

## Phase 8 : Déploiement Production (1h)

### ☐ 8.1 Préparation

- [ ] Variables d'environnement prod vérifiées
- [ ] Secrets régénérés (ne pas réutiliser ceux de dev)
- [ ] Base de données prod créée (séparée de dev)

### ☐ 8.2 Déploiement

- [ ] Push vers la branche main
- [ ] Vercel build réussi
- [ ] Déploiement réussi
- [ ] URL de production accessible

### ☐ 8.3 Tests Production

- [ ] Création d'un workspace test
- [ ] Création d'un lien test
- [ ] Test de redirection
- [ ] Test de tracking
- [ ] Vérification analytics

---

## Phase 9 : Optimisations (Optionnel)

### ☐ 9.1 Monitoring

- [ ] Configurer Axiom (logs) ou Sentry (erreurs)
- [ ] Configurer des alertes
- [ ] Dashboard de monitoring

### ☐ 9.2 Performance

- [ ] Vérifier les temps de chargement
- [ ] Optimiser les images
- [ ] Configurer le CDN correctement

### ☐ 9.3 SEO

- [ ] Vérifier les meta tags
- [ ] Configurer sitemap
- [ ] Configurer robots.txt

---

## 📋 Checklist Rapide (Minimum Viable)

Pour avoir une app fonctionnelle rapidement, **minimum absolu** :

- [ ] ✅ PlanetScale configuré
- [ ] ✅ Tinybird configuré (datasources + pipes déployés)
- [ ] ✅ Upstash Redis configuré
- [ ] ✅ Upstash QStash configuré
- [ ] ✅ Resend configuré OU SMTP local (MailHog)
- [ ] ✅ NEXTAUTH_SECRET généré
- [ ] ✅ `.env.local` créé avec toutes les variables
- [ ] ✅ `pnpm install` exécuté
- [ ] ✅ `pnpm prisma:push` exécuté
- [ ] ✅ `pnpm dev` démarre sans erreurs

**Si tout est coché : vous avez une app Traaaction fonctionnelle ! 🎉**

---

## 🆘 Troubleshooting

### Erreur : "PrismaClientInitializationError"
**Solution :** Vérifiez `DATABASE_URL` dans `.env.local`

### Erreur : "Tinybird API error"
**Solution :** Vérifiez `TINYBIRD_API_KEY` et `TINYBIRD_API_URL`

### Erreur : "Redis connection failed"
**Solution :** Vérifiez `UPSTASH_REDIS_REST_URL` et `UPSTASH_REDIS_REST_TOKEN`

### Erreur : "NEXTAUTH_SECRET missing"
**Solution :** Générez un secret sur https://generate-secret.vercel.app/32

### L'app démarre mais pas d'analytics
**Solution :** Vérifiez que les datasources/pipes Tinybird sont déployés

---

## 📞 Support

**En cas de blocage :**
1. Consultez `docs/AUDIT_TRAAACTION.md` pour les tutoriels détaillés
2. Vérifiez `docs/traaaction-env.md` pour les variables
3. Relisez les erreurs dans la console

---

**Dernière mise à jour** : Décembre 2024




