import { BountyProps } from "@/lib/types";
import { cn } from "@traaaction/utils";

export function BountyThumbnailImage({
  bounty,
  className,
}: {
  bounty: Pick<BountyProps, "type">;
  className?: string;
}) {
  return (
    <img
      {...(bounty.type === "performance"
        ? {
            src: "/branding/logo_secondaire.png/icons/trophy.webp",
            alt: "Trophy thumbnail",
          }
        : {
            src: "/branding/logo_secondaire.png/icons/heart.webp",
            alt: "Heart thumbnail",
          })}
      className={cn("size-full object-contain", className)}
    />
  );
}
