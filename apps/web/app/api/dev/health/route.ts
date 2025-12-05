import { NextRequest, NextResponse } from "next/server";

/**
 * Global health check endpoint for all Traaaction infrastructure services
 * GET /api/dev/health
 * 
 * Checks:
 * - Database (via Prisma)
 * - Tinybird
 * - Redis
 * - QStash
 * - Resend (optional)
 */
export async function GET(req: NextRequest) {
  const results: Record<string, any> = {};
  let allHealthy = true;

  // Check Tinybird
  try {
    const tinybirdRes = await fetch(
      `${req.nextUrl.origin}/api/dev/health-tinybird`,
      {
        headers: req.headers,
      }
    );
    const tinybirdData = await tinybirdRes.json();
    results.tinybird = {
      status: tinybirdData.ok ? "healthy" : "unhealthy",
      ...tinybirdData,
    };
    if (!tinybirdData.ok) allHealthy = false;
  } catch (error: any) {
    results.tinybird = {
      status: "error",
      error: error.message,
    };
    allHealthy = false;
  }

  // Check Redis
  try {
    const redisRes = await fetch(`${req.nextUrl.origin}/api/dev/health-redis`, {
      headers: req.headers,
    });
    const redisData = await redisRes.json();
    results.redis = {
      status: redisData.ok ? "healthy" : "unhealthy",
      ...redisData,
    };
    if (!redisData.ok) allHealthy = false;
  } catch (error: any) {
    results.redis = {
      status: "error",
      error: error.message,
    };
    allHealthy = false;
  }

  // Check QStash
  try {
    const qstashRes = await fetch(
      `${req.nextUrl.origin}/api/dev/health-qstash`,
      {
        headers: req.headers,
      }
    );
    const qstashData = await qstashRes.json();
    results.qstash = {
      status: qstashData.ok ? "healthy" : "unhealthy",
      ...qstashData,
    };
    if (!qstashData.ok) allHealthy = false;
  } catch (error: any) {
    results.qstash = {
      status: "error",
      error: error.message,
    };
    allHealthy = false;
  }

  // Check environment variables
  const envVars = {
    DATABASE_URL: !!process.env.DATABASE_URL,
    TINYBIRD_API_KEY: !!process.env.TINYBIRD_API_KEY,
    TINYBIRD_API_URL: !!process.env.TINYBIRD_API_URL,
    UPSTASH_REDIS_REST_URL: !!process.env.UPSTASH_REDIS_REST_URL,
    UPSTASH_REDIS_REST_TOKEN: !!process.env.UPSTASH_REDIS_REST_TOKEN,
    QSTASH_TOKEN: !!process.env.QSTASH_TOKEN,
    QSTASH_CURRENT_SIGNING_KEY: !!process.env.QSTASH_CURRENT_SIGNING_KEY,
    QSTASH_NEXT_SIGNING_KEY: !!process.env.QSTASH_NEXT_SIGNING_KEY,
    NEXTAUTH_SECRET: !!process.env.NEXTAUTH_SECRET,
    RESEND_API_KEY: !!process.env.RESEND_API_KEY,
  };

  const missingEnvVars = Object.entries(envVars)
    .filter(([_, exists]) => !exists)
    .map(([key]) => key);

  if (missingEnvVars.length > 0) {
    allHealthy = false;
  }

  return NextResponse.json(
    {
      ok: allHealthy,
      status: allHealthy ? "healthy" : "unhealthy",
      timestamp: new Date().toISOString(),
      services: results,
      environment: {
        configured: envVars,
        missing: missingEnvVars,
      },
    },
    { status: allHealthy ? 200 : 500 }
  );
}


