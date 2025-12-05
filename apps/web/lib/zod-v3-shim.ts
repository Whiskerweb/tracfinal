// apps/web/lib/zod-v3-shim.ts

// Shim local pour "zod/v3".
// Certaines librairies (comme zod-to-json-schema) importent "zod/v3",
// mais le package zod que nous utilisons n'exporte pas ce chemin.
// On ré-exporte donc tout depuis "zod" pour garder le comportement attendu.

export * from "zod";




