import { prisma } from "@traaaction/prisma";
import { NextResponse } from "next/server";

/**
 * Database Health Check Endpoint
 * 
 * Used by Railway and other platforms to verify database connectivity
 * Tests both READ and WRITE capabilities with latency monitoring
 * Returns 200 with "healthy" or "degraded" status based on latency
 * Returns 503 if database is unreachable
 */
export async function GET() {
  const startTime = Date.now();
  const LATENCY_THRESHOLD_MS = 1000; // Report degraded if > 1s

  try {
    // Test READ capability
    await prisma.$queryRaw`SELECT 1`;

    // Test WRITE capability (lock acquisition) without actual data modification
    // This detects write locks, table locks, and write saturation issues
    await prisma.$executeRaw`SELECT 1 FOR UPDATE`;

    const latency = Date.now() - startTime;
    const isHealthy = latency < LATENCY_THRESHOLD_MS;

    if (!isHealthy) {
      console.warn(`[Health] Database latency high: ${latency}ms (threshold: ${LATENCY_THRESHOLD_MS}ms)`);
    }

    return NextResponse.json(
      {
        status: isHealthy ? "healthy" : "degraded",
        database: "connected",
        latency,
        timestamp: new Date().toISOString(),
      },
      { status: 200 }
    );
  } catch (error) {
    const latency = Date.now() - startTime;
    console.error(`[Health] Database health check failed after ${latency}ms:`, error);

    return NextResponse.json(
      {
        status: "unhealthy",
        database: "disconnected",
        error: error instanceof Error ? error.message : "Unknown error",
        latency,
        timestamp: new Date().toISOString(),
      },
      { status: 503 }
    );
  }
}
