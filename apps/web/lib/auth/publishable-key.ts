import { TraaactionApiError, handleAndReturnErrorResponse } from "@/lib/api/errors";
import { withAxiom } from "@/lib/axiom/server";
import { ratelimit } from "@/lib/upstash";
import { prisma } from "@traaaction/prisma";
import { getSearchParams } from "@traaaction/utils";
import { Project } from "@prisma/client";
import { headers } from "next/headers";
import { COMMON_CORS_HEADERS } from "../api/cors";

interface WithPublishableKeyHandler {
  ({
    req,
    params,
    searchParams,
    workspace,
  }: {
    req: Request;
    params: Record<string, string>;
    searchParams: Record<string, string>;
    workspace: Project;
  }): Promise<Response>;
}

export const withPublishableKey = (
  handler: WithPublishableKeyHandler,
  {
    requiredPlan = [
      "free",
      "pro",
      "business",
      "business plus",
      "business max",
      "business extra",
      "advanced",
      "enterprise",
    ],
  },
) =>
  withAxiom(
    async (
      req,
      { params: initialParams }: { params: Promise<Record<string, string>> },
    ) => {
      const params = (await initialParams) || {};
      let requestHeaders = await headers();
      let responseHeaders = COMMON_CORS_HEADERS;

      try {
        const authorizationHeader = requestHeaders.get("Authorization");
        if (authorizationHeader) {
          if (!authorizationHeader.includes("Bearer ")) {
            throw new TraaactionApiError({
              code: "bad_request",
              message: "Invalid or missing publishable key.",
            });
          }

          const publishableKey = authorizationHeader.replace("Bearer ", "");
          if (!publishableKey.startsWith("traaaction_pk_")) {
            throw new TraaactionApiError({
              code: "bad_request",
              message: "Invalid or missing publishable key.",
            });
          }

          const { success, limit, reset, remaining } = await ratelimit(
            600,
            "1 m",
          ).limit(publishableKey);

          responseHeaders.set("Retry-After", reset.toString());
          responseHeaders.set("X-RateLimit-Limit", limit.toString());
          responseHeaders.set("X-RateLimit-Remaining", remaining.toString());
          responseHeaders.set("X-RateLimit-Reset", reset.toString());

          if (!success) {
            throw new TraaactionApiError({
              code: "rate_limit_exceeded",
              message: "Too many requests.",
            });
          }

          const workspace = await prisma.project.findUnique({
            where: {
              publishableKey,
            },
          });

          if (!workspace) {
            throw new TraaactionApiError({
              code: "unauthorized",
              message: "Invalid publishable key.",
            });
          }

          if (!requiredPlan.includes(workspace.plan)) {
            throw new TraaactionApiError({
              code: "forbidden",
              message: "Unauthorized: Need higher plan.",
            });
          }

          const searchParams = getSearchParams(req.url);
          return await handler({ req, params, searchParams, workspace });
        } else {
          throw new TraaactionApiError({
            code: "unauthorized",
            message: "Missing publishable key.",
          });
        }
      } catch (error) {
        return handleAndReturnErrorResponse(error, responseHeaders);
      }
    },
  );
