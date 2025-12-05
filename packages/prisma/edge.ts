import { Client } from "@planetscale/database";
import { PrismaPlanetScale } from "@prisma/adapter-planetscale";
import { PrismaClient } from "@prisma/client";

// Check if we have a valid HTTP URL for PlanetScale
const hasPlanetScaleHttpUrl = 
  (process.env.PLANETSCALE_DATABASE_URL?.startsWith("http") ?? false) ||
  (process.env.DATABASE_URL?.includes("psdb.cloud") ?? false);

let prismaEdge: any;

if (hasPlanetScaleHttpUrl) {
  // Use PlanetScale adapter with HTTP connection (for real PlanetScale or HTTP proxy)
  const client = new Client({
    url: process.env.PLANETSCALE_DATABASE_URL || process.env.DATABASE_URL,
  });

  const adapter = new PrismaPlanetScale(client);

  prismaEdge = new PrismaClient({
    adapter,
  });
} else {
  // Development fallback when no Docker proxy is running:
  // Create a Proxy that will skip all database calls and return empty results
  // This allows the app to load without Edge Runtime errors
  console.warn(
    "\n⚠️  WARNING: No HTTP database connection for Edge Runtime.\n" +
    "   Using mock Prisma client for middleware. Database operations will be skipped.\n" +
    "   To fix: Run 'cd apps/web && docker-compose up -d planetscale-proxy'\n"
  );

  // Create a Proxy that returns mock data for all Prisma operations
  prismaEdge = new Proxy({} as PrismaClient, {
    get: (target, prop) => {
      // Return a Proxy for any model accessed (user, workspace, etc.)
      return new Proxy({}, {
        get: (target, method) => {
          // Return an async function that resolves to null/empty for any method
          return async (...args: any[]) => {
            console.log(`[MockPrismaEdge] Skipping ${String(prop)}.${String(method)}() - no Edge Runtime DB connection`);
            
            // Return appropriate mock data based on the method
            if (method === 'findMany') return [];
            if (method === 'count') return 0;
            return null;
          };
        }
      });
    }
  });
}

export { prismaEdge };
