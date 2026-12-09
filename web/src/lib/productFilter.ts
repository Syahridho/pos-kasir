import type { Product } from "@/gen/pos/v1/product_pb";

export const ALL_CATEGORIES = "all";
const SESSION_KEY = "pos_active_category";

export function loadSavedCategory(): string {
  try {
    return sessionStorage.getItem(SESSION_KEY) || ALL_CATEGORIES;
  } catch {
    return ALL_CATEGORIES;
  }
}

export function saveActiveCategory(categoryId: string): void {
  try {
    sessionStorage.setItem(SESSION_KEY, categoryId);
  } catch {
    // Abaikan jika sessionStorage tidak tersedia.
  }
}

export function filterProductsByCategory<T extends { product: Product }>(
  items: readonly T[],
  activeCategory: string,
): T[] {
  if (activeCategory === ALL_CATEGORIES) {
    return [...items];
  }
  return items.filter((item) => item.product.categoryId === activeCategory);
}

export function countProductsByCategory(
  products: readonly Product[],
): Map<string, number> {
  const counts = new Map<string, number>();
  for (const p of products) {
    if (p.categoryId) {
      counts.set(p.categoryId, (counts.get(p.categoryId) ?? 0) + 1);
    }
  }
  return counts;
}
