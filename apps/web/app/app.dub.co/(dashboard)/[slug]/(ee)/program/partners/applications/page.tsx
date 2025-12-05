import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { ApplicationsMenu } from "./applications-menu";
import { ProgramPartnersApplicationsPageClient } from "./page-client";

export default function ProgramPartnersApplications() {
  return (
    <PageContent
      title="Applications"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Learn how to manage your pending applications, and to bring the best students to your program.",
        href: "https://docs.traaaction.com/student-programs/applications",
      }}
      controls={<ApplicationsMenu />}
    >
      <PageWidthWrapper>
        <ProgramPartnersApplicationsPageClient />
      </PageWidthWrapper>
    </PageContent>
  );
}
