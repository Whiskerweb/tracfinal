import { Button } from "@traaaction/ui";

export const CompleteStepButton = ({
  onClick,
  loading,
}: {
  onClick: () => void;
  loading?: boolean;
}) => {
  return (
    <Button text="Mark step as complete" loading={loading} onClick={onClick} />
  );
};
