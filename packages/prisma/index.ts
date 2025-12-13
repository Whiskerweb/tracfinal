import { PrismaClient } from "@prisma/client";

// Parse DATABASE_URL to extract connection parameters
function getDatabaseConfig() {
  const databaseUrl = process.env.DATABASE_URL || "";
  const isRailway = databaseUrl.includes("railway.app") || databaseUrl.includes("rlwy.net");
  const isProduction = process.env.NODE_ENV === "production";

  // Default connection pool settings
  const poolConfig: {
    connection_limit?: number;
    pool_timeout?: number;
    connect_timeout?: number;
  } = {};

  if (isRailway || isProduction) {
    // Railway MySQL recommendations:
    // - connection_limit: 10-20 for serverless, 50+ for dedicated
    // - pool_timeout: 10 seconds
    // - connect_timeout: 5 seconds
    poolConfig.connection_limit = parseInt(
      process.env.DATABASE_POOL_SIZE || "10",
      10
    );
    poolConfig.pool_timeout = 10;
    poolConfig.connect_timeout = 5;
  }

  // Build connection string with pool parameters
  if (Object.keys(poolConfig).length > 0) {
    const url = new URL(databaseUrl.replace(/^mysql:\/\//, "http://"));
    Object.entries(poolConfig).forEach(([key, value]) => {
      url.searchParams.set(key, value.toString());
    });
    // Convert back to mysql:// URL
    return url.toString().replace(/^http:\/\//, "mysql://");
  }

  return databaseUrl;
}

// SSL configuration for Railway/Production
function getPrismaConfig() {
  const databaseUrl = process.env.DATABASE_URL || "";
  const isRailway = databaseUrl.includes("railway.app") || databaseUrl.includes("rlwy.net");
  const isProduction = process.env.NODE_ENV === "production";

  const config: {
    omit?: { user: { passwordHash: true } };
    datasources?: {
      db: {
        url: string;
      };
    };
    log?: Array<"query" | "info" | "warn" | "error">;
  } = {
    omit: {
      user: { passwordHash: true },
    },
  };

  // Configure SSL for Railway MySQL in production
  if ((isRailway || isProduction) && databaseUrl.startsWith("mysql://")) {
    // Railway MySQL requires SSL - add SSL parameters to connection string
    const url = new URL(databaseUrl.replace(/^mysql:\/\//, "http://"));
    url.searchParams.set("ssl", "true");
    url.searchParams.set("sslmode", "require");
    
    config.datasources = {
      db: {
        url: url.toString().replace(/^http:\/\//, "mysql://"),
      },
    };
  }

  // Enable query logging in development
  if (process.env.NODE_ENV === "development" && process.env.PRISMA_LOG_QUERIES === "true") {
    config.log = ["query", "info", "warn", "error"];
  }

  return config;
}

export const prisma =
  global.prisma ||
  new PrismaClient(getPrismaConfig());

declare global {
  var prisma:
    | PrismaClient<{ omit: { user: { passwordHash: true } } }>
    | undefined;
}

if (process.env.NODE_ENV === "development") {
  global.prisma = prisma;
}

// Graceful shutdown: disconnect Prisma on process termination
if (typeof process !== "undefined") {
  process.on("beforeExit", async () => {
    await prisma.$disconnect();
  });

  process.on("SIGINT", async () => {
    await prisma.$disconnect();
    process.exit(0);
  });

  process.on("SIGTERM", async () => {
    await prisma.$disconnect();
    process.exit(0);
  });
}

export const sanitizeFullTextSearch = (search: string) => {
  // remove unsupported characters for full text search
  return search.replace(/[*+\-()~@%<>!=?:]/g, "").trim();
};
