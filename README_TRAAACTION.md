# 🚀 Traaaction - Plateforme Startup-Étudiants

Fork de [Dub](https://github.com/dubinc/dub) adapté pour connecter des startups avec des étudiants ambassadeurs.

---

## 📚 Documentation

### 🔍 Documents Principaux

1. **[AUDIT_TRAAACTION.md](docs/AUDIT_TRAAACTION.md)** ⭐ **COMMENCEZ ICI**
   - Audit complet du projet (1474 lignes)
   - Comparaison avec Dub
   - Tutoriels détaillés pour chaque service
   - Questions critiques à répondre
   - Plan d'action et roadmap

2. **[traaaction-env.md](docs/traaaction-env.md)**
   - Documentation des variables d'environnement (288 lignes)
   - Checklist des variables requises
   - Guide de démarrage rapide

3. **[ANALYSE_STRUCTURE_DUB.md](ANALYSE_STRUCTURE_DUB.md)**
   - Analyse de la structure du repo Dub (411 lignes)
   - Explication de chaque partie (App, API, Middleware, etc.)

4. **[MODIFICATIONS_TRAACTION.md](MODIFICATIONS_TRAACTION.md)**
   - Liste des modifications UI effectuées (123 lignes)
   - Fichiers modifiés avec commentaires

---

## 📊 État Actuel

### ✅ Complété (20%)

- ✅ Fork du repo Dub
- ✅ Analyse de la structure
- ✅ Rebranding UI côté étudiant (Dashboard students)
- ✅ Template de configuration créé
- ✅ Documentation complète

### 🔴 En Attente (80%)

- 🔴 Configuration infrastructure (DB, Tinybird, Upstash, etc.)
- 🔴 Rebranding UI côté startup (Dashboard workspace)
- 🔴 Déploiement Tinybird
- 🔴 Configuration domaines
- 🔴 Assets visuels (logo, couleurs, favicon)
- 🔴 Tests fonctionnels

---

## 🎯 Modèle de Données

**Architecture conservée de Dub :**
- **Program** (code) = **Startup** (UI)
- **Partner** (code) = **Étudiant** (UI)
- **Link** = Shortlink créé par startup ou étudiant
- **ProgramEnrollment** = Inscription étudiant à une startup

✅ Aucune modification du schéma Prisma nécessaire

---

## 🛠️ Stack Technique

- **Framework** : Next.js 15 (App Router)
- **Language** : TypeScript
- **ORM** : Prisma
- **Database** : MySQL (PlanetScale recommandé)
- **Analytics** : Tinybird
- **Cache** : Upstash Redis
- **Jobs** : Upstash QStash
- **Emails** : Resend
- **Storage** : Cloudflare R2 / AWS S3
- **Auth** : NextAuth.js
- **Déploiement** : Vercel

---

## 🚀 Démarrage Rapide (Quand l'infrastructure sera prête)

### Installation

```bash
# Cloner le repo (déjà fait)
cd /Users/lucasroncey/Desktop/traactiontrack/Base

# Installer les dépendances
pnpm install

# Configurer l'environnement
cp apps/web/.env.traaaction.template apps/web/.env.local
# Puis remplir les valeurs dans .env.local

# Créer les tables dans la base de données
pnpm prisma:push

# Démarrer l'application en développement
pnpm dev
```

### Accès Local

- **Dashboard Startups** : http://app.localhost:8888
- **Dashboard Étudiants** : http://partners.localhost:8888
- **API** : http://api.localhost:8888

---

## 📋 Services Requis

### Obligatoires (Sans ça, l'app ne démarre pas)

| Service | Coût | Guide |
|---------|------|-------|
| MySQL (PlanetScale) | Gratuit → $29/mois | [Tutoriel](docs/AUDIT_TRAAACTION.md#tutoriel-1--configurer-planetscale-recommandé) |
| Tinybird | Gratuit → $99/mois | [Tutoriel](docs/AUDIT_TRAAACTION.md#tutoriel-2--configurer-tinybird-analytics) |
| Upstash Redis | Gratuit → $10/mois | [Tutoriel](docs/AUDIT_TRAAACTION.md#tutoriel-3--configurer-upstash-redis--qstash) |
| Upstash QStash | Gratuit → inclus | [Tutoriel](docs/AUDIT_TRAAACTION.md#tutoriel-3--configurer-upstash-redis--qstash) |
| Resend | Gratuit → $20/mois | [Tutoriel](docs/AUDIT_TRAAACTION.md#tutoriel-4--configurer-resend-emails) |

**Total gratuit pour démarrer : 0€/mois**

### Recommandés

| Service | Coût | Utilité |
|---------|------|---------|
| Cloudflare R2 | Gratuit → $5/mois | Stockage images |
| Google OAuth | Gratuit | Connexion via Google |
| GitHub OAuth | Gratuit | Connexion via GitHub |

---

## ❓ Prochaines Étapes

**Lisez l'audit complet** : [`docs/AUDIT_TRAAACTION.md`](docs/AUDIT_TRAAACTION.md)

L'audit contient :
- 📋 Checklist complète des services à configurer
- 📘 8 tutoriels détaillés étape par étape
- ❓ Questions critiques pour avancer
- 🚀 Plan d'action recommandé
- 💰 Estimation des coûts

**Questions à répondre pour débloquer la suite :**

1. Quel provider de base de données : PlanetScale, Railway, ou autre ?
2. Avez-vous un compte Tinybird ? Quelle région (EU/US) ?
3. Préférez-vous l'approche "Infrastructure First" ou "UI First" ?
4. Avez-vous un logo et des couleurs de marque ?
5. Le domaine traaaction.com est-il acheté ?

---

## 📞 Support

Pour toute question, consultez :
- **Audit complet** : `docs/AUDIT_TRAAACTION.md`
- **Config environnement** : `docs/traaaction-env.md`
- **Structure Dub** : `ANALYSE_STRUCTURE_DUB.md`

---

**Dernière mise à jour** : Décembre 2024  
**Statut** : Infrastructure en attente de configuration




