/**
 * Traaaction Analytics Utilities
 * @module utils
 */

export interface CookieOptions {
  domain?: string;
  expires?: Date;
  expiresInDays?: number;
  path?: string;
}

/**
 * Set a cookie with the given name and value
 */
export function setCookie(
  name: string,
  value: string,
  options: CookieOptions = {}
): void {
  if (typeof document === "undefined") return;

  const {
    domain,
    expires,
    expiresInDays = 90,
    path = "/",
  } = options;

  let cookieString = `${name}=${encodeURIComponent(value)}`;

  // Set expiration
  const expiryDate =
    expires || new Date(Date.now() + expiresInDays * 24 * 60 * 60 * 1000);
  cookieString += `; expires=${expiryDate.toUTCString()}`;

  // Set path
  cookieString += `; path=${path}`;

  // Set domain
  if (domain) {
    cookieString += `; domain=${domain}`;
  }

  // Set SameSite
  cookieString += `; SameSite=Lax`;

  document.cookie = cookieString;
}

/**
 * Get a cookie value by name
 */
export function getCookie(name: string): string | null {
  if (typeof document === "undefined") return null;

  const matches = document.cookie.match(
    new RegExp(
      `(?:^|; )${name.replace(/([.$?*|{}()[\]\\/+^])/g, "\\$1")}=([^;]*)`
    )
  );

  return matches ? decodeURIComponent(matches[1]) : null;
}

/**
 * Delete a cookie by name
 */
export function deleteCookie(name: string, options: CookieOptions = {}): void {
  setCookie(name, "", {
    ...options,
    expires: new Date(0),
  });
}

/**
 * Get all query parameters from URL
 */
export function getQueryParams(): Record<string, string> {
  if (typeof window === "undefined") return {};

  const params: Record<string, string> = {};
  const urlParams = new URLSearchParams(window.location.search);

  urlParams.forEach((value, key) => {
    params[key] = value;
  });

  return params;
}

/**
 * Check if running in browser environment
 */
export function isBrowser(): boolean {
  return typeof window !== "undefined" && typeof document !== "undefined";
}

/**
 * Generate a unique ID
 */
export function generateId(): string {
  return `${Date.now()}-${Math.random().toString(36).substring(2, 9)}`;
}

/**
 * Safely parse JSON
 */
export function safeJsonParse<T>(json: string, fallback: T): T {
  try {
    return JSON.parse(json);
  } catch {
    return fallback;
  }
}
