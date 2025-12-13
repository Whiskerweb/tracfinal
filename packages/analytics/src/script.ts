/**
 * Standalone browser script for Traaaction Analytics
 * Can be loaded via <script> tag
 * 
 * @example
 * ```html
 * <!-- Load the script -->
 * <script src="https://assets.traaaction.com/analytics.js"></script>
 * 
 * <!-- Configure (optional) -->
 * <script>
 *   window.__TRAAACTION_CONFIG__ = {
 *     apiHost: 'https://api.traaaction.com',
 *     domainsConfig: { refer: 'traaaction.com' }
 *   };
 * </script>
 * 
 * <!-- Track events -->
 * <script>
 *   window.traaaction.trackLead({
 *     eventName: 'Sign Up',
 *     customerExternalId: 'user_123',
 *   });
 * </script>
 * ```
 * 
 * @module script
 */

import { init } from "./index";
import type { TraaactionConfig } from "./config";

// Auto-initialize with config from window object
if (typeof window !== "undefined") {
  try {
    // Get config from window or use defaults
    const config: Partial<TraaactionConfig> =
      (window as any).__TRAAACTION_CONFIG__ || {};

    // Initialize tracker
    const tracker = init(config);

    // Expose globally
    (window as any).traaaction = tracker;

    console.log("[Traaaction] Analytics script loaded and initialized", {
      apiHost: config.apiHost || "https://api.traaaction.com",
      version: "0.1.0",
    });
  } catch (error) {
    console.error("[Traaaction] Failed to initialize analytics script:", error);
  }
}
