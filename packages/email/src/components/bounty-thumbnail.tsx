import { cn, DUB_WORDMARK } from "@traaaction/utils";

export function BountyThumbnailImage({
  type,
  className,
}: {
  type: "performance" | "submission";
  className?: string;
}) {
  return (
    <img
      src={DUB_WORDMARK}
      alt={type === "performance" ? "Performance bounty" : "Submission bounty"}
      width={118}
      height={118}
      className={cn("mx-auto my-auto object-contain", className)}
      style={{
        display: "block",
        margin: "0 auto",
        maxWidth: "118px",
        maxHeight: "118px",
      }}
    />
  );
}
