import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { ProgramPayoutsPageClient } from "./page-client";
import { ProgramPayoutSettingsButton } from "./program-payout-settings-button";

export default function ProgramPayoutsPage() {
  return (
    <PageContent
      title="Payouts"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Learn more about how you can send payouts to your students globally with Traaaction.",
        href: "https://docs.traaaction.com/student-programs/payouts",
      }}
      controls={<ProgramPayoutSettingsButton />}
    >
      <PageWidthWrapper>
        <ProgramPayoutsPageClient />
      </PageWidthWrapper>
    </PageContent>
  );
}
