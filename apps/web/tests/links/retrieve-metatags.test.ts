import { expect, test } from "vitest";
import { IntegrationHarness } from "../utils/integration";

test("GET /links/metatags", async (ctx) => {
  const h = new IntegrationHarness(ctx);
  const { http } = await h.init();

  const { status, data: metatags } = await http.get({
    path: "/links/metatags",
    query: {
      url: "https://traaaction.com",
    },
  });

  expect(status).toEqual(200);
  expect(metatags).toStrictEqual({
    title: "Dub - The Modern Link Attribution Platform",
    description:
      "Dub is the modern link attribution platform for short links, conversion tracking, and affiliate programs.",
    image: "/branding/logo_secondaire.png/thumbnail.jpg",
    poweredBy: "Dub - The Modern Link Attribution Platform",
  });
});
