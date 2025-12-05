import { qstash } from "@/lib/cron";
import { NextRequest, NextResponse } from "next/server";

/**
 * Health check endpoint for Upstash QStash
 * GET /api/dev/health-qstash
 * 
 * Verifies:
 * - QSTASH_TOKEN is configured
 * - QSTASH_CURRENT_SIGNING_KEY is configured
 * - QSTASH_NEXT_SIGNING_KEY is configured
 * - QStash API is accessible
 */
export async function GET(req: NextRequest) {
  try {
    // Check environment variables
    const qstashToken = process.env.QSTASH_TOKEN;
    const currentSigningKey = process.env.QSTASH_CURRENT_SIGNING_KEY;
    const nextSigningKey = process.env.QSTASH_NEXT_SIGNING_KEY;

    if (!qstashToken || !currentSigningKey || !nextSigningKey) {
      return NextResponse.json(
        {
          ok: false,
          error: "Missing environment variables",
          details: {
            hasQstashToken: !!qstashToken,
            hasCurrentSigningKey: !!currentSigningKey,
            hasNextSigningKey: !!nextSigningKey,
          },
        },
        { status: 500 }
      );
    }

    // Try to get QStash queue information
    // Note: We're using a simple API call to verify connectivity
    // without actually sending a message
    const response = await fetch("https://qstash.upstash.io/v2/queues", {
      method: "GET",
      headers: {
        Authorization: `Bearer ${qstashToken}`,
      },
    });

    if (!response.ok) {
      const errorText = await response.text();
      return NextResponse.json(
        {
          ok: false,
          error: "QStash API error",
          status: response.status,
          statusText: response.statusText,
          body: errorText,
        },
        { status: response.status }
      );
    }

    const data = await response.json();

    // Success!
    return NextResponse.json({
      ok: true,
      message: "QStash is healthy",
      config: {
        qstashTokenPrefix: `${qstashToken.substring(0, 10)}...`,
        currentSigningKeyPrefix: `${currentSigningKey.substring(0, 10)}...`,
        nextSigningKeyPrefix: `${nextSigningKey.substring(0, 10)}...`,
      },
      queues: data.length || 0,
      timestamp: new Date().toISOString(),
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        ok: false,
        error: "Failed to connect to QStash",
        message: error.message,
        stack: process.env.NODE_ENV === "development" ? error.stack : undefined,
      },
      { status: 500 }
    );
  }
}


