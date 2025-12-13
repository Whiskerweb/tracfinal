# 🔧 RÉSOLUTION : Port 8888 déjà utilisé

**Problème** : `Error: listen EADDRINUSE: address already in use :::8888`

---

## ✅ SOLUTION 1 : Arrêter manuellement les processus Node.js

### Via le Gestionnaire des tâches

1. **Ouvrir le Gestionnaire des tâches** :
   - Appuyez sur `Ctrl + Shift + Esc`
   - Ou `Ctrl + Alt + Suppr` → Gestionnaire des tâches

2. **Trouver les processus Node.js** :
   - Onglet **"Processus"** ou **"Détails"**
   - Cherchez tous les processus `node.exe`
   - Cliquez droit → **"Terminer la tâche"** sur chacun

3. **Redémarrer l'application** :
   ```powershell
   cd C:\Users\Lucas\Desktop\track\apps\web
   pnpm dev
   ```

---

## ✅ SOLUTION 2 : Utiliser un autre port

Si vous ne pouvez pas arrêter les processus, utilisez un autre port :

### Modifier le port dans `package.json`

Dans `apps/web/package.json`, modifiez la commande `dev` :

```json
{
  "scripts": {
    "dev": "pnpm prisma:generate && pnpm next dev --port 8889"
  }
}
```

Puis redémarrez :
```powershell
cd apps/web
pnpm dev
```

L'application sera accessible sur **http://localhost:8889**

**N'oubliez pas** de mettre à jour l'URL dans vos tests :
```bash
curl http://localhost:8889/api/dev/health-tinybird
```

---

## ✅ SOLUTION 3 : Script PowerShell pour forcer l'arrêt

Exécutez ce script dans PowerShell (en tant qu'administrateur si nécessaire) :

```powershell
# Arrêter tous les processus Node.js
Get-Process -Name "node" -ErrorAction SilentlyContinue | Stop-Process -Force

# Attendre 3 secondes
Start-Sleep -Seconds 3

# Vérifier que le port est libre
$portCheck = Get-NetTCPConnection -LocalPort 8888 -ErrorAction SilentlyContinue
if ($portCheck) {
    Write-Host "Le port est toujours utilise. Arret des processus utilisant le port..." -ForegroundColor Yellow
    $portCheck | ForEach-Object {
        Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 2
}

# Vérification finale
$finalCheck = Get-NetTCPConnection -LocalPort 8888 -ErrorAction SilentlyContinue
if ($finalCheck) {
    Write-Host "ERREUR: Le port 8888 est toujours utilise" -ForegroundColor Red
    Write-Host "Utilisez la SOLUTION 2 (changer de port)" -ForegroundColor Yellow
} else {
    Write-Host "OK: Le port 8888 est libre" -ForegroundColor Green
    Write-Host "Vous pouvez maintenant demarrer l'application avec: cd apps\web && pnpm dev" -ForegroundColor Cyan
}
```

---

## 🧪 TESTER LA CONNEXION TINYBIRD

Une fois l'application démarrée (sur le port 8888 ou 8889), testez :

```bash
# Si port 8888
curl http://localhost:8888/api/dev/health-tinybird

# Si port 8889
curl http://localhost:8889/api/dev/health-tinybird
```

**Résultat attendu** :
```json
{
  "ok": true,
  "message": "Tinybird is healthy",
  "config": {
    "apiUrl": "https://api.europe-west2.gcp.tinybird.co",
    "apiKeyPrefix": "p.eyJ1Ijog..."
  },
  "datasources": 14,
  "timestamp": "2025-12-05T..."
}
```

---

## 📝 NOTES

- **Port 8888** : Port par défaut de l'application
- **Variables d'environnement** : Déjà configurées dans `apps/web/.env.local`
- **Tinybird** : 14 datasources `traaaction_*` déployées et prêtes

---

**Status** : ⚠️ **En attente de libération du port 8888**  
**Prochaine étape** : Arrêter les processus Node.js ou utiliser un autre port

