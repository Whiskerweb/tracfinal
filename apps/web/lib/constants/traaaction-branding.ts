/**
 * Traaaction Branding Constants
 * 
 * Centralized terminology and labels for the Traaaction platform.
 * Use these constants throughout the UI to maintain consistency.
 * 
 * IMPORTANT: This file contains UI labels only - do NOT rename
 * database models, types, or API endpoints.
 */

// ===== PARTNER / STUDENT TERMINOLOGY =====
export const TRAAACTION_BRANDING = {
  // Partner → Student
  partner: {
    singular: "Student",
    plural: "Students",
    possessive: "Student's",
    verb: "student",
    // Alternative terms (commented out for future use)
    // singular: "Ambassador",
    // plural: "Ambassadors",
    // singular: "Campus Rep",
    // plural: "Campus Reps",
  },

  // Partner Program → Student Program
  program: {
    singular: "Student Program",
    plural: "Student Programs",
    possessive: "Student Program's",
    short: "Program",
    // Alternative terms
    // singular: "Campus Program",
    // singular: "Referral Program",
  },

  // Partner Network → Student Network
  network: {
    singular: "Student Network",
    plural: "Student Networks",
    description: "Browse and invite students to your program",
  },

  // Partner Profile → Student Profile
  profile: {
    singular: "Student Profile",
    plural: "Student Profiles",
    description: "Manage your student information",
  },

  // Partner Enrollment → Student Enrollment
  enrollment: {
    singular: "Enrollment",
    plural: "Enrollments",
    verb: "enroll",
    pastTense: "enrolled",
  },

  // Actions
  actions: {
    invitePartner: "Invite Student",
    addPartner: "Add Student",
    removePartner: "Remove Student",
    approvePartner: "Approve Student",
    rejectPartner: "Reject Student",
    banPartner: "Ban Student",
    unbanPartner: "Unban Student",
    archivePartner: "Archive Student",
    reactivatePartner: "Reactivate Student",
  },

  // Pages and sections
  pages: {
    partnerDashboard: "Student Dashboard",
    partnerSettings: "Student Settings",
    partnerAnalytics: "Student Analytics",
    partnerPayouts: "Student Payouts",
    partnerCommissions: "Student Commissions",
    partnerLinks: "Student Links",
    managePartners: "Manage Students",
    partnerApplications: "Student Applications",
  },

  // Messages and notifications
  messages: {
    partnerInvited: "Student invited successfully",
    partnerApproved: "Student approved",
    partnerRejected: "Student application rejected",
    partnerRemoved: "Student removed from program",
    noPartnersYet: "No students enrolled yet",
    inviteFirstPartner: "Invite your first student to get started",
    partnerJoined: "New student joined your program",
  },

  // Workspace terminology (for startups)
  workspace: {
    name: "Startup",
    plural: "Startups",
    description: "Create programs and track student performance",
  },

  // Platform branding
  platform: {
    name: "Traaaction",
    tagline: "Connect startups with students",
    description: "The platform connecting startups and students through referral programs",
  },
} as const;

// Helper functions for grammatically correct usage
export function getPartnerLabel(count?: number): string {
  if (count === undefined) return TRAAACTION_BRANDING.partner.singular;
  return count === 1
    ? TRAAACTION_BRANDING.partner.singular
    : TRAAACTION_BRANDING.partner.plural;
}

export function getProgramLabel(count?: number): string {
  if (count === undefined) return TRAAACTION_BRANDING.program.singular;
  return count === 1
    ? TRAAACTION_BRANDING.program.singular
    : TRAAACTION_BRANDING.program.plural;
}

// Export individual constants for convenience
export const PARTNER_SINGULAR = TRAAACTION_BRANDING.partner.singular;
export const PARTNER_PLURAL = TRAAACTION_BRANDING.partner.plural;
export const PROGRAM_SINGULAR = TRAAACTION_BRANDING.program.singular;
export const PROGRAM_PLURAL = TRAAACTION_BRANDING.program.plural;
export const PLATFORM_NAME = TRAAACTION_BRANDING.platform.name;


