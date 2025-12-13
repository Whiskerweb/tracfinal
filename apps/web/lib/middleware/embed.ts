import { NextRequest, NextResponse } from "next/server";
import { parse } from "./utils";

export function EmbedMiddleware(req: NextRequest) {
  const { searchParamsObj, fullPath } = parse(req);

  if (searchParamsObj.token) {
    return NextResponse.rewrite(new URL(`/app.traaaction.com${fullPath}`, req.url));
  }

  // TODO: Show token expiry page
  return NextResponse.redirect(new URL("/", req.url));
}
