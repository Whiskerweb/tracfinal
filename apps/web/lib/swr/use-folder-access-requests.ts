import { FolderAccessRequest } from "@traaaction/prisma/client";
import { fetcher } from "@traaaction/utils";
import useSWR from "swr";
import useWorkspace from "./use-workspace";

export function useFolderAccessRequests() {
  const { id, plan } = useWorkspace();

  const { data, error, isLoading, isValidating, mutate } = useSWR<
    FolderAccessRequest[]
  >(
    id && plan !== "free" && plan !== "pro"
      ? `/api/folders/access-requests?workspaceId=${id}`
      : null,
    fetcher,
    {
      dedupingInterval: 60000,
    },
  );

  return {
    accessRequests: data,
    error,
    isLoading,
    isValidating,
    mutate,
  };
}
