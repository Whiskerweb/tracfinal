export const RESEND_AUDIENCE_ID = "f5ff0661-4234-43f6-b0ca-a3f3682934e3";

// Traaaction: use env-based from/reply-to with Traaaction defaults instead of Dub
// In dev: uses noreply@resend.dev as safe fallback
// In prod: RESEND_FROM_EMAIL should be set to the verified Traaaction domain
export const VARIANT_TO_FROM_MAP = {
  primary: process.env.RESEND_FROM_EMAIL || "Traaaction <noreply@resend.dev>",
  notifications: process.env.RESEND_FROM_EMAIL || "Traaaction Notifications <noreply@resend.dev>",
  marketing: process.env.RESEND_FROM_EMAIL || "Traaaction <hello@traaaction.com>",
};
