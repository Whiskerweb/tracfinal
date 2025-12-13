import { prisma } from "@traaaction/prisma";
import { TraaactionApiError } from "../errors";

export const getGroupOrThrow = async ({
  programId,
  groupId,
  includeExpandedFields = false,
}: {
  programId: string;
  groupId: string;
  includeExpandedFields?: boolean;
}) => {
  const group = await prisma.partnerGroup.findUnique({
    where: {
      ...(groupId.startsWith("grp_")
        ? {
            id: groupId,
          }
        : {
            programId_slug: {
              programId,
              slug: groupId,
            },
          }),
    },
    include: {
      clickReward: includeExpandedFields,
      leadReward: includeExpandedFields,
      saleReward: includeExpandedFields,
      discount: includeExpandedFields,
      utmTemplate: includeExpandedFields,
      partnerGroupDefaultLinks: includeExpandedFields,
      program: includeExpandedFields,
    },
  });

  if (!group) {
    throw new TraaactionApiError({
      code: "not_found",
      message: `Group with ID ${groupId} not found.`,
    });
  }

  if (group.programId !== programId) {
    throw new TraaactionApiError({
      code: "forbidden",
      message: `Group with ID ${groupId} not found in your program.`,
    });
  }

  return group;
};
