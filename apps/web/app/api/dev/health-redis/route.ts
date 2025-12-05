import { redis } from "@/lib/upstash";
import { NextRequest, NextResponse } from "next/server";

/**
 * Health check endpoint for Upstash Redis
 * GET /api/dev/health-redis
 * 
 * Verifies:
 * - UPSTASH_REDIS_REST_URL is configured
 * - UPSTASH_REDIS_REST_TOKEN is configured
 * - Redis connection is working
 * - Can SET and GET a test value
 */
export async function GET(req: NextRequest) {
  try {
    // Check environment variables
    const redisUrl = process.env.UPSTASH_REDIS_REST_URL;
    const redisToken = process.env.UPSTASH_REDIS_REST_TOKEN;

    if (!redisUrl || !redisToken) {
      return NextResponse.json(
        {
          ok: false,
          error: "Missing environment variables",
          details: {
            hasRedisUrl: !!redisUrl,
            hasRedisToken: !!redisToken,
          },
        },
        { status: 500 }
      );
    }

    // Test Redis connection with SET and GET
    const testKey = `health-check:${Date.now()}`;
    const testValue = `test-${Math.random().toString(36).substring(7)}`;

    // SET
    await redis.set(testKey, testValue, { ex: 10 }); // Expire in 10 seconds

    // GET
    const retrievedValue = await redis.get(testKey);

    // DELETE (cleanup)
    await redis.del(testKey);

    if (retrievedValue !== testValue) {
      return NextResponse.json(
        {
          ok: false,
          error: "Redis SET/GET mismatch",
          expected: testValue,
          received: retrievedValue,
        },
        { status: 500 }
      );
    }

    // Test PING
    const pingResult = await redis.ping();

    // Success!
    return NextResponse.json({
      ok: true,
      message: "Redis is healthy",
      config: {
        redisUrl,
        redisTokenPrefix: `${redisToken.substring(0, 10)}...`,
      },
      tests: {
        ping: pingResult,
        setGet: "passed",
      },
      timestamp: new Date().toISOString(),
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        ok: false,
        error: "Failed to connect to Redis",
        message: error.message,
        stack: process.env.NODE_ENV === "development" ? error.stack : undefined,
      },
      { status: 500 }
    );
  }
}


