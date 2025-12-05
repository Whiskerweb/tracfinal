# 🚀 Démarrage rapide optimisé

## ⚡ Lancement immédiat (recommandé)

```bash
# Arrêter les anciens processus
pkill -f "next dev"

# Démarrer en mode optimisé
cd apps/web
pnpm dev
```

**C'est tout !** Le serveur sera disponible sur http://localhost:8888

## 📊 Options de démarrage

### 1. Mode standard (le plus rapide) ⚡
```bash
pnpm dev
```
- Next.js uniquement
- Consommation mémoire minimale
- Redémarrages rares
- **Recommandé pour le développement quotidien**

### 2. Mode complet 🔧
```bash
pnpm dev:full
```
- Next.js + Prisma Studio
- Utile si vous devez consulter la base de données
- Plus gourmand en ressources

### 3. Vérifier les performances 📈
```bash
cd apps/web
./check-performance.sh
```
- Affiche l'état de la mémoire
- Détecte les processus en cours
- Donne des recommandations

## 🔥 Si c'est encore lent

### Étape 1 : Nettoyer les caches
```bash
cd apps/web
rm -rf .next
rm -rf ../../node_modules/.cache
```

### Étape 2 : Tuer tous les processus Node
```bash
pkill -f "next dev"
pkill -f "node"
```

### Étape 3 : Redémarrer proprement
```bash
pnpm dev
```

## 🆘 Problèmes courants

### "Server is approaching the used memory threshold"
**Solution :** Fermez des applications ou augmentez encore la mémoire :
```json
// apps/web/package.json
"dev": "NODE_OPTIONS='--max-old-space-size=12288' ..."
```

### Compilation très lente (>60s)
**Solution :**
1. Vérifiez qu'aucun autre process Next.js ne tourne : `ps aux | grep "next dev"`
2. Nettoyez le cache : `rm -rf .next`
3. Redémarrez votre machine

### Port 8888 déjà utilisé
**Solution :**
```bash
lsof -ti:8888 | xargs kill -9
```

## 📝 Ce qui a changé

✅ **Mémoire Node.js** : 4GB → 8GB  
✅ **Cache Next.js** : Optimisé pour garder les pages plus longtemps  
✅ **Imports** : Packages lourds optimisés automatiquement  
✅ **Scripts** : Séparation dev simple / dev complet  
✅ **Turbo** : Meilleure gestion du cache

## 🎯 Résultats attendus

| Avant | Après |
|-------|-------|
| Compilation : 50-113s | Compilation : 30-60s |
| Hot reload : 5-10s | Hot reload : 2-5s |
| Redémarrages : Toutes les 5min | Redémarrages : Rares |
| Mémoire : Saturée | Mémoire : OK |

## 📚 Documentation complète

Voir [OPTIMISATIONS_DEV.md](./OPTIMISATIONS_DEV.md) pour tous les détails.

