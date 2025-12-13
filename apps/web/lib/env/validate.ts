import { z } from "zod";

const envSchema = z.object({
  // Database
  DATABASE_URL: z.string().url("DATABASE_URL must be a valid URL"),
  
  // NextAuth
  NEXTAUTH_SECRET: z.string().min(32, "NEXTAUTH_SECRET must be at least 32 characters"),
  NEXTAUTH_URL: z.string().url().optional(),
  
  // Railway
  PORT: z.string().optional(),
  RAILWAY_ENVIRONMENT: z.string().optional(),
  
  // Analytics (optionnel mais recommandé)
  TINYBIRD_API_KEY: z.string().optional(),
  TINYBIRD_API_URL: z.string().url().optional(),
  
  // Redis (optionnel mais recommandé)
  UPSTASH_REDIS_REST_URL: z.string().url().optional(),
  UPSTASH_REDIS_REST_TOKEN: z.string().optional(),
});

export type Env = z.infer<typeof envSchema>;

let validatedEnv: Env | null = null;

export function validateEnv(): Env {
  if (validatedEnv) {
    return validatedEnv;
  }

  try {
    validatedEnv = envSchema.parse(process.env);
    return validatedEnv;
  } catch (error) {
    if (error instanceof z.ZodError) {
      const missingVars = error.errors.map((e) => `${e.path.join(".")}: ${e.message}`);
      console.error("❌ Environment validation failed:");
      console.error(missingVars.join("\n"));
      throw new Error(`Missing or invalid environment variables: ${missingVars.join(", ")}`);
    }
    throw error;
  }
}

// Validate on import in production
if (process.env.NODE_ENV === "production") {
  validateEnv();
}
