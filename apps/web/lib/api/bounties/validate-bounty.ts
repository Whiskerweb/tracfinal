import { createBountySchema } from "@/lib/zod/schemas/bounties";
import { z } from "zod";
import { TraaactionApiError } from "../errors";

export function validateBounty({
  type,
  startsAt,
  endsAt,
  submissionsOpenAt,
  rewardAmount,
  rewardDescription,
  performanceScope,
}: Partial<z.infer<typeof createBountySchema>>) {
  startsAt = startsAt || new Date();

  if (endsAt && endsAt < startsAt) {
    throw new TraaactionApiError({
      message:
        "Bounty end date (endsAt) must be on or after start date (startsAt).",
      code: "bad_request",
    });
  }

  if (submissionsOpenAt) {
    if (!endsAt) {
      throw new TraaactionApiError({
        message:
          "An end date is required to determine when the submission window opens.",
        code: "bad_request",
      });
    }

    if (submissionsOpenAt < startsAt) {
      throw new TraaactionApiError({
        message:
          "Bounty submissions open date (submissionsOpenAt) must be on or after start date (startsAt).",
        code: "bad_request",
      });
    }

    if (submissionsOpenAt > endsAt) {
      throw new TraaactionApiError({
        message:
          "Bounty submissions open date (submissionsOpenAt) must be on or before end date (endsAt).",
        code: "bad_request",
      });
    }
  }

  if (rewardAmount === null || rewardAmount === 0) {
    if (type === "performance") {
      throw new TraaactionApiError({
        code: "bad_request",
        message: "Reward amount is required for performance bounties.",
      });
    } else if (!rewardDescription) {
      throw new TraaactionApiError({
        code: "bad_request",
        message:
          "For submission bounties, either reward amount or reward description is required.",
      });
    }
  }

  if (rewardAmount && rewardAmount < 0) {
    throw new TraaactionApiError({
      code: "bad_request",
      message: "Reward amount cannot be negative.",
    });
  }

  if (!performanceScope && type === "performance") {
    throw new TraaactionApiError({
      code: "bad_request",
      message: "performanceScope must be set for performance bounties.",
    });
  }
}
