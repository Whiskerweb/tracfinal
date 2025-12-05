#!/usr/bin/env tsx
/**
 * Service Validation Script
 * 
 * This script validates that all required Traaaction infrastructure services
 * are properly configured and accessible.
 * 
 * Services checked:
 * - Database (via DATABASE_URL)
 * - Tinybird Analytics
 * - Upstash Redis
 * - Upstash QStash
 * - Resend (Email)
 * - NextAuth
 * 
 * Usage:
 *   pnpm tsx scripts/validate-services.ts
 */

import "dotenv/config";

interface ServiceCheck {
  name: string;
  status: "✓" | "✗" | "⚠";
  message: string;
  details?: string;
}

const results: ServiceCheck[] = [];

// ===== UTILITY FUNCTIONS =====
function logCheck(check: ServiceCheck) {
  const icon = check.status === "✓" ? "✓" : check.status === "⚠" ? "⚠" : "✗";
  const color =
    check.status === "✓" ? "\x1b[32m" : check.status === "⚠" ? "\x1b[33m" : "\x1b[31m";
  console.log(`${color}${icon}\x1b[0m ${check.name}: ${check.message}`);
  if (check.details) {
    console.log(`  ${check.details}`);
  }
}

// ===== CHECK ENVIRONMENT VARIABLES =====
async function checkEnvVars() {
  console.log("\n📦 Checking environment variables...\n");

  const requiredVars = [
    { name: "DATABASE_URL", service: "Database" },
    { name: "NEXTAUTH_SECRET", service: "NextAuth" },
    { name: "NEXTAUTH_URL", service: "NextAuth" },
  ];

  const optionalVars = [
    { name: "TINYBIRD_API_KEY", service: "Tinybird" },
    { name: "TINYBIRD_API_URL", service: "Tinybird" },
    { name: "UPSTASH_REDIS_REST_URL", service: "Upstash Redis" },
    { name: "UPSTASH_REDIS_REST_TOKEN", service: "Upstash Redis" },
    { name: "QSTASH_TOKEN", service: "QStash" },
    { name: "QSTASH_CURRENT_SIGNING_KEY", service: "QStash" },
    { name: "QSTASH_NEXT_SIGNING_KEY", service: "QStash" },
    { name: "RESEND_API_KEY", service: "Resend" },
  ];

  // Check required variables
  for (const { name, service } of requiredVars) {
    if (process.env[name]) {
      results.push({
        name: `${service} (${name})`,
        status: "✓",
        message: "Configured",
      });
    } else {
      results.push({
        name: `${service} (${name})`,
        status: "✗",
        message: "Missing (REQUIRED)",
        details: `Set ${name} in .env.local`,
      });
    }
  }

  // Check optional variables
  for (const { name, service } of optionalVars) {
    if (process.env[name]) {
      results.push({
        name: `${service} (${name})`,
        status: "✓",
        message: "Configured",
      });
    } else {
      results.push({
        name: `${service} (${name})`,
        status: "⚠",
        message: "Not configured (optional)",
      });
    }
  }

  results.forEach(logCheck);
}

// ===== CHECK TINYBIRD =====
async function checkTinybird() {
  console.log("\n🐦 Checking Tinybird connection...\n");

  const apiKey = process.env.TINYBIRD_API_KEY;
  const apiUrl = process.env.TINYBIRD_API_URL;

  if (!apiKey || !apiUrl) {
    const check: ServiceCheck = {
      name: "Tinybird",
      status: "⚠",
      message: "Not configured",
      details: "Set TINYBIRD_API_KEY and TINYBIRD_API_URL to enable analytics",
    };
    results.push(check);
    logCheck(check);
    return;
  }

  try {
    const response = await fetch(`${apiUrl}/v0/datasources`, {
      headers: { Authorization: `Bearer ${apiKey}` },
    });

    if (response.ok) {
      const data = await response.json();
      const check: ServiceCheck = {
        name: "Tinybird",
        status: "✓",
        message: "Connected",
        details: `Found ${data.datasources?.length || 0} datasources`,
      };
      results.push(check);
      logCheck(check);
    } else {
      const check: ServiceCheck = {
        name: "Tinybird",
        status: "✗",
        message: `API error (${response.status})`,
        details: await response.text(),
      };
      results.push(check);
      logCheck(check);
    }
  } catch (error: any) {
    const check: ServiceCheck = {
      name: "Tinybird",
      status: "✗",
      message: "Connection failed",
      details: error.message,
    };
    results.push(check);
    logCheck(check);
  }
}

// ===== CHECK REDIS =====
async function checkRedis() {
  console.log("\n🔴 Checking Upstash Redis connection...\n");

  const url = process.env.UPSTASH_REDIS_REST_URL;
  const token = process.env.UPSTASH_REDIS_REST_TOKEN;

  if (!url || !token) {
    const check: ServiceCheck = {
      name: "Upstash Redis",
      status: "⚠",
      message: "Not configured",
      details:
        "Set UPSTASH_REDIS_REST_URL and UPSTASH_REDIS_REST_TOKEN to enable caching",
    };
    results.push(check);
    logCheck(check);
    return;
  }

  try {
    const testKey = `validation-test-${Date.now()}`;
    const testValue = "test";

    // Test SET
    const setResponse = await fetch(`${url}/set/${testKey}/${testValue}`, {
      headers: { Authorization: `Bearer ${token}` },
    });

    if (!setResponse.ok) {
      throw new Error(`SET failed: ${setResponse.statusText}`);
    }

    // Test GET
    const getResponse = await fetch(`${url}/get/${testKey}`, {
      headers: { Authorization: `Bearer ${token}` },
    });

    if (!getResponse.ok) {
      throw new Error(`GET failed: ${getResponse.statusText}`);
    }

    const data = await getResponse.json();

    if (data.result === testValue) {
      const check: ServiceCheck = {
        name: "Upstash Redis",
        status: "✓",
        message: "Connected and working",
        details: "SET/GET test passed",
      };
      results.push(check);
      logCheck(check);

      // Cleanup
      await fetch(`${url}/del/${testKey}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
    } else {
      const check: ServiceCheck = {
        name: "Upstash Redis",
        status: "✗",
        message: "SET/GET mismatch",
        details: `Expected "${testValue}", got "${data.result}"`,
      };
      results.push(check);
      logCheck(check);
    }
  } catch (error: any) {
    const check: ServiceCheck = {
      name: "Upstash Redis",
      status: "✗",
      message: "Connection failed",
      details: error.message,
    };
    results.push(check);
    logCheck(check);
  }
}

// ===== CHECK QSTASH =====
async function checkQStash() {
  console.log("\n📬 Checking Upstash QStash connection...\n");

  const token = process.env.QSTASH_TOKEN;
  const currentKey = process.env.QSTASH_CURRENT_SIGNING_KEY;
  const nextKey = process.env.QSTASH_NEXT_SIGNING_KEY;

  if (!token || !currentKey || !nextKey) {
    const check: ServiceCheck = {
      name: "Upstash QStash",
      status: "⚠",
      message: "Not configured",
      details:
        "Set QSTASH_TOKEN, QSTASH_CURRENT_SIGNING_KEY, and QSTASH_NEXT_SIGNING_KEY to enable job scheduling",
    };
    results.push(check);
    logCheck(check);
    return;
  }

  try {
    const response = await fetch("https://qstash.upstash.io/v2/queues", {
      headers: { Authorization: `Bearer ${token}` },
    });

    if (response.ok) {
      const data = await response.json();
      const check: ServiceCheck = {
        name: "Upstash QStash",
        status: "✓",
        message: "Connected",
        details: `Found ${data.length || 0} queues`,
      };
      results.push(check);
      logCheck(check);
    } else {
      const check: ServiceCheck = {
        name: "Upstash QStash",
        status: "✗",
        message: `API error (${response.status})`,
        details: await response.text(),
      };
      results.push(check);
      logCheck(check);
    }
  } catch (error: any) {
    const check: ServiceCheck = {
      name: "Upstash QStash",
      status: "✗",
      message: "Connection failed",
      details: error.message,
    };
    results.push(check);
    logCheck(check);
  }
}

// ===== CHECK RESEND =====
async function checkResend() {
  console.log("\n📧 Checking Resend (Email) connection...\n");

  const apiKey = process.env.RESEND_API_KEY;

  if (!apiKey) {
    const check: ServiceCheck = {
      name: "Resend",
      status: "⚠",
      message: "Not configured",
      details: "Set RESEND_API_KEY to enable email sending",
    };
    results.push(check);
    logCheck(check);
    return;
  }

  try {
    const response = await fetch("https://api.resend.com/domains", {
      headers: { Authorization: `Bearer ${apiKey}` },
    });

    if (response.ok) {
      const data = await response.json();
      const check: ServiceCheck = {
        name: "Resend",
        status: "✓",
        message: "Connected",
        details: `Found ${data.data?.length || 0} domain(s)`,
      };
      results.push(check);
      logCheck(check);
    } else {
      const check: ServiceCheck = {
        name: "Resend",
        status: "✗",
        message: `API error (${response.status})`,
        details: await response.text(),
      };
      results.push(check);
      logCheck(check);
    }
  } catch (error: any) {
    const check: ServiceCheck = {
      name: "Resend",
      status: "✗",
      message: "Connection failed",
      details: error.message,
    };
    results.push(check);
    logCheck(check);
  }
}

// ===== MAIN =====
async function main() {
  console.log("🚀 Traaaction Service Validation\n");
  console.log("=" + "=".repeat(60) + "\n");

  await checkEnvVars();
  await checkTinybird();
  await checkRedis();
  await checkQStash();
  await checkResend();

  console.log("\n" + "=" + "=".repeat(60));
  console.log("\n📊 Summary:\n");

  const success = results.filter((r) => r.status === "✓").length;
  const warnings = results.filter((r) => r.status === "⚠").length;
  const errors = results.filter((r) => r.status === "✗").length;

  console.log(`✓ Success: ${success}`);
  console.log(`⚠ Warnings: ${warnings}`);
  console.log(`✗ Errors: ${errors}`);

  if (errors > 0) {
    console.log(
      "\n❌ Some required services are not properly configured. Please fix the errors above."
    );
    process.exit(1);
  } else if (warnings > 0) {
    console.log(
      "\n⚠️  All required services are configured, but some optional services are missing."
    );
    process.exit(0);
  } else {
    console.log("\n✅ All services are properly configured!");
    process.exit(0);
  }
}

main().catch((error) => {
  console.error("\n❌ Fatal error:", error);
  process.exit(1);
});


