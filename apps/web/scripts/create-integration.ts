import { createId } from "@/lib/api/create-id";
import { prisma } from "@traaaction/prisma";
import { DUB_WORKSPACE_ID } from "@traaaction/utils";
import "dotenv-flow/config";

async function main() {
  const integration = await prisma.integration.create({
    data: {
      id: createId({ prefix: "int_" }),
      name: "Hubspot",
      slug: "hubspot",
      description: "Hubspot",
      developer: "Dub",
      website: "https://traaaction.com",
      verified: true,
      projectId: DUB_WORKSPACE_ID,
      category: "",
      guideUrl: "",
    },
  });

  console.log(`${integration.name} integration created`, integration);
}

main();
