/**
 * Traaaction Analytics SDK Configuration
 * @module config
 */

export interface TraaactionConfig {
  /** API host for tracking endpoints */
  apiHost: string;
  /** 
   * Publishable Key for workspace authentication
   * Format: traaaction_pk_xxx or dub_pk_xxx
   * Get this from your Traaaction dashboard under Settings > API Keys
   */
  publishableKey?: string;
  /** @deprecated Use domainsConfig.refer instead */
  shortDomain?: string;
  /** Domain configuration for tracking */
  domainsConfig?: {
    /** Short domain for referral program tracking */
    refer?: string;
    /** Domain for site visit tracking */
    site?: string;
    /** Domains for cross-domain tracking */
    outbound?: string[];
  };
  /** Cookie configuration */
  cookieOptions?: {
    domain?: string;
    expires?: Date;
    expiresInDays?: number;
    path?: string;
  };
  /** Attribution model */
  attributionModel?: "first-click" | "last-click";
  /** Query parameter for referral tracking (default: "via") */
  queryParam?: string;
  /** Custom script properties */
  scriptProps?: Record<string, any>;
}

/**
 * Default configuration for Traaaction Analytics
 * Uses environment variables when available (Node.js/Next.js) or window config (browser)
 */
export const DEFAULT_CONFIG: TraaactionConfig = {
  // Traaaction: Use environment variable or default to production API
  apiHost:
    typeof window !== "undefined" && (window as any).__TRAAACTION_API_HOST__
      ? (window as any).__TRAAACTION_API_HOST__
      : typeof process !== "undefined" && process.env?.NEXT_PUBLIC_API_HOST
      ? process.env.NEXT_PUBLIC_API_HOST
      : typeof process !== "undefined" && process.env?.NEXT_PUBLIC_APP_DOMAIN
      ? `https://api.${process.env.NEXT_PUBLIC_APP_DOMAIN}`
      : "https://api.traaaction.com",
  attributionModel: "last-click",
  queryParam: "via",
  cookieOptions: {
    expiresInDays: 90,
    path: "/",
  },
  domainsConfig: {
    refer:
      typeof process !== "undefined" && process.env?.NEXT_PUBLIC_TRACKING_DOMAIN
        ? process.env.NEXT_PUBLIC_TRACKING_DOMAIN
        : typeof process !== "undefined" && process.env?.NEXT_PUBLIC_APP_SHORT_DOMAIN
        ? process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN
        : "traaaction.com",
  },
};

/**
 * Merge user config with defaults
 */
export function getConfig(
  userConfig: Partial<TraaactionConfig> = {}
): TraaactionConfig {
  return {
    ...DEFAULT_CONFIG,
    ...userConfig,
    cookieOptions: {
      ...DEFAULT_CONFIG.cookieOptions,
      ...userConfig.cookieOptions,
    },
    domainsConfig: {
      ...DEFAULT_CONFIG.domainsConfig,
      ...userConfig.domainsConfig,
    },
  };
}
