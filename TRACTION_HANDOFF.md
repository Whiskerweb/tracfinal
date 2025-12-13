# Traaaction Handoff & Setup Guide

> Dernière mise à jour : 5 décembre 2025  
> Auteur : Assistant Cursor (session GPT-5.1 Codex)

Ce document résume tout ce qui a été collecté durant l’audit Traaaction (fork de Dub.co), afin que tu puisses reprendre le projet depuis une autre machine sans perte d’information.

---

## 1. Vision produit & positionnement

- **But** : transformer l’infrastructure Dub en plateforme de mise en relation entre **startups** et **commerciaux/étudiants** (« students »).  
- **Promesse Startups** : créer gratuitement leurs programmes, générer des liens traçables, suivre clics / leads / ventes, gérer commissions et bounties.  
- **Promesse Étudiants** : accéder aux offres, générer leurs propres liens personnalisés, être rémunérés à la commission, disposer d’un suivi des performances.
- **Contraintes** : conserver l’outil de tracking Dub (links, Tinybird, conversions) tout en rebrandant l’expérience (UI, e-mails, assets, docs, domaines).

---

## 2. Architecture monorepo

- **Gestionnaire** : pnpm 8.6.10 + Turborepo (`package.json` racine).  
- **Apps** : `apps/web` (Next.js 15 App Router, TypeScript, Tailwind).  
- **Packages partagés** : `@traaaction/utils`, `@traaaction/prisma`, `@traaaction/email`, `@traaaction/ui`, `@dub/analytics`, etc.  
- **Design & Assets** : `apps/web/public/branding`, `design/`, `docs/`.  
- **Scripts** : `apps/web/scripts/*.ts` (maintenance, migrations, helpers).  
- **Tests** : `apps/web/tests`, Vitest 4.x.  
- **CI/CD** : non configuré dans ce fork (à brancher à Vercel + services externes).

---

## 3. Environnements & hôtes clés

| Surface | Domaine cible (Traaaction) | Ancien domaine Dub | Détails |
| --- | --- | --- | --- |
| Startup workspace | `app.traaaction.com` | `app.dub.co` | Dashboards / links / analytics / gestion de programme |
| Student portal | `partners.traaaction.com` | `partners.dub.co` | Onboarding, marketplace, payouts, messages |
| Marketing site | `traaaction.com` | `dub.co` | Pages publiques, docs, blog (non encore migrées) |
| API | `api.traaaction.com` | `api.dub.co` | REST, webhooks, tracking |
| Admin | `admin.traaaction.com` | `admin.dub.co` | Back-office interne |
| Short domain | `traaaction.com`, `dub.sh` | `dub.sh` | Redirections, tracking liens |

Middleware (`apps/web/middleware.ts`) route selon l’hostname ; l’Edge middleware Partners (`apps/web/lib/middleware/partners.ts`) réécrit encore vers `/partners.dub.co/*`, à remplacer quand l’infrastructure sera prête.

---

## 4. Dépendances critiques à installer / vérifier

### Dev tooling
- Node 18.18+ (recommandé : Node 20 LTS).  
- pnpm 8.6.10 (`corepack enable`).  
- Turborepo (`pnpm dlx turbo`).  
- Docker (optionnel pour proxys Planetscale locaux).  
- Git, openssl, jq.

### Services externes & SDK
- **Base de données** : PlanetScale (MySQL). Prisma 5.18 + adapter Planetscale.  
- **Queue & cache** : Upstash Redis (`@upstash/redis`, `@upstash/qstash`, `@upstash/workflow`).  
- **Analytics temps réel** : Tinybird (`apps/web/lib/tinybird/**`).  
- **Auth** : NextAuth Email/Password, OAuth (config à vérifier).  
- **E-mails** : Resend (`packages/email`, `packages/email/src/resend/constants.ts`).  
- **Jobs / Cron** : Vercel Cron ou Upstash QStash (`apps/web/lib/cron`).  
- **Support** : Plain.com SDK.  
- **Paiements** : Stripe (checkout onboarding), PayPal (payouts), AWS S3/R2 (assets).  
- **Autres** : Svix (webhooks), PostHog, Plausible, Axiom logging, Anthropic (AI features).

### Commandes utiles
```
pnpm install
cd apps/web
pnpm dev          # Next.js + Prisma generate
pnpm test         # vitest
pnpm prisma:studio
```

---

## 5. Variables d’environnement (aperçu)

> Utiliser `apps/web/.env.traaaction.template` comme référence.

- `NEXT_PUBLIC_APP_DOMAIN`, `NEXT_PUBLIC_PARTNERS_APP_DOMAIN`.  
- `DATABASE_URL`, `PLANETSCALE_DATABASE_URL`.  
- `TINYBIRD_TOKEN`, `TINYBIRD_DATASOURCE_*`.  
- `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN`, `QSTASH_URL`, `QSTASH_TOKEN`.  
- `RESEND_API_KEY`, `RESEND_FROM_EMAIL`.  
- `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`.  
- `PAYPAL_CLIENT_ID/SECRET`.  
- `NEXTAUTH_SECRET`, `NEXTAUTH_URL`.  
- `AXIOM_TOKEN`, `POSTHOG_KEY`, `PLAUSIBLE_DOMAIN`.  
- `S3/R2 credentials` pour assets, `STORAGE_BASE_URL`.  
- `PLAIN_API_KEY`, `TEAM_PLAIN_*`.

---

## 6. Surfaces & statut de rebranding

### ✅ Déjà rebrandé Traaaction
- Principales constantes (`packages/utils/src/constants/main.ts`), logos et badges.  
- PWA manifest (`apps/web/app/manifest.ts`), meta tags API.  
- Sidebar startup (« Student Program »), modals, analytics tabs, invite flows.  
- Plusieurs scripts & actions partenaires (Stripe/PayPal).  
- >100 templates e-mails (`packages/email/src/templates/**`) : login, welcome, invites, payouts, campagnes, etc., tous pointant vers domaines Traaaction, logos locaux (`/branding/...`).  
- Footer email, Resend `FROM`, Trusted Student badge, public scripts (sitemap, callbacks).  
- Partners portal : messages d’erreurs, bannière login/register, connect payout button.

### 🟡 Partiel / à finaliser
- Fichiers encore sous chemins `partners.dub.co` (middleware rewrite, revalidatePath, commentaires).  
- Assets de fallback hébergés sur `assets.dub.co` (TODO remplacer par `/branding/*` ou CDN Traaaction).  
- Documents marketing (docs/README*) mixant FR/EN, à harmoniser.  
- Next.js `next.config.js` redirections encore orientées `*.dub.sh`.  
- `apps/web/lib/middleware/partners.ts` réécrit vers `/partners.dub.co...`.  
- Cron scripts mentionnent encore « partner program ».  
- `packages/ui/src/footer.tsx` : image SOC2 cassée (chemin `"/branding/logo_secondaire.png/misc/soc2.svg"` à corriger).  
- Auth flows : certains toasts / placeholders contiennent « partner ».  
- Docs publics (`apps/web/guides`, `docs/**`) à aligner avec vision.

### 🔴 À surveiller / manquant
- Branding global du site marketing (`apps/web/app/[domain]`, `apps/web/public/favicons`).  
- Vérification Edge runtime : `packages/prisma/edge.ts` contient un proxy mock si PlanetScale HTTP absent → risque d’omettre des contrôles.  
- Assets fournis (`logo_principal.png`, `logo_secondaire.png`, `tracfavicon.png`) doivent être branchés dans toutes les surfaces (manifest, OG, email).  
- Pas encore de migration des readmes EN/FR vers doc centralisée.

---

## 7. Ressources & documentation interne

- `docs/AUDIT_TRAAACTION.md` : audit détaillé (1769 lignes) listant toutes les occurrences « Dub ».  
- `TRAAACTION_REFACTOR_RAPPORT.md`, `MODIFICATIONS_TRAACTION.md`, `ANALYSE_STRUCTURE_DUB.md` : notes techniques FR.  
- `README_TRAAACTION.md`, `README_IMPLEMENTATION.md`, `IMPLEMENTATION_SUMMARY.md`.  
- `CHANGELOG_INFRA.md`, `CHANGELOG_PERFORMANCE.md`, `OPTIMISATIONS_DEV.md`.  
- Design tokens : `design/design-system.json`.  
- Branding pack : `apps/web/public/branding/*.png`.

---

## 8. Roadmap « server-less » (sans `pnpm dev`)

| Tâche | Zone | Difficulté | Risque | Validation |
| --- | --- | --- | --- | --- |
| Rechercher-remplacer « partner(s) » → « student(s) » dans UI startup | `apps/web/app/app.dub.co/(dashboard)/[slug]/(ee)/program/**` | M | Moyen (copie produit) | Vérifier navigation dans workspace |
| Harmoniser assets (logos, favicons, OG) | `apps/web/public/branding`, `apps/web/app/manifest.ts` | S | Faible | Lighthouse / vérif favicon |
| Nettoyer liens `partners.dub.co` restants | Codebase globale (voir `rg`) | M | Moyen (redirections) | Grep zéro résultat |
| Rebrand docs & guides | `docs/**`, `apps/web/guides/**` | M | Faible | Review markdown |
| Vérifier e-mails restants (ton + CTA) | `packages/email/src/templates` | S | Faible | Aperçu via Storybook/email preview |
| Vérifier middleware Edge / Prisma | `apps/web/middleware.ts`, `packages/prisma/edge.ts` | M | Moyen (runtime) | Tests unitaires + `pnpm dev` |
| Configurer env + secrets | `.env.*`, Vercel | M | Moyen | `pnpm prisma:generate`, `pnpm dev` |

---

## 9. Tests & QA conseillés

- `pnpm test` (Vitest) pour schemas/tinybird libs.  
- Tests manuels :  
  - Création d’un workspace, d’un programme étudiant.  
  - Invitation d’un étudiant → e-mail → inscription partners.  
  - Tracking d’un lien (API `/api/links/metatags`, events Tinybird).  
  - Payout flows Stripe/PayPal (sandboxes).  
  - Cron endpoints (`/api/(ee)/cron/*`).  
- Vérifier manifest/OG (Chrome DevTools Lighthouse).  
- Edge runtime : Next middleware + `packages/prisma/edge.ts` sur Vercel.

---

## 10. État Git actuel

- Branche locale : `main` (divergente d’`origin/main`).  
- Beaucoup de fichiers modifiés (voir `git status -sb`).  
- De nouveaux fichiers docs & configs (`.traaaction-commands`, `docs/**`, `apps/web/public/branding/**`, etc.).  
- **Attention** : ne pas réinitialiser les modifications de l’utilisateur.

---

## 11. Actions restantes avant mise en prod

1. **Compléter le rebranding** des chemins `partners.dub.co` (routing, comments, revalidatePath).  
2. **Remplacer tous assets externes Dub** par `/branding` ou CDN Traaaction.  
3. **Configurer secrets** sur Vercel + services (PlanetScale, Tinybird, Upstash, Resend, Stripe, PayPal, Plain, Svix).  
4. **QA multi-domaines** : `app`, `partners`, `short domain`, `api`.  
5. **Mettre à jour docs publiques** avec la vision « startups ↔ étudiants ».  
6. **Créer playbooks** pour support / payouts / bounties.  
7. **Plan de migration données** (import workspaces/links de Dub si nécessaire).  
8. **Vérifier licences & mentions légales** (footer, emails, ToS, privacy).  
9. **Mettre en place pipeline déploiement** (GitHub Actions + Vercel/GCP).  
10. **Auditer sécurité** (NextAuth secrets, rate limiting, fraud detection).

---

## 12. Commandes Git pour setup nouveau repo

1. Créer repo GitHub vide (`Whiskerweb/traction`).  
2. Sur ta machine :
   ```bash
   cd /Users/lucasroncey/Desktop/traactiontrack/Base
   git remote add traction git@github.com:Whiskerweb/traction.git
   git push traction main
   ```
   (ou `https://` si tu préfères https + token).  
3. Configurer branches protégées, secrets (Vercel, PlanetScale, etc.).  
4. Inviter collaborateurs depuis GitHub.

---

## 13. Points de contact & ressources externes

- **Docs Traaaction** (à créer) : `https://docs.traaaction.com/*`.  
- **Site marketing** : `https://traaaction.com`.  
- **Student landing** : `https://traaaction.com/students`.  
- **Support** : Plain (Team Traaaction).  
- **Logs** : Axiom.  
- **Analytics** : Posthog + Tinybird + Plausible.

---

## 14. Résumé exécutif

- L’infrastructure Dub est opérationnelle et adaptée aux programmes étudiants (UI + e-mails majoritairement rebrandés).  
- Reste à finaliser les rewrites/middleware, assets, docs, et configurer les services pour les domaines Traaaction.  
- Le présent document, associé aux fichiers dans `docs/`, constitue la base de connaissance à transporter sur ton nouveau poste.

Bonne prise en main ! N’hésite pas à compléter ce document à mesure que tu avances.

