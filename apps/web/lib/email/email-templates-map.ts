import BountyApproved from "@traaaction/email/templates/bounty-approved";
import PartnerBanned from "@traaaction/email/templates/partner-banned";
import PartnerDeactivated from "@traaaction/email/templates/partner-deactivated";
import PartnerPayoutConfirmed from "@traaaction/email/templates/partner-payout-confirmed";
import PartnerPayoutProcessed from "@traaaction/email/templates/partner-payout-processed";
import ProgramPayoutThankYou from "@traaaction/email/templates/program-payout-thank-you";
import UnresolvedFraudEventsSummary from "@traaaction/email/templates/unresolved-fraud-events-summary";

export const EMAIL_TEMPLATES_MAP = {
  BountyApproved,
  PartnerPayoutConfirmed,
  PartnerPayoutProcessed,
  PartnerDeactivated,
  PartnerBanned,
  ProgramPayoutThankYou,
  UnresolvedFraudEventsSummary,
} as const;
