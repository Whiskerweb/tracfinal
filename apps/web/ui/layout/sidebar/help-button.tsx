import { CircleQuestion } from "@traaaction/ui";

export async function HelpButton() {
  return (
    <a
      href="https://traaaction.com/contact/support"
      target="_blank"
      className="text-content-default hover:bg-bg-inverted/5 flex size-11 shrink-0 items-center justify-center rounded-lg"
    >
      <CircleQuestion className="size-5" strokeWidth={2} />
    </a>
  );
}
