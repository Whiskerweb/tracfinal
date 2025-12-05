/**
 * Traaaction Platform Configuration
 * 
 * Global configuration for the Traaaction platform including branding,
 * domains, and asset URLs.
 */

// ===== PLATFORM INFORMATION =====
export const TRAAACTION_CONFIG = {
  // Platform branding
  name: "Traaaction",
  tagline: "Connect startups with students",
  description:
    "The platform connecting startups and students through referral programs",

  // URLs - Update these when deploying to production
  domains: {
    // Main app domain (for startups)
    app: process.env.NEXT_PUBLIC_APP_DOMAIN || "app.localhost:8888",
    
    // Student/Partner dashboard domain
    students: process.env.NEXT_PUBLIC_PARTNERS_DOMAIN || "partners.localhost:8888",
    
    // API domain (optional, can be same as app)
    api: process.env.NEXT_PUBLIC_API_DOMAIN || "app.localhost:8888",
    
    // Short domain for links
    short: process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN || "traaaction.com",
    
    // Marketing site (optional)
    marketing: process.env.NEXT_PUBLIC_MARKETING_DOMAIN || "https://traaaction.com",
  },

  // Asset URLs - Replace these with actual Traaaction assets
  assets: {
    // Logo (square, for favicons and avatars)
    logo: process.env.NEXT_PUBLIC_LOGO_URL || "/logo.svg",
    
    // Wordmark (horizontal logo with text)
    wordmark: process.env.NEXT_PUBLIC_WORDMARK_URL || "/wordmark.svg",
    
    // Favicon
    favicon: "/favicon.ico",
    
    // OG Image (for social media sharing)
    ogImage: process.env.NEXT_PUBLIC_OG_IMAGE_URL || "/og-image.png",
    
    // Default avatar URL template (for users without profile pictures)
    defaultAvatar: "https://api.dicebear.com/7.x/initials/svg?seed=",
  },

  // Brand colors - Customize these for Traaaction's brand
  colors: {
    // Primary brand color (used for CTAs, links)
    primary: process.env.NEXT_PUBLIC_PRIMARY_COLOR || "#000000",
    
    // Secondary color
    secondary: process.env.NEXT_PUBLIC_SECONDARY_COLOR || "#6366F1",
    
    // Accent color
    accent: process.env.NEXT_PUBLIC_ACCENT_COLOR || "#10B981",
    
    // Success color
    success: "#10B981",
    
    // Warning color
    warning: "#F59E0B",
    
    // Error color
    error: "#EF4444",
  },

  // Email configuration
  email: {
    // From email address
    from: process.env.EMAIL_FROM || "noreply@traaaction.com",
    
    // Support email
    support: process.env.SUPPORT_EMAIL || "support@traaaction.com",
    
    // Reply-to email
    replyTo: process.env.REPLY_TO_EMAIL || "team@traaaction.com",
  },

  // Social links (optional)
  social: {
    twitter: process.env.NEXT_PUBLIC_TWITTER_URL || "https://twitter.com/traaaction",
    github: process.env.NEXT_PUBLIC_GITHUB_URL,
    linkedin: process.env.NEXT_PUBLIC_LINKEDIN_URL,
    discord: process.env.NEXT_PUBLIC_DISCORD_URL,
  },

  // Support & documentation
  support: {
    // Help center URL
    helpCenter: process.env.NEXT_PUBLIC_HELP_URL || "https://traaaction.com/help",
    
    // Status page URL
    statusPage: process.env.NEXT_PUBLIC_STATUS_URL,
    
    // Changelog URL
    changelog: process.env.NEXT_PUBLIC_CHANGELOG_URL,
  },

  // Feature flags
  features: {
    // Enable OAuth providers
    enableGoogleOAuth: process.env.GOOGLE_CLIENT_ID !== undefined,
    enableGitHubOAuth: process.env.GITHUB_CLIENT_ID !== undefined,
    
    // Enable storage features
    enableStorage: process.env.STORAGE_ACCESS_KEY_ID !== undefined,
    
    // Enable fraud detection
    enableFraudDetection: true,
    
    // Enable analytics
    enableAnalytics: process.env.TINYBIRD_API_KEY !== undefined,
  },
} as const;

// Export individual constants for convenience
export const PLATFORM_NAME = TRAAACTION_CONFIG.name;
export const PLATFORM_TAGLINE = TRAAACTION_CONFIG.tagline;
export const PLATFORM_LOGO = TRAAACTION_CONFIG.assets.logo;
export const PLATFORM_WORDMARK = TRAAACTION_CONFIG.assets.wordmark;
export const PRIMARY_COLOR = TRAAACTION_CONFIG.colors.primary;

// Helper function to get full URL
export function getFullUrl(path: string, domain: "app" | "students" | "api" = "app"): string {
  const baseUrl = TRAAACTION_CONFIG.domains[domain];
  const protocol = baseUrl.includes("localhost") ? "http://" : "https://";
  return `${protocol}${baseUrl}${path}`;
}

// Helper function to check if a feature is enabled
export function isFeatureEnabled(feature: keyof typeof TRAAACTION_CONFIG.features): boolean {
  return TRAAACTION_CONFIG.features[feature];
}


