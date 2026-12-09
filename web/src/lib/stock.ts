import type { Product } from "@/gen/pos/v1/product_pb";

export type StockStatus = "untracked" | "ok" | "low" | "out";

export function stockStatusOf(product: Product): StockStatus {
  if (!product.trackStock) return "untracked";
  if (product.stockQuantity <= 0) return "out";
  if (product.stockQuantity <= product.lowStockThreshold) return "low";
  return "ok";
}

export function isProductOutOfStock(product: Product): boolean {
  return product.trackStock && product.stockQuantity <= 0;
}

export function canAddToCart(product: Product, currentQty: number): boolean {
  if (!product.trackStock) return true;
  return currentQty + 1 <= product.stockQuantity;
}
