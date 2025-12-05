import { Redis } from "@upstash/redis";

// Initiate Redis instance by connecting to REST URL
// UPSTASH_REDIS_REST_URL: REST URL from Upstash dashboard (e.g., https://your-redis.upstash.io)
// UPSTASH_REDIS_REST_TOKEN: REST token from Upstash dashboard
export const redis = new Redis({
  url: process.env.UPSTASH_REDIS_REST_URL || "",
  token: process.env.UPSTASH_REDIS_REST_TOKEN || "",
});

// Special Redis instance with timeout (1 second)
// Use this for operations that should fail fast
export const redisWithTimeout = new Redis({
  url: process.env.UPSTASH_REDIS_REST_URL || "",
  token: process.env.UPSTASH_REDIS_REST_TOKEN || "",
  signal: () => AbortSignal.timeout(1000),
});

// Helper function to log Redis errors with detailed information
export async function logRedisError(
  operation: string,
  error: any,
  context?: Record<string, any>
) {
  console.error(`[Redis Error] ${operation}:`, {
    message: error?.message || "Unknown error",
    name: error?.name,
    context,
    timestamp: new Date().toISOString(),
  });
}

// Safe wrapper for Redis operations
export async function redisOperationSafe<T>(
  operation: string,
  fn: () => Promise<T>,
  fallback?: T
): Promise<T | undefined> {
  try {
    return await fn();
  } catch (error) {
    await logRedisError(operation, error);
    if (fallback !== undefined) {
      return fallback;
    }
    throw error;
  }
}
