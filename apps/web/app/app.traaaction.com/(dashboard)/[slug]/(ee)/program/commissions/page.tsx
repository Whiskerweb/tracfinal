"use client";

import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { CommissionPopoverButtons } from "./commission-popover-buttons";
import { CommissionStats } from "./commission-stats";
import { CommissionTable } from "./commission-table";
import { CreateCommissionButton } from "./create-commission-button";

export default function ProgramCommissions() {
  return (
    <PageContent
      title="Commissions"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Learn how student commissions work on Traaaction, and how to create manual commissions or clawbacks.",
        href: "https://docs.traaaction.com/student-programs/commissions",
      }}
      controls={
        <>
          <CreateCommissionButton />
          <CommissionPopoverButtons />
        </>
      }
    >
      <PageWidthWrapper>
        <CommissionStats />
        <div className="mt-6">
          <CommissionTable />
        </div>
      </PageWidthWrapper>
    </PageContent>
  );
}
