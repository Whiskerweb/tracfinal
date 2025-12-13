"use client";

import { PartnerLinkStructure } from "@traaaction/prisma/client";
import { getDomainWithoutWWW } from "@traaaction/utils";

export const getLinkStructureOptions = ({
  domain,
  url,
}: {
  domain?: string | null;
  url?: string | null;
}) => {
  const shortDomain = domain || "refer.traaaction.com";
  const websiteDomain = (url && getDomainWithoutWWW(url)) || "traaaction.com";

  return [
    {
      id: PartnerLinkStructure.short,
      label: "Short Link",
      example: `${shortDomain}/{partner-link-key}`,
      recommended: true,
    },
    {
      id: PartnerLinkStructure.query,
      label: "Query Parameter",
      example: `${websiteDomain}?via={partner-link-key}`,
    },
    // {
    //   id: PartnerLinkStructure.path,
    //   label: "Dynamic path",
    //   example: `${websiteDomain}/refer/{partner-link-key}`,
    // },
  ];
};
