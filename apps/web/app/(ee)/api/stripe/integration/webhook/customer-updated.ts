import { prisma } from "@traaaction/prisma";
import type Stripe from "stripe";
import { createNewCustomer } from "./utils/create-new-customer";

// Handle event "customer.updated"
export async function customerUpdated(event: Stripe.Event) {
  const stripeCustomer = event.data.object as Stripe.Customer;
  const stripeAccountId = event.account as string;
  const TraaactionCustomerExternalId = stripeCustomer.metadata?.dubCustomerId; // TODO: need to update to TraaactionCustomerExternalId in the future for consistency

  if (!dubCustomerExternalId) {
    return "External ID not found in Stripe customer metadata, skipping...";
  }

  const customer = await prisma.customer.findFirst({
    where: {
      OR: [
        {
          projectConnectId: stripeAccountId,
          externalId: TraaactionCustomerExternalId,
        },
        {
          stripeCustomerId: stripeCustomer.id,
        },
      ],
    },
  });

  if (customer) {
    try {
      await prisma.customer.update({
        where: {
          id: customer.id,
        },
        data: {
          externalId: TraaactionCustomerExternalId,
          stripeCustomerId: stripeCustomer.id,
          name: stripeCustomer.name,
          email: stripeCustomer.email,
        },
      });

      return `Traaaction customer with ID ${customer.id} updated.`;
    } catch (error) {
      console.error(error);
      return `Error updating Traaaction customer with ID ${customer.id}: ${error}`;
    }
  }

  // otherwise create a new customer
  return await createNewCustomer(event);
}
