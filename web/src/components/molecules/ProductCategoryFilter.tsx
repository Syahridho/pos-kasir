import { Button } from "@/components/ui/button";
import type { ProductCategory } from "@/gen/pos/v1/product_pb";
import { ALL_CATEGORIES } from "@/lib/productFilter";

type ProductCategoryFilterProps = {
  categories: ProductCategory[];
  activeCategory: string;
  totalCount: number;
  countsByCategory: Map<string, number>;
  onSelectCategory: (categoryId: string) => void;
};

export function ProductCategoryFilter({
  categories,
  activeCategory,
  totalCount,
  countsByCategory,
  onSelectCategory,
}: ProductCategoryFilterProps) {
  return (
    <div
      role="tablist"
      aria-label="Filter kategori produk"
      className="flex items-center gap-2 overflow-x-auto pb-1"
    >
      <Button
        type="button"
        role="tab"
        aria-selected={activeCategory === ALL_CATEGORIES}
        size="sm"
        variant={activeCategory === ALL_CATEGORIES ? "default" : "outline"}
        onClick={() => onSelectCategory(ALL_CATEGORIES)}
        className="shrink-0 rounded-full"
      >
        Semua ({totalCount})
      </Button>

      {categories.map((cat) => {
        const isActive = activeCategory === cat.id;
        const count = countsByCategory.get(cat.id) ?? 0;
        return (
          <Button
            key={cat.id}
            type="button"
            role="tab"
            aria-selected={isActive}
            size="sm"
            variant={isActive ? "default" : "outline"}
            onClick={() => onSelectCategory(cat.id)}
            className="shrink-0 rounded-full"
          >
            {cat.name} ({count})
          </Button>
        );
      })}
    </div>
  );
}
