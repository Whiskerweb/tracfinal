import {
  PARTNER_PLURAL,
  PROGRAM_SINGULAR,
} from "@/lib/constants/traaaction-branding";
import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { ImportExportButtons } from "./import-export-buttons";
import { InvitePartnerButton } from "./invite-partner-button";
import { PartnersTable } from "./partners-table";

export default function ProgramPartners() {
  return (
    <PageContent
      title={PARTNER_PLURAL}
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title: `Understand how all your ${PARTNER_PLURAL.toLowerCase()} are performing and contributing to the success of your ${PROGRAM_SINGULAR.toLowerCase()}.`,
        href: "https://docs.traaaction.com/student-programs/manage-students",
      }}
      controls={
        <>
          <InvitePartnerButton />
          <ImportExportButtons />
        </>
      }
    >
      <PageWidthWrapper>
        <PartnersTable />
      </PageWidthWrapper>
    </PageContent>
  );
}
