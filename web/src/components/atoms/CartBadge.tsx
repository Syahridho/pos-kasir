import { cn } from "@/lib/utils";

type CartBadgeProps = {
  totalQty: number;
  popKey?: number;
  animating?: boolean;
  className?: string;
};

export function CartBadge({
  totalQty,
  popKey = 0,
  animating = false,
  className,
}: CartBadgeProps) {
  if (totalQty <= 0) return null;

  return (
    <span
      key={popKey}
      aria-hidden="true"
      className={cn(
        "flex h-5 min-w-[20px] items-center justify-center rounded-full bg-destructive px-1 text-[11px] font-bold leading-none text-white tabular-nums",
        animating && "animate-badge-pop motion-reduce:animate-none",
        className,
      )}
    >
      {totalQty > 99 ? "99+" : totalQty}
    </span>
  );
}
