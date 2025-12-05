import { PROGRAM_SINGULAR } from "@/lib/constants/traaaction-branding";
import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import ProgramOverviewPageClient from "./page-client";

export default async function ProgramOverviewPage() {
  return (
    <PageContent
      title="Overview"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title: `Learn how you can use Traaaction to create, manage, and scale your ${PROGRAM_SINGULAR.toLowerCase()}.`,
        href: "https://docs.traaaction.com/student-programs/getting-started",
      }}
    >
      <PageWidthWrapper className="mb-10">
        <ProgramOverviewPageClient />
      </PageWidthWrapper>
    </PageContent>
  );
}
