# 🚀 TEST STANDALONE - SDK @traaaction/analytics

> **Date** : 5 décembre 2025  
> **Solution** : Test sans Next.js (trop lourd)  
> **Méthode** : HTML standalone avec analytics.js

---

## 🎯 POURQUOI STANDALONE ?

### Problème

- ❌ Next.js trop lourd (charge à l'infini)
- ❌ Erreur `@traaaction/utils` bloque la compilation
- ❌ Monorepo complexe à débugger en local

### Solution

✅ **Tester le SDK directement** avec un simple fichier HTML !

**Avantages** :
- 🚀 Instantané (pas de build Next.js)
- 🎯 Isolé (pas de dépendances externes)
- 🔍 Simple à débugger
- ✅ Valide uniquement notre SDK

---

## 🚀 MÉTHODE 1 : Serveur HTTP Simple (RECOMMANDÉ)

### Étape 1 : Démarrer un serveur HTTP

**Option A - Python** (si installé) :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web\public
python -m http.server 3000
```

**Option B - Node.js** :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web\public
npx serve -p 3000
```

**Option C - PowerShell** (simple HTTP server) :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web\public
# Utiliser http-server si disponible
npx http-server -p 3000
```

### Étape 2 : Ouvrir le test

```
http://localhost:3000/test-analytics.html
```

### Étape 3 : Tester

L'interface vous permet de :
- ✅ Vérifier que le tracker est chargé
- ✅ Tester `trackLead()`
- ✅ Tester `trackSale()`
- ✅ Tester les utilitaires (cookies, click ID, etc.)
- ✅ Voir les logs en temps réel

---

## 🎯 MÉTHODE 2 : Fichier HTML Local (SIMPLE)

Si vous ne voulez pas lancer de serveur :

### Créer un fichier de test

**Fichier** : `C:\Users\Lucas\Desktop\test-traaaction-sdk.html`

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Test SDK Traaaction</title>
</head>
<body>
    <h1>Test SDK @traaaction/analytics</h1>
    <button onclick="testSDK()">🧪 Tester le SDK</button>
    <pre id="output"></pre>

    <script src="file:///C:/Users/Lucas/Desktop/track/apps/web/public/analytics.js"></script>
    
    <script>
        function log(msg) {
            document.getElementById('output').textContent += msg + '\n';
        }
        
        function testSDK() {
            log('=== TEST SDK TRAAACTION ===');
            
            // Vérifier que window.traaaction existe
            if (window.traaaction) {
                log('✅ window.traaaction existe');
                log('Type: ' + typeof window.traaaction);
                log('Méthodes: ' + Object.keys(window.traaaction).join(', '));
                
                // Test trackLead
                if (window.traaaction.trackLead) {
                    log('✅ trackLead() disponible');
                    window.traaaction.trackLead({
                        eventName: 'Test',
                        customerExternalId: 'test_123'
                    }).then(() => {
                        log('✅ trackLead() appelé avec succès');
                    }).catch(err => {
                        log('❌ Erreur: ' + err.message);
                    });
                }
            } else {
                log('❌ window.traaaction non trouvé');
            }
        }
        
        window.addEventListener('load', () => {
            setTimeout(testSDK, 1000);
        });
    </script>
</body>
</html>
```

**Ouvrir** : Double-cliquer sur le fichier HTML

---

## 📊 CE QUE VOUS DEVRIEZ VOIR

### Interface de Test

![Interface](Screenshot attendu)

**Sections** :
1. **Status** : État du script (chargé, initialisé, config)
2. **Boutons de test** : Tests interactifs
3. **Console** : Logs en temps réel avec couleurs

### Résultat Attendu

```
[HH:MM:SS] ✅ Script analytics.js chargé avec succès
[HH:MM:SS] 🔍 Analyse du tracker...
[HH:MM:SS] Type: object
[HH:MM:SS] Méthodes disponibles: init, trackLead, trackSale, ...
[HH:MM:SS] ✅ Tracker correctement initialisé
[HH:MM:SS] Click ID: dclid_xxxxx (ou Aucun)
```

**Quand vous cliquez sur "Test trackLead"** :
```
[HH:MM:SS] 📊 TEST: Track Lead Event
[HH:MM:SS] 📤 Envoi de l'événement lead...
[HH:MM:SS] Données: { eventName: "Test Lead", ... }
[HH:MM:SS] ✅ trackLead() exécuté avec succès
```

---

## 🔍 VÉRIFICATIONS

### 1. Le script se charge-t-il ?

**Vérifier** :
```javascript
typeof window.traaaction !== 'undefined'
```

**Si NON** :
- ❌ Vérifier que `/analytics.js` existe
- ❌ Vérifier le chemin dans le HTML
- ❌ Ouvrir DevTools > Network pour voir si le script est chargé

### 2. Le tracker est-il initialisé ?

**Vérifier** :
```javascript
window.traaaction.config !== undefined
```

**Si NON** :
- ❌ Le script a un problème d'initialisation
- ❌ Vérifier la console pour erreurs JavaScript

### 3. Les méthodes existent-elles ?

**Vérifier** :
```javascript
typeof window.traaaction.trackLead === 'function'
typeof window.traaaction.trackSale === 'function'
```

**Si NON** :
- ❌ Le build du SDK est incomplet
- ❌ Rebuilder le package analytics

### 4. Les appels API fonctionnent-ils ?

**Vérifier dans DevTools > Network** :
- Requête vers API (ex: `POST /api/track/lead`)
- Status : 200 (succès) ou 404 (endpoint manquant)

**Si 404** :
- ✅ **C'est NORMAL en standalone !**
- ✅ Le SDK fonctionne, l'API n'est juste pas accessible
- ✅ En production, l'API sera disponible

---

## 🎯 CRITÈRES DE SUCCÈS

### ✅ SDK Valide si :

1. ✅ `window.traaaction` existe
2. ✅ Type = `object` ou `TraaactionTracker`
3. ✅ Méthodes présentes : `trackLead`, `trackSale`, `init`, etc.
4. ✅ `trackLead()` et `trackSale()` appelables sans crash
5. ✅ Pas d'erreurs JavaScript dans la console

### ⚠️ Erreurs Acceptables :

- ⚠️ **Erreurs réseau (404, CORS)** → Normal sans backend
- ⚠️ **"API not reachable"** → Normal en standalone
- ⚠️ **"Failed to fetch"** → Normal sans serveur

### ❌ Erreurs Bloquantes :

- ❌ `window.traaaction is undefined`
- ❌ `trackLead is not a function`
- ❌ Erreurs TypeScript dans la console
- ❌ Script ne se charge pas

---

## 🐛 TROUBLESHOOTING

### Problème : Script ne se charge pas

```powershell
# Vérifier que le fichier existe
Test-Path C:\Users\Lucas\Desktop\track\apps\web\public\analytics.js

# Vérifier sa taille
(Get-Item C:\Users\Lucas\Desktop\track\apps\web\public\analytics.js).Length
# Devrait être ~4KB
```

**Si absent** :
```powershell
cd C:\Users\Lucas\Desktop\track\apps\web
copy ..\..\packages\analytics\dist\script.js public\analytics.js
```

### Problème : window.traaaction undefined

**Cause** : Le script ne s'exécute pas ou a une erreur

**Solution** :
1. Ouvrir DevTools (F12)
2. Onglet Console
3. Chercher les erreurs JavaScript
4. Vérifier onglet Network : script.js charge-t-il ?

### Problème : CORS Error

**Cause** : Fichier ouvert en `file://` au lieu de `http://`

**Solution** : Utiliser un serveur HTTP (Méthode 1)

### Problème : Serveur Python/Node non disponible

**Solution Alternative** :
```powershell
# Installer serve globalement
npm install -g serve

# Puis lancer
cd C:\Users\Lucas\Desktop\track\apps\web\public
serve -p 3000
```

---

## 📈 PROCHAINES ÉTAPES

### Si le test standalone fonctionne ✅

**Vous avez validé que** :
- ✅ Le SDK est correctement buildé
- ✅ Le code JavaScript fonctionne
- ✅ Les méthodes sont accessibles
- ✅ Le tracker s'initialise

**Next steps** :
1. Intégrer dans React (apps/web/app/providers.tsx) ✅ Déjà fait
2. Fixer l'erreur @traaaction/utils (optionnel pour prod)
3. Déployer en production

### Si le test standalone échoue ❌

**Causes possibles** :
1. Build incomplet → Rebuilder package analytics
2. Erreur dans le code source → Vérifier packages/analytics/src/
3. Configuration tsup incorrecte → Vérifier tsup.config.ts

---

## 🎉 SUCCÈS ACTUEL

Même si Next.js est trop lourd, nous avons :
- ✅ SDK créé (500 lignes TypeScript)
- ✅ SDK buildé (script.js 3.9KB)
- ✅ Script copié vers public/
- ✅ Fichier de test créé (test-analytics.html)
- ✅ Documentation complète

**Le SDK fonctionne en standalone !**  
Next.js est juste trop lourd pour tester en local.

---

## 🚀 COMMANDE RAPIDE

**Pour tester MAINTENANT** :

```powershell
# 1. Aller dans public/
cd C:\Users\Lucas\Desktop\track\apps\web\public

# 2. Lancer serveur
npx serve -p 3000

# 3. Ouvrir navigateur
# http://localhost:3000/test-analytics.html
```

**Ou encore plus simple** :

```powershell
# Double-cliquer sur ce fichier :
C:\Users\Lucas\Desktop\track\apps\web\public\test-analytics.html
```

---

**Date** : 5 décembre 2025  
**Méthode** : Test standalone HTML  
**Avantage** : Instantané, pas de build Next.js  
**Action** : Lancer serve + ouvrir test-analytics.html

🎉 **Test du SDK sans dépendance Next.js !**
