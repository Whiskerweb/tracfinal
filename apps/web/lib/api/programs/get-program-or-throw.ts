import { programInviteEmailDataSchema } from "@/lib/zod/schemas/program-invite-email";
import { ProgramSchema } from "@/lib/zod/schemas/programs";
import { prisma } from "@traaaction/prisma";
import { TraaactionApiError } from "../errors";

export const getProgramOrThrow = async ({
  workspaceId,
  programId,
}: {
  workspaceId: string;
  programId: string;
}) => {
  const program = await prisma.program.findUnique({
    where: {
      id: programId,
    },
  });

  if (!program || program.workspaceId !== workspaceId) {
    throw new TraaactionApiError({
      code: "not_found",
      message: "Program not found.",
    });
  }

  return ProgramSchema.extend({
    inviteEmailData: programInviteEmailDataSchema,
  }).parse(program);
};
