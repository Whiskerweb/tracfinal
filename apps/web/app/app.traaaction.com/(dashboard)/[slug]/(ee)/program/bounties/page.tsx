import { PageContent } from "@/ui/layout/page-content";
import { PageWidthWrapper } from "@/ui/layout/page-width-wrapper";
import { BountyList } from "./bounty-list";
import { CreateBountyButton } from "./create-bounty-button";

export default function Page() {
  return (
    <PageContent
      title="Bounties"
      titleInfo={{
        // Traaaction: rebranded copy and docs link for startup dashboard
        title:
          "Drive student engagement by creating performance and submission bounties for your student program.",
        href: "https://docs.traaaction.com/student-programs/bounties",
      }}
      controls={<CreateBountyButton />}
    >
      <PageWidthWrapper className="pb-10">
        <BountyList />
      </PageWidthWrapper>
    </PageContent>
  );
}
