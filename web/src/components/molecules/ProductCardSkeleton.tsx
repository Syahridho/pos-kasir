import { Skeleton } from "@/components/ui/skeleton";

export function ProductCardSkeleton() {
  return (
    <div className="rounded-lg border bg-card p-3 shadow-sm">
      <Skeleton className="mb-2 aspect-[4/3] w-full rounded-md motion-reduce:animate-none" />
      <Skeleton className="h-5 w-3/4 motion-reduce:animate-none" />
      <Skeleton className="mt-1 h-5 w-1/2 motion-reduce:animate-none" />
    </div>
  );
}
