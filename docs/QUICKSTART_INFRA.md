# 🚀 Traaaction Infrastructure - Quick Start Guide

**Dernière mise à jour** : 4 Décembre 2024

---

## 📖 Vue d'Ensemble

Ce guide vous permet de démarrer rapidement avec l'infrastructure Traaaction nouvellement implémentée.

### ✅ Ce Qui A Été Fait

- ✅ **Tinybird** : Code amélioré avec logging d'erreurs détaillé
- ✅ **Redis/QStash** : Wrappers sécurisés et logging structuré
- ✅ **Health Checks** : 4 routes API pour valider les services
- ✅ **Rebranding** : Constantes UI centralisées (Student/Student Program)
- ✅ **Configuration** : Fichier de config global pour la plateforme
- ✅ **Validation** : Script CLI pour tester tous les services
- ✅ **Documentation** : Guide complet (IMPLEMENTATION_TRAACTION_INFRA.md)

---

## 🏁 Démarrage Rapide

### 1. Vérifier la Configuration

```bash
cd apps/web
pnpm tsx ../../scripts/validate-services.ts
```

**Résultat attendu** : Tous les services configurés doivent afficher ✓

### 2. Lancer l'Application

```bash
cd apps/web
pnpm dev
```

L'app démarre sur http://localhost:8888

### 3. Tester les Health Checks

Dans un autre terminal :

```bash
# Test global
curl http://localhost:8888/api/dev/health | jq

# Tests individuels
curl http://localhost:8888/api/dev/health-tinybird | jq
curl http://localhost:8888/api/dev/health-redis | jq
curl http://localhost:8888/api/dev/health-qstash | jq
```

---

## ⚙️ Configuration Requise

### Variables d'Environnement Minimales

Créer `apps/web/.env.local` avec au minimum :

```bash
# Base de données
DATABASE_URL="mysql://user:password@host:port/database"

# NextAuth
NEXTAUTH_SECRET="your-32-char-secret-here"
NEXTAUTH_URL="http://localhost:8888"

# Optionnel mais recommandé
TINYBIRD_API_KEY="p.your-key"
TINYBIRD_API_URL="https://api.tinybird.co"

UPSTASH_REDIS_REST_URL="https://your-redis.upstash.io"
UPSTASH_REDIS_REST_TOKEN="your-token"

QSTASH_TOKEN="your-qstash-token"
QSTASH_CURRENT_SIGNING_KEY="sig_xxx"
QSTASH_NEXT_SIGNING_KEY="sig_yyy"

RESEND_API_KEY="re_your-key"
```

---

## 📂 Fichiers Importants

### Nouveaux Fichiers

```
apps/web/
├── app/api/dev/
│   ├── health/route.ts                    # ← Health check global
│   ├── health-tinybird/route.ts
│   ├── health-redis/route.ts
│   └── health-qstash/route.ts
├── lib/constants/
│   ├── traaaction-branding.ts             # ← Constantes UI
│   └── traaaction-config.ts               # ← Config plateforme

scripts/
├── validate-services.ts                   # ← Script de validation
└── rebrand-ui-startup.ts                  # ← Script rebranding

docs/
├── IMPLEMENTATION_TRAACTION_INFRA.md      # ← Documentation complète
└── QUICKSTART_INFRA.md                    # ← Ce fichier
```

### Fichiers Modifiés

```
apps/web/lib/
├── tinybird/
│   ├── client.ts                          # + logTinybirdError()
│   ├── record-lead.ts                     # + recordLeadSafe()
│   └── record-sale.ts                     # + recordSaleSafe()
├── upstash/
│   └── redis.ts                           # + logRedisError() + redisOperationSafe()
└── cron/
    └── index.ts                           # + logQStashError() + qstashOperationSafe()
```

---

## 🧪 Tests

### Test 1 : Validation des Services

```bash
pnpm tsx scripts/validate-services.ts
```

### Test 2 : Health Checks

```bash
# Global
curl localhost:8888/api/dev/health

# Individuel
curl localhost:8888/api/dev/health-tinybird
```

### Test 3 : Flux Complet

1. Créer un compte
2. Créer un workspace
3. Créer un Student Program
4. Créer un lien
5. Cliquer sur le lien
6. Vérifier le tracking dans Analytics

---

## 🎨 Rebranding UI

### Utiliser les Constantes

**Avant** :
```tsx
<h1>Partner Program</h1>
<p>Invite partners to your program</p>
```

**Après** :
```tsx
import { PROGRAM_SINGULAR, PARTNER_PLURAL } from "@/lib/constants/traaaction-branding";

<h1>{PROGRAM_SINGULAR}</h1>
<p>Invite {PARTNER_PLURAL.toLowerCase()} to your program</p>
```

### Constantes Disponibles

```typescript
// Fichier: apps/web/lib/constants/traaaction-branding.ts

PARTNER_SINGULAR       // "Student"
PARTNER_PLURAL         // "Students"
PROGRAM_SINGULAR       // "Student Program"
PROGRAM_PLURAL         // "Student Programs"
PLATFORM_NAME          // "Traaaction"

// Helpers
getPartnerLabel(count)  // "Student" ou "Students"
getProgramLabel(count)  // "Student Program" ou "Student Programs"
```

---

## 🛠️ Troubleshooting

### Erreur : "Missing environment variables"

**Solution** : Vérifier `.env.local` et exécuter :
```bash
pnpm tsx scripts/validate-services.ts
```

### Erreur : "Tinybird 401 Unauthorized"

**Solution** : 
- Vérifier que `TINYBIRD_API_KEY` est correct
- Vérifier que le token a les permissions READ + WRITE

### Erreur : "Redis connection failed"

**Solution** :
- Vérifier `UPSTASH_REDIS_REST_URL` et `UPSTASH_REDIS_REST_TOKEN`
- Tester avec curl :
  ```bash
  curl https://your-redis.upstash.io/ping \
    -H "Authorization: Bearer YOUR_TOKEN"
  ```

### Analytics vides

**Solution** :
1. Vérifier que Tinybird est configuré
2. Vérifier que les datasources/pipes sont déployés :
   ```bash
   cd packages/tinybird
   tb datasource ls
   tb pipe ls
   ```

---

## 📚 Documentation Complète

Pour plus de détails, consulter :

- **[IMPLEMENTATION_TRAACTION_INFRA.md](./IMPLEMENTATION_TRAACTION_INFRA.md)** : Documentation technique complète
- **[AUDIT_TRAAACTION.md](./AUDIT_TRAAACTION.md)** : Audit du projet existant

---

## 🚀 Prochaines Étapes

### Immédiat

1. ✅ Configurer les services (Tinybird, Redis, etc.)
2. ✅ Valider avec `validate-services.ts`
3. ✅ Tester les health checks
4. ⏳ Compléter le rebranding UI (30-40 fichiers restants)

### Court Terme

5. ⏳ Remplacer les assets (logo, favicon, etc.)
6. ⏳ Configurer les domaines (traaaction.com)
7. ⏳ Déployer sur Vercel

### Moyen Terme

8. ⏳ Ajouter OAuth (Google, GitHub)
9. ⏳ Configurer le storage (R2/S3)
10. ⏳ Monitoring (Sentry, etc.)

---

## 💡 Ressources Utiles

### Scripts

```bash
# Valider tous les services
pnpm tsx scripts/validate-services.ts

# Rebranding automatique (à venir)
pnpm tsx scripts/rebrand-ui-startup.ts

# Déployer Tinybird
cd packages/tinybird
tb push datasources/*.datasource
tb push pipes/*.pipe
```

### Routes API Utiles

- `/api/dev/health` - Health check global
- `/api/dev/health-tinybird` - Status Tinybird
- `/api/dev/health-redis` - Status Redis
- `/api/dev/health-qstash` - Status QStash

### Configuration

- `apps/web/lib/constants/traaaction-branding.ts` - Terminologie UI
- `apps/web/lib/constants/traaaction-config.ts` - Config plateforme
- `apps/web/.env.local` - Variables d'environnement

---

## 📞 Support

Pour toute question :
1. Consulter [IMPLEMENTATION_TRAACTION_INFRA.md](./IMPLEMENTATION_TRAACTION_INFRA.md)
2. Vérifier la section FAQ/Troubleshooting
3. Utiliser les scripts de validation

---

**Bon développement ! 🎉**


