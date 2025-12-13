import { Tooltip } from "@traaaction/ui";
import { Traaaction_TRUSTED_BADGE } from "@traaaction/utils";

export function TrustedPartnerBadge() {
  return (
    <Tooltip
      content={
        <div className="flex max-w-xs items-start gap-2 p-3">
          <img
            alt="Trusted student badge"
            src={DUB_TRUSTED_BADGE}
            className="size-6 shrink-0 rounded-md"
          />
          <div className="flex flex-col gap-1">
            <span className="text-sm font-semibold text-neutral-900">
              Trusted Student {/* Traaaction: Changed "Partner" to "Student" */}
            </span>
            <span className="text-sm font-normal text-neutral-600">
              This student is a top-performer and trusted on Traaaction. {/* Traaaction: Changed "partner" and "Traaaction Partner Network" */}
            </span>
          </div>
        </div>
      }
    >
      <div className="absolute -bottom-1 -right-1 overflow-hidden rounded-md transition-transform duration-100 hover:scale-[1.15]">
        <img
          alt="Trusted student badge"
          src={DUB_TRUSTED_BADGE}
          className="size-6"
        />
      </div>
    </Tooltip>
  );
}
