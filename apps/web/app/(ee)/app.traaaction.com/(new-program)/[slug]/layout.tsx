import WorkspaceAuth from "app/app.traaaction.com/(dashboard)/[slug]/auth";
import { ReactNode } from "react";

export default function NewProgramWorkspaceLayout({
  children,
}: {
  children: ReactNode;
}) {
  return <WorkspaceAuth>{children}</WorkspaceAuth>;
}
