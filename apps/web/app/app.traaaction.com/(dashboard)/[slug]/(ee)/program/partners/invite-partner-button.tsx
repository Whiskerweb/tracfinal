"use client";

import { PARTNER_SINGULAR } from "@/lib/constants/traaaction-branding";
import { Button, useKeyboardShortcut, useMediaQuery } from "@traaaction/ui";
import { useInvitePartnerSheet } from "./invite-partner-sheet";

export function InvitePartnerButton() {
  const { isMobile } = useMediaQuery();
  const { invitePartnerSheet, setIsOpen: setShowInvitePartnerSheet } =
    useInvitePartnerSheet();

  useKeyboardShortcut("p", () => setShowInvitePartnerSheet(true));

  return (
    <>
      {invitePartnerSheet}
      <Button
        type="button"
        onClick={() => setShowInvitePartnerSheet(true)}
        text={`Invite${isMobile ? "" : ` ${PARTNER_SINGULAR.toLowerCase()}`}`}
        shortcut="P"
        className="h-8 px-3 sm:h-9"
      />
    </>
  );
}
