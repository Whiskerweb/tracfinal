import { z } from "zod";
import { leadEventSchemaTB } from "../zod/schemas/leads";
import { logTinybirdError, tb } from "./client";

export const recordLead = tb.buildIngestEndpoint({
  datasource: "traaaction_lead_events",
  event: leadEventSchemaTB,
});

export const recordLeadWithTimestamp = tb.buildIngestEndpoint({
  datasource: "traaaction_lead_events",
  event: leadEventSchemaTB.extend({
    timestamp: z.string(),
  }),
});

// Wrapper function with error logging for recordLead
export async function recordLeadSafe(data: z.infer<typeof leadEventSchemaTB>) {
  try {
    return await recordLead(data);
  } catch (error) {
    await logTinybirdError("recordLead", error, { leadData: data });
    throw error;
  }
}

// Wrapper function with error logging for recordLeadWithTimestamp
export async function recordLeadWithTimestampSafe(
  data: z.infer<typeof leadEventSchemaTB> & { timestamp: string }
) {
  try {
    return await recordLeadWithTimestamp(data);
  } catch (error) {
    await logTinybirdError("recordLeadWithTimestamp", error, { leadData: data });
    throw error;
  }
}
