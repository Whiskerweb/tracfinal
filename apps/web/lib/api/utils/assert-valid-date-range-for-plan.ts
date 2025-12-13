import { validDateRangeForPlan } from "@/lib/analytics/utils";
import { TraaactionApiError } from "../../api/errors";

export const assertValidDateRangeForPlan = (params: {
  plan?: string | null;
  dataAvailableFrom?: Date;
  interval?: string;
  start?: Date | null;
  end?: Date | null;
}) => {
  const result = validDateRangeForPlan(params);

  if (!result.valid) {
    throw new TraaactionApiError({
      code: "forbidden",
      message: result.message,
    });
  }

  return true;
};
