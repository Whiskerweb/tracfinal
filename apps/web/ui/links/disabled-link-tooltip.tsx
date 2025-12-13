import { StatusBadge, Tooltip } from "@traaaction/ui";

export const DisabledLinkTooltip = () => {
  return (
    <Tooltip content="This link is disabled. It will redirect to its [domain's not found URL](https://traaaction.com/help/article/setting-not-found-url), and its stats will be excluded from [your overall stats](https://traaaction.com/help/article/dub-analytics).">
      <StatusBadge variant="neutral" size="sm" icon={null}>
        Disabled
      </StatusBadge>
    </Tooltip>
  );
};
