# 🎯 PLAN D'INDÉPENDANCE TRACKING - TRAAACTION

> **Date** : 5 décembre 2025  
> **Objectif** : Rendre Traaaction 100% indépendant de l'infrastructure Dub  
> **Statut** : En cours

---

## 📊 AUDIT INITIAL

### Ce qui existe actuellement :

✅ **API Endpoints** (Backend)
- ✅ `/api/track/lead` - Track lead conversions
- ✅ `/api/track/sale` - Track sale conversions
- ✅ `/api/track/click` - Track clicks
- ✅ `/api/analytics` - Get analytics data
- ✅ Tous utilisent déjà les variables d'env correctes (TINYBIRD_API_KEY, etc.)

❌ **SDK Client** (Frontend)
- ❌ Utilise `@dub/analytics` v0.0.27 (package NPM externe)
- ❌ Configuré dans `apps/web/app/providers.tsx`
- ❌ Envoie vers `/_proxy/dub` (proxy vers api.dub.co)
- ❌ Domaines hardcodés : `refer.dub.co`, `.dub.co`

🟡 **Assets & CDN**
- 🟡 Référence unique dans `TRACTION_HANDOFF.md` (documentation)
- ✅ Next.config déjà configuré pour domaines Traaaction
- ✅ Images remotePatterns incluent `cdn.traaaction.com`, `assets.traaaction.com`

---

## 🎯 PLAN D'ACTION - 4 PRIORITÉS

### 🚨 PRIORITÉ 1 : Créer @traaaction/analytics (Le SDK Client)

**Objectif** : Fork complet du SDK Dub pour tracking autonome

**Étapes** :
1. ✅ Analyser le repo GitHub dubinc/analytics
2. ⏳ Créer `packages/analytics/` dans le monorepo
3. ⏳ Copier la structure du SDK Dub officiel
4. ⏳ Remplacer toutes les URLs hardcodées par variables d'env
5. ⏳ Renommer package `@dub/analytics` → `@traaaction/analytics`
6. ⏳ Configurer build pour générer script.js standalone

**Fichiers à créer** :
```
packages/analytics/
├── package.json                    # @traaaction/analytics
├── tsconfig.json
├── src/
│   ├── index.ts                   # Export principal
│   ├── react.tsx                  # Component React <Analytics />
│   ├── tracker.ts                 # Logique de tracking
│   ├── config.ts                  # Configuration (API host, domains)
│   └── utils.ts                   # Utilitaires (cookies, etc.)
└── dist/
    ├── index.js                   # Bundle ESM
    ├── index.cjs                  # Bundle CommonJS
    ├── react.js                   # Bundle React
    └── script.js                  # Bundle standalone autonome
```

**Changements clés** :
```typescript
// AVANT (Dub)
const API_HOST = "https://api.dub.co";

// APRÈS (Traaaction)
const API_HOST = 
  process.env.NEXT_PUBLIC_API_HOST || 
  process.env.NEXT_PUBLIC_APP_DOMAIN 
    ? `https://api.${process.env.NEXT_PUBLIC_APP_DOMAIN}`
    : "https://api.traaaction.com";
```

**Variables d'environnement à supporter** :
- `NEXT_PUBLIC_API_HOST` - Override complet de l'API host
- `NEXT_PUBLIC_APP_DOMAIN` - Utilisé pour construire api.{domain}
- `NEXT_PUBLIC_TRACKING_DOMAIN` - Domaine de tracking (défaut: traaaction.com)

---

### 🚨 PRIORITÉ 2 : Vérifier l'API d'Ingestion (Le Récepteur)

**Objectif** : S'assurer que les endpoints API écrivent dans NOTRE Tinybird

**Statut actuel** : ✅ Déjà configuré correctement !

**Endpoints vérifiés** :
- ✅ `apps/web/app/(ee)/api/track/lead/route.ts`
- ✅ `apps/web/app/(ee)/api/track/sale/route.ts`
- ✅ `apps/web/app/api/analytics/route.ts`

**Ce qui est déjà bien** :
- ✅ Utilise `@/lib/tinybird/` pour toutes les opérations
- ✅ Les fonctions `recordLead`, `recordSale` utilisent `TINYBIRD_API_KEY` d'env
- ✅ Logging robuste avec `logTinybirdError()`
- ✅ Wrappers sécurisés (`recordLeadSafe`, `recordSaleSafe`)

**Actions à faire** :
1. ⏳ Ajouter log "Traaaction Event Received" dans chaque endpoint
2. ⏳ Vérifier que les noms de pipes Tinybird correspondent
3. ⏳ Créer un endpoint de debug `/api/dev/track-test`

**Exemple de log à ajouter** :
```typescript
// apps/web/app/(ee)/api/track/lead/route.ts
export const POST = withWorkspace(async ({ req, workspace }) => {
  console.log("[Traaaction] Lead event received", {
    workspace: workspace.slug,
    timestamp: new Date().toISOString(),
  });
  
  // ... reste du code
});
```

---

### 🚨 PRIORITÉ 3 : Remplacer @dub/analytics par @traaaction/analytics

**Fichiers à modifier** :

1. **`apps/web/package.json`**
```json
// AVANT
"@dub/analytics": "^0.0.27",

// APRÈS
"@traaaction/analytics": "workspace:*",
```

2. **`apps/web/app/providers.tsx`**
```typescript
// AVANT
import { Analytics as DubAnalytics } from "@dub/analytics/react";

<DubAnalytics
  apiHost="/_proxy/dub"
  cookieOptions={{
    domain: process.env.VERCEL === "1" ? ".dub.co" : "localhost",
  }}
  domainsConfig={{
    refer: "refer.dub.co",
  }}
/>

// APRÈS
import { Analytics as TraaactionAnalytics } from "@traaaction/analytics/react";

<TraaactionAnalytics
  apiHost={
    process.env.NEXT_PUBLIC_VERCEL_ENV === "production"
      ? "https://api.traaaction.com"
      : "/_proxy/traaaction"
  }
  cookieOptions={{
    domain: process.env.VERCEL === "1" 
      ? ".traaaction.com" 
      : "localhost",
  }}
  domainsConfig={{
    refer: process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN || "traaaction.com",
  }}
/>
```

3. **Autres fichiers utilisant @dub/analytics** :
- `apps/web/lib/actions/verify-workspace-setup.ts`
- `apps/web/guides/*.md` (documentation)

---

### 🚨 PRIORITÉ 4 : Éliminer assets.dub.co

**Résultat du scan** : ✅ Aucune référence critique trouvée !

**Seule référence** : Documentation (`TRACTION_HANDOFF.md`)
- Ligne 108 : Mention TODO pour remplacer assets.dub.co

**Action** : 
- ⏳ Mettre à jour la documentation
- ✅ `next.config.js` déjà configuré pour Traaaction domains
- ✅ Logo constants déjà configurés avec env overrides

**Variables d'environnement assets déjà supportées** :
```bash
NEXT_PUBLIC_APP_LOGO_URL
NEXT_PUBLIC_APP_LOGO_SQUARE_URL
NEXT_PUBLIC_APP_QR_LOGO_URL
NEXT_PUBLIC_APP_WORDMARK_URL
NEXT_PUBLIC_APP_THUMBNAIL_URL
NEXT_PUBLIC_APP_TRUSTED_BADGE_URL
```

---

## 🚀 IMPLÉMENTATION DÉTAILLÉE

### Étape 1 : Créer le Package @traaaction/analytics

#### 1.1 Structure du package

```bash
mkdir -p packages/analytics/src
cd packages/analytics
```

#### 1.2 Créer `packages/analytics/package.json`

```json
{
  "name": "@traaaction/analytics",
  "version": "0.1.0",
  "description": "Client-side tracking SDK for Traaaction analytics",
  "main": "./dist/index.cjs",
  "module": "./dist/index.js",
  "types": "./dist/index.d.ts",
  "exports": {
    ".": {
      "import": "./dist/index.js",
      "require": "./dist/index.cjs",
      "types": "./dist/index.d.ts"
    },
    "./react": {
      "import": "./dist/react.js",
      "require": "./dist/react.cjs",
      "types": "./dist/react.d.ts"
    },
    "./script": "./dist/script.js"
  },
  "scripts": {
    "build": "tsup",
    "dev": "tsup --watch",
    "lint": "tsc --noEmit"
  },
  "keywords": ["analytics", "tracking", "traaaction", "conversion"],
  "license": "AGPL-3.0-or-later",
  "peerDependencies": {
    "react": "^18.0.0 || ^19.0.0"
  },
  "peerDependenciesMeta": {
    "react": {
      "optional": true
    }
  },
  "devDependencies": {
    "@types/react": "^18.3.11",
    "react": "^18.3.1",
    "tsup": "^8.0.1",
    "typescript": "^5.3.3"
  }
}
```

#### 1.3 Créer `packages/analytics/tsconfig.json`

```json
{
  "extends": "../tsconfig/base.json",
  "compilerOptions": {
    "outDir": "./dist",
    "rootDir": "./src",
    "jsx": "react-jsx"
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
```

#### 1.4 Créer `packages/analytics/tsup.config.ts`

```typescript
import { defineConfig } from "tsup";

export default defineConfig([
  // Main package (ESM + CJS)
  {
    entry: ["src/index.ts"],
    format: ["esm", "cjs"],
    dts: true,
    clean: true,
    external: ["react"],
  },
  // React component
  {
    entry: ["src/react.tsx"],
    format: ["esm", "cjs"],
    dts: true,
    external: ["react"],
  },
  // Standalone script (IIFE for browser)
  {
    entry: ["src/script.ts"],
    format: ["iife"],
    globalName: "TraaactionAnalytics",
    minify: true,
    outExtension: () => ({ js: ".js" }),
  },
]);
```

#### 1.5 Créer `packages/analytics/src/config.ts`

```typescript
/**
 * Traaaction Analytics SDK Configuration
 */

export interface TraaactionConfig {
  apiHost: string;
  shortDomain?: string;
  domainsConfig?: {
    refer?: string;
    site?: string;
    outbound?: string[];
  };
  cookieOptions?: {
    domain?: string;
    expires?: Date;
    expiresInDays?: number;
    path?: string;
  };
  attributionModel?: "first-click" | "last-click";
  queryParam?: string;
}

export const DEFAULT_CONFIG: TraaactionConfig = {
  // Traaaction: Use environment variable or default to production API
  apiHost:
    typeof window !== "undefined" && (window as any).__TRAAACTION_API_HOST__
      ? (window as any).__TRAAACTION_API_HOST__
      : "https://api.traaaction.com",
  attributionModel: "last-click",
  queryParam: "via",
  cookieOptions: {
    expiresInDays: 90,
    path: "/",
  },
};

export function getConfig(userConfig: Partial<TraaactionConfig> = {}): TraaactionConfig {
  return {
    ...DEFAULT_CONFIG,
    ...userConfig,
    cookieOptions: {
      ...DEFAULT_CONFIG.cookieOptions,
      ...userConfig.cookieOptions,
    },
    domainsConfig: {
      ...userConfig.domainsConfig,
    },
  };
}
```

#### 1.6 Créer `packages/analytics/src/tracker.ts`

```typescript
/**
 * Traaaction Analytics Tracker
 * Core tracking logic for clicks, leads, and sales
 */

import { TraaactionConfig } from "./config";
import { getCookie, setCookie } from "./utils";

export class TraaactionTracker {
  private config: TraaactionConfig;

  constructor(config: TraaactionConfig) {
    this.config = config;
    this.init();
  }

  private init() {
    // Initialize tracking on page load
    if (typeof window !== "undefined") {
      this.captureReferral();
      this.trackPageView();
    }
  }

  /**
   * Capture referral information from URL params
   */
  private captureReferral() {
    const urlParams = new URLSearchParams(window.location.search);
    const referralParam = this.config.queryParam || "via";
    const referralCode = urlParams.get(referralParam);

    if (referralCode) {
      // Store referral code in cookie
      setCookie("traaaction_ref", referralCode, this.config.cookieOptions);
      console.log("[Traaaction] Referral captured:", referralCode);
    }

    // Also capture dub_id for cross-domain tracking
    const dubId = urlParams.get("dub_id") || getCookie("dub_id");
    if (dubId) {
      setCookie("dub_id", dubId, this.config.cookieOptions);
    }
  }

  /**
   * Track page view / site visit
   */
  private trackPageView() {
    // Only track if we have a valid click ID
    const clickId = getCookie("dub_id");
    if (!clickId) return;

    const data = {
      event: "visit",
      clickId,
      url: window.location.href,
      referrer: document.referrer,
      timestamp: new Date().toISOString(),
    };

    this.sendEvent("/track/visit", data);
  }

  /**
   * Track lead conversion
   */
  public trackLead(data: {
    eventName: string;
    customerExternalId: string;
    customerName?: string;
    customerEmail?: string;
    eventQuantity?: number;
    metadata?: Record<string, any>;
  }) {
    const clickId = getCookie("dub_id");

    const payload = {
      ...data,
      clickId: clickId || "",
      timestamp: new Date().toISOString(),
    };

    console.log("[Traaaction] Tracking lead:", payload);
    return this.sendEvent("/track/lead/client", payload);
  }

  /**
   * Track sale conversion
   */
  public trackSale(data: {
    eventName: string;
    customerExternalId: string;
    amount: number;
    currency?: string;
    customerName?: string;
    customerEmail?: string;
    paymentProcessor?: string;
    invoiceId?: string;
    metadata?: Record<string, any>;
  }) {
    const clickId = getCookie("dub_id");

    const payload = {
      ...data,
      clickId: clickId || "",
      currency: data.currency || "USD",
      timestamp: new Date().toISOString(),
    };

    console.log("[Traaaction] Tracking sale:", payload);
    return this.sendEvent("/track/sale/client", payload);
  }

  /**
   * Send event to Traaaction API
   */
  private async sendEvent(endpoint: string, data: any) {
    try {
      const url = `${this.config.apiHost}${endpoint}`;
      
      const response = await fetch(url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify(data),
      });

      if (!response.ok) {
        throw new Error(`HTTP ${response.status}: ${response.statusText}`);
      }

      const result = await response.json();
      console.log("[Traaaction] Event tracked successfully:", result);
      return result;
    } catch (error) {
      console.error("[Traaaction] Failed to track event:", error);
      throw error;
    }
  }
}
```

#### 1.7 Créer `packages/analytics/src/utils.ts`

```typescript
/**
 * Traaaction Analytics Utilities
 */

interface CookieOptions {
  domain?: string;
  expires?: Date;
  expiresInDays?: number;
  path?: string;
}

export function setCookie(
  name: string,
  value: string,
  options: CookieOptions = {}
) {
  if (typeof document === "undefined") return;

  const {
    domain,
    expires,
    expiresInDays = 90,
    path = "/",
  } = options;

  let cookieString = `${name}=${encodeURIComponent(value)}`;

  // Set expiration
  const expiryDate = expires || new Date(Date.now() + expiresInDays * 24 * 60 * 60 * 1000);
  cookieString += `; expires=${expiryDate.toUTCString()}`;

  // Set path
  cookieString += `; path=${path}`;

  // Set domain
  if (domain) {
    cookieString += `; domain=${domain}`;
  }

  // Set SameSite
  cookieString += `; SameSite=Lax`;

  document.cookie = cookieString;
}

export function getCookie(name: string): string | null {
  if (typeof document === "undefined") return null;

  const matches = document.cookie.match(
    new RegExp(`(?:^|; )${name.replace(/([.$?*|{}()[\]\\/+^])/g, "\\$1")}=([^;]*)`)
  );

  return matches ? decodeURIComponent(matches[1]) : null;
}

export function deleteCookie(name: string, options: CookieOptions = {}) {
  setCookie(name, "", {
    ...options,
    expires: new Date(0),
  });
}
```

#### 1.8 Créer `packages/analytics/src/index.ts`

```typescript
/**
 * @traaaction/analytics
 * Client-side tracking SDK for Traaaction
 */

export { TraaactionTracker } from "./tracker";
export { getConfig, type TraaactionConfig } from "./config";
export { setCookie, getCookie, deleteCookie } from "./utils";

// Export default tracker instance
import { TraaactionTracker } from "./tracker";
import { getConfig, type TraaactionConfig } from "./config";

export function init(config: Partial<TraaactionConfig> = {}) {
  return new TraaactionTracker(getConfig(config));
}
```

#### 1.9 Créer `packages/analytics/src/react.tsx`

```typescript
/**
 * React component for Traaaction Analytics
 */

"use client";

import { useEffect } from "react";
import { init } from "./index";
import { type TraaactionConfig } from "./config";

export interface AnalyticsProps extends Partial<TraaactionConfig> {
  scriptProps?: React.HTMLProps<HTMLScriptElement>;
}

export function Analytics(props: AnalyticsProps) {
  const { scriptProps, ...config } = props;

  useEffect(() => {
    // Initialize tracker on mount
    const tracker = init(config);

    // Expose tracker globally for imperative usage
    if (typeof window !== "undefined") {
      (window as any).traaaction = tracker;
    }
  }, [config]);

  return null;
}

// Export for default import
export default Analytics;
```

#### 1.10 Créer `packages/analytics/src/script.ts`

```typescript
/**
 * Standalone browser script for Traaaction Analytics
 * Can be loaded via <script> tag
 */

import { init } from "./index";
import { type TraaactionConfig } from "./config";

// Auto-initialize with config from window object
if (typeof window !== "undefined") {
  const config: Partial<TraaactionConfig> = (window as any).__TRAAACTION_CONFIG__ || {};
  const tracker = init(config);

  // Expose globally
  (window as any).traaaction = tracker;

  console.log("[Traaaction] Analytics script loaded and initialized");
}
```

---

### Étape 2 : Build et Test du Package

```bash
cd packages/analytics
pnpm install
pnpm build
```

**Fichiers générés** :
- `dist/index.js` - Module ESM
- `dist/index.cjs` - Module CommonJS
- `dist/react.js` - React component
- `dist/script.js` - Standalone script (minifié)

---

### Étape 3 : Héberger le Script Autonome

#### Option A : Via Next.js Public

```bash
cp packages/analytics/dist/script.js apps/web/public/analytics.js
```

Accessible à : `https://app.traaaction.com/analytics.js`

#### Option B : Via CDN (R2/S3)

```bash
# Upload vers Cloudflare R2
aws s3 cp packages/analytics/dist/script.js s3://traaaction-assets/analytics.js --acl public-read
```

Accessible à : `https://assets.traaaction.com/analytics.js`

---

### Étape 4 : Intégration Client

#### Pour les clients Next.js/React :

```tsx
import { Analytics } from "@traaaction/analytics/react";

export default function App() {
  return (
    <div>
      {/* Your app */}
      <Analytics
        apiHost="https://api.traaaction.com"
        domainsConfig={{
          refer: "traaaction.com",
        }}
      />
    </div>
  );
}
```

#### Pour les clients HTML/JS :

```html
<!-- Option 1: Script tag -->
<script src="https://assets.traaaction.com/analytics.js"></script>
<script>
  // Track a lead
  window.traaaction.trackLead({
    eventName: "Sign Up",
    customerExternalId: "user_123",
    customerEmail: "user@example.com",
  });
</script>

<!-- Option 2: Dynamic load -->
<script>
  (function() {
    var script = document.createElement('script');
    script.src = 'https://assets.traaaction.com/analytics.js';
    script.async = true;
    document.head.appendChild(script);
  })();
</script>
```

---

## 📊 RÉSUMÉ DES CHANGEMENTS

### Fichiers à créer (11 nouveaux)
```
packages/analytics/
├── package.json
├── tsconfig.json
├── tsup.config.ts
└── src/
    ├── index.ts
    ├── config.ts
    ├── tracker.ts
    ├── utils.ts
    ├── react.tsx
    └── script.ts

apps/web/public/
└── analytics.js (copie du build)
```

### Fichiers à modifier (3 existants)
```
apps/web/
├── package.json              # Remplacer @dub/analytics
├── app/providers.tsx         # Utiliser @traaaction/analytics
└── next.config.js            # (déjà OK)
```

### Variables d'environnement à ajouter
```bash
# Pour le SDK client
NEXT_PUBLIC_API_HOST="https://api.traaaction.com"
NEXT_PUBLIC_TRACKING_DOMAIN="traaaction.com"

# Pour les assets (optionnel, déjà supporté)
NEXT_PUBLIC_ASSETS_URL="https://assets.traaaction.com"
```

---

## 🎯 CHECKLIST DE VALIDATION

### Phase 1 : Package Creation
- [ ] Créer structure packages/analytics/
- [ ] Installer dépendances (tsup, typescript)
- [ ] Build réussi (pnpm build)
- [ ] Types générés correctement (.d.ts)
- [ ] Script standalone généré et minifié

### Phase 2 : Integration
- [ ] Remplacer @dub/analytics dans package.json
- [ ] Mettre à jour providers.tsx
- [ ] Mettre à jour les guides (docs)
- [ ] Build global réussi (pnpm build --filter web)

### Phase 3 : API Endpoints
- [ ] Ajouter logs "Traaaction Event Received"
- [ ] Vérifier noms de pipes Tinybird
- [ ] Créer endpoint /api/dev/track-test
- [ ] Tester en local

### Phase 4 : Déploiement
- [ ] Copier script.js vers public/ ou S3
- [ ] Configurer CORS si nécessaire
- [ ] Tester chargement script externe
- [ ] Vérifier tracking fonctionne

### Phase 5 : Documentation
- [ ] Créer guide d'intégration client
- [ ] Documenter API du SDK
- [ ] Exemples React + HTML
- [ ] Migration guide depuis Dub

---

## 🚀 ORDRE D'EXÉCUTION RECOMMANDÉ

1. **Aujourd'hui** (2-3h)
   - Créer package @traaaction/analytics
   - Build et test local
   - Intégrer dans providers.tsx

2. **Demain** (1-2h)
   - Ajouter logs API endpoints
   - Créer endpoint de test
   - Tester flux complet

3. **Cette semaine** (1h)
   - Héberger script.js
   - Configurer CDN
   - Documentation client

4. **Plus tard** (optionnel)
   - Créer App Shopify avec nouveau SDK
   - Tests automatisés
   - Monitoring avancé

---

## 📞 SUPPORT & TROUBLESHOOTING

### Problème : Build échoue
```bash
# Nettoyer et réinstaller
cd packages/analytics
rm -rf node_modules dist
pnpm install
pnpm build
```

### Problème : Types non résolus
```bash
# Regénérer les types
cd packages/analytics
pnpm tsc --noEmit
```

### Problème : Script ne charge pas
- Vérifier CORS headers
- Vérifier URL est accessible
- Vérifier console browser pour erreurs

---

**Dernière mise à jour** : 5 décembre 2025  
**Auteur** : Assistant Cursor  
**Status** : Plan créé, prêt pour implémentation
