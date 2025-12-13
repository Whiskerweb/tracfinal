// ============================================================================
//                    PHASE 1: RENOMMER PACKAGES - Node.js Script
// ============================================================================
// Script Node.js pour remplacer TOUS les @dub/ par @traaaction/
// ============================================================================

const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const EXCLUDE_PATTERNS = [
  'node_modules',
  '.next',
  'dist',
  '.git',
  'pnpm-lock',
  '.turbo',
  'PHASE',
  'LOG',
  'test-analytics.html',
  'scripts'
];

const REPLACEMENTS = {
  '@traaaction/utils': '@traaaction/utils',
  '@traaaction/prisma': '@traaaction/prisma',
  '@traaaction/ui': '@traaaction/ui',
  '@traaaction/email': '@traaaction/email',
  '@traaaction/embed-react': '@traaaction/embed-react',
  '@traaaction/embed-core': '@traaaction/embed-core',
  '@traaaction/tailwind-config': '@traaaction/tailwind-config',
};

function shouldProcessFile(filePath) {
  return !EXCLUDE_PATTERNS.some(pattern => filePath.includes(pattern));
}

function processFile(filePath) {
  try {
    let content = fs.readFileSync(filePath, 'utf8');
    let modified = false;
    let replacements = 0;

    for (const [old, new_] of Object.entries(REPLACEMENTS)) {
      const regex = new RegExp(old.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'g');
      const matches = content.match(regex);
      if (matches) {
        content = content.replace(regex, new_);
        modified = true;
        replacements += matches.length;
      }
    }

    if (modified) {
      fs.writeFileSync(filePath, content, 'utf8');
      return { modified: true, replacements };
    }
    return { modified: false, replacements: 0 };
  } catch (error) {
    console.error(`Erreur sur ${filePath}:`, error.message);
    return { modified: false, replacements: 0, error: error.message };
  }
}

function getAllFiles(dir, fileList = []) {
  const files = fs.readdirSync(dir);

  files.forEach(file => {
    const filePath = path.join(dir, file);
    const stat = fs.statSync(filePath);

    if (stat.isDirectory()) {
      if (shouldProcessFile(filePath)) {
        getAllFiles(filePath, fileList);
      }
    } else if (stat.isFile()) {
      const ext = path.extname(file);
      if (['.ts', '.tsx', '.js', '.jsx', '.json', '.mjs', '.cjs'].includes(ext)) {
        if (shouldProcessFile(filePath)) {
          fileList.push(filePath);
        }
      }
    }
  });

  return fileList;
}

// Main
console.log('========================================');
console.log('  PHASE 1: RENOMMER PACKAGES');
console.log('========================================');
console.log('');

const files = getAllFiles(path.join(ROOT, 'apps', 'web'))
  .concat(getAllFiles(path.join(ROOT, 'packages')));

console.log(`Fichiers à traiter: ${files.length}`);
console.log('');

let totalModified = 0;
let totalReplacements = 0;

files.forEach((file, index) => {
  const result = processFile(file);
  if (result.modified) {
    totalModified++;
    totalReplacements += result.replacements;
    if (totalModified % 100 === 0) {
      console.log(`  → ${totalModified} fichiers modifiés (${totalReplacements} remplacements)...`);
    }
  }
});

console.log('');
console.log('========================================');
console.log('  RÉSULTATS');
console.log('========================================');
console.log('');
console.log(`Fichiers modifiés: ${totalModified}`);
console.log(`Total remplacements: ${totalReplacements}`);
console.log('');

// Vérification finale
console.log('Vérification finale...');
const remainingFiles = files.filter(file => {
  try {
    const content = fs.readFileSync(file, 'utf8');
    return Object.keys(REPLACEMENTS).some(old => content.includes(old));
  } catch {
    return false;
  }
});

if (remainingFiles.length === 0) {
  console.log('✅ SUCCÈS: Aucune occurrence @dub/ restante !');
} else {
  console.log(`⚠️  ATTENTION: ${remainingFiles.length} fichiers avec occurrences @dub/ restantes`);
  console.log('   Premiers fichiers:');
  remainingFiles.slice(0, 10).forEach(file => {
    console.log(`     - ${file}`);
  });
}

console.log('');


