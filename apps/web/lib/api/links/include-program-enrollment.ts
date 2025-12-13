import { Prisma } from "@traaaction/prisma/client";

export const includeProgramEnrollment = {
  programEnrollment: {
    select: {
      groupId: true,
    },
  },
} satisfies Prisma.LinkInclude;
