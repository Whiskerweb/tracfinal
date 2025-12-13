// ============================================================================
//                    DÉPLOIEMENT DATASOURCES TINYBIRD (Node.js)
// ============================================================================
// Script Node.js pour déployer toutes les datasources traaaction_*
// ============================================================================

const fs = require('fs');
const path = require('path');
const https = require('https');
const http = require('http');

// Désactiver la vérification SSL (pour éviter les erreurs de certificat)
process.env.NODE_TLS_REJECT_UNAUTHORIZED = '0';

const ROOT = path.join(__dirname, '..');

// Token Tinybird fourni
const TINYBIRD_API_KEY = process.env.TINYBIRD_API_KEY || "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwMDJhYTZkMi1hNjM3LTQwMTctYjZmZC1kOTdmNmViMTc1YzkiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.L4FBMQ_pOLXzRPIwwqGsDZKn5pFn3kkU93hQUaOPLK4";
const TINYBIRD_API_URL = process.env.TINYBIRD_API_URL || "https://api.eu.tinybird.co";

// Fonction pour appeler l'API Tinybird
function callTinybirdAPI(method, endpoint, body) {
  return new Promise((resolve, reject) => {
    const url = new URL(endpoint, TINYBIRD_API_URL);
    const options = {
      hostname: url.hostname,
      port: url.port || 443,
      path: url.pathname + url.search,
      method: method,
      headers: {
        'Authorization': `Bearer ${TINYBIRD_API_KEY}`,
        'Content-Type': 'text/plain',
        'User-Agent': 'Traaaction-Deploy-Script/1.0',
      },
      rejectUnauthorized: false, // Désactiver la vérification SSL pour éviter les erreurs
      agent: new https.Agent({
        rejectUnauthorized: false,
        keepAlive: true,
      }),
    };

    if (body) {
      options.headers['Content-Length'] = Buffer.byteLength(body);
    }

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => {
        data += chunk;
      });
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          try {
            resolve({ success: true, data: JSON.parse(data) });
          } catch {
            resolve({ success: true, data: data });
          }
        } else {
          reject({ 
            success: false, 
            error: `HTTP ${res.statusCode}: ${data}`,
            statusCode: res.statusCode
          });
        }
      });
    });

    req.on('error', (error) => {
      reject({ success: false, error: error.message });
    });

    if (body) {
      req.write(body);
    }
    req.end();
  });
}

// Liste des datasources à déployer
const datasources = [
  "packages/tinybird/datasources/traaaction_click_events.datasource",
  "packages/tinybird/datasources/traaaction_lead_events.datasource",
  "packages/tinybird/datasources/traaaction_sale_events.datasource",
  "packages/tinybird/datasources/traaaction_click_events_mv.datasource",
  "packages/tinybird/datasources/traaaction_lead_events_mv.datasource",
  "packages/tinybird/datasources/traaaction_sale_events_mv.datasource",
  "packages/tinybird/datasources/traaaction_click_events_id.datasource",
  "packages/tinybird/datasources/traaaction_links_metadata.datasource",
  "packages/tinybird/datasources/traaaction_links_metadata_latest.datasource",
  "packages/tinybird/datasources/traaaction_conversion_events_log.datasource",
  "packages/tinybird/datasources/traaaction_import_error_logs.datasource",
  "packages/tinybird/datasources/traaaction_first_sale_mv.datasource",
  "packages/tinybird/datasources/traaaction_webhook_events.datasource",
  "packages/tinybird/datasources/traaaction_audit_logs.datasource",
];

async function deployDatasources() {
  console.log('');
  console.log('========================================');
  console.log('  DÉPLOIEMENT DATASOURCES TINYBIRD');
  console.log('========================================');
  console.log('');
  console.log(`API URL: ${TINYBIRD_API_URL}`);
  console.log('');

  let deployed = 0;
  let skipped = 0;
  let errors = 0;

  // Test de connexion d'abord
  console.log('Test de connexion...');
  try {
    const testResult = await callTinybirdAPI('GET', '/v0/datasources');
    console.log(`✅ Connexion OK - ${testResult.data.datasources?.length || 0} datasources existantes`);
    console.log('');
  } catch (error) {
    console.log(`❌ Erreur de connexion: ${error.error}`);
    console.log('');
    return;
  }

  console.log('Déploiement des datasources...');
  console.log('');

  for (const dsFile of datasources) {
    const filePath = path.join(ROOT, dsFile);
    const dsName = path.basename(filePath, '.datasource');

    if (!fs.existsSync(filePath)) {
      console.log(`  ⚠️  Fichier introuvable: ${dsFile}`);
      skipped++;
      continue;
    }

    console.log(`  → ${dsName}`);

    try {
      const content = fs.readFileSync(filePath, 'utf8');
      const result = await callTinybirdAPI('POST', '/v0/datasources', content);

      console.log(`    ✅ Déployée avec succès`);
      deployed++;
    } catch (error) {
      const errorMsg = error.error || error.message || 'Unknown error';
      
      // Vérifier si c'est une erreur "déjà existante"
      if (error.statusCode === 409 || errorMsg.includes('already exists') || errorMsg.includes('duplicate')) {
        console.log(`    ⚠️  Déjà existante, ignorée`);
        skipped++;
      } else {
        console.log(`    ❌ Erreur: ${errorMsg}`);
        errors++;
      }
    }
  }

  console.log('');
  console.log('========================================');
  console.log('  RÉSULTATS');
  console.log('========================================');
  console.log('');
  console.log(`Déployées: ${deployed}`);
  console.log(`Ignorées (déjà existantes): ${skipped}`);
  console.log(`Erreurs: ${errors}`);
  console.log('');

  if (deployed > 0 || skipped > 0) {
    console.log('✅ Déploiement terminé !');
    console.log('');
    console.log('⚠️  Vérifiez dans votre dashboard Tinybird que les datasources sont créées.');
    console.log('');
  }
}

// Exécuter
deployDatasources().catch(console.error);
