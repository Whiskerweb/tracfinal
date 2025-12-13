/**
 * Script pour réparer votre configuration de workspace
 * Usage: cd apps/web && pnpm script fix-my-workspace <email>
 */

import "dotenv-flow/config";
import { prisma } from "@traaaction/prisma";

async function fixWorkspace(userEmail: string) {
  console.log(`🔍 Recherche de l'utilisateur: ${userEmail}\n`);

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
    console.error(`❌ Utilisateur non trouvé: ${userEmail}`);
    console.log("\n💡 Pour voir tous les utilisateurs, exécutez :");
    console.log("   cd apps/web && pnpm script get-my-workspace");
    process.exit(1);
  }

  console.log(`✅ Utilisateur trouvé: ${user.name || "Sans nom"} (${user.id})`);
  console.log(`📊 Workspaces associés: ${user.projects.length}`);

  // 2. Vérifier qu'il y a des workspaces
  if (user.projects.length === 0) {
    console.error("\n❌ Aucun workspace trouvé pour cet utilisateur");
    console.log("\n💡 Vous devez créer un workspace via l'interface d'onboarding");
    console.log(`   Accédez à : http://localhost:8888/onboarding/workspace`);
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
  } else if (user.defaultWorkspace) {
    console.log(`✅ Workspace par défaut déjà configuré: ${user.defaultWorkspace}`);
  }

  const finalWorkspace = user.defaultWorkspace || user.projects[0].project.slug;

  console.log("\n✨ Configuration terminée !");
  console.log(`\n🌐 Accédez maintenant à : http://localhost:8888/${finalWorkspace}`);
  console.log("\n⚠️  Note: Le middleware Edge peut toujours vous rediriger vers /onboarding");
  console.log("   car il utilise un mock de Prisma en l'absence de proxy HTTP.");
  console.log("   Solution: Accédez directement à l'URL ci-dessus.");
}

// Récupérer l'email depuis les arguments
const email = process.argv[2];

if (!email) {
  console.error("❌ Veuillez fournir un email");
  console.log("\nUsage: cd apps/web && pnpm script fix-my-workspace <email>");
  console.log("\nPour voir tous les utilisateurs:");
  console.log("   cd apps/web && pnpm script get-my-workspace");
  process.exit(1);
}

fixWorkspace(email)
  .then(() => {
    console.log("\n✅ Script terminé avec succès");
    process.exit(0);
  })
  .catch((error) => {
    console.error("\n❌ Erreur:", error.message);
    console.error(error);
    process.exit(1);
  })
  .finally(() => {
    prisma.$disconnect();
  });

