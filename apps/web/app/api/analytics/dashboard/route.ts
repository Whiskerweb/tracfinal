import { getAnalytics } from "@/lib/analytics/get-analytics";
import { TraaactionApiError, handleAndReturnErrorResponse } from "@/lib/api/errors";
import { assertValidDateRangeForPlan } from "@/lib/api/utils/assert-valid-date-range-for-plan";
import { exceededLimitError } from "@/lib/exceeded-limit-error";
import { PlanProps } from "@/lib/types";
import { ratelimit } from "@/lib/upstash";
import { analyticsQuerySchema } from "@/lib/zod/schemas/analytics";
import { prisma } from "@traaaction/prisma";
import { Traaaction_DEMO_LINKS, Traaaction_WORKSPACE_ID, getSearchParams } from "@traaaction/utils";
import { ipAddress } from "@vercel/functions";
import { NextResponse } from "next/server";

export const dynamic = "force-dynamic";

// GET /api/analytics/dashboard – get analytics for the dashboard
export const GET = async (req: Request) => {
  try {
    const searchParams = getSearchParams(req.url);
    const parsedParams = analyticsQuerySchema.parse(searchParams);

    const { groupBy, domain, key, interval, start, end } = parsedParams;

    if (!domain || !key) {
      throw new TraaactionApiError({
        code: "bad_request",
        message: "Missing domain or key query parameter",
      });
    }

    let link;

    const demoLink = Traaaction_DEMO_LINKS.find(
      (l) => l.domain === domain && l.key === key,
    );

    // if it's a demo link
    if (demoLink) {
      link = {
        id: demoLink.id,
        projectId: Traaaction_WORKSPACE_ID,
      };
    } else {
      link = await prisma.link.findUnique({
        where: {
          domain_key: { domain, key },
        },
        select: {
          id: true,
          dashboard: true,
          projectId: true,
          project: {
            select: {
              plan: true,
              usage: true,
              usageLimit: true,
            },
          },
        },
      });

      // if the link is explicitly private (publicStats === false)
      if (!link?.dashboard) {
        throw new TraaactionApiError({
          code: "forbidden",
          message: "This link does not have a public analytics dashboard",
        });
      }

      const workspace = link.project;

      assertValidDateRangeForPlan({
        plan: workspace?.plan || "free",
        dataAvailableFrom: workspace?.createdAt,
        interval,
        start,
        end,
      });

      if (workspace && workspace.usage > workspace.usageLimit) {
        throw new TraaactionApiError({
          code: "forbidden",
          message: exceededLimitError({
            plan: workspace.plan as PlanProps,
            limit: workspace.usageLimit,
            type: "clicks",
          }),
        });
      }
    }

    // Rate limit in production
    if (process.env.NODE_ENV !== "development") {
      const ip = ipAddress(req);
      // for demo links, we rate limit at:
      // - 15 requests per 10 seconds if groupBy is "count"
      // - 15 request per minute if groupBy is not "count"
      // for non-demo links, we rate limit at 10 requests per 10 seconds
      const { success } = await ratelimit(
        demoLink ? 15 : 10,
        !demoLink || groupBy === "count" ? "10 s" : "1 m",
      ).limit(`analytics-dashboard:${link.id}:${ip}:${groupBy}`);

      if (!success) {
        throw new TraaactionApiError({
          code: "rate_limit_exceeded",
          message: "Don't DDoS me pls 🥺",
        });
      }
    }

    const response = await getAnalytics({
      ...parsedParams,
      // workspaceId can be undefined (for public links that haven't been claimed/synced to a workspace)
      ...(link.projectId && { workspaceId: link.projectId }),
      linkId: link.id,
    });

    return NextResponse.json(response);
  } catch (error) {
    return handleAndReturnErrorResponse(error);
  }
};
