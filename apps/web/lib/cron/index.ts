import { Client } from "@upstash/qstash";

// QStash client for job scheduling and background tasks
// QSTASH_TOKEN: Token from Upstash QStash dashboard
export const qstash = new Client({
  token: process.env.QSTASH_TOKEN || "",
});

// Helper function to log QStash errors with detailed information
export async function logQStashError(
  operation: string,
  error: any,
  context?: Record<string, any>
) {
  console.error(`[QStash Error] ${operation}:`, {
    message: error?.message || "Unknown error",
    status: error?.status || error?.statusCode,
    body: error?.body,
    context,
    timestamp: new Date().toISOString(),
  });
}

// Safe wrapper for QStash operations
export async function qstashOperationSafe<T>(
  operation: string,
  fn: () => Promise<T>,
  fallback?: T
): Promise<T | undefined> {
  try {
    return await fn();
  } catch (error) {
    await logQStashError(operation, error);
    if (fallback !== undefined) {
      return fallback;
    }
    throw error;
  }
}
