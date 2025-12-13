# Analyse de la Structure du Repo Dub

Cette analyse décrit la structure du monorepo Dub pour comprendre où se trouvent les différentes composantes clés avant de créer l'application "Traaaction".

---

## 📁 Vue d'ensemble de l'Architecture

Le repo Dub est un **monorepo Turborepo** organisé en deux parties principales :
- **`apps/web/`** : Application web principale (Next.js)
- **`packages/`** : Packages partagés réutilisables

---

## 1. 🖥️ L'Application Web (Dashboard)

### 📍 Localisation
- **Répertoire principal** : `apps/web/`
- **Stack** : Next.js 15, React 19, TypeScript

### 📂 Structure Clé

#### **Interface Utilisateur (Dashboard)**
- **`apps/web/app/(ee)/`** : Routes de l'application principale
  - **`apps/web/app/(ee)/admin.dub.co/`** : Dashboard admin (features Enterprise)
  - **`apps/web/app/(ee)/app.dub.co/`** : Dashboard principal pour les workspaces
  - **`apps/web/app/(ee)/partners.dub.co/`** : Interface "Dub Partners" pour les partenaires/affiliés
  - **`apps/web/app/[domain]/`** : Pages publiques par domaine

#### **Composants UI**
- **`apps/web/ui/`** : Composants React réutilisables
  - `ui/analytics/` : Composants pour les analytics
  - `ui/links/` : Composants pour la gestion des liens
  - `ui/partners/` : Composants pour les partenaires (similaire à ce que vous voudrez pour étudiants)
  - `ui/shared/` : Composants partagés
  - `ui/layout/` : Layouts et navigation

#### **Pages Principales**
- Dashboard : `apps/web/app/(ee)/app.dub.co/`
- Analytics : Intégré dans les pages de workspace
- Gestion de liens : `apps/web/ui/links/`
- Gestion de partenaires : `apps/web/ui/partners/` et `apps/web/app/(ee)/partners.dub.co/`

### 🔗 Dépendances Internes
- **`@traaaction/ui`** : Package UI partagé (packages/ui)
- **`@traaaction/utils`** : Utilitaires partagés (packages/utils)
- **`@traaaction/prisma`** : Client Prisma (packages/prisma)
- **`@traaaction/email`** : Templates email (packages/email)
- **`@traaaction/tailwind-config`** : Configuration Tailwind partagée

### 📋 Fichiers Clés
- `apps/web/package.json` : Dépendances principales
- `apps/web/next.config.js` : Configuration Next.js
- `apps/web/middleware.ts` : Middleware global (routage principal)
- `apps/web/tailwind.config.ts` : Configuration Tailwind

---

## 2. 🔌 L'API

### 📍 Localisation
- **Répertoire principal** : `apps/web/app/api/`
- **Architecture** : Next.js App Router API Routes

### 📂 Structure Clé

#### **Endpoints Principaux**

**Gestion des Liens**
- `apps/web/app/api/links/` : CRUD des liens
  - `route.ts` : POST (création), GET (liste)
  - `[linkId]/route.ts` : GET, PATCH, DELETE (lien spécifique)
  - `bulk/route.ts` : Opérations en masse
  - `export/route.ts` : Export de liens
  - `info/route.ts` : Informations sur un lien

**Analytics**
- `apps/web/app/api/analytics/` : Endpoints d'analytics
  - `route.ts` : Analytics principaux
  - `dashboard/route.ts` : Données pour dashboard
  - `export/route.ts` : Export des analytics

**Workspaces (Projects)**
- `apps/web/app/api/workspaces/` : Gestion des workspaces
  - `route.ts` : Liste/création
  - `[idOrSlug]/route.ts` : Workspace spécifique
  - `[idOrSlug]/stats/` : Stats du workspace

**Domaines**
- `apps/web/app/api/domains/` : Gestion des domaines
  - `route.ts` : Liste/création
  - `[domain]/route.ts` : Domaine spécifique
  - `[domain]/verify/route.ts` : Vérification DNS

**Tracking**
- `apps/web/app/(ee)/api/track/` : Endpoints de tracking
  - `click/route.ts` : Tracking des clics
  - `lead/route.ts` : Tracking des leads
  - `sale/route.ts` : Tracking des ventes

#### **Logique Métier (Server Actions & API Helpers)**
- `apps/web/lib/actions/` : Server Actions Next.js (98 fichiers)
- `apps/web/lib/api/` : Helpers pour les appels API (166 fichiers)
  - `apps/web/lib/api/links/` : Logique métier pour les liens
  - `apps/web/lib/api/analytics/` : Logique pour analytics

### 🔗 Dépendances Internes
- **`@traaaction/prisma`** : Accès à la base de données
- **`@traaaction/utils`** : Utilitaires partagés
- **`@dub/analytics`** : Package analytics externe
- **PlanetScale** : Connexion directe via `@planetscale/database` pour certaines opérations

### 📋 Fichiers Clés
- `apps/web/lib/planetscale/` : Connexions PlanetScale
- `apps/web/lib/upstash/` : Redis/Upstash pour cache
- `apps/web/lib/tinybird/` : Intégration Tinybird

---

## 3. 🔄 Le Middleware de Redirection de Liens

### 📍 Localisation
- **Point d'entrée** : `apps/web/middleware.ts`
- **Implémentation** : `apps/web/lib/middleware/link.ts`

### 📂 Structure Clé

#### **Fichier Principal**
- **`apps/web/middleware.ts`** : Middleware Next.js qui route toutes les requêtes
  - Détecte le type de requête (app, API, admin, partenaire, lien)
  - Appelle les middlewares appropriés

#### **Logique de Redirection**
- **`apps/web/lib/middleware/link.ts`** : Logique principale de redirection
  - Parse le domaine et la clé du lien
  - Récupère le lien depuis Redis (cache) ou la base de données
  - Gère les mots de passe, expiration, géo-targeting
  - Enregistre le clic via `recordClick()`
  - Redirige vers l'URL finale ou rewrite pour proxy/cloaking

#### **Utilitaires Middleware**
- `apps/web/lib/middleware/utils/` : 25+ fichiers utilitaires
  - `parse.ts` : Parse l'URL pour extraire domaine/clé
  - `detect-bot.ts` : Détection des bots
  - `detect-qr.ts` : Détection des scans QR
  - `get-identity-hash.ts` : Hash pour déduplication
  - `get-final-url.ts` : Construction de l'URL finale
  - `resolve-ab-test-url.ts` : Résolution des variantes A/B
  - `is-ios-app-store-url.ts` : Détection des liens iOS/Android

#### **Autres Middlewares**
- `apps/web/lib/middleware/admin.ts` : Routes admin
- `apps/web/lib/middleware/api.ts` : Routes API
- `apps/web/lib/middleware/app.ts` : Application principale
- `apps/web/lib/middleware/partners.ts` : Routes partenaires
- `apps/web/lib/middleware/create-link.ts` : Création rapide de liens

### 🔄 Flux de Redirection

1. **Requête arrive** → `middleware.ts`
2. **Parsing** : Extraction de `domain` et `key` (ex: `dub.sh/github`)
3. **Cache Redis** : Vérification du lien en cache (`linkCache.get()`)
4. **Base de données** : Si pas en cache, requête PlanetScale (`getLinkViaEdge()`)
5. **Validation** : Mots de passe, expiration, statut
6. **Tracking** : Génération de `clickId`, appel à `recordClick()` (async)
7. **Redirection** : 
   - Proxy/cloaking → Rewrite vers `/proxy/[domain]/[key]`
   - Lien direct → Redirect vers l'URL cible
   - Géotargeting → URL selon pays/appareil

### 🔗 Dépendances Internes
- **`@traaaction/utils`** : Constantes et utilitaires
- **`lib/tinybird`** : Enregistrement des clics
- **`lib/upstash`** : Cache Redis
- **`lib/planetscale`** : Requêtes base de données

### 📋 Fichiers Clés
- `apps/web/middleware.ts` : Point d'entrée
- `apps/web/lib/middleware/link.ts` : Logique de redirection (~558 lignes)
- `apps/web/lib/api/links/cache.ts` : Cache des liens
- `apps/web/lib/planetscale/` : Requêtes optimisées

---

## 4. 💾 Le Modèle de Données (Prisma)

### 📍 Localisation
- **Package** : `packages/prisma/`
- **Schémas** : `packages/prisma/schema/` (31 fichiers .prisma)
- **Client** : Généré depuis les schémas

### 📂 Structure Clé

#### **Fichiers Principaux**
- **`packages/prisma/schema/schema.prisma`** : Modèles de base (User, Account, Session)
- **`packages/prisma/schema/link.prisma`** : Modèle Link (le plus important)
- **`packages/prisma/schema/workspace.prisma`** : Workspaces/Projects
- **`packages/prisma/schema/domain.prisma`** : Domaines
- **`packages/prisma/schema/partner.prisma`** : Partenaires/Affiliés
- **`packages/prisma/schema/program.prisma`** : Programmes d'affiliation

#### **Modèles Clés**

**Link** (`link.prisma`)
- `id`, `domain`, `key`, `url` : Identifiants et URL
- `clicks`, `leads`, `sales`, `saleAmount` : Métriques
- `userId`, `projectId` : Relations
- `expiresAt`, `password`, `proxy`, `rewrite` : Features
- `ios`, `android`, `geo` : Géotargeting
- `programId`, `partnerId` : Relations partenaires

**Workspace/Project** (`workspace.prisma`)
- Représente un "workspace" (organisation/équipe)
- Gère les limites d'usage, plans, billing

**Partner** (`partner.prisma`)
- Profil partenaire (individu/entreprise)
- Gère payouts, commissions, messages
- **Important pour Traaaction** : C'est le modèle équivalent à "étudiant"

**Program** (`program.prisma`)
- Programme d'affiliation
- **Important pour Traaaction** : C'est le modèle équivalent à "startup"

**Customer** (`customer.prisma`)
- Clients/leads associés aux liens
- Tracking des conversions

#### **Clients Prisma**
- `packages/prisma/client.ts` : Client standard
- `packages/prisma/edge.ts` : Client Edge (pour middleware/fonctions edge)
- `packages/prisma/index.ts` : Exports

### 🔗 Dépendances
- **PlanetScale** : Base de données MySQL
- **Prisma Client** : ORM

### 📋 Fichiers Clés
- `packages/prisma/package.json` : Scripts de génération
- `packages/prisma/schema/` : 31 fichiers de schéma
- Utilisation : Import via `@traaaction/prisma` dans le code

---

## 5. 📊 La Logique d'Analytics (Tinybird / Tracking)

### 📍 Localisation
- **Tinybird Pipes** : `packages/tinybird/pipes/` et `packages/tinybird/datasources/`
- **Logique d'enregistrement** : `apps/web/lib/tinybird/`
- **Logique de requête** : `apps/web/lib/analytics/`

### 📂 Structure Clé

#### **Tinybird Datasources** (Sources de données)
- `packages/tinybird/datasources/dub_click_events.datasource` : Événements de clics
- `packages/tinybird/datasources/dub_lead_events.datasource` : Événements de leads
- `packages/tinybird/datasources/dub_sale_events.datasource` : Événements de ventes
- `packages/tinybird/datasources/dub_links_metadata.datasource` : Métadonnées des liens

#### **Tinybird Pipes** (Requêtes SQL)
- `packages/tinybird/pipes/v3_count.pipe` : Comptage d'événements
- `packages/tinybird/pipes/v3_timeseries.pipe` : Séries temporelles
- `packages/tinybird/pipes/v3_group_by.pipe` : Groupement par dimensions
- `packages/tinybird/pipes/v3_events.pipe` : Liste d'événements
- `packages/tinybird/pipes/get_lead_events.pipe` : Requêtes leads
- `packages/tinybird/pipes/get_click_event.pipe` : Requêtes clics

#### **Enregistrement des Événements** (`apps/web/lib/tinybird/`)

**Clics**
- `apps/web/lib/tinybird/record-click.ts` : Enregistre un clic
  - Collecte : geo, UA, referer, device, IP
  - Envoie à Tinybird via API (`/v0/events`)
  - Met à jour le compteur dans la base (Link.clicks++)
  - Cache le clickId pour déduplication

**Leads**
- `apps/web/lib/tinybird/record-lead.ts` : Enregistre un lead
  - Utilise le schéma Zod `leadEventSchemaTB`
  - Envoie à datasource `dub_lead_events`

**Sales**
- `apps/web/lib/tinybird/record-sale.ts` : Enregistre une vente
  - Utilise le schéma Zod `saleEventSchemaTB`
  - Envoie à datasource `dub_sale_events`
  - Met à jour `Link.sales++` et `Link.saleAmount`

#### **Requêtes d'Analytics** (`apps/web/lib/analytics/`)

**Fichier Principal**
- `apps/web/lib/analytics/get-analytics.ts` : Fonction principale
  - Parse les filtres (dates, workspace, lien, etc.)
  - Construit une requête Tinybird via `tb.buildPipe()`
  - Utilise les pipes `v3_count`, `v3_timeseries`, `v3_group_by`
  - Retourne les données formatées

**Utilitaires**
- `apps/web/lib/analytics/get-events.ts` : Liste d'événements
- `apps/web/lib/analytics/get-customer-events.ts` : Événements par client
- `apps/web/lib/analytics/query-parser.ts` : Parsing de filtres avancés
- `apps/web/lib/analytics/utils/` : Utilitaires (dates, CSV, etc.)

### 🔄 Flux de Tracking

#### **Enregistrement d'un Clic**
1. **Middleware** (`link.ts`) : Génère un `clickId` unique
2. **recordClick()** : Collecte données (geo, UA, device)
3. **Tinybird** : Envoi async via API REST (`waitUntil()`)
4. **Base de données** : Mise à jour `Link.clicks++` (immédiat)
5. **Redis** : Cache pour déduplication (1h)

#### **Requête d'Analytics**
1. **Frontend** : Appel `/api/analytics` avec filtres
2. **getAnalytics()** : Parse filtres, construit requête
3. **Tinybird Pipe** : Exécute SQL sur les datasources
4. **Retour** : Données formatées pour le dashboard

### 🔗 Dépendances Internes
- **`@chronark/zod-bird`** : Client TypeScript pour Tinybird
- **`@dub/analytics`** : Package analytics externe
- **PlanetScale** : Compteurs en temps réel
- **Upstash Redis** : Cache et déduplication

### 📋 Fichiers Clés
- `apps/web/lib/tinybird/client.ts` : Client Tinybird
- `apps/web/lib/tinybird/record-click.ts` : Enregistrement clics (~357 lignes)
- `apps/web/lib/analytics/get-analytics.ts` : Requêtes analytics (~337 lignes)
- `packages/tinybird/pipes/` : 25 pipes SQL

---

## 📦 Packages Partagés

### **`packages/ui/`**
- Composants React réutilisables
- Utilisé par `apps/web/`
- 456 fichiers (420 .tsx)

### **`packages/utils/`**
- Fonctions utilitaires
- Constantes, helpers
- 72 fichiers

### **`packages/prisma/`**
- Schémas et client Prisma
- Exporté comme `@traaaction/prisma`

### **`packages/email/`**
- Templates email React Email
- 85 fichiers (74 .tsx)

### **`packages/tinybird/`**
- Configuration Tinybird (pipes, datasources)
- Ne contient pas de code TypeScript, seulement config

### **`packages/tailwind-config/`**
- Configuration Tailwind partagée

### **`packages/tsconfig/`**
- Configurations TypeScript de base

---

## 🔐 Points Importants pour Traaaction

### **Parties à Adapter**

1. **Partners → Étudiants**
   - Modèle : `packages/prisma/schema/partner.prisma`
   - UI : `apps/web/ui/partners/` et `apps/web/app/(ee)/partners.dub.co/`
   - API : `apps/web/app/(ee)/api/partners/`

2. **Programs → Startups**
   - Modèle : `packages/prisma/schema/program.prisma`
   - Les startups créent des "programs" auxquels les étudiants peuvent s'inscrire

3. **Links**
   - Le modèle `Link` est déjà adapté avec `programId` et `partnerId`
   - Les étudiants créent des liens associés à une startup

4. **Analytics**
   - Le système de tracking existant fonctionne déjà
   - Tinybird track clics, leads, ventes
   - Dashboard analytics déjà en place

### **Structure Recommandée pour Traaaction**

```
apps/web/app/(ee)/
  ├── app.traaaction.co/          # Dashboard startups
  ├── students.traaaction.co/      # Dashboard étudiants (similaire à partners.dub.co)
  └── api/
      ├── students/               # API étudiants (équivalent partners/)
      ├── startups/               # API startups (équivalent programs/)
      └── track/                  # Tracking (déjà existant)
```

---

## 📚 Ressources Complémentaires

- **Documentation Tinybird** : Les pipes SQL sont dans `packages/tinybird/pipes/`
- **Schémas Prisma** : Tous les modèles sont dans `packages/prisma/schema/`
- **Exemple UI Partners** : `apps/web/app/(ee)/partners.dub.co/` est un bon exemple pour l'interface étudiants

---

*Analyse effectuée le : $(date)*
*Repo analysé : dubinc/dub*






