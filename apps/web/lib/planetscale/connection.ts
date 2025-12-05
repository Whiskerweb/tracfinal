// Traaaction: Edge-compatible database connection
// This connection is used in Edge Runtime (middleware) for link lookups
// - With PlanetScale HTTP URL: uses real @planetscale/database connection
// - With Railway/standard MySQL URL: uses mock connection to avoid crashes

import { connect, type Connection } from "@planetscale/database";

// Check if we have a valid HTTP URL for PlanetScale
const databaseUrl = process.env.PLANETSCALE_DATABASE_URL || process.env.DATABASE_URL || "";
const hasPlanetScaleHttpUrl = 
  databaseUrl.startsWith("http") || 
  databaseUrl.includes("psdb.cloud");

let conn: Connection;

if (hasPlanetScaleHttpUrl) {
  // Use real PlanetScale HTTP connection
  conn = connect({ url: databaseUrl });
} else {
  // Traaaction: Mock connection for Railway/standard MySQL
  // Edge Runtime can't use standard MySQL connections (requires TCP)
  // In dev, API routes (Node Runtime) will use the real Prisma client
  console.warn(
    "\n⚠️  [PlanetScale Connection] No HTTP database URL detected.\n" +
    "   Using mock connection for Edge Runtime. Link lookups will return null.\n" +
    "   This is expected for Railway MySQL in development.\n" +
    "   → Link middleware will fall back to 404 handling.\n"
  );

  // Create a mock connection that returns empty results
  conn = {
    execute: async () => {
      console.log("[MockPlanetScaleConn] Skipping query - no Edge Runtime DB connection");
      return { rows: [] };
    },
    transaction: async () => {
      throw new Error("Transactions not supported in mock connection");
    },
  } as Connection;
}

export { conn };
