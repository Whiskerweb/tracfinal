import z from "../zod";
import { saleEventSchemaTB } from "../zod/schemas/sales";
import { logTinybirdError, tb } from "./client";

export const recordSale = tb.buildIngestEndpoint({
  datasource: "traaaction_sale_events",
  event: saleEventSchemaTB,
});

export const recordSaleWithTimestamp = tb.buildIngestEndpoint({
  datasource: "traaaction_sale_events",
  event: saleEventSchemaTB.extend({
    timestamp: z.string(),
  }),
});

// Wrapper function with error logging for recordSale
export async function recordSaleSafe(data: z.infer<typeof saleEventSchemaTB>) {
  try {
    return await recordSale(data);
  } catch (error) {
    await logTinybirdError("recordSale", error, { saleData: data });
    throw error;
  }
}

// Wrapper function with error logging for recordSaleWithTimestamp
export async function recordSaleWithTimestampSafe(
  data: z.infer<typeof saleEventSchemaTB> & { timestamp: string }
) {
  try {
    return await recordSaleWithTimestamp(data);
  } catch (error) {
    await logTinybirdError("recordSaleWithTimestamp", error, { saleData: data });
    throw error;
  }
}
