# Variables d'environnement pour les performances

## Variables à ajouter dans votre `.env.local` (optionnel)

Ces variables peuvent améliorer encore les performances en développement :

```bash
# Désactive la télémétrie Next.js
NEXT_TELEMETRY_DISABLED=1

# Active le mode turbo (compilation plus rapide)
NEXT_PRIVATE_TURBO_MODE=1

# Désactive les warnings Node.js inutiles
NODE_NO_WARNINGS=1

# Optionnel : Réduit les logs
LOG_LEVEL=error
```

## Comment les appliquer

1. Créez ou éditez le fichier `.env.local` à la racine de `apps/web/`
2. Ajoutez les variables ci-dessus
3. Redémarrez le serveur de développement

## Impact

- **NEXT_TELEMETRY_DISABLED** : Évite l'envoi de données anonymes à Vercel (plus rapide au démarrage)
- **NEXT_PRIVATE_TURBO_MODE** : Force l'utilisation de Turbo mode (déjà activé par défaut)
- **NODE_NO_WARNINGS** : Réduit le bruit dans les logs (déjà géré dans package.json)

## Note

Ces variables sont **optionnelles** - les optimisations principales sont déjà appliquées dans :
- `package.json` (mémoire Node.js)
- `next.config.js` (cache, imports optimisés)
- `turbo.json` (configuration Turbo)

