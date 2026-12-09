import { ProductCardSkeleton } from "@/components/molecules/ProductCardSkeleton";
import { Skeleton } from "@/components/ui/skeleton";

const SKELETON_COUNT = 6;
const CHIP_SKELETON_COUNT = 4;

export function ProductGridSkeleton() {
  return (
    <>
      <p className="sr-only">Memuat produk</p>
      <div aria-hidden="true" className="mb-4 flex gap-2 overflow-hidden">
        {Array.from({ length: CHIP_SKELETON_COUNT }, (_, i) => (
          <Skeleton
            key={i}
            className="h-8 w-20 shrink-0 rounded-full motion-reduce:animate-none"
          />
        ))}
      </div>
      <div
        aria-hidden="true"
        className="grid grid-cols-2 gap-3 sm:grid-cols-3 md:grid-cols-4"
      >
        {Array.from({ length: SKELETON_COUNT }, (_, i) => (
          <ProductCardSkeleton key={i} />
        ))}
      </div>
    </>
  );
}
