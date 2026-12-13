import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type KeyboardEvent,
  type WheelEvent,
} from "react";

import { Button } from "@/components/ui/button";
import type { ProductCategory } from "@/gen/pos/v1/product_pb";
import { ALL_CATEGORIES } from "@/lib/productFilter";
import { cn } from "@/lib/utils";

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
  const listRef = useRef<HTMLDivElement | null>(null);
  const [canScrollLeft, setCanScrollLeft] = useState(false);
  const [canScrollRight, setCanScrollRight] = useState(false);

  const updateScrollHints = useCallback(() => {
    const el = listRef.current;
    if (!el) return;
    setCanScrollLeft(el.scrollLeft > 4);
    setCanScrollRight(el.scrollLeft + el.clientWidth < el.scrollWidth - 4);
  }, []);

  useEffect(() => {
    const frame = requestAnimationFrame(updateScrollHints);
    const el = listRef.current;
    if (!el || typeof ResizeObserver === "undefined") {
      return () => cancelAnimationFrame(frame);
    }
    const observer = new ResizeObserver(updateScrollHints);
    observer.observe(el);
    return () => {
      cancelAnimationFrame(frame);
      observer.disconnect();
    };
  }, [categories, totalCount, updateScrollHints]);

  useEffect(() => {
    const el = listRef.current;
    if (!el) return;
    const activeEl = el.querySelector<HTMLElement>('[aria-selected="true"]');
    if (!activeEl || typeof activeEl.scrollIntoView !== "function") return;
    const prefersReduced =
      typeof window !== "undefined" &&
      window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
    activeEl.scrollIntoView({
      behavior: prefersReduced ? "auto" : "smooth",
      inline: "center",
      block: "nearest",
    });
  }, [activeCategory, categories]);

  const handleWheel = (e: WheelEvent<HTMLDivElement>) => {
    const el = listRef.current;
    if (!el || el.scrollWidth <= el.clientWidth) return;
    if (e.deltaX === 0 && e.deltaY !== 0) {
      el.scrollLeft += e.deltaY;
    }
  };

  const handleKeyDown = (e: KeyboardEvent<HTMLDivElement>) => {
    if (e.key !== "ArrowLeft" && e.key !== "ArrowRight") return;
    const el = listRef.current;
    if (!el) return;
    const tabs = Array.from(el.querySelectorAll<HTMLElement>('[role="tab"]'));
    if (tabs.length === 0) return;
    const currentIndex = tabs.indexOf(document.activeElement as HTMLElement);
    if (currentIndex === -1) return;
    e.preventDefault();
    const nextIndex =
      e.key === "ArrowRight"
        ? (currentIndex + 1) % tabs.length
        : (currentIndex - 1 + tabs.length) % tabs.length;
    tabs[nextIndex]?.focus();
  };

  return (
    <div className="relative w-full min-w-0">
      <div
        aria-hidden="true"
        className={cn(
          "pointer-events-none absolute inset-y-0 left-0 z-10 w-8 bg-gradient-to-r from-card to-transparent transition-opacity duration-200 motion-reduce:transition-none",
          canScrollLeft ? "opacity-100" : "opacity-0",
        )}
      />
      <div
        aria-hidden="true"
        className={cn(
          "pointer-events-none absolute inset-y-0 right-0 z-10 w-8 bg-gradient-to-l from-card to-transparent transition-opacity duration-200 motion-reduce:transition-none",
          canScrollRight ? "opacity-100" : "opacity-0",
        )}
      />

      <div
        ref={listRef}
        role="tablist"
        aria-label="Filter kategori produk"
        onScroll={updateScrollHints}
        onWheel={handleWheel}
        onKeyDown={handleKeyDown}
        className="no-scrollbar flex w-full min-w-0 snap-x snap-proximity items-center gap-2 overflow-x-auto overscroll-x-contain scroll-smooth touch-pan-x motion-reduce:scroll-auto lg:flex-wrap"
      >
        <Button
          type="button"
          role="tab"
          aria-selected={activeCategory === ALL_CATEGORIES}
          size="sm"
          variant={activeCategory === ALL_CATEGORIES ? "default" : "outline"}
          onClick={() => onSelectCategory(ALL_CATEGORIES)}
          className="snap-start shrink-0 whitespace-nowrap rounded-full"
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
              className="snap-start shrink-0 whitespace-nowrap rounded-full"
            >
              {cat.name} ({count})
            </Button>
          );
        })}
      </div>
    </div>
  );
}
