import { NextRequest, NextResponse } from "next/server";

/**
 * Health check endpoint for Tinybird
 * GET /api/dev/health-tinybird
 * 
 * Verifies:
 * - TINYBIRD_API_KEY is configured
 * - TINYBIRD_API_URL is configured
 * - Tinybird API is accessible
 */
export async function GET(req: NextRequest) {
  try {
    // Check environment variables
    const apiKey = process.env.TINYBIRD_API_KEY;
    const apiUrl = process.env.TINYBIRD_API_URL;

    if (!apiKey || !apiUrl) {
      return NextResponse.json(
        {
          ok: false,
          error: "Missing environment variables",
          details: {
            hasApiKey: !!apiKey,
            hasApiUrl: !!apiUrl,
          },
        },
        { status: 500 }
      );
    }

    // Try to ping Tinybird API by listing datasources
    const response = await fetch(`${apiUrl}/v0/datasources`, {
      method: "GET",
      headers: {
        Authorization: `Bearer ${apiKey}`,
      },
    });

    const data = await response.json();

    if (!response.ok) {
      return NextResponse.json(
        {
          ok: false,
          error: "Tinybird API error",
          status: response.status,
          statusText: response.statusText,
          body: data,
        },
        { status: response.status }
      );
    }

    // Success!
    return NextResponse.json({
      ok: true,
      message: "Tinybird is healthy",
      config: {
        apiUrl,
        apiKeyPrefix: `${apiKey.substring(0, 10)}...`,
      },
      datasources: data.datasources?.length || 0,
      timestamp: new Date().toISOString(),
    });
  } catch (error: any) {
    return NextResponse.json(
      {
        ok: false,
        error: "Failed to connect to Tinybird",
        message: error.message,
        stack: process.env.NODE_ENV === "development" ? error.stack : undefined,
      },
      { status: 500 }
    );
  }
}


