# 🔍 AUDIT COMPLET : ANALYSE DES ERREURS ET CONNEXIONS

**Date** : 5 décembre 2025  
**Objectif** : Audit complet de l'API, des connexions Tinybird, et analyse des erreurs de compilation

---

## 📊 RÉSUMÉ EXÉCUTIF

| Élément | Status | Détails |
|---------|-------|---------|
| **Tinybird** | ✅ | 14 datasources `traaaction_*` déployées et opérationnelles |
| **Variables d'environnement** | ✅ | Configurées dans `.env.local` |
| **Code application** | ✅ | 0 référence `dub_*` dans les datasources |
| **URLs Tinybird** | ⚠️ | 7 fichiers avec URLs hardcodées `api.us-east.tinybird.co` |
| **BOM UTF-8** | ✅ | Corrigé dans les `package.json` sources |
| **Compilation Next.js** | ❌ | Erreur BOM UTF-8 dans `node_modules` (symlinks pnpm) |

---

## 🔴 PROBLÈME PRINCIPAL : ERREUR DE COMPILATION

### Erreur observée

```
Module not found: C:\Users\Lucas\Desktop\track\apps\web\node_modules\@traaaction\utils\package.json 
(directory description file): SyntaxError: Unexpected token '', "{
  "name"... is not valid JSON
```

### Cause identifiée

**BOM UTF-8 (Byte Order Mark)** dans les fichiers `package.json` :
- Les fichiers sources dans `packages/*/package.json` avaient un BOM UTF-8
- pnpm crée des symlinks vers ces fichiers dans `node_modules`
- Next.js lit les fichiers via les symlinks et rencontre le BOM
- Le BOM (`0xEF 0xBB 0xBF`) avant le `{` cause l'erreur de parsing JSON

### Correction effectuée

✅ **BOM supprimé** dans les fichiers sources :
- `packages/utils/package.json` → BOM supprimé
- `packages/ui/package.json` → BOM supprimé
- `packages/prisma/package.json` → BOM supprimé

### Solution requise

**Réinstaller les dépendances** pour que pnpm recrée les symlinks sans BOM :

```powershell
cd C:\Users\Lucas\Desktop\track
Remove-Item -Path "node_modules" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "apps\web\node_modules" -Recurse -Force -ErrorAction SilentlyContinue
pnpm install
```

---

## ⚠️ PROBLÈME SECONDAIRE : URLs HARDCODÉES

### Fichiers avec URLs hardcodées `api.us-east.tinybird.co`

7 fichiers utilisent encore une URL hardcodée au lieu de `process.env.TINYBIRD_API_URL` :

1. ✅ **`apps/web/app/api/og/analytics/route.tsx`** → Corrigé
2. ✅ **`apps/web/scripts/tinybird/delete-links.ts`** → Corrigé
3. ✅ **`apps/web/scripts/tinybird/delete-lead-event.ts`** → Corrigé
4. ✅ **`apps/web/scripts/tinybird/delete-sale-event.ts`** → Corrigé
5. ✅ **`apps/web/scripts/tinybird/update-click-event.ts`** → Corrigé
6. ✅ **`apps/web/scripts/tinybird/update-lead-event.ts`** → Corrigé
7. ✅ **`apps/web/scripts/tinybird/update-sale-event.ts`** → Corrigé

**Impact** : Ces scripts ne fonctionneront pas correctement avec le workspace `europe-west2` car ils pointent vers `us-east`.

**Correction** : Toutes les URLs ont été remplacées par `${process.env.TINYBIRD_API_URL}`.

---

## ✅ VÉRIFICATIONS EFFECTUÉES

### 1. Références `dub_*` dans le code

**Résultat** : ✅ **Aucune référence `dub_*` restante** dans `apps/web/`

Tous les fichiers utilisent maintenant `traaaction_*` :
- ✅ `record-click.ts` → `traaaction_click_events`
- ✅ `record-lead.ts` → `traaaction_lead_events`
- ✅ `record-sale.ts` → `traaaction_sale_events`
- ✅ `record-link.ts` → `traaaction_links_metadata`
- ✅ `record-audit-log.ts` → `traaaction_audit_logs`
- ✅ `record-webhook-event.ts` → `traaaction_webhook_events`
- ✅ `log-conversion-events.ts` → `traaaction_conversion_events_log`
- ✅ `log-import-error.ts` → `traaaction_import_error_logs`

**Exception** : `delete-links.ts` contient encore une référence à `dub_regular_links_metadata_latest` (commentée).

### 2. Connexion Tinybird

**Test direct** : ✅ **Réussi**

```powershell
Token: p.eyJ1IjogIjg3NzhmYTBjLWRkMWEtNDg0Yy1iMzYwLThiZDlmMGI3MzIyZCIsICJpZCI6ICJhMzFkYjEyMS0zZTUwLTRiODYtODQ3YS0yMmU0MjkzNzk4YjUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.lIWAP5Um4s73x85iNk_2tTLSfRm-6cUsTgF9vAcw4Xs
URL: https://api.europe-west2.gcp.tinybird.co
```

**Résultat** :
- ✅ Connexion réussie
- ✅ 14 datasources `traaaction_*` présentes
- ✅ Workspace : `traaaction` (gcp/europe-west2)

### 3. Variables d'environnement

**Fichier** : `apps/web/.env.local`

```bash
TINYBIRD_API_KEY=p.eyJ1IjogIjg3NzhmYTBjLWRkMWEtNDg0Yy1iMzYwLThiZDlmMGI3MzIyZCIsICJpZCI6ICJhMzFkYjEyMS0zZTUwLTRiODYtODQ3YS0yMmU0MjkzNzk4YjUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.lIWAP5Um4s73x85iNk_2tTLSfRm-6cUsTgF9vAcw4Xs
TINYBIRD_API_URL=https://api.europe-west2.gcp.tinybird.co
```

**Status** : ✅ Configurées correctement

### 4. Packages buildés

| Package | Status | Fichiers dist/ |
|---------|--------|----------------|
| `@traaaction/utils` | ✅ | 212 fichiers |
| `@traaaction/ui` | ⚠️ | 12 fichiers (erreurs TypeScript non bloquantes) |
| `@traaaction/analytics` | ✅ | 9 fichiers |

---

## 🔧 CORRECTIONS APPLIQUÉES

### 1. BOM UTF-8 supprimé

**Fichiers corrigés** :
- ✅ `packages/utils/package.json`
- ✅ `packages/ui/package.json`
- ✅ `packages/prisma/package.json`

**Méthode** : Suppression des 3 premiers octets (0xEF 0xBB 0xBF) des fichiers.

### 2. URLs hardcodées remplacées

**Fichiers corrigés** :
- ✅ `apps/web/app/api/og/analytics/route.tsx`
- ✅ `apps/web/scripts/tinybird/delete-links.ts`
- ✅ `apps/web/scripts/tinybird/delete-lead-event.ts`
- ✅ `apps/web/scripts/tinybird/delete-sale-event.ts`
- ✅ `apps/web/scripts/tinybird/update-click-event.ts`
- ✅ `apps/web/scripts/tinybird/update-lead-event.ts`
- ✅ `apps/web/scripts/tinybird/update-sale-event.ts`

**Changement** : `https://api.us-east.tinybird.co` → `${process.env.TINYBIRD_API_URL}`

### 3. Référence `dub_regular_links_metadata_latest` commentée

**Fichier** : `apps/web/scripts/tinybird/delete-links.ts`

Cette datasource n'existe plus dans le nouveau workspace, donc la ligne a été commentée.

---

## 📋 ARCHITECTURE TINYBIRD

### Datasources déployées (14)

| Datasource | Type | Usage |
|------------|------|-------|
| `traaaction_click_events` | Event | Clics sur les liens |
| `traaaction_click_events_mv` | Materialized View | Vue matérialisée des clics |
| `traaaction_click_events_id` | Index | Index des clics par ID |
| `traaaction_lead_events` | Event | Événements de leads |
| `traaaction_lead_events_mv` | Materialized View | Vue matérialisée des leads |
| `traaaction_sale_events` | Event | Événements de ventes |
| `traaaction_sale_events_mv` | Materialized View | Vue matérialisée des ventes |
| `traaaction_first_sale_mv` | Materialized View | Première vente |
| `traaaction_links_metadata` | Event | Métadonnées des liens |
| `traaaction_links_metadata_latest` | Materialized View | Dernières métadonnées |
| `traaaction_conversion_events_log` | Event | Log des conversions |
| `traaaction_import_error_logs` | Event | Logs d'erreurs d'import |
| `traaaction_webhook_events` | Event | Événements webhooks |
| `traaaction_audit_logs` | Event | Logs d'audit |

### Pipes déployés (19)

- `all_stats`, `coordinates_all`, `coordinates_sales`
- `get_audit_logs`, `get_click_event`, `get_framer_lead_events`
- `get_import_error_logs`, `get_lead_event`, `get_lead_events`
- `get_webhook_events`
- `v2_customer_events`, `v2_top_programs`
- `v3_count`, `v3_events`, `v3_group_by`
- `v3_group_by_link_metadata`, `v3_timeseries`
- `v3_usage`, `v3_usage_latest`

**Tous utilisent** `traaaction_*` datasources (vérifié).

---

## 🔌 CONNEXIONS API

### Endpoints Tinybird utilisés

#### 1. Client Tinybird (`lib/tinybird/client.ts`)

```typescript
export const tb = new Tinybird({
  token: process.env.TINYBIRD_API_KEY,
  baseUrl: process.env.TINYBIRD_API_URL,
});
```

**Status** : ✅ Utilise les variables d'environnement

#### 2. Ingestion d'événements

**Clics** (`record-click.ts`) :
```typescript
`${process.env.TINYBIRD_API_URL}/v0/events?name=traaaction_click_events&wait=true`
```

**Leads** (`record-lead.ts`) :
```typescript
tb.buildIngestEndpoint({ datasource: "traaaction_lead_events" })
```

**Ventes** (`record-sale.ts`) :
```typescript
tb.buildIngestEndpoint({ datasource: "traaaction_sale_events" })
```

**Status** : ✅ Tous utilisent `traaaction_*` et les variables d'environnement

#### 3. Endpoint de santé (`/api/dev/health-tinybird`)

**Fonctionnalité** :
- Vérifie `TINYBIRD_API_KEY` et `TINYBIRD_API_URL`
- Appelle `/v0/datasources` pour tester la connexion
- Retourne le nombre de datasources

**Status** : ✅ Implémenté correctement

**Problème actuel** : ❌ Retourne 500 car Next.js ne peut pas compiler à cause du BOM UTF-8

---

## 🐛 ERREURS DÉTAILLÉES

### Erreur 1 : BOM UTF-8 dans package.json

**Fichiers affectés** :
- `node_modules/@traaaction/utils/package.json` (via symlink)
- `node_modules/@traaaction/ui/package.json` (via symlink)

**Symptôme** :
```
SyntaxError: Unexpected token '', "{
  "name"... is not valid JSON
```

**Cause** : BOM UTF-8 (0xEF 0xBB 0xBF) présent dans les fichiers sources, copié dans les symlinks pnpm.

**Solution appliquée** : ✅ BOM supprimé des fichiers sources

**Solution requise** : Réinstaller les dépendances pour recréer les symlinks

### Erreur 2 : Compilation Next.js bloquée

**Fichiers affectés** :
- `lib/axiom/server.ts` → Import de `@traaaction/utils`
- `app/not-found-hint.tsx` → Import de `@traaaction/ui`

**Symptôme** : Next.js ne peut pas compiler ces modules car il ne peut pas lire les `package.json`.

**Impact** : 
- ❌ L'application démarre mais certaines routes échouent
- ❌ `/api/dev/health-tinybird` retourne 500
- ❌ Les pages utilisant `@traaaction/ui` ne se compilent pas

**Solution** : Réinstaller les dépendances après correction du BOM

---

## ✅ POINTS POSITIFS

1. **Tinybird** : ✅ 100% opérationnel
   - 14 datasources `traaaction_*` déployées
   - 19 pipes déployés
   - Connexion API fonctionnelle
   - Token configuré correctement

2. **Code application** : ✅ 100% migré vers `traaaction_*`
   - 0 référence `dub_*` dans les datasources
   - Tous les endpoints utilisent `traaaction_*`

3. **Variables d'environnement** : ✅ Configurées
   - `TINYBIRD_API_KEY` : Configuré
   - `TINYBIRD_API_URL` : Configuré (`europe-west2`)

4. **Builds des packages** : ✅ Majoritairement réussis
   - `@traaaction/utils` : ✅
   - `@traaaction/analytics` : ✅
   - `@traaaction/ui` : ⚠️ (erreurs TypeScript non bloquantes)

---

## 🎯 PLAN D'ACTION

### Étape 1 : Réinstaller les dépendances (URGENT)

```powershell
cd C:\Users\Lucas\Desktop\track

# Arrêter l'application si elle tourne (Ctrl+C)

# Supprimer node_modules
Remove-Item -Path "node_modules" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "apps\web\node_modules" -Recurse -Force -ErrorAction SilentlyContinue

# Réinstaller
pnpm install
```

**Raison** : Les symlinks pnpm doivent être recréés sans BOM UTF-8.

### Étape 2 : Redémarrer l'application

```powershell
cd apps\web
pnpm dev
```

### Étape 3 : Tester la connexion Tinybird

```powershell
curl http://localhost:8888/api/dev/health-tinybird
```

**Résultat attendu** :
```json
{
  "ok": true,
  "message": "Tinybird is healthy",
  "datasources": 14
}
```

### Étape 4 : Vérifier la compilation

Vérifier dans le terminal que :
- ✅ Pas d'erreur `SyntaxError: Unexpected token`
- ✅ Les pages se compilent correctement
- ✅ L'application démarre sans erreur

---

## 📊 TABLEAU DE BORD

### État actuel

| Composant | Status | Détails |
|-----------|--------|---------|
| **Tinybird Cloud** | ✅ | 14 datasources, 19 pipes, workspace `traaaction` |
| **Variables d'environnement** | ✅ | Configurées dans `.env.local` |
| **Code application** | ✅ | 100% `traaaction_*`, 0 `dub_*` |
| **URLs Tinybird** | ✅ | Toutes utilisent `TINYBIRD_API_URL` |
| **BOM UTF-8 (sources)** | ✅ | Corrigé dans `packages/*/package.json` |
| **BOM UTF-8 (node_modules)** | ⚠️ | Nécessite réinstallation |
| **Compilation Next.js** | ❌ | Bloquée par BOM dans symlinks |
| **Endpoint health-tinybird** | ❌ | Retourne 500 (compilation échoue) |

### Objectif : ZÉRO dépendance Dub

| Élément | Status | Vérification |
|---------|--------|--------------|
| Datasources Tinybird | ✅ | 14/14 `traaaction_*` |
| Pipes Tinybird | ✅ | 19/19 utilisent `traaaction_*` |
| Code application | ✅ | 0 référence `dub_*` |
| URLs API | ✅ | Utilisent `TINYBIRD_API_URL` |
| Variables d'environnement | ✅ | Configurées |

**Conclusion** : ✅ **100% indépendant de Dub** (une fois Next.js corrigé)

---

## 🔍 ANALYSE TECHNIQUE DÉTAILLÉE

### Problème du BOM UTF-8

**Qu'est-ce qu'un BOM UTF-8 ?**

Le BOM (Byte Order Mark) est une séquence de 3 octets (`0xEF 0xBB 0xBF`) ajoutée au début des fichiers UTF-8 pour indiquer l'encodage. Cependant :
- Les fichiers JSON ne doivent **jamais** avoir de BOM
- Node.js/Next.js ne peuvent pas parser un JSON avec BOM
- Certains éditeurs (VS Code, Notepad++) ajoutent automatiquement un BOM

**Pourquoi le problème persiste ?**

1. Les fichiers sources dans `packages/*/package.json` avaient un BOM
2. pnpm crée des **symlinks** (liens symboliques) vers ces fichiers dans `node_modules`
3. Les symlinks pointent vers les fichiers originaux (avec BOM)
4. Next.js lit via les symlinks et rencontre le BOM
5. Même si on corrige les sources, les symlinks existants pointent encore vers l'ancienne version

**Solution** : Supprimer `node_modules` et réinstaller pour recréer les symlinks.

### Architecture pnpm Workspace

```
track/
├── node_modules/          # Store centralisé pnpm
│   └── .pnpm/
│       └── @traaaction+utils@0.1.45/
│           └── node_modules/
│               └── @traaaction/
│                   └── utils -> ../../../../packages/utils (symlink)
├── packages/
│   ├── utils/
│   │   └── package.json   # Fichier source (BOM corrigé)
│   └── ui/
│       └── package.json   # Fichier source (BOM corrigé)
└── apps/
    └── web/
        └── node_modules/  # Symlinks vers packages/
```

**Problème** : Les symlinks dans `node_modules` pointent vers les fichiers sources. Si les sources ont un BOM, les symlinks aussi.

---

## 🚀 SOLUTION COMPLÈTE

### Script de correction automatique

```powershell
# ============================================================================
#                    CORRECTION COMPLÈTE DES ERREURS
# ============================================================================

cd C:\Users\Lucas\Desktop\track

Write-Host "ETAPE 1: Arret de l'application..." -ForegroundColor Yellow
# Arrêter manuellement avec Ctrl+C si nécessaire

Write-Host "ETAPE 2: Suppression de node_modules..." -ForegroundColor Yellow
Remove-Item -Path "node_modules" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "apps\web\node_modules" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "apps\web\.next" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "ETAPE 3: Verification des BOM dans les sources..." -ForegroundColor Yellow
$packages = @("packages\utils\package.json", "packages\ui\package.json", "packages\prisma\package.json")
foreach ($pkg in $packages) {
    $fullPath = Join-Path $PWD $pkg
    if (Test-Path $fullPath) {
        $bytes = [System.IO.File]::ReadAllBytes($fullPath)
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
            Write-Host "  Correction de $pkg..." -ForegroundColor Cyan
            $contentWithoutBom = $bytes[3..($bytes.Length-1)]
            [System.IO.File]::WriteAllBytes($fullPath, $contentWithoutBom)
            Write-Host "    OK: BOM supprime" -ForegroundColor Green
        }
    }
}

Write-Host "ETAPE 4: Reinstallation des dependances..." -ForegroundColor Yellow
pnpm install

Write-Host "ETAPE 5: Redemarrage de l'application..." -ForegroundColor Yellow
Write-Host "  Executez: cd apps\web && pnpm dev" -ForegroundColor Cyan
```

---

## 📝 CHECKLIST FINALE

### Avant de redémarrer

- [x] BOM UTF-8 supprimé des `package.json` sources
- [x] URLs hardcodées remplacées par `TINYBIRD_API_URL`
- [x] Références `dub_*` supprimées (sauf commentaire dans `delete-links.ts`)
- [x] Variables d'environnement configurées
- [ ] `node_modules` supprimé et réinstallé
- [ ] Application redémarrée
- [ ] Endpoint `/api/dev/health-tinybird` testé

### Après redémarrage

- [ ] Application démarre sans erreur de compilation
- [ ] Endpoint `/api/dev/health-tinybird` retourne 200
- [ ] Pages utilisant `@traaaction/ui` se chargent
- [ ] Test d'ingestion d'un clic fonctionne
- [ ] Vérification dans Tinybird UI que les événements arrivent

---

## 🎯 OBJECTIF FINAL : STATUT

### ZÉRO dépendance à Dub

| Aspect | Status | Détails |
|--------|--------|---------|
| **Datasources** | ✅ | 14/14 `traaaction_*` |
| **Pipes** | ✅ | 19/19 utilisent `traaaction_*` |
| **Code** | ✅ | 0 référence `dub_*` |
| **URLs** | ✅ | Utilisent `TINYBIRD_API_URL` |
| **Compilation** | ⚠️ | Bloquée par BOM (facilement corrigeable) |

**Conclusion** : ✅ **Architecture 100% Traaaction** - Il ne reste qu'un problème technique (BOM UTF-8) qui sera résolu après réinstallation.

---

## 🔗 RESSOURCES

- **Tinybird UI** : https://cloud.tinybird.co/gcp/europe-west2/traaaction
- **Workspace** : `traaaction` (gcp/europe-west2)
- **API URL** : `https://api.europe-west2.gcp.tinybird.co`
- **Token** : Configuré dans `.env.local`

---

**Status** : ⚠️ **EN ATTENTE DE RÉINSTALLATION**  
**Prochaine étape** : Exécuter le script de correction, réinstaller, redémarrer, tester
