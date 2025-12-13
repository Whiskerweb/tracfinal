// Traaaction: Runtime-aware user existence check
// This function works in both Edge Runtime (middleware) and Node Runtime (API routes)
// - In Edge: uses prismaEdge (HTTP adapter or mock)
// - In Node: uses standard Prisma client for Railway MySQL

export const checkIfUserExists = async (userId: string): Promise<boolean> => {
  // Detect runtime environment
  const isEdgeRuntime = 
    typeof (globalThis as any).EdgeRuntime !== "undefined" || 
    process.env.NEXT_RUNTIME === "edge";

  try {
    if (isEdgeRuntime) {
      // Edge Runtime: use prismaEdge (which may be mocked if no HTTP connection)
      const { prismaEdge } = await import("@traaaction/prisma/edge");
      
      const user = await prismaEdge.user.findUnique({
        where: { id: userId },
        select: { id: true },
      });

      // If prismaEdge is mocked, it returns null, which means we can't verify
      // In this case, we'll return true to avoid blocking the flow
      // (The middleware should handle auth checks via NextAuth session anyway)
      return user !== null;
    } else {
      // Node Runtime: use standard Prisma client for Railway
      const { prisma } = await import("@traaaction/prisma");
      
      const user = await prisma.user.findUnique({
        where: { id: userId },
        select: { id: true },
      });

      return user !== null;
    }
  } catch (error) {
    console.error("[checkIfUserExists] Error checking user existence:", error);
    
    // Traaaction: In case of error (e.g., DB connection issue), return false
    // This will trigger proper error messages upstream
    return false;
  }
};
