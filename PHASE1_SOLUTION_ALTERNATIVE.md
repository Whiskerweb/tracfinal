# 🔧 PHASE 1 - SOLUTION ALTERNATIVE

**Problème** : Les scripts PowerShell ne remplacent pas tous les fichiers  
**Occurrences restantes** : 3,137 dans 1,788 fichiers  
**Solution** : Utiliser un outil de remplacement massif

---

## ✅ CE QUI A FONCTIONNÉ

1. ✅ **Packages package.json renommés** (7/7)
2. ✅ **apps/web/package.json** mis à jour
3. ✅ **Fichiers critiques** modifiés manuellement
4. ✅ **Quelques fichiers UI** modifiés

---

## ❌ CE QUI NE FONCTIONNE PAS

Les scripts PowerShell/Node.js ne traitent pas tous les fichiers correctement.

**Raison probable** :
- Encodage UTF-8
- Permissions fichiers
- Chemins Windows
- Performance (trop de fichiers)

---

## 🎯 SOLUTIONS ALTERNATIVES

### Option A : Utiliser VS Code Find & Replace (RECOMMANDÉ)

**Avantages** :
- ✅ Interface graphique
- ✅ Preview avant remplacement
- ✅ Traite tous les fichiers
- ✅ Rapide et fiable

**Étapes** :
1. Ouvrir VS Code dans le projet
2. Ctrl+Shift+H (Find & Replace dans fichiers)
3. Chercher : `@traaaction/utils`
4. Remplacer par : `@traaaction/utils`
5. Cliquer "Replace All"
6. Répéter pour chaque package :
   - `@traaaction/prisma` → `@traaaction/prisma`
   - `@traaaction/ui` → `@traaaction/ui`
   - `@traaaction/email` → `@traaaction/email`
   - `@traaaction/embed-react` → `@traaaction/embed-react`
   - `@traaaction/embed-core` → `@traaaction/embed-core`
   - `@traaaction/tailwind-config` → `@traaaction/tailwind-config`

**Temps estimé** : 5-10 minutes

---

### Option B : Script Python (Plus fiable)

**Créer** : `scripts/phase1-rename-packages.py`

```python
import os
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent
EXCLUDE = ['node_modules', '.next', 'dist', '.git', 'pnpm-lock', '.turbo']

REPLACEMENTS = {
    '@traaaction/utils': '@traaaction/utils',
    '@traaaction/prisma': '@traaaction/prisma',
    '@traaaction/ui': '@traaaction/ui',
    '@traaaction/email': '@traaaction/email',
    '@traaaction/embed-react': '@traaaction/embed-react',
    '@traaaction/embed-core': '@traaaction/embed-core',
    '@traaaction/tailwind-config': '@traaaction/tailwind-config',
}

def should_process(path):
    return not any(exclude in str(path) for exclude in EXCLUDE)

def process_file(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original = content
        for old, new in REPLACEMENTS.items():
            content = content.replace(old, new)
        
        if content != original:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            return True
        return False
    except Exception as e:
        print(f"Error on {file_path}: {e}")
        return False

def main():
    files = []
    for ext in ['*.ts', '*.tsx', '*.js', '*.jsx', '*.json']:
        files.extend(ROOT.rglob(ext))
    
    files = [f for f in files if should_process(f)]
    
    print(f"Processing {len(files)} files...")
    
    modified = 0
    for file_path in files:
        if process_file(file_path):
            modified += 1
            if modified % 100 == 0:
                print(f"  → {modified} files modified...")
    
    print(f"\n✅ Modified {modified} files")

if __name__ == '__main__':
    main()
```

**Exécuter** :
```powershell
python scripts/phase1-rename-packages.py
```

---

### Option C : Utiliser sed (Linux/WSL) ou PowerShell avancé

**Commande sed** (si WSL disponible) :
```bash
find apps/web packages -type f \( -name "*.ts" -o -name "*.tsx" \) \
  -not -path "*/node_modules/*" \
  -not -path "*/.next/*" \
  -exec sed -i 's/@dub\/utils/@traaaction\/utils/g' {} +
# Répéter pour chaque package
```

---

## 📋 CHECKLIST MANUELLE

Si les scripts ne fonctionnent pas, voici les fichiers les plus critiques à modifier manuellement :

### Fichiers Critiques (Priorité 1)

- [ ] `apps/web/lib/**/*.ts` (tous les fichiers lib/)
- [ ] `apps/web/app/**/*.tsx` (tous les fichiers app/)
- [ ] `apps/web/ui/**/*.tsx` (tous les fichiers ui/)

### Packages (Priorité 2)

- [ ] `packages/email/src/**/*.tsx` (templates email)
- [ ] `packages/embeds/**/*.ts` (embeds)

---

## 🎯 RECOMMANDATION

**Utiliser VS Code Find & Replace** (Option A) :
- ✅ Le plus rapide
- ✅ Le plus fiable
- ✅ Preview avant remplacement
- ✅ Traite tous les fichiers

**Temps** : 5-10 minutes pour 7 remplacements

---

**Status** : ⚠️ **SCRIPTS NE FONCTIONNENT PAS**  
**Solution** : Utiliser VS Code Find & Replace ou script Python


