#!/bin/bash

# Script pour vérifier les performances du serveur de développement
# Usage: ./check-performance.sh

echo "🔍 Vérification des performances du serveur Next.js..."
echo ""

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. Vérifier la mémoire système disponible
echo "📊 Mémoire système:"
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    TOTAL_RAM=$(sysctl -n hw.memsize | awk '{print $1/1024/1024/1024}')
    FREE_RAM=$(vm_stat | grep "Pages free" | awk '{print $3}' | sed 's/\.//' | awk '{print $1*4096/1024/1024/1024}')
    echo "  RAM totale: ${TOTAL_RAM%.*} GB"
    echo "  RAM libre: ${FREE_RAM%.*} GB"
    
    if (( $(echo "$FREE_RAM < 4" | bc -l) )); then
        echo -e "  ${RED}⚠️  Attention: Moins de 4GB de RAM libre${NC}"
        echo "  Conseil: Fermez quelques applications"
    else
        echo -e "  ${GREEN}✓ RAM suffisante${NC}"
    fi
else
    # Linux
    free -h
fi

echo ""

# 2. Vérifier les processus Node existants
echo "🔄 Processus Node.js en cours:"
NODE_PROCESSES=$(pgrep -f "next dev" | wc -l)
if [ $NODE_PROCESSES -gt 0 ]; then
    echo -e "  ${YELLOW}⚠️  $NODE_PROCESSES processus Next.js détecté(s)${NC}"
    echo "  Si vous relancez le serveur, arrêtez d'abord les anciens processus:"
    echo "  pkill -f 'next dev'"
    ps aux | grep "next dev" | grep -v grep | awk '{print "  PID: "$2" - Mémoire: "$4"%"}'
else
    echo -e "  ${GREEN}✓ Aucun processus Next.js en cours${NC}"
fi

echo ""

# 3. Vérifier la taille du cache Next.js
echo "💾 Cache Next.js:"
if [ -d ".next" ]; then
    CACHE_SIZE=$(du -sh .next 2>/dev/null | awk '{print $1}')
    echo "  Taille du cache: $CACHE_SIZE"
    
    if [ -d ".next/cache" ]; then
        BUILD_CACHE=$(du -sh .next/cache 2>/dev/null | awk '{print $1}')
        echo "  Cache de build: $BUILD_CACHE"
    fi
    
    echo ""
    echo "  Pour nettoyer le cache:"
    echo "  rm -rf .next"
else
    echo -e "  ${YELLOW}Aucun cache trouvé (première exécution)${NC}"
fi

echo ""

# 4. Vérifier node_modules
echo "📦 Dépendances:"
if [ -d "../../node_modules" ]; then
    MODULES_SIZE=$(du -sh ../../node_modules 2>/dev/null | awk '{print $1}')
    echo "  Taille node_modules: $MODULES_SIZE"
else
    echo -e "  ${RED}⚠️  node_modules non trouvé${NC}"
    echo "  Exécutez: pnpm install"
fi

echo ""

# 5. Recommandations
echo "💡 Recommandations:"
echo ""
echo "  Pour un démarrage rapide (recommandé):"
echo -e "  ${GREEN}pnpm dev${NC}"
echo ""
echo "  Avec Prisma Studio:"
echo -e "  ${GREEN}pnpm dev:full${NC}"
echo ""
echo "  Pour nettoyer et redémarrer:"
echo "  rm -rf .next && pnpm dev"
echo ""
echo "  Pour surveiller la mémoire en temps réel:"
echo "  top -pid \$(pgrep -f 'next dev')"
echo ""

# 6. Configuration actuelle
echo "⚙️  Configuration:"
echo "  Mémoire Node.js allouée: 8 GB"
echo "  Port: 8888"
echo "  URL: http://localhost:8888"
echo ""

echo "✅ Vérification terminée!"

