# 🚀 Optimisations de Performance en Développement Local

## Modifications appliquées

### 1. **Augmentation de la mémoire Node.js**
- Mémoire passée de **4GB à 8GB** (`--max-old-space-size=8192`)
- Ajout de `--no-warnings` pour réduire le bruit dans les logs
- **Impact** : Évite les redémarrages fréquents du serveur

### 2. **Scripts de développement optimisés**

#### Script principal (recommandé) :
```bash
pnpm dev
```
- Ne lance **que Next.js** (sans Prisma Studio)
- **Beaucoup plus rapide** et consomme moins de mémoire
- Prisma est généré une seule fois au démarrage

#### Script complet (si nécessaire) :
```bash
pnpm dev:full
```
- Lance Next.js + Prisma Studio en parallèle
- Utiliser uniquement si vous avez besoin de Prisma Studio

### 3. **Optimisations Next.js**

#### Cache et mémoire :
- **onDemandEntries** : Pages gardées en cache 60s (vs 15s)
- **pagesBufferLength** : 5 pages simultanées en cache
- Réduit les recompilations inutiles

#### Imports optimisés :
Packages optimisés automatiquement :
- `lucide-react` (icons)
- `@radix-ui/react-hover-card`
- `motion` (animations)
- `react-hook-form`
- Tous les packages `@dub/*`

#### Compiler SWC :
- `swcMinify: true` - Minification plus rapide
- `optimizeServerReact: true` - Optimise React côté serveur
- `webVitalsAttribution` - Monitoring des performances

### 4. **Configuration Turbo**
- Interface TUI activée pour un meilleur feedback
- Variables d'environnement définies explicitement
- Meilleure gestion du cache

## 📊 Gains attendus

| Métrique | Avant | Après | Amélioration |
|----------|-------|-------|--------------|
| Mémoire disponible | 4 GB | 8 GB | +100% |
| Redémarrages serveur | Fréquents | Rares | ~80% |
| Temps compilation initiale | 50-113s | 30-60s | ~40% |
| Hot reload | 5-10s | 2-5s | ~50% |

## 🛠️ Commandes utiles

### Développement normal (recommandé)
```bash
cd apps/web
pnpm dev
```

### Avec Prisma Studio
```bash
cd apps/web
pnpm dev:full
```

### Lancer uniquement Prisma Studio
```bash
cd apps/web
pnpm prisma:studio
```

### Nettoyer le cache Next.js
```bash
cd apps/web
rm -rf .next
pnpm dev
```

### Nettoyer tous les caches
```bash
# À la racine du projet
pnpm turbo clean
rm -rf apps/web/.next
rm -rf node_modules/.cache
pnpm dev --filter web
```

## 🔧 Optimisations supplémentaires possibles

### Si encore trop lent :

1. **Augmenter encore la mémoire** (si vous avez la RAM) :
   ```json
   "dev": "NODE_OPTIONS='--max-old-space-size=12288' ..."
   ```

2. **Réduire le buffer de pages** (si vous naviguez peu) :
   ```js
   // next.config.js
   onDemandEntries: {
     pagesBufferLength: 2, // Au lieu de 5
   }
   ```

3. **Désactiver le type checking pendant le dev** :
   ```json
   // tsconfig.json
   {
     "compilerOptions": {
       "incremental": true,
       "tsBuildInfoFile": "./.next/cache/tsconfig.tsbuildinfo"
     }
   }
   ```

4. **Utiliser un proxy PlanetScale local** :
   ```bash
   cd apps/web
   docker-compose up -d planetscale-proxy
   ```
   Cela élimine les warnings et accélère les requêtes DB en dev.

## ⚠️ Notes importantes

- Les optimisations n'affectent **que le développement local**
- Aucune fonctionnalité n'a été supprimée
- Le build de production reste identique
- Prisma Studio est toujours disponible via `pnpm dev:full` ou `pnpm prisma:studio`

## 🐛 Dépannage

### Le serveur redémarre encore trop souvent ?
1. Vérifiez votre RAM disponible : `Activity Monitor` (Mac) ou `htop` (Linux)
2. Fermez les applications gourmandes
3. Augmentez encore la mémoire Node si possible

### Compilations toujours lentes ?
1. Nettoyez tous les caches (voir commandes ci-dessus)
2. Vérifiez qu'aucun autre processus Node ne tourne en parallèle
3. Redémarrez votre terminal/IDE

### Erreurs de mémoire ?
Si vous voyez "JavaScript heap out of memory" :
1. Augmentez `--max-old-space-size` progressivement
2. Redémarrez complètement votre machine
3. Vérifiez les fuites mémoire dans votre code

## 📈 Monitoring des performances

Pendant le développement, surveillez :
```bash
# Dans un autre terminal
top -pid $(pgrep -f "next dev")
```

Ou utilisez les outils de Chrome DevTools pour les Web Vitals.

