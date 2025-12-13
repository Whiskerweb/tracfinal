/**
 * Traaaction Analytics Tracker
 * Core tracking logic for clicks, leads, and sales
 * @module tracker
 */

import { TraaactionConfig } from "./config";
import { getCookie, setCookie, getQueryParams, isBrowser } from "./utils";

export interface LeadEventData {
  eventName: string;
  customerExternalId: string;
  customerName?: string;
  customerEmail?: string;
  customerAvatar?: string;
  eventQuantity?: number;
  metadata?: Record<string, any>;
}

export interface SaleEventData {
  eventName: string;
  customerExternalId: string;
  amount: number;
  currency?: string;
  customerName?: string;
  customerEmail?: string;
  customerAvatar?: string;
  paymentProcessor?: string;
  invoiceId?: string;
  metadata?: Record<string, any>;
}

export class TraaactionTracker {
  private config: TraaactionConfig;
  private initialized: boolean = false;

  constructor(config: TraaactionConfig) {
    this.config = config;

    if (isBrowser()) {
      this.init();
    }
  }

  /**
   * Initialize tracking on page load
   */
  private init(): void {
    if (this.initialized) return;

    this.captureReferral();
    this.trackPageView();
    this.setupOutboundLinkTracking();

    this.initialized = true;
    console.log("[Traaaction] Analytics initialized", {
      apiHost: this.config.apiHost,
      referDomain: this.config.domainsConfig?.refer,
    });
  }

  /**
   * Capture referral information from URL params
   */
  private captureReferral(): void {
    const params = getQueryParams();
    const referralParam = this.config.queryParam || "via";
    const referralCode = params[referralParam] || params.ref;

    if (referralCode) {
      // Store referral code in cookie
      setCookie("traaaction_ref", referralCode, this.config.cookieOptions);
      console.log("[Traaaction] Referral captured:", referralCode);
    }

    // Also capture dub_id for cross-domain tracking
    const dubId = params.dub_id || getCookie("dub_id");
    if (dubId) {
      setCookie("dub_id", dubId, this.config.cookieOptions);
    }

    // Capture click ID if present
    const clickId = params.clickId || params.click_id;
    if (clickId) {
      setCookie("traaaction_click_id", clickId, this.config.cookieOptions);
    }
  }

  /**
   * Track page view / site visit
   */
  private trackPageView(): void {
    // Only track if we have a valid click ID
    const clickId = getCookie("dub_id") || getCookie("traaaction_click_id");
    if (!clickId) return;

    const data = {
      event: "visit",
      clickId,
      url: window.location.href,
      referrer: document.referrer,
      timestamp: new Date().toISOString(),
    };

    this.sendEvent("/track/visit", data).catch((error) => {
      console.error("[Traaaction] Failed to track page view:", error);
    });
  }

  /**
   * Setup outbound link tracking for cross-domain attribution
   */
  private setupOutboundLinkTracking(): void {
    const outboundDomains = this.config.domainsConfig?.outbound;
    if (!outboundDomains || outboundDomains.length === 0) return;

    const dubId = getCookie("dub_id");
    if (!dubId) return;

    // Add dub_id to outbound links
    document.addEventListener("click", (event) => {
      const target = event.target as HTMLElement;
      const link = target.closest("a");

      if (!link) return;

      const href = link.href;
      if (!href) return;

      // Check if link matches outbound domains
      const isOutbound = outboundDomains.some((domain) =>
        href.includes(domain)
      );

      if (isOutbound && !href.includes("dub_id=")) {
        const separator = href.includes("?") ? "&" : "?";
        link.href = `${href}${separator}dub_id=${dubId}`;
      }
    });
  }

  /**
   * Track lead conversion
   */
  public async trackLead(data: LeadEventData): Promise<any> {
    const clickId =
      getCookie("dub_id") ||
      getCookie("traaaction_click_id") ||
      "";

    const payload = {
      ...data,
      clickId,
      timestamp: new Date().toISOString(),
    };

    console.log("[Traaaction] Tracking lead:", payload);
    return this.sendEvent("/track/lead/client", payload);
  }

  /**
   * Track sale conversion
   */
  public async trackSale(data: SaleEventData): Promise<any> {
    const clickId =
      getCookie("dub_id") ||
      getCookie("traaaction_click_id") ||
      "";

    const payload = {
      ...data,
      clickId,
      currency: data.currency || "USD",
      timestamp: new Date().toISOString(),
    };

    console.log("[Traaaction] Tracking sale:", payload);
    return this.sendEvent("/track/sale/client", payload);
  }

  /**
   * Send event to Traaaction API
   */
  private async sendEvent(endpoint: string, data: any): Promise<any> {
    try {
      const url = `${this.config.apiHost}${endpoint}`;

      // Prepare headers
      const headers: Record<string, string> = {
        "Content-Type": "application/json",
      };

      // Add Authorization header if publishableKey is configured
      // This authenticates the workspace making the tracking request
      if (this.config.publishableKey) {
        headers["Authorization"] = `Bearer ${this.config.publishableKey}`;
      }

      const response = await fetch(url, {
        method: "POST",
        headers,
        body: JSON.stringify(data),
      });

      if (!response.ok) {
        const errorText = await response.text();
        throw new Error(
          `HTTP ${response.status}: ${response.statusText} - ${errorText}`
        );
      }

      const result = await response.json();
      console.log("[Traaaction] Event tracked successfully:", result);
      return result;
    } catch (error) {
      console.error("[Traaaction] Failed to track event:", error);
      throw error;
    }
  }

  /**
   * Get current click ID
   */
  public getClickId(): string | null {
    return getCookie("dub_id") || getCookie("traaaction_click_id");
  }

  /**
   * Get current referral code
   */
  public getReferralCode(): string | null {
    return getCookie("traaaction_ref");
  }
}
