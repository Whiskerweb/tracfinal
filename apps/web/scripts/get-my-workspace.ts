/**
 * Script pour trouver l'URL de votre workspace
 * Usage: cd apps/web && pnpm script get-my-workspace [email]
 */

import "dotenv-flow/config";
import { prisma } from "@traaaction/prisma";

async function getWorkspaceUrl(userEmail?: string) {
  if (!userEmail) {
    // Liste tous les utilisateurs et leurs workspaces
    console.log("🔍 Recherche de tous les utilisateurs et workspaces...\n");
    
    const users = await prisma.user.findMany({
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
      orderBy: {
        createdAt: 'desc',
      },
      take: 10, // Les 10 derniers utilisateurs
    });

    if (users.length === 0) {
      console.log("❌ Aucun utilisateur trouvé dans la base de données");
      process.exit(1);
    }

    console.log(`📋 Utilisateurs récents (${users.length}) :\n`);
    users.forEach((user, i) => {
      console.log(`${i + 1}. ${user.name || "Sans nom"} (${user.email})`);
      console.log(`   Workspace par défaut: ${user.defaultWorkspace || "AUCUN"}`);
      if (user.projects.length > 0) {
        console.log(`   Workspaces:`);
        user.projects.forEach(p => {
          console.log(`     - ${p.project.name} → http://localhost:8888/${p.project.slug}`);
        });
      } else {
        console.log(`   ⚠️  Aucun workspace`);
      }
      console.log("");
    });

    console.log("\n💡 Pour réparer automatiquement, exécutez :");
    console.log("   cd apps/web && pnpm script fix-my-workspace [votre-email]");

    return;
  }

  // Recherche pour un utilisateur spécifique
  console.log(`🔍 Recherche de l'utilisateur: ${userEmail}\n`);
  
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
    process.exit(1);
  }

  console.log(`✅ Utilisateur: ${user.name || "Sans nom"} (${user.email})`);
  console.log(`🏠 Workspace par défaut: ${user.defaultWorkspace || "AUCUN"}\n`);

  if (user.projects.length === 0) {
    console.error("❌ Aucun workspace trouvé pour cet utilisateur");
    console.log("\n💡 Vous devez créer un workspace via l'interface d'onboarding");
    process.exit(1);
  }

  console.log(`📋 Vos workspaces (${user.projects.length}) :\n`);
  user.projects.forEach((p, i) => {
    const url = `http://localhost:8888/${p.project.slug}`;
    console.log(`${i + 1}. ${p.project.name}`);
    console.log(`   🌐 URL: ${url}\n`);
  });

  console.log("💡 Copiez l'une de ces URLs dans votre navigateur pour accéder à votre workspace");
  console.log("\n💡 Pour réparer la redirection automatique, exécutez :");
  console.log(`   cd apps/web && pnpm script fix-my-workspace ${userEmail}`);
}

const email = process.argv[2];

getWorkspaceUrl(email)
  .then(() => {
    process.exit(0);
  })
  .catch((error) => {
    console.error("\n❌ Erreur:", error.message);
    process.exit(1);
  })
  .finally(() => {
    prisma.$disconnect();
  });

