import { Tinybird } from "@chronark/zod-bird";

// Tinybird client with environment variables
// TINYBIRD_API_KEY: API token from Tinybird dashboard
// TINYBIRD_API_URL: Base URL (e.g., https://api.tinybird.co or https://api.eu.tinybird.co for EU)
export const tb = new Tinybird({
  token: process.env.TINYBIRD_API_KEY as string,
  baseUrl: process.env.TINYBIRD_API_URL as string,
});

// Helper function to log Tinybird errors with detailed information
export async function logTinybirdError(
  operation: string,
  error: any,
  context?: Record<string, any>
) {
  console.error(`[Tinybird Error] ${operation}:`, {
    message: error?.message || "Unknown error",
    status: error?.status || error?.statusCode,
    body: error?.body,
    context,
    timestamp: new Date().toISOString(),
  });
}
