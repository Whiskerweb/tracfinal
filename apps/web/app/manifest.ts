// Traaaction: rebranded PWA manifest
import { MetadataRoute } from "next";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "Traaaction",
    short_name: "Traaaction",
    description:
      "Traaaction – la plateforme qui relie startups et étudiants pour créer, partager et suivre des liens à la commission.",
    start_url: "/",
    display: "standalone",
    background_color: "#ffffff",
    theme_color: "#ffffff",
    icons: [
      {
        src: "/branding/logo_principal.png",
        sizes: "192x192",
        type: "image/png",
        purpose: "maskable",
      },
      {
        src: "/branding/logo_secondaire.png",
        sizes: "512x512",
        type: "image/png",
        purpose: "maskable",
      },
      {
        src: "/branding/tracfavicon.png",
        sizes: "64x64",
        type: "image/png",
      },
    ],
  };
}
