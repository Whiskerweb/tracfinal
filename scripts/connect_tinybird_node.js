// Script Node.js pour se connecter à Tinybird et déployer les datasources
const https = require('https');
const fs = require('fs');
const path = require('path');

const TOKEN = "p.eyJ1IjogImY2ZjIwMTVkLWUxNzQtNDI2OC1iYmVjLTRmMTE3MTQ4ZDAzYiIsICJpZCI6ICIwM2YzNjkxMS1iODk5LTQyNTUtYjJlOC05YWYyYjZkMzkwYmUiLCAiaG9zdCI6ICJnY3AtZXVyb3BlLXdlc3QyIn0.EmeDNoX2YU-m8F_fWSDvDscH53cVf7t6NAcPJ457JI4";
const API_URL = "api.eu.tinybird.co";

function makeRequest(method, endpoint, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: API_URL,
      port: 443,
      path: `${endpoint}?token=${TOKEN}`,
      method: method,
      headers: {
        'Content-Type': 'application/json',
      },
      rejectUnauthorized: false, // Désactiver la vérification SSL pour tester
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => {
        body += chunk;
      });
      res.on('end', () => {
        try {
          const parsed = JSON.parse(body);
          resolve({ status: res.statusCode, data: parsed });
        } catch (e) {
          resolve({ status: res.statusCode, data: body });
        }
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    if (data) {
      req.write(JSON.stringify(data));
    }

    req.end();
  });
}

async function main() {
  console.log('========================================');
  console.log('  CONNEXION TINYBIRD (Node.js)');
  console.log('========================================');
  console.log('');

  try {
    // Test de connexion
    console.log('→ Test de connexion...');
    const workspace = await makeRequest('GET', '/v0/workspace');
    
    if (workspace.status === 200) {
      console.log('✅ Connexion réussie!');
      console.log(`   Workspace: ${workspace.data.name || 'N/A'}`);
      console.log('');

      // Lister les datasources
      console.log('→ Récupération des datasources...');
      const datasources = await makeRequest('GET', '/v0/datasources');
      
      if (datasources.status === 200) {
        const dsList = datasources.data.datasources || [];
        const dubCount = dsList.filter(ds => ds.name.startsWith('dub_')).length;
        const traaactionCount = dsList.filter(ds => ds.name.startsWith('traaaction_')).length;
        
        console.log(`✅ Datasources trouvées:`);
        console.log(`   - dub_* : ${dubCount}`);
        console.log(`   - traaaction_* : ${traaactionCount}`);
        console.log('');

        if (traaactionCount < 14) {
          console.log(`⚠️  Il manque ${14 - traaactionCount} datasources traaaction_*`);
          console.log('');
          console.log('→ Déploiement des datasources manquantes...');
          
          const datasourcesToDeploy = [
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
            'traaaction_audit_logs'
          ];

          let deployed = 0;
          let skipped = 0;
          let errors = 0;

          for (const dsName of datasourcesToDeploy) {
            const dsFile = path.join(__dirname, '..', 'packages', 'tinybird', 'datasources', `${dsName}.datasource`);
            
            if (!fs.existsSync(dsFile)) {
              console.log(`   ⚠️  Fichier introuvable: ${dsName}`);
              skipped++;
              continue;
            }

            // Vérifier si existe déjà
            const exists = dsList.find(ds => ds.name === dsName);
            if (exists) {
              console.log(`   ⏭️  ${dsName} (déjà existante)`);
              skipped++;
              continue;
            }

            console.log(`   → Déploiement: ${dsName}`);

            try {
              const content = fs.readFileSync(dsFile, 'utf8');
              
              // Créer la datasource
              const createResult = await makeRequest('POST', '/v0/datasources', {
                name: dsName,
                sql: content
              });

              if (createResult.status === 200 || createResult.status === 201) {
                console.log(`      ✅ Déployée avec succès`);
                deployed++;
              } else {
                const errorMsg = JSON.stringify(createResult.data);
                if (errorMsg.includes('already exists') || errorMsg.includes('duplicate') || createResult.status === 409) {
                  console.log(`      ⚠️  Déjà existante`);
                  skipped++;
                } else {
                  console.log(`      ❌ Erreur: ${errorMsg}`);
                  errors++;
                }
              }
            } catch (error) {
              console.log(`      ❌ Erreur: ${error.message}`);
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
    } else {
      console.log(`❌ Erreur: Status ${workspace.status}`);
      console.log(JSON.stringify(workspace.data, null, 2));
    }
  } catch (error) {
    console.log(`❌ Erreur de connexion: ${error.message}`);
    console.log('');
    console.log('⚠️  IMPOSSIBLE DE SE CONNECTER AUTOMATIQUEMENT');
    console.log('');
    console.log('Veuillez déployer manuellement via l\'interface web:');
    console.log('  URL: https://cloud.tinybird.co/gcp/europe-west2/traaaction');
    console.log('  Guide: DEPLOIEMENT_TINYBIRD_UI.md');
  }
}

main();


