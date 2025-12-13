import { BlurImage } from "@traaaction/ui";
import { Program } from "@prisma/client";
import Link from "next/link";

export function PartnerBanner({
  program,
}: {
  program: Pick<Program, "name" | "logo" | "slug">;
}) {
  return (
    <div className="absolute left-1/2 top-0 z-10 flex h-[60px] w-screen -translate-x-1/2 items-center justify-center gap-2 border-b border-neutral-200 bg-neutral-50/80 p-3 backdrop-blur-sm">
      {program.logo && (
        <div className="relative size-6 shrink-0 overflow-hidden rounded-full">
          <BlurImage
            src={program.logo}
            alt="Program logo"
            fill
            className="object-cover"
          />
        </div>
      )}
      <p className="text-left text-sm text-neutral-800">
        <Link
          href={`/${program.slug}`}
          className="font-semibold underline-offset-2 transition-colors hover:underline"
        >
          {program.name}
        </Link>{" "}
        uses{" "}
        <a
          href="https://traaaction.com/partners"
          target="_blank"
          className="font-semibold underline-offset-2 transition-colors hover:underline"
        >
          Traaaction {/* Traaaction: Changed "Traaaction Partners" to "Traaaction" */}
        </a>{" "}
        to power their student program {/* Traaaction: Changed "affiliate program" to "student program" */}
      </p>
    </div>
  );
}
