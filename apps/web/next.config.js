const path = require("path");
const { PrismaPlugin } = require("@prisma/nextjs-monorepo-workaround-plugin");

// Suppress specific external package warnings
const originalConsoleWarn = console.warn;
console.warn = (...args) => {
  const message = args.join(" ");
  if (
    message.includes("Package mongodb can't be external") ||
    message.includes("Package pg can't be external") ||
    message.includes("Package sqlite3 can't be external") ||
    message.includes("Package typeorm can't be external") ||
    message.includes("matches serverExternalPackages") ||
    message.includes("Try to install it into the project directory")
  ) {
    return; // Suppress these warnings
  }
  originalConsoleWarn.apply(console, args);
};

/** @type {import('next').NextConfig} */
module.exports = {
  reactStrictMode: false,
  transpilePackages: [
    "shiki",
    "@traaaction/ui",
    "@traaaction/utils",
    "@traaaction/prisma",
    "@traaaction/email",
    "@traaaction/embed-react",
    "@boxyhq/saml-jackson",
  ],
  outputFileTracingIncludes: {
    "/api/auth/saml/token": [
      "./node_modules/jose/**/*",
      "./node_modules/openid-client/**/*",
    ],
  },
  experimental: {
    optimizePackageImports: [
      "@traaaction/email",
      "@traaaction/ui",
      "@traaaction/utils",
      "@team-plain/typescript-sdk",
      "lucide-react",
      "@radix-ui/react-hover-card",
      "motion",
      "react-hook-form",
    ],
    // Optimisations supplémentaires pour le développement
    webVitalsAttribution: ["CLS", "LCP"],
    // Améliore les performances de compilation
    optimizeServerReact: true,
    // Utilise le SWC minifier (plus rapide)
    swcMinify: true,
  },
  // Configuration du compilateur pour de meilleures performances
  compiler: {
    removeConsole: false, // Garder les console.log en dev
  },
  // Optimisation du cache et de la mémoire
  onDemandEntries: {
    // période pendant laquelle une page reste en cache (en ms)
    maxInactiveAge: 60 * 1000, // 1 minute au lieu de 15 secondes par défaut
    // nombre de pages à garder simultanément
    pagesBufferLength: 5, // réduit de 2 à 5 pour équilibrer
  },
  webpack: (config, { webpack, isServer }) => {
    if (isServer) {
      config.plugins.push(
        // mute errors for unused typeorm deps
        new webpack.IgnorePlugin({
          resourceRegExp:
            /(^@google-cloud\/spanner|^@mongodb-js\/zstd|^aws-crt|^aws4$|^pg-native$|^mongodb-client-encryption$|^@sap\/hana-client$|^@sap\/hana-client\/extension\/Stream$|^snappy$|^react-native-sqlite-storage$|^bson-ext$|^cardinal$|^kerberos$|^hdb-pool$|^sql.js$|^sqlite3$|^better-sqlite3$|^ioredis$|^typeorm-aurora-data-api-driver$|^pg-query-stream$|^oracledb$|^mysql$|^snappy\/package\.json$|^cloudflare:sockets$)/,
        }),
      );

      config.plugins = [...config.plugins, new PrismaPlugin()];
    }

    config.module = {
      ...config.module,
      exprContextCritical: false,
    };

    config.resolve = config.resolve || {};
    config.resolve.alias = {
      ...(config.resolve.alias || {}),
      "zod/v3": path.resolve(__dirname, "lib/zod-v3-shim.ts"),
    };

    return config;
  },
  images: {
    remotePatterns: [
      // Traaaction: allow Traaaction asset domains for when logos are hosted
      {
        hostname: "cdn.traaaction.com",
      },
      {
        hostname: "assets.traaaction.com",
      },
      {
        hostname: "traaaction.com",
      },
      {
        hostname: "app.traaaction.com",
      },
      // Third-party image sources
      {
        hostname: "www.google.com",
      },
      {
        hostname: "avatar.vercel.sh",
      },
      {
        hostname: "faisalman.github.io",
      },
      {
        hostname: "api.dicebear.com",
      },
      {
        hostname: "pbs.twimg.com",
      },
      {
        hostname: "lh3.googleusercontent.com",
      },
      {
        hostname: "avatars.githubusercontent.com",
      },
      {
        hostname: "media.cleanshot.cloud", // only for staging purposes
      },
    ],
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          {
            key: "Referrer-Policy",
            value: "no-referrer-when-downgrade",
          },
          {
            key: "X-DNS-Prefetch-Control",
            value: "on",
          },
          {
            key: "X-Frame-Options",
            value: "DENY",
          },
        ],
      },
      {
        source: "/embed/:path*",
        headers: [
          {
            key: "Content-Security-Policy",
            value: "frame-ancestors *",
          },
        ],
      },
    ];
  },
  async redirects() {
    return [
      {
        source: "/",
        has: [
          {
            type: "host",
            value: "app.dub.sh",
          },
        ],
        destination: "https://app.traaaction.com",
        permanent: true,
        statusCode: 301,
      },
      {
        source: "/:path*",
        has: [
          {
            type: "host",
            value: "app.dub.sh",
          },
        ],
        destination: "https://app.traaaction.com/:path*",
        permanent: true,
        statusCode: 301,
      },
      {
        source: "/",
        has: [
          {
            type: "host",
            value: "staging.dub.sh",
          },
        ],
        destination: "https://traaaction.com",
        permanent: true,
        statusCode: 301,
      },
      {
        source: "/",
        has: [
          {
            type: "host",
            value: "preview.dub.sh",
          },
        ],
        destination: "https://preview.traaaction.com",
        permanent: true,
        statusCode: 301,
      },
      {
        source: "/",
        has: [
          {
            type: "host",
            value: "admin.dub.sh",
          },
        ],
        destination: "https://admin.traaaction.com",
        permanent: true,
        statusCode: 301,
      },
    ];
  },
  async rewrites() {
    return [
      // for dub proxy
      {
        source: "/_proxy/dub/track/click",
        destination: "https://api.traaaction.com/track/click",
      },
    ];
  },
};
