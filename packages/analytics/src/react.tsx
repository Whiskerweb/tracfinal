/**
 * React component for Traaaction Analytics
 * @module react
 * 
 * @example
 * ```tsx
 * import { Analytics } from '@traaaction/analytics/react';
 * 
 * export default function App() {
 *   return (
 *     <>
 *       <YourApp />
 *       <Analytics apiHost="https://api.traaaction.com" />
 *     </>
 *   );
 * }
 * ```
 */

"use client";

import { useEffect, useRef } from "react";
import { init } from "./index";
import type { TraaactionConfig } from "./config";

export interface AnalyticsProps extends Partial<TraaactionConfig> {
  /** Custom script properties (not used in React mode) */
  scriptProps?: React.HTMLProps<HTMLScriptElement>;
}

/**
 * Analytics component for React/Next.js applications
 * 
 * Initializes Traaaction tracking and exposes tracker instance globally
 */
export function Analytics(props: AnalyticsProps): null {
  const { scriptProps, ...config } = props;
  const trackerRef = useRef<any>(null);

  useEffect(() => {
    // Only initialize once
    if (trackerRef.current) return;

    try {
      // Initialize tracker
      const tracker = init(config);
      trackerRef.current = tracker;

      // Expose tracker globally for imperative usage
      if (typeof window !== "undefined") {
        (window as any).traaaction = tracker;
      }

      console.log("[Traaaction] React Analytics component mounted");
    } catch (error) {
      console.error("[Traaaction] Failed to initialize analytics:", error);
    }

    // Cleanup on unmount
    return () => {
      if (typeof window !== "undefined" && (window as any).traaaction) {
        console.log("[Traaaction] React Analytics component unmounted");
      }
    };
  }, [config]);

  return null;
}

// Export for default import
export default Analytics;
