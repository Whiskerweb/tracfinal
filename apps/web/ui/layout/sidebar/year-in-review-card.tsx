"use client";

import useWorkspace from "@/lib/swr/use-workspace";
import { cn } from "@traaaction/utils";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";

export function YearInReviewCard() {
  const pathname = usePathname();
  const { slug } = useWorkspace();

  // for next year's year in review, we can replace true with yearInReview
  if (true) return null;

  return (
    <Link
      href={`/${slug}/wrapped/2024`}
      className={cn(
        "group m-3 mt-8 h-44 select-none gap-2 overflow-hidden rounded-lg border border-neutral-200 bg-white p-3 text-[0.8125rem] transition-[height] duration-200 hover:h-52",
        pathname.endsWith("/wrapped/2024") && "h-52",
      )}
    >
      <div className="flex flex-col gap-1">
        <span className="line-clamp-1 font-medium text-neutral-900">
          Traaaction 2024 Year in Review 🎊
        </span>
        <p className="line-clamp-2 h-10 leading-5 text-neutral-500">
          Merci d’avoir propulsé vos programmes étudiants avec nous cette année !
        </p>
      </div>
      <div className="relative mt-3 aspect-[16/9] w-full shrink-0 overflow-hidden rounded border border-neutral-200 bg-neutral-100">
        <div
          className={cn(
            "absolute z-10 h-36 w-full bg-gradient-to-b from-transparent to-white transition-[opacity] duration-200 group-hover:opacity-0",
            pathname.endsWith("/wrapped/2024") && "opacity-0",
          )}
        />
        <Image
          src="/branding/logo_principal.png"
          alt="Traaaction logo with confetti"
          fill
          sizes="10vw"
          className="rounded object-cover object-center"
          draggable={false}
        />
      </div>
    </Link>
  );
}
