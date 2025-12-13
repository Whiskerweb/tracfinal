import { TraaactionApiError, handleAndReturnErrorResponse } from "@/lib/api/errors";
import { normalizeWorkspaceId } from "@/lib/api/workspaces/workspace-id";
import { withAxiom } from "@/lib/axiom/server";
import { trackSingularLeadEvent } from "@/lib/integrations/singular/track-lead";
import { trackSingularSaleEvent } from "@/lib/integrations/singular/track-sale";
import { prisma } from "@traaaction/prisma";
import { getSearchParams } from "@traaaction/utils";
import { NextResponse } from "next/server";
import { z } from "zod";

const singularToDubEvent = {
  activated: "lead",
  sng_complete_registration: "lead",
  sng_subscribe: "sale",
  sng_ecommerce_purchase: "sale",
  __iap__: "sale", // In-app purchase
  "Copy GAID": "lead", // Singular Device Assist
  "copy IDFA": "lead", // Singular Device Assist
};

const supportedEvents = Object.keys(singularToDubEvent);

const authSchema = z.object({
  Traaaction_token: z
    .string()
    .min(1, "dub_token is required")
    .describe("Global token to identify Singular events."),
  Traaaction_workspace_id: z
    .string()
    .min(1, "dub_workspace_id is required")
    .describe(
      "The Singular advertiser's workspace ID on Traaaction (see https://d.to/id).",
    )
    .transform((v) => normalizeWorkspaceId(v)),
});

const singularWebhookToken = process.env.SINGULAR_WEBHOOK_TOKEN;

// GET /api/singular/webhook – listen to Postback events from Singular
export const GET = withAxiom(async (req) => {
  try {
    if (!singularWebhookToken) {
      throw new TraaactionApiError({
        code: "bad_request",
        message:
          "SINGULAR_WEBHOOK_TOKEN is not set in the environment variables.",
      });
    }

    const queryParams = getSearchParams(req.url);

    const { Traaaction_token: token, Traaaction_workspace_id: workspaceId } =
      authSchema.parse(queryParams);

    if (token !== singularWebhookToken) {
      throw new TraaactionApiError({
        code: "unauthorized",
        message: "Invalid Singular webhook token. Skipping event processing.",
      });
    }

    const { event_name: eventName } = queryParams;

    if (!eventName) {
      throw new TraaactionApiError({
        code: "bad_request",
        message: "event_name is required.",
      });
    }

    if (!supportedEvents.includes(eventName)) {
      console.error(
        `Event ${eventName} is not supported by Singular <> Traaaction integration.`,
      );

      return NextResponse.json("OK");
    }

    const workspace = await prisma.project.findUnique({
      where: {
        id: workspaceId,
      },
      select: {
        id: true,
        stripeConnectId: true,
        webhookEnabled: true,
      },
    });

    if (!workspace) {
      throw new TraaactionApiError({
        code: "not_found",
        message: `Workspace ${workspaceId} not found.`,
      });
    }

    const TraaactionEvent = singularToDubEvent[eventName];

    delete queryParams.dub_token;
    delete queryParams.dub_workspace_id;

    if (dubEvent === "lead") {
      await trackSingularLeadEvent({
        queryParams,
        workspace,
      });
    } else if (dubEvent === "sale") {
      await trackSingularSaleEvent({
        queryParams,
        workspace,
      });
    }

    return NextResponse.json("OK");
  } catch (error) {
    return handleAndReturnErrorResponse(error);
  }
});

export const HEAD = () => {
  return new Response("OK");
};
