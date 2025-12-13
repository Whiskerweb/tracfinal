#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PHASE 1: Renommer packages @dub/* → @traaaction/*
Script Python pour remplacement massif fiable
"""

import os
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent
EXCLUDE_PATTERNS = [
    'node_modules', '.next', 'dist', '.git', 'pnpm-lock', 
    '.turbo', 'PHASE', 'LOG', 'test-analytics', 'analytics/src'
]

REPLACEMENTS = {
    '@traaaction/utils': '@traaaction/utils',
    '@traaaction/prisma': '@traaaction/prisma',
    '@traaaction/ui': '@traaaction/ui',
    '@traaaction/email': '@traaaction/email',
    '@traaaction/embed-react': '@traaaction/embed-react',
    '@traaaction/embed-core': '@traaaction/embed-core',
    '@traaaction/tailwind-config': '@traaaction/tailwind-config',
}

def should_process_file(file_path):
    """Vérifier si le fichier doit être traité"""
    path_str = str(file_path)
    return not any(pattern in path_str for pattern in EXCLUDE_PATTERNS)

def process_file(file_path):
    """Traiter un fichier et remplacer les imports"""
    try:
        # Lire le fichier
        with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
            content = f.read()
        
        original_content = content
        
        # Appliquer tous les remplacements
        for old, new in REPLACEMENTS.items():
            content = content.replace(old, new)
        
        # Si des modifications ont été faites, sauvegarder
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8', newline='') as f:
                f.write(content)
            return True
        return False
    except Exception as e:
        print(f"  ⚠️  Erreur sur {file_path}: {e}")
        return False

def main():
    print("=" * 50)
    print("  PHASE 1: RENOMMER PACKAGES")
    print("=" * 50)
    print("")
    
    # Trouver tous les fichiers
    extensions = ['*.ts', '*.tsx', '*.js', '*.jsx', '*.json', '*.mjs', '*.cjs']
    files = []
    
    for ext in extensions:
        files.extend(ROOT.rglob(ext))
    
    # Filtrer les fichiers à traiter
    files = [f for f in files if should_process_file(f)]
    
    print(f"Fichiers à traiter: {len(files)}")
    print("")
    
    # Traiter les fichiers
    modified = 0
    total_replacements = 0
    
    for i, file_path in enumerate(files, 1):
        if process_file(file_path):
            modified += 1
            # Compter les remplacements
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                for old in REPLACEMENTS.keys():
                    total_replacements += content.count(REPLACEMENTS[old])
            
            if modified % 100 == 0:
                print(f"  → {modified}/{len(files)} fichiers modifiés...")
    
    print("")
    print("=" * 50)
    print("  RÉSULTATS")
    print("=" * 50)
    print("")
    print(f"Fichiers modifiés: {modified}/{len(files)}")
    print(f"Total remplacements: ~{total_replacements}")
    print("")
    
    # Vérification finale
    print("Vérification finale...")
    remaining = 0
    for file_path in files[:100]:  # Vérifier un échantillon
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                if any(old in content for old in REPLACEMENTS.keys()):
                    remaining += 1
        except:
            pass
    
    if remaining == 0:
        print("✅ SUCCÈS: Aucune occurrence @dub/ trouvée dans l'échantillon !")
    else:
        print(f"⚠️  ATTENTION: {remaining} fichiers avec @dub/ dans l'échantillon")
        print("   (Vérifier manuellement ou relancer le script)")
    
    print("")

if __name__ == '__main__':
    main()


