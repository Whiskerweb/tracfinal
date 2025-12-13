export const PROGRAM_ONBOARDING_PARTNERS_LIMIT = 5;
export const LARGE_PROGRAM_IDS = ["prog_1K0QHV7MP3PR05CJSCF5VN93X"];
export const LARGE_PROGRAM_MIN_TOTAL_COMMISSIONS_CENTS = 500000; // $5000
export const PROGRAM_SIMILARITY_SCORE_THRESHOLD = 0.3;

export const PROGRAM_IMPORT_SOURCES = [
  {
    id: "rewardful",
    value: "Rewardful",
    image: "/branding/logo_secondaire.png/misc/icons/rewardful.svg",
    helpUrl: "https://traaaction.com/help/article/migrating-from-rewardful",
  },
  {
    id: "tolt",
    value: "Tolt",
    image: "/branding/logo_secondaire.png/misc/icons/tolt.svg",
    helpUrl: "https://traaaction.com/help/article/migrating-from-tolt",
  },
  {
    id: "partnerstack",
    value: "PartnerStack",
    image: "/branding/logo_secondaire.png/misc/icons/partnerstack.svg",
    helpUrl: "https://traaaction.com/help/article/migrating-from-partnerstack",
  },
  {
    id: "firstpromoter",
    value: "FirstPromoter",
    image: "/branding/logo_secondaire.png/misc/icons/firstpromoter.svg",
    helpUrl: "https://traaaction.com/help/article/migrating-from-firstpromoter",
  },
] as const;
