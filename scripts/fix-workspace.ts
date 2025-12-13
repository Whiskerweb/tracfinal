/**
 * Script pour diagnostiquer et corriger les problèmes de workspace
 * Usage: npx tsx scripts/fix-workspace.ts <email>
 */

import { prisma } from "@traaaction/prisma";
import { redis } from "../apps/web/lib/upstash/redis";

const CACHE_KEY_PREFIX = "onboardingStep";

async function fixWorkspace(userEmail: string) {
  console.log(`🔍 Recherche de l'utilisateur avec l'email: ${userEmail}`);

  // 1. Trouver l'utilisateur
  const user = await prisma.user.findUnique({
    where: { email: userEmail },
    include: {
      projects: {
        include: {
          project: {
            select: {
              id: true,
              name: true,
              slug: true,
            },
          },
        },
      },
    },
  });

  if (!user) {
    console.error(`❌ Utilisateur non trouvé avec l'email: ${userEmail}`);
    process.exit(1);
  }

  console.log(`✅ Utilisateur trouvé: ${user.name} (${user.id})`);
  console.log(`📊 Workspaces associés: ${user.projects.length}`);

  // 2. Afficher les workspaces
  if (user.projects.length === 0) {
    console.error("❌ Aucun workspace trouvé pour cet utilisateur");
    console.log("\n💡 Vous devez créer un workspace via l'interface d'onboarding");
    process.exit(1);
  }

  console.log("\n📋 Liste des workspaces:");
  user.projects.forEach((p, i) => {
    console.log(`  ${i + 1}. ${p.project.name} (slug: ${p.project.slug})`);
  });

  // 3. Vérifier le workspace par défaut
  console.log(`\n🏠 Workspace par défaut actuel: ${user.defaultWorkspace || "AUCUN"}`);

  // 4. Définir le premier workspace comme workspace par défaut si aucun n'est défini
  if (!user.defaultWorkspace && user.projects.length > 0) {
    const firstWorkspace = user.projects[0].project;
    console.log(`\n🔧 Définition de "${firstWorkspace.name}" comme workspace par défaut...`);

    await prisma.user.update({
      where: { id: user.id },
      data: {
        defaultWorkspace: firstWorkspace.slug,
      },
    });

    console.log(`✅ Workspace par défaut défini: ${firstWorkspace.slug}`);
  }

  // 5. Marquer l'onboarding comme complété dans Redis
  console.log("\n🔧 Marquage de l'onboarding comme complété...");
  
  try {
    await redis.set(`${CACHE_KEY_PREFIX}:${user.id}`, "completed", {
      ex: 60 * 60 * 24, // 24 heures
    });
    console.log("✅ Onboarding marqué comme complété dans le cache");
  } catch (error) {
    console.warn("⚠️  Impossible de mettre à jour le cache Redis:", error);
    console.log("   (Ce n'est pas grave si Redis n'est pas configuré en local)");
  }

  console.log("\n✨ Configuration terminée !");
  console.log(`🌐 Vous pouvez maintenant accéder à: http://localhost:8888/${user.defaultWorkspace || user.projects[0].project.slug}`);
}

// Récupérer l'email depuis les arguments
const email = process.argv[2];

if (!email) {
  console.error("❌ Veuillez fournir un email");
  console.log("Usage: npx tsx scripts/fix-workspace.ts <email>");
  process.exit(1);
}

fixWorkspace(email)
  .then(() => {
    console.log("\n✅ Script terminé avec succès");
    process.exit(0);
  })
  .catch((error) => {
    console.error("\n❌ Erreur lors de l'exécution du script:", error);
    process.exit(1);
  });

