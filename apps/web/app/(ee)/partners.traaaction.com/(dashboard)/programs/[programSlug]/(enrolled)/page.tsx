import { PageContent } from "@/ui/layout/page-content";
import { HideProgramDetailsButton } from "./hide-program-details-button";
import ProgramPageClient from "./page-client";

export default function ProgramPage() {
  return (
    <PageContent
      title="Overview"
      titleInfo={{
        title:
          "Learn how to measure your performance, manage your referral links, and view your earnings for a startup program on Traaaction.", // Traaaction: Adapted for startup context
        href: "https://traaaction.com/help/article/navigating-partner-program",
      }}
      controls={<HideProgramDetailsButton />}
    >
      <ProgramPageClient />
    </PageContent>
  );
}
