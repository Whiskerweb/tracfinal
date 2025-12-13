import { defineConfig, Options } from "tsup";

export default defineConfig((options: Options) => ({
  entry: ["src/**/*.ts"],
  format: ["esm"],
  dts: process.env.NODE_ENV !== 'production', // Skip DTS in production
  minify: true,
  external: ["react"],
  ...options,
}));
