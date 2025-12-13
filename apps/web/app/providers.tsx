"use client";

import { PosthogPageview } from "@/ui/layout/posthog-pageview";
// Traaaction: Use our own analytics SDK instead of @dub/analytics
import { Analytics as TraaactionAnalytics } from "@traaaction/analytics/react";
import {
  KeyboardShortcutProvider,
  TooltipProvider,
  useRemoveGAParams,
} from "@traaaction/ui";
import PlausibleProvider from "next-plausible";
import posthog from "posthog-js";
import { PostHogProvider } from "posthog-js/react";
import { ReactNode } from "react";
import { Toaster } from "sonner";

if (typeof window !== "undefined" && process.env.NEXT_PUBLIC_POSTHOG_KEY) {
  posthog.init(process.env.NEXT_PUBLIC_POSTHOG_KEY!, {
    ui_host: "https://us.posthog.com",
    person_profiles: "identified_only",
    capture_pageview: false, // Disable automatic pageview capture, as we capture manually
    capture_pageleave: true, // Enable pageleave capture
  });
}

export default function RootProviders({ children }: { children: ReactNode }) {
  useRemoveGAParams();

  return (
    <PostHogProvider client={posthog}>
      <PlausibleProvider domain="traaaction.com" revenue />
      <TooltipProvider>
        <KeyboardShortcutProvider>
          <Toaster className="pointer-events-auto" closeButton />
          <PosthogPageview />
          {children}
          {/* Traaaction: Independent analytics tracking */}
          <TraaactionAnalytics
            apiHost={
              process.env.NEXT_PUBLIC_VERCEL_ENV === "production"
                ? "https://api.traaaction.com"
                : "/_proxy/traaaction"
            }
            cookieOptions={{
              domain: process.env.VERCEL === "1" ? ".traaaction.com" : "localhost",
            }}
            domainsConfig={{
              refer: process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN || "traaaction.com",
            }}
            attributionModel="last-click"
            queryParam="via"
          />
        </KeyboardShortcutProvider>
      </TooltipProvider>
    </PostHogProvider>
  );
}
