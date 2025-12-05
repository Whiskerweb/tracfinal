import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { CreateGroupButton } from "./create-group-button";
import { GroupsTable } from "./groups-table";

export default function ProgramPartnersGroups() {
  return (
    <PageContent
      title="Groups"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Learn how you can create student groups to segment students by rewards, discounts, performance, location, and more.",
        href: "https://docs.traaaction.com/student-programs/groups",
      }}
      controls={<CreateGroupButton />}
    >
      <PageWidthWrapper>
        <GroupsTable />
      </PageWidthWrapper>
    </PageContent>
  );
}
