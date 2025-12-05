"use client";

import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { ProgramAnalyticsPageClient } from "./page-client";

export default function ProgramAnalytics() {
  return (
    <PageContent
      title="Analytics"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Learn how to use Traaaction to track and measure your student program's performance.",
        href: "https://docs.traaaction.com/student-programs/analytics",
      }}
    >
      <PageWidthWrapper>
        <ProgramAnalyticsPageClient />
      </PageWidthWrapper>
    </PageContent>
  );
}
