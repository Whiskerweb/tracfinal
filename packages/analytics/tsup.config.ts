import { defineConfig } from "tsup";

export default defineConfig([
  // Main package (ESM + CJS)
  {
    entry: ["src/index.ts"],
    format: ["esm", "cjs"],
    dts: true,
    clean: true,
    external: ["react"],
    treeshake: true,
    splitting: false,
  },
  // React component
  {
    entry: ["src/react.tsx"],
    format: ["esm", "cjs"],
    dts: true,
    external: ["react"],
    treeshake: true,
    splitting: false,
  },
  // Standalone script (IIFE for browser)
  {
    entry: ["src/script.ts"],
    format: ["iife"],
    globalName: "TraaactionAnalytics",
    minify: true,
    outExtension: () => ({ js: ".js" }),
    treeshake: false, // Disabled to preserve publishableKey auth code
    platform: "browser",
  },
]);
