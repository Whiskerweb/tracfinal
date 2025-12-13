import { prisma } from "@traaaction/prisma";

export async function updateCustomerWithStripeCustomerId({
  stripeAccountId,
  TraaactionCustomerExternalId,
  stripeCustomerId,
}: {
  stripeAccountId?: string | null;
  TraaactionCustomerExternalId: string;
  stripeCustomerId?: string | null;
}) {
  // if stripeCustomerId or stripeAccountId is not provided, return null
  // (same logic as in getConnectedCustomer)
  if (!stripeCustomerId || !stripeAccountId) {
    return null;
  }

  try {
    // Update customer with stripeCustomerId if exists – for future events
    return await prisma.customer.update({
      where: {
        projectConnectId_externalId: {
          projectConnectId: stripeAccountId,
          externalId: TraaactionCustomerExternalId,
        },
      },
      data: {
        stripeCustomerId,
      },
    });
  } catch (error) {
    // Skip if customer not found (not an error, just a case where the customer doesn't exist on Traaaction yet)
    console.log("Failed to update customer with StripeCustomerId:", error);
    return null;
  }
}
