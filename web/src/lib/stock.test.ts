import { describe, expect, it } from "vitest";

import type { Product } from "@/gen/pos/v1/product_pb";
import {
  canAddToCart,
  isProductOutOfStock,
  stockStatusOf,
} from "@/lib/stock";

function makeProduct(
  trackStock: boolean,
  stockQuantity: number,
  lowStockThreshold = 5,
): Product {
  return {
    $typeName: "pos.v1.Product",
    id: "p1",
    name: "Kopi Susu",
    price: 18000n,
    isActive: true,
    imageUrl: "",
    categoryId: "",
    trackStock,
    stockQuantity,
    lowStockThreshold,
    archivedAt: "",
    updatedAt: "",
  };
}

describe("stock helpers", () => {
  it("produk tanpa pelacakan stok bisa ditambah tanpa batas", () => {
    const p = makeProduct(false, 0);
    expect(stockStatusOf(p)).toBe("untracked");
    expect(isProductOutOfStock(p)).toBe(false);
    expect(canAddToCart(p, 999)).toBe(true);
  });

  it("produk dengan stok 0 berstatus Habis dan kartu nonaktif", () => {
    const p = makeProduct(true, 0);
    expect(stockStatusOf(p)).toBe("out");
    expect(isProductOutOfStock(p)).toBe(true);
    expect(canAddToCart(p, 0)).toBe(false);
  });

  it("produk dengan stok <= ambang berstatus Menipis", () => {
    const p = makeProduct(true, 3, 5);
    expect(stockStatusOf(p)).toBe("low");
    expect(canAddToCart(p, 2)).toBe(true);
    expect(canAddToCart(p, 3)).toBe(false);
  });

  it("produk dengan stok > ambang berstatus Aman", () => {
    const p = makeProduct(true, 10, 5);
    expect(stockStatusOf(p)).toBe("ok");
  });
});
