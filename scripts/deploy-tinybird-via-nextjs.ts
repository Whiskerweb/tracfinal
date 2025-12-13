/**
 * Script pour déployer les datasources Tinybird via l'API Next.js
 * Ce script utilise le client Tinybird du codebase pour éviter les problèmes SSL
 */

import { readFileSync } from 'fs';
import { join } from 'path';

const TOKEN = process.env.TINYBIRD_API_KEY || "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4";
const API_URL = process.env.TINYBIRD_API_URL || "https://api.eu.tinybird.co";

const ROOT = join(__dirname, '..');
const DATASOURCES_DIR = join(ROOT, 'packages', 'tinybird', 'datasources');

const datasources = [
  'traaaction_click_events',
  'traaaction_lead_events',
  'traaaction_sale_events',
  'traaaction_click_events_mv',
  'traaaction_lead_events_mv',
  'traaaction_sale_events_mv',
  'traaaction_click_events_id',
  'traaaction_links_metadata',
  'traaaction_links_metadata_latest',
  'traaaction_conversion_events_log',
  'traaaction_import_error_logs',
  'traaaction_first_sale_mv',
  'traaaction_webhook_events',
  'traaaction_audit_logs',
];

async function deployDatasource(name: string): Promise<{ success: boolean; message: string }> {
  const filePath = join(DATASOURCES_DIR, `${name}.datasource`);
  
  try {
    const content = readFileSync(filePath, 'utf-8');
    
    // Créer la datasource via API
    const response = await fetch(`${API_URL}/v0/datasources?token=${TOKEN}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        name,
        sql: content,
      }),
    });

    const data = await response.json();

    if (response.ok || response.status === 201) {
      return { success: true, message: 'Déployée avec succès' };
    } else {
      const errorMsg = JSON.stringify(data);
      if (errorMsg.includes('already exists') || errorMsg.includes('duplicate') || response.status === 409) {
        return { success: true, message: 'Déjà existante' };
      }
      return { success: false, message: `Erreur: ${errorMsg}` };
    }
  } catch (error: any) {
    return { success: false, message: `Erreur: ${error.message}` };
  }
}

async function listDatasources() {
  try {
    const response = await fetch(`${API_URL}/v0/datasources?token=${TOKEN}`);
    const data = await response.json();
    return data.datasources || [];
  } catch (error) {
    console.error('Erreur lors de la récupération des datasources:', error);
    return [];
  }
}

async function main() {
  console.log('========================================');
  console.log('  DÉPLOIEMENT TINYBIRD (via Next.js)');
  console.log('========================================');
  console.log('');
  console.log(`API URL: ${API_URL}`);
  console.log(`Token: ${TOKEN.substring(0, 20)}...`);
  console.log('');

  // Test de connexion
  console.log('→ Test de connexion...');
  try {
    const workspace = await fetch(`${API_URL}/v0/workspace?token=${TOKEN}`);
    if (workspace.ok) {
      const wsData = await workspace.json();
      console.log('✅ Connexion réussie!');
      console.log(`   Workspace: ${wsData.name || 'N/A'}`);
      console.log('');
    } else {
      console.log(`❌ Erreur de connexion: ${workspace.status}`);
      return;
    }
  } catch (error: any) {
    console.log(`❌ Erreur de connexion: ${error.message}`);
    return;
  }

  // Lister les datasources existantes
  console.log('→ Récupération des datasources existantes...');
  const existing = await listDatasources();
  const existingNames = existing.map((ds: any) => ds.name);
  const dubCount = existingNames.filter((n: string) => n.startsWith('dub_')).length;
  const traaactionCount = existingNames.filter((n: string) => n.startsWith('traaaction_')).length;
  
  console.log(`✅ Datasources trouvées:`);
  console.log(`   - dub_* : ${dubCount}`);
  console.log(`   - traaaction_* : ${traaactionCount}`);
  console.log('');

  if (traaactionCount < 14) {
    console.log(`⚠️  Il manque ${14 - traaactionCount} datasources traaaction_*`);
    console.log('');
    console.log('→ Déploiement des datasources manquantes...');
    console.log('');

    let deployed = 0;
    let skipped = 0;
    let errors = 0;

    for (const dsName of datasources) {
      if (existingNames.includes(dsName)) {
        console.log(`   ⏭️  ${dsName} (déjà existante)`);
        skipped++;
        continue;
      }

      console.log(`   → Déploiement: ${dsName}`);
      const result = await deployDatasource(dsName);
      
      if (result.success) {
        console.log(`      ✅ ${result.message}`);
        deployed++;
      } else {
        console.log(`      ❌ ${result.message}`);
        errors++;
      }
    }

    console.log('');
    console.log('RÉSULTATS:');
    console.log(`   Déployées: ${deployed}`);
    console.log(`   Ignorées: ${skipped}`);
    console.log(`   Erreurs: ${errors}`);
  } else {
    console.log('✅ Toutes les datasources traaaction_* sont déjà déployées!');
  }
}

main().catch(console.error);


