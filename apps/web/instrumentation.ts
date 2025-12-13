import { logger } from "@/lib/axiom/server";
import { createOnRequestError } from "@axiomhq/nextjs";
import { validateEnv } from "@/lib/env/validate";

// Validate environment variables on startup
if (process.env.NODE_ENV === "production") {
  try {
    validateEnv();
    console.log("✅ Environment variables validated");
  } catch (error) {
    console.error("❌ Environment validation failed:", error);
    process.exit(1);
  }
}

export const onRequestError = createOnRequestError(logger);
