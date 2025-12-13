import { NextRequest } from "next/server";

// Allowed origins for CORS (production)
const ALLOWED_ORIGINS = [
  process.env.NEXT_PUBLIC_APP_DOMAIN ? `https://${process.env.NEXT_PUBLIC_APP_DOMAIN}` : null,
  process.env.NEXT_PUBLIC_PARTNERS_DOMAIN ? `https://${process.env.NEXT_PUBLIC_PARTNERS_DOMAIN}` : null,
  "https://traaaction.com",
  "https://app.traaaction.com",
  "https://partners.traaaction.com",
  "https://api.traaaction.com",
].filter(Boolean) as string[];

// Development origins
const DEV_ORIGINS = [
  "http://localhost:8888",
  "http://localhost:3000",
  "http://127.0.0.1:8888",
];

/**
 * Validates if origin is a valid subdomain or exact match of allowed domain
 * Prevents subdomain spoofing attacks like: evil.traaaction.com.hacker.io
 */
function isValidSubdomain(origin: string, allowed: string): boolean {
  const normalizedOrigin = origin.replace(/^https?:\/\//, '');
  const normalizedAllowed = allowed.replace(/^https?:\/\//, '');
  
  // Exact match
  if (normalizedOrigin === normalizedAllowed) {
    return true;
  }
  
  // Subdomain match: must end with .domain AND have correct suffix
  if (normalizedOrigin.endsWith(`.${normalizedAllowed}`)) {
    const originParts = normalizedOrigin.split('.');
    const allowedParts = normalizedAllowed.split('.');
    
    // Verify the last N parts match exactly (prevents evil.traaaction.com.hacker.io)
    const originSuffix = originParts.slice(-allowedParts.length).join('.');
    return originSuffix === normalizedAllowed;
  }
  
  return false;
}

export function getCorsHeaders(req: NextRequest): Headers {
  const origin = req.headers.get("origin");
  const isDevelopment = process.env.NODE_ENV === "development";
  
  const allowedOrigins = isDevelopment 
    ? [...ALLOWED_ORIGINS, ...DEV_ORIGINS]
    : ALLOWED_ORIGINS;

  // Validate origin with strict subdomain checking
  const isValidOrigin = origin && allowedOrigins.some((allowed) => 
    isValidSubdomain(origin, allowed)
  );

  const headers = new Headers({
    "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type, Authorization, X-API-Key",
    "Access-Control-Max-Age": "86400", // 24 hours
  });

  if (isValidOrigin) {
    headers.set("Access-Control-Allow-Origin", origin);
    headers.set("Access-Control-Allow-Credentials", "true");
  } else {
    // Critical: Only allow wildcard in LOCAL development, not Railway with NODE_ENV=development
    const isLocalDev = isDevelopment && !process.env.RAILWAY_ENVIRONMENT;
    
    if (isLocalDev) {
      // Local development: allow but warn
      console.warn(`[CORS] Dev mode (local): allowing unauthorized origin: ${origin}`);
      headers.set("Access-Control-Allow-Origin", origin || "*");
    } else {
      // Production OR Railway: block completely
      console.error(`[CORS] BLOCKED origin: ${origin} (isDev: ${isDevelopment}, Railway: ${!!process.env.RAILWAY_ENVIRONMENT})`);
      // DO NOT set Access-Control-Allow-Origin header - browser will block
    }
  }

  return headers;
}

// Legacy export for backward compatibility (deprecated)
// TODO: Migrate all endpoints to use getCorsHeaders() instead
export const COMMON_CORS_HEADERS = new Headers({
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
});
