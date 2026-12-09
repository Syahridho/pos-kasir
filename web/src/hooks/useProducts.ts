import { useCallback, useEffect, useState } from "react";

import { productClient } from "@/api";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import {
  loadProductsCache,
  PRODUCTS_STALE_WARN_MS,
  saveProductsCache,
} from "@/lib/offlineDb";
import { errorText } from "@/lib/pos";

const MEM_STALE_MS = 60_000;

let memProducts: Product[] | null = null;
let memCategories: ProductCategory[] = [];
let memFetchedAt = 0;
let inFlightProducts: Promise<[Product[], ProductCategory[]]> | null = null;

const fetchProducts = () =>
  productClient.listProducts({}).then((res) => res.products);

const fetchCategoriesSafe = async (): Promise<ProductCategory[]> => {
  try {
    const res = await productClient.listProductCategories({});
    return res.categories;
  } catch {
    return [];
  }
};

function fetchProductsDedup(force = false): Promise<[Product[], ProductCategory[]]> {
  if (!force && inFlightProducts) return inFlightProducts;
  inFlightProducts = Promise.all([fetchProducts(), fetchCategoriesSafe()])
    .then(([list, cats]) => {
      memProducts = list;
      memCategories = cats;
      memFetchedAt = Date.now();
      return [list, cats] as [Product[], ProductCategory[]];
    })
    .finally(() => {
      inFlightProducts = null;
    });
  return inFlightProducts;
}

function mapCachedProducts(
  rows: Awaited<ReturnType<typeof loadProductsCache>>["products"],
): Product[] {
  return rows.map((r) => ({
    $typeName: "pos.v1.Product",
    id: r.id,
    name: r.name,
    price: BigInt(r.price),
    isActive: true,
    imageUrl: r.imageUrl,
    categoryId: r.categoryId,
    trackStock: r.trackStock,
    stockQuantity: r.stockQuantity,
    lowStockThreshold: r.lowStockThreshold,
    archivedAt: "",
    updatedAt: "",
  }));
}

function mapCachedCategories(
  rows: Awaited<ReturnType<typeof loadProductsCache>>["categories"],
): ProductCategory[] {
  return rows.map((c) => ({
    $typeName: "pos.v1.ProductCategory",
    id: c.id,
    name: c.name,
    sortOrder: c.sortOrder,
    productCount: 0,
  }));
}

async function persistProducts(list: Product[], cats: ProductCategory[]) {
  await saveProductsCache(
    list.map((p) => ({
      id: p.id,
      name: p.name,
      price: Number(p.price),
      imageUrl: p.imageUrl,
      categoryId: p.categoryId,
      trackStock: p.trackStock,
      stockQuantity: p.stockQuantity,
      lowStockThreshold: p.lowStockThreshold,
    })),
    cats.map((c) => ({
      id: c.id,
      name: c.name,
      sortOrder: c.sortOrder,
    })),
  ).catch(() => {});
}

export function useProducts() {
  const [products, setProducts] = useState<Product[]>(() => memProducts ?? []);
  const [categories, setCategories] = useState<ProductCategory[]>(
    () => memCategories,
  );
  const [isLoading, setIsLoading] = useState(() => memProducts === null);
  const [error, setError] = useState<string | null>(null);
  const [lastSyncAt, setLastSyncAt] = useState<number | null>(() =>
    memFetchedAt > 0 ? memFetchedAt : null,
  );

  useEffect(() => {
    let active = true;

    if (memProducts !== null && Date.now() - memFetchedAt < MEM_STALE_MS) {
      setIsLoading(false);
      return () => {
        active = false;
      };
    }

    if (memProducts === null) {
      loadProductsCache()
        .then((cached) => {
          if (!active || cached.products.length === 0) return;
          setProducts(mapCachedProducts(cached.products));
          setCategories(mapCachedCategories(cached.categories));
          setLastSyncAt(cached.lastSyncAt);
          setIsLoading(false);
        })
        .catch(() => {});
    }

    fetchProductsDedup(false)
      .then(([list, cats]) => {
        if (!active) return;
        setProducts(list);
        setCategories(cats);
        setError(null);
        setLastSyncAt(Date.now());
        void persistProducts(list, cats);
      })
      .catch(async (e: unknown) => {
        if (!active) return;
        const cached = await loadProductsCache().catch(() => null);
        if (cached && cached.products.length > 0 && active) {
          setProducts(mapCachedProducts(cached.products));
          setCategories(mapCachedCategories(cached.categories));
          setLastSyncAt(cached.lastSyncAt);
          setError(null);
        } else if (active) {
          setError(errorText(e));
        }
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  /** Muat ulang setelah menyimpan produk; daftar lama tetap tampil selama proses. */
  const reload = useCallback(async () => {
    const [list, cats] = await fetchProductsDedup(true);
    setProducts(list);
    if (cats.length > 0) setCategories(cats);
    setError(null);
    setLastSyncAt(Date.now());
    void persistProducts(list, cats);
  }, []);

  /** Coba lagi dari keadaan gagal memuat. */
  const retryLoad = useCallback(async () => {
    try {
      const [list, cats] = await fetchProductsDedup(true);
      setProducts(list);
      setCategories(cats);
      setError(null);
      setLastSyncAt(Date.now());
      void persistProducts(list, cats);
    } catch (e) {
      setError(errorText(e));
    }
  }, []);

  const isStale =
    lastSyncAt !== null && Date.now() - lastSyncAt > PRODUCTS_STALE_WARN_MS;

  return {
    products,
    categories,
    isLoading,
    error,
    lastSyncAt,
    isStale,
    reload,
    retryLoad,
  };
}
