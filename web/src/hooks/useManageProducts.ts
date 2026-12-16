import { useCallback, useEffect, useState } from "react";

import { productClient, uploadImage } from "@/api";
import type { Product, ProductCategory } from "@/gen/pos/v1/product_pb";
import { useAuth } from "@/hooks/useAuth";
import { updateProductsMemoryCache } from "@/hooks/useProducts";
import { saveProductsCache } from "@/lib/offlineDb";
import { errorText } from "@/lib/pos";

export function useManageProducts() {
  const { employee } = useAuth();
  const storeId = employee?.storeId ?? null;
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<ProductCategory[]>([]);
  const [uncategorizedCount, setUncategorizedCount] = useState(0);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const syncOfflineCache = useCallback(
    (list: Product[], cats: ProductCategory[]) => {
      if (!storeId) return;
      const activeOnly = list.filter((p) => !p.archivedAt && p.isActive);
      // Segarkan cache memori useProducts agar kembali ke / (Kasir) langsung menampilkan perubahan.
      updateProductsMemoryCache(storeId, activeOnly, cats);
      void saveProductsCache(
        storeId,
        activeOnly.map((p) => ({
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
    },
    [storeId],
  );

  const loadAll = useCallback(async () => {
    const [prodRes, catRes] = await Promise.all([
      productClient.listProducts({ includeArchived: true }),
      productClient.listProductCategories({}),
    ]);
    setProducts(prodRes.products);
    setCategories(catRes.categories);
    setUncategorizedCount(catRes.uncategorizedCount);
    setError(null);
    syncOfflineCache(prodRes.products, catRes.categories);
  }, [syncOfflineCache]);

  useEffect(() => {
    let active = true;
    setIsLoading(true);
    Promise.all([
      productClient.listProducts({ includeArchived: true }),
      productClient.listProductCategories({}),
    ])
      .then(([prodRes, catRes]) => {
        if (!active) return;
        setProducts(prodRes.products);
        setCategories(catRes.categories);
        setUncategorizedCount(catRes.uncategorizedCount);
        setError(null);
        syncOfflineCache(prodRes.products, catRes.categories);
      })
      .catch((e) => {
        if (active) setError(errorText(e));
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, [syncOfflineCache]);

  const retryLoad = useCallback(async () => {
    setIsLoading(true);
    try {
      await loadAll();
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, [loadAll]);

  const createProduct = useCallback(
    async (input: {
      name: string;
      price: number;
      categoryId: string;
      imageFile: File | null;
    }) => {
      let imageUrl = "";
      if (input.imageFile) {
        imageUrl = await uploadImage(input.imageFile);
      }
      await productClient.createProduct({
        name: input.name,
        price: BigInt(input.price),
        categoryId: input.categoryId,
        imageUrl,
      });
      await loadAll();
    },
    [loadAll],
  );

  const updateProduct = useCallback(
    async (input: {
      id: string;
      name: string;
      price: number;
      categoryId: string;
      imageFile: File | null;
      clearImage: boolean;
      updatedAt: string;
    }) => {
      let imageUrl = "";
      if (input.imageFile) {
        imageUrl = await uploadImage(input.imageFile);
      }
      await productClient.updateProduct({
        id: input.id,
        name: input.name,
        price: BigInt(input.price),
        categoryId: input.categoryId,
        imageUrl,
        clearImage: input.clearImage && !input.imageFile,
        updatedAt: input.updatedAt,
      });
      await loadAll();
    },
    [loadAll],
  );

  const archiveProduct = useCallback(
    async (id: string) => {
      await productClient.archiveProduct({ id });
      await loadAll();
    },
    [loadAll],
  );

  const restoreProduct = useCallback(
    async (id: string) => {
      await productClient.restoreProduct({ id });
      await loadAll();
    },
    [loadAll],
  );

  const createCategory = useCallback(
    async (name: string) => {
      await productClient.createProductCategory({ name });
      await loadAll();
    },
    [loadAll],
  );

  const updateCategory = useCallback(
    async (id: string, name: string) => {
      await productClient.updateProductCategory({ id, name });
      await loadAll();
    },
    [loadAll],
  );

  const previewDeleteCategory = useCallback(async (id: string) => {
    const res = await productClient.previewDeleteProductCategory({ id });
    return {
      affectedProducts: res.affectedProducts,
      affectedDiscounts: res.affectedDiscounts,
    };
  }, []);

  const deleteCategory = useCallback(
    async (id: string) => {
      const res = await productClient.deleteProductCategory({ id });
      await loadAll();
      return {
        affectedProducts: res.affectedProducts,
        deactivatedDiscounts: res.deactivatedDiscounts,
      };
    },
    [loadAll],
  );

  const reorderCategories = useCallback(
    async (ids: string[]) => {
      await productClient.reorderProductCategories({ ids });
      await loadAll();
    },
    [loadAll],
  );

  return {
    products,
    categories,
    uncategorizedCount,
    isLoading,
    error,
    reload: loadAll,
    retryLoad,
    createProduct,
    updateProduct,
    archiveProduct,
    restoreProduct,
    createCategory,
    updateCategory,
    previewDeleteCategory,
    deleteCategory,
    reorderCategories,
  };
}
