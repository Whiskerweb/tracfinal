import { prisma } from "@traaaction/prisma";
import { TraaactionApiError } from "../errors";

export const getCampaignOrThrow = async ({
  campaignId,
  programId,
  includeWorkflow = false,
  includeGroups = false,
}: {
  campaignId: string;
  programId: string;
  includeWorkflow?: boolean;
  includeGroups?: boolean;
}) => {
  const campaign = await prisma.campaign.findUnique({
    where: {
      id: campaignId,
    },
    include: {
      workflow: includeWorkflow,
      groups: includeGroups,
    },
  });

  if (!campaign) {
    throw new TraaactionApiError({
      code: "not_found",
      message: "Campaign not found.",
    });
  }

  if (campaign.programId !== programId) {
    throw new TraaactionApiError({
      code: "forbidden",
      message: "You are not authorized to access this campaign.",
    });
  }

  return campaign;
};
