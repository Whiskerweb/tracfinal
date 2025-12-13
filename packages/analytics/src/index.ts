/**
 * @traaaction/analytics
 * Client-side tracking SDK for Traaaction
 * 
 * @example
 * ```typescript
 * import { init } from '@traaaction/analytics';
 * 
 * const tracker = init({
 *   apiHost: 'https://api.traaaction.com',
 *   domainsConfig: {
 *     refer: 'traaaction.com',
 *   },
 * });
 * 
 * // Track a lead
 * tracker.trackLead({
 *   eventName: 'Sign Up',
 *   customerExternalId: 'user_123',
 *   customerEmail: 'user@example.com',
 * });
 * ```
 * 
 * @module @traaaction/analytics
 */

export { TraaactionTracker } from "./tracker";
export type { LeadEventData, SaleEventData } from "./tracker";
export { getConfig, DEFAULT_CONFIG } from "./config";
export type { TraaactionConfig } from "./config";
export {
  setCookie,
  getCookie,
  deleteCookie,
  getQueryParams,
  isBrowser,
  generateId,
  safeJsonParse,
} from "./utils";
export type { CookieOptions } from "./utils";

// Export default tracker initialization
import { TraaactionTracker } from "./tracker";
import { getConfig } from "./config";
import type { TraaactionConfig } from "./config";

/**
 * Initialize Traaaction Analytics tracker
 * 
 * @param config - Configuration options
 * @returns Tracker instance
 */
export function init(config: Partial<TraaactionConfig> = {}): TraaactionTracker {
  return new TraaactionTracker(getConfig(config));
}

// Default export
export default { init, TraaactionTracker };
