# 🔍 AUDIT BACKEND RAILWAY - Architecture & Robustesse

> **Date** : Décembre 2024  
> **Contexte** : Application Next.js déployée sur Railway avec API de transactions critiques  
> **Objectif** : Identifier les problèmes critiques et proposer des corrections pour la production

---

## 📋 RÉSUMÉ EXÉCUTIF

### ✅ Points Forts Identifiés
- ✅ Gestion d'erreurs structurée avec `TraaactionApiError` et logging Axiom
- ✅ Retry automatique Prisma pour les erreurs de connexion (`withPrismaRetry`)
- ✅ Types TypeScript bien définis pour les transactions
- ✅ Validation Zod complète des requêtes

### 🚨 Problèmes Critiques Identifiés

1. **🔴 CRITIQUE** : Configuration Prisma sans pool de connexion explicite
2. **🔴 CRITIQUE** : CORS trop permissif (`Access-Control-Allow-Origin: *`)
3. **🟡 IMPORTANT** : Pas de configuration SSL explicite pour Railway MySQL
4. **🟡 IMPORTANT** : Script `start` non optimisé pour Railway
5. **🟡 IMPORTANT** : Pas d'export centralisé des types pour SDKs

---

## 1. CONFIGURATION RAILWAY & ENVIRONNEMENT

### 🔴 Problème 1.1 : Script `start` non optimisé

**Fichier** : `apps/web/package.json`

**Problème actuel** :
```json
"start": "next start"
```

**Risque** :
- Next.js gère automatiquement `process.env.PORT`, mais pas de validation explicite
- Pas de gestion d'erreur si le port n'est pas disponible
- Pas de healthcheck explicite

**Correction proposée** :

```json
{
  "scripts": {
    "start": "next start -p ${PORT:-3000}",
    "start:railway": "next start"
  }
}
```

**Note** : Railway injecte automatiquement `PORT`, donc `next start` fonctionne. Mais ajouter une valeur par défaut est une bonne pratique.

---

### 🟡 Problème 1.2 : Variables d'environnement non validées au démarrage

**Fichier** : `apps/web/instrumentation.ts` (existe déjà) ou créer `apps/web/lib/env/validate.ts`

**Problème actuel** :
- Pas de validation des variables d'environnement critiques au démarrage
- Risque de crash en production si une variable manque

**Correction proposée** :

Créer `apps/web/lib/env/validate.ts` :

```typescript
import { z } from "zod";

const envSchema = z.object({
  // Database
  DATABASE_URL: z.string().url("DATABASE_URL must be a valid URL"),
  
  // NextAuth
  NEXTAUTH_SECRET: z.string().min(32, "NEXTAUTH_SECRET must be at least 32 characters"),
  NEXTAUTH_URL: z.string().url().optional(),
  
  // Railway
  PORT: z.string().optional(),
  RAILWAY_ENVIRONMENT: z.string().optional(),
  
  // Analytics (optionnel mais recommandé)
  TINYBIRD_API_KEY: z.string().optional(),
  TINYBIRD_API_URL: z.string().url().optional(),
  
  // Redis (optionnel mais recommandé)
  UPSTASH_REDIS_REST_URL: z.string().url().optional(),
  UPSTASH_REDIS_REST_TOKEN: z.string().optional(),
});

export type Env = z.infer<typeof envSchema>;

let validatedEnv: Env | null = null;

export function validateEnv(): Env {
  if (validatedEnv) {
    return validatedEnv;
  }

  try {
    validatedEnv = envSchema.parse(process.env);
    return validatedEnv;
  } catch (error) {
    if (error instanceof z.ZodError) {
      const missingVars = error.errors.map((e) => `${e.path.join(".")}: ${e.message}`);
      console.error("❌ Environment validation failed:");
      console.error(missingVars.join("\n"));
      throw new Error(`Missing or invalid environment variables: ${missingVars.join(", ")}`);
    }
    throw error;
  }
}

// Validate on import in production
if (process.env.NODE_ENV === "production") {
  validateEnv();
}
```

Modifier `apps/web/instrumentation.ts` :

```typescript
import { logger } from "@/lib/axiom/server";
import { createOnRequestError } from "@axiomhq/nextjs";
import { validateEnv } from "@/lib/env/validate";

// Validate environment variables on startup
if (process.env.NODE_ENV === "production") {
  try {
    validateEnv();
    console.log("✅ Environment variables validated");
  } catch (error) {
    console.error("❌ Environment validation failed:", error);
    process.exit(1);
  }
}

export const onRequestError = createOnRequestError(logger);
```

---

## 2. CONNEXION BASE DE DONNÉES (CRITIQUE)

### 🔴 Problème 2.1 : Prisma Client sans configuration de pool explicite

**Fichier** : `packages/prisma/index.ts`

**Problème actuel** :
```typescript
export const prisma =
  global.prisma ||
  new PrismaClient({
    omit: {
      user: { passwordHash: true },
    },
  });
```

**Risques** :
- Pas de limite de connexions simultanées
- Risque de saturation du pool MySQL sur Railway
- Pas de configuration de timeout
- Pas de configuration SSL explicite pour Railway

**Correction proposée** :

```typescript
import { PrismaClient } from "@prisma/client";

// Parse DATABASE_URL to extract connection parameters
function getDatabaseConfig() {
  const databaseUrl = process.env.DATABASE_URL || "";
  const isRailway = databaseUrl.includes("railway.app") || databaseUrl.includes("rlwy.net");
  const isProduction = process.env.NODE_ENV === "production";

  // Default connection pool settings
  const poolConfig: {
    connection_limit?: number;
    pool_timeout?: number;
    connect_timeout?: number;
  } = {};

  if (isRailway || isProduction) {
    // Railway MySQL recommendations:
    // - connection_limit: 10-20 for serverless, 50+ for dedicated
    // - pool_timeout: 10 seconds
    // - connect_timeout: 5 seconds
    poolConfig.connection_limit = parseInt(
      process.env.DATABASE_POOL_SIZE || "10",
      10
    );
    poolConfig.pool_timeout = 10;
    poolConfig.connect_timeout = 5;
  }

  // Build connection string with pool parameters
  if (Object.keys(poolConfig).length > 0) {
    const url = new URL(databaseUrl);
    Object.entries(poolConfig).forEach(([key, value]) => {
      url.searchParams.set(key, value.toString());
    });
    return url.toString();
  }

  return databaseUrl;
}

// SSL configuration for Railway/Production
function getPrismaConfig() {
  const databaseUrl = process.env.DATABASE_URL || "";
  const isRailway = databaseUrl.includes("railway.app") || databaseUrl.includes("rlwy.net");
  const isProduction = process.env.NODE_ENV === "production";

  const config: {
    omit?: { user: { passwordHash: true } };
    datasources?: {
      db: {
        url: string;
      };
    };
    log?: Array<"query" | "info" | "warn" | "error">;
  } = {
    omit: {
      user: { passwordHash: true },
    },
  };

  // Configure SSL for Railway MySQL in production
  if ((isRailway || isProduction) && databaseUrl.startsWith("mysql://")) {
    // Railway MySQL requires SSL
    const url = new URL(databaseUrl.replace("mysql://", "mysql://"));
    url.searchParams.set("ssl", "true");
    url.searchParams.set("sslmode", "require");
    
    config.datasources = {
      db: {
        url: url.toString().replace("mysql://", "mysql://"),
      },
    };
  }

  // Enable query logging in development
  if (process.env.NODE_ENV === "development" && process.env.PRISMA_LOG_QUERIES === "true") {
    config.log = ["query", "info", "warn", "error"];
  }

  return config;
}

export const prisma =
  global.prisma ||
  new PrismaClient(getPrismaConfig());

declare global {
  var prisma:
    | PrismaClient<{ omit: { user: { passwordHash: true } } }>
    | undefined;
}

if (process.env.NODE_ENV === "development") {
  global.prisma = prisma;
}

// Graceful shutdown: disconnect Prisma on process termination
if (typeof process !== "undefined") {
  process.on("beforeExit", async () => {
    await prisma.$disconnect();
  });

  process.on("SIGINT", async () => {
    await prisma.$disconnect();
    process.exit(0);
  });

  process.on("SIGTERM", async () => {
    await prisma.$disconnect();
    process.exit(0);
  });
}

export const sanitizeFullTextSearch = (search: string) => {
  return search.replace(/[*+\-()~@%<>!=?:]/g, "").trim();
};
```

**Variables d'environnement à ajouter** :

```bash
# Railway - Database Pool Configuration
DATABASE_POOL_SIZE=10  # Ajuster selon votre plan Railway (10 pour starter, 50+ pour pro)
```

---

### 🟡 Problème 2.2 : Pas de healthcheck de la base de données

**Fichier** : Créer `apps/web/app/api/health/db/route.ts`

**Correction proposée** :

```typescript
import { prisma } from "@traaaction/prisma";
import { NextResponse } from "next/server";

export async function GET() {
  try {
    // Simple query to check DB connection
    await prisma.$queryRaw`SELECT 1`;
    
    return NextResponse.json(
      {
        status: "healthy",
        database: "connected",
        timestamp: new Date().toISOString(),
      },
      { status: 200 }
    );
  } catch (error) {
    console.error("Database health check failed:", error);
    
    return NextResponse.json(
      {
        status: "unhealthy",
        database: "disconnected",
        error: error instanceof Error ? error.message : "Unknown error",
        timestamp: new Date().toISOString(),
      },
      { status: 503 }
    );
  }
}
```

---

## 3. API TRANSACTION & CORS

### 🔴 Problème 3.1 : CORS trop permissif

**Fichier** : `apps/web/lib/api/cors.ts`

**Problème actuel** :
```typescript
export const COMMON_CORS_HEADERS = new Headers({
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
});
```

**Risques** :
- Permet les requêtes depuis n'importe quelle origine
- Risque de CSRF
- Non conforme aux bonnes pratiques de sécurité

**Correction proposée** :

```typescript
import { NextRequest } from "next/server";

// Allowed origins for CORS (production)
const ALLOWED_ORIGINS = [
  process.env.NEXT_PUBLIC_APP_DOMAIN ? `https://${process.env.NEXT_PUBLIC_APP_DOMAIN}` : null,
  process.env.NEXT_PUBLIC_PARTNERS_DOMAIN ? `https://${process.env.NEXT_PUBLIC_PARTNERS_DOMAIN}` : null,
  "https://traaaction.com",
  "https://app.traaaction.com",
  "https://partners.traaaction.com",
  "https://api.traaaction.com",
].filter(Boolean) as string[];

// Development origins
const DEV_ORIGINS = [
  "http://localhost:8888",
  "http://localhost:3000",
  "http://127.0.0.1:8888",
];

export function getCorsHeaders(req: NextRequest): Headers {
  const origin = req.headers.get("origin");
  const isDevelopment = process.env.NODE_ENV === "development";
  
  const allowedOrigins = isDevelopment 
    ? [...ALLOWED_ORIGINS, ...DEV_ORIGINS]
    : ALLOWED_ORIGINS;

  // Validate origin
  const isValidOrigin = origin && allowedOrigins.some(
    (allowed) => origin === allowed || origin.endsWith(`.${allowed.replace("https://", "")}`)
  );

  const headers = new Headers({
    "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Authorization, X-API-Key",
    "Access-Control-Max-Age": "86400", // 24 hours
  });

  if (isValidOrigin) {
    headers.set("Access-Control-Allow-Origin", origin);
    headers.set("Access-Control-Allow-Credentials", "true");
  } else if (isDevelopment) {
    // In development, allow all origins but log a warning
    console.warn(`[CORS] Unauthorized origin: ${origin}`);
    headers.set("Access-Control-Allow-Origin", origin || "*");
  } else {
    // In production, reject unauthorized origins
    console.error(`[CORS] Blocked origin: ${origin}`);
  }

  return headers;
}

// Legacy export for backward compatibility (deprecated)
export const COMMON_CORS_HEADERS = new Headers({
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
});
```

**Mise à jour des endpoints** :

Modifier `apps/web/app/(ee)/api/track/sale/client/route.ts` :

```typescript
import { getCorsHeaders } from "@/lib/api/cors";

export const POST = withPublishableKey(
  async ({ req, workspace }) => {
    // ... existing code ...
    
    return NextResponse.json(response, { 
      headers: getCorsHeaders(req) 
    });
  },
  // ... rest of config
);

export const OPTIONS = (req: NextRequest) => {
  return new Response(null, {
    status: 204,
    headers: getCorsHeaders(req),
  });
};
```

---

### 🟡 Problème 3.2 : Gestion d'erreurs transaction - amélioration du logging

**Fichier** : `apps/web/lib/api/conversions/track-sale.ts`

**Problème actuel** :
- Bonne gestion d'erreurs mais pas de contexte suffisant pour le debugging en production
- Pas de correlation ID pour tracer les transactions

**Correction proposée** :

Ajouter un middleware de logging avec correlation ID :

Créer `apps/web/lib/api/middleware/request-context.ts` :

```typescript
import { nanoid } from "nanoid";
import { NextRequest } from "next/server";

export interface RequestContext {
  requestId: string;
  timestamp: string;
  path: string;
  method: string;
  workspaceId?: string;
  userId?: string;
}

export function createRequestContext(req: NextRequest, workspaceId?: string, userId?: string): RequestContext {
  return {
    requestId: nanoid(16),
    timestamp: new Date().toISOString(),
    path: req.nextUrl.pathname,
    method: req.method,
    workspaceId,
    userId,
  };
}

export function logTransactionError(
  context: RequestContext,
  error: Error,
  additionalData?: Record<string, unknown>
) {
  const logData = {
    ...context,
    error: {
      message: error.message,
      stack: process.env.NODE_ENV === "development" ? error.stack : undefined,
      name: error.name,
    },
    ...additionalData,
  };

  console.error(`[Transaction Error] ${context.requestId}:`, logData);
  
  // Send to Axiom if available
  if (typeof window === "undefined") {
    const { logger } = require("@/lib/axiom/server");
    logger.error(`Transaction failed: ${error.message}`, logData);
  }
}
```

Modifier `apps/web/lib/api/conversions/track-sale.ts` :

```typescript
import { createRequestContext, logTransactionError } from "../middleware/request-context";

export const trackSale = async ({
  // ... existing params
  workspace,
}: TrackSaleParams) => {
  const context = createRequestContext(
    req, // Pass request if available
    workspace.id,
    undefined // userId if available
  );

  try {
    // ... existing code ...
    
    // Add requestId to response for client tracking
    return {
      ...trackSaleResponse,
      requestId: context.requestId, // Add to response schema
    };
  } catch (error) {
    logTransactionError(
      context,
      error instanceof Error ? error : new Error(String(error)),
      {
        customerExternalId,
        amount,
        currency,
        invoiceId,
      }
    );
    throw error;
  }
};
```

---

## 4. PRÉPARATION SDK

### 🟡 Problème 4.1 : Pas d'export centralisé des types

**Fichier** : Créer `packages/api-types/index.ts`

**Correction proposée** :

Créer un nouveau package pour les types API :

**Structure** :
```
packages/
  api-types/
    package.json
    index.ts
    src/
      transactions.ts
      errors.ts
      common.ts
    tsconfig.json
```

**`packages/api-types/package.json`** :

```json
{
  "name": "@traaaction/api-types",
  "version": "1.0.0",
  "main": "./index.ts",
  "types": "./index.ts",
  "exports": {
    ".": "./index.ts",
    "./transactions": "./src/transactions.ts",
    "./errors": "./src/errors.ts"
  },
  "dependencies": {
    "zod": "^3.22.4"
  },
  "devDependencies": {
    "@types/node": "^18.11.9",
    "typescript": "^5.4.4"
  }
}
```

**`packages/api-types/src/transactions.ts`** :

```typescript
import { z } from "zod";

/**
 * Sale Transaction Request
 * 
 * @example
 * ```typescript
 * const sale: TrackSaleRequest = {
 *   customerExternalId: "user_123",
 *   amount: 4999, // $49.99 in cents
 *   currency: "usd",
 *   eventName: "Subscription Purchase",
 *   paymentProcessor: "stripe",
 *   invoiceId: "inv_abc123",
 *   metadata: { plan: "pro" }
 * };
 * ```
 */
export const TrackSaleRequestSchema = z.object({
  customerExternalId: z.string().min(1).max(100),
  amount: z.number().int().min(0),
  currency: z.string().default("usd"),
  eventName: z.string().max(255).optional().default("Purchase"),
  paymentProcessor: z.enum(["stripe", "shopify", "polar", "paddle", "revenuecat", "custom"]).default("custom"),
  invoiceId: z.string().nullish(),
  metadata: z.record(z.unknown()).nullish(),
  customerName: z.string().max(100).nullish(),
  customerEmail: z.string().email().max(100).nullish(),
  customerAvatar: z.string().nullish(),
  clickId: z.string().nullish(),
  leadEventName: z.string().nullish(),
});

export type TrackSaleRequest = z.infer<typeof TrackSaleRequestSchema>;

/**
 * Sale Transaction Response
 */
export const TrackSaleResponseSchema = z.object({
  requestId: z.string().optional(), // Correlation ID
  eventName: z.string(),
  customer: z.object({
    id: z.string(),
    name: z.string().nullable(),
    email: z.string().nullable(),
    avatar: z.string().nullable(),
    externalId: z.string().nullable(),
  }).nullable(),
  sale: z.object({
    amount: z.number(),
    currency: z.string(),
    paymentProcessor: z.string(),
    invoiceId: z.string().nullable(),
    metadata: z.record(z.unknown()).nullable(),
  }).nullable(),
});

export type TrackSaleResponse = z.infer<typeof TrackSaleResponseSchema>;
```

**`packages/api-types/src/errors.ts`** :

```typescript
import { z } from "zod";

/**
 * API Error Response
 */
export const ApiErrorSchema = z.object({
  error: z.object({
    code: z.enum([
      "bad_request",
      "unauthorized",
      "forbidden",
      "exceeded_limit",
      "not_found",
      "conflict",
      "unprocessable_entity",
      "rate_limit_exceeded",
      "internal_server_error",
    ]),
    message: z.string(),
    doc_url: z.string().optional(),
  }),
});

export type ApiError = z.infer<typeof ApiErrorSchema>;
```

**`packages/api-types/index.ts`** :

```typescript
/**
 * @traaaction/api-types
 * 
 * Shared TypeScript types and Zod schemas for Traaaction API
 * 
 * Use this package in your SDKs to ensure type safety and consistency
 */

// Transactions
export * from "./src/transactions";

// Errors
export * from "./src/errors";

// Common types
export type { 
  TrackSaleRequest,
  TrackSaleResponse,
  ApiError,
} from "./src/transactions";
```

**Mettre à jour `apps/web/lib/zod/schemas/sales.ts`** pour utiliser les types exportés :

```typescript
// Re-export from api-types package for backward compatibility
export { 
  TrackSaleRequestSchema as trackSaleRequestSchema,
  TrackSaleResponseSchema as trackSaleResponseSchema,
} from "@traaaction/api-types";
```

---

### 🟡 Problème 4.2 : Format de réponse API non standardisé

**Fichier** : `apps/web/lib/api/utils/response-format.ts`

**Correction proposée** :

Créer un format de réponse standardisé :

```typescript
import { NextResponse } from "next/server";
import { nanoid } from "nanoid";

export interface ApiResponse<T = unknown> {
  success: boolean;
  data?: T;
  error?: {
    code: string;
    message: string;
    doc_url?: string;
  };
  requestId?: string;
  timestamp: string;
}

export function createSuccessResponse<T>(
  data: T,
  status: number = 200,
  requestId?: string
): NextResponse<ApiResponse<T>> {
  return NextResponse.json(
    {
      success: true,
      data,
      requestId: requestId || nanoid(16),
      timestamp: new Date().toISOString(),
    },
    { status }
  );
}

export function createErrorResponse(
  error: {
    code: string;
    message: string;
    doc_url?: string;
  },
  status: number = 500,
  requestId?: string
): NextResponse<ApiResponse> {
  return NextResponse.json(
    {
      success: false,
      error,
      requestId: requestId || nanoid(16),
      timestamp: new Date().toISOString(),
    },
    { status }
  );
}
```

**Mettre à jour les endpoints pour utiliser ce format** (optionnel, pour cohérence future) :

```typescript
// Example: apps/web/app/(ee)/api/track/sale/route.ts
import { createSuccessResponse } from "@/lib/api/utils/response-format";

export const POST = withWorkspace(
  async ({ req, workspace }) => {
    // ... existing code ...
    
    return createSuccessResponse(response, 201);
  },
  // ... rest
);
```

---

## 📊 CHECKLIST DE DÉPLOIEMENT

### Avant le déploiement sur Railway

- [ ] **Variables d'environnement** :
  - [ ] `DATABASE_URL` configuré avec SSL
  - [ ] `DATABASE_POOL_SIZE` défini (10 pour starter, 50+ pour pro)
  - [ ] `NEXTAUTH_SECRET` généré (32+ caractères)
  - [ ] `NEXTAUTH_URL` pointant vers votre domaine Railway
  - [ ] `NEXT_PUBLIC_APP_DOMAIN` configuré

- [ ] **Configuration Railway** :
  - [ ] Healthcheck configuré : `GET /api/health/db`
  - [ ] Port automatique (Railway gère `PORT`)
  - [ ] Build command : `pnpm build`
  - [ ] Start command : `pnpm start`

- [ ] **Base de données** :
  - [ ] SSL activé dans `DATABASE_URL` (ajouter `?ssl=true&sslmode=require`)
  - [ ] Pool de connexion configuré
  - [ ] Test de connexion réussi

- [ ] **Sécurité** :
  - [ ] CORS configuré avec origines autorisées
  - [ ] Variables sensibles dans Railway Secrets (pas dans le code)

- [ ] **Monitoring** :
  - [ ] Axiom/Logging configuré
  - [ ] Healthcheck fonctionnel
  - [ ] Alertes configurées

---

## 🚀 PLAN D'IMPLÉMENTATION

### Phase 1 : Critiques (À faire immédiatement)
1. ✅ Configuration Prisma avec pool de connexion
2. ✅ CORS sécurisé
3. ✅ Validation des variables d'environnement

### Phase 2 : Importants (Cette semaine)
4. ✅ Healthcheck base de données
5. ✅ Amélioration du logging avec correlation ID
6. ✅ Export centralisé des types

### Phase 3 : Améliorations (Prochain sprint)
7. ✅ Format de réponse standardisé
8. ✅ Documentation API pour SDKs
9. ✅ Tests d'intégration pour les transactions

---

## 📝 NOTES ADDITIONNELLES

### Railway-Specific Recommendations

1. **Connection Pooling** :
   - Railway MySQL a une limite de connexions selon le plan
   - Starter : ~10 connexions simultanées
   - Pro : ~50+ connexions simultanées
   - Configurer `DATABASE_POOL_SIZE` en conséquence

2. **Healthchecks** :
   - Railway utilise les healthchecks pour redémarrer les services
   - Configurer : `GET /api/health/db` avec timeout de 5s

3. **Environment Variables** :
   - Utiliser Railway Secrets pour les variables sensibles
   - Ne jamais commiter `.env` dans Git

4. **Build Optimization** :
   - Railway cache `node_modules` entre les builds
   - Utiliser `pnpm` pour de meilleures performances

---

## 🔗 RESSOURCES

- [Railway Documentation](https://docs.railway.app)
- [Prisma Connection Pooling](https://www.prisma.io/docs/guides/performance-and-optimization/connection-management)
- [Next.js Production Deployment](https://nextjs.org/docs/deployment)
- [CORS Best Practices](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)

---

**Auteur** : Audit technique backend  
**Date** : Décembre 2024  
**Version** : 1.0
