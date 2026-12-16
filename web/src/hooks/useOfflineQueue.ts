import { useCallback, useEffect, useRef, useState } from "react";
import { Code, ConnectError } from "@connectrpc/connect";
import { toast } from "sonner";

import { saleClient } from "@/api";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import type { CartItem } from "@/lib/cart";
import {
  getOrCreateDeviceId,
  nextOfflineReceiptNo,
  offlineDb,
  summarizeOtherStoresHeldQueue,
  toLocalIsoWithOffset,
  withSyncLock,
  type OfflineQueueItem,
  type OtherStoresHeldSummary,
} from "@/lib/offlineDb";
import { errorText } from "@/lib/pos";

const MAX_BATCH = 10;

export function useOfflineQueue(params: {
  storeId: number | null;
  userId: string | null;
  connection: ConnectionState;
  onSynced?: () => void;
}) {
  const { storeId, userId, connection, onSynced } = params;
  const [queue, setQueue] = useState<OfflineQueueItem[]>([]);
  const [isSyncing, setIsSyncing] = useState(false);
  const [otherStoresHeld, setOtherStoresHeld] = useState<OtherStoresHeldSummary>(
    {
      count: 0,
      oldestCreatedAtMs: null,
      hasStaleOver7Days: false,
    },
  );

  const onSyncedRef = useRef(onSynced);
  onSyncedRef.current = onSynced;
  const connectionRef = useRef(connection);
  connectionRef.current = connection;

  const refreshQueue = useCallback(async () => {
    if (!storeId || !userId) {
      setQueue([]);
      setOtherStoresHeld({
        count: 0,
        oldestCreatedAtMs: null,
        hasStaleOver7Days: false,
      });
      return;
    }
    const [rows, held] = await Promise.all([
      offlineDb.salesQueue
        .where("[storeId+userId]")
        .equals([storeId, userId])
        .sortBy("createdAtMs"),
      summarizeOtherStoresHeldQueue(storeId),
    ]);
    setQueue(rows.reverse());
    setOtherStoresHeld(held);
  }, [storeId, userId]);

  useEffect(() => {
    void refreshQueue();
  }, [refreshQueue]);

  const enqueueSale = useCallback(
    async (input: {
      clientSaleId?: string;
      clientReceiptNo?: string;
      shiftId?: string;
      items: CartItem[];
      subtotal: number;
      cashReceived: number;
      change: number;
    }): Promise<OfflineQueueItem> => {
      if (!storeId || !userId) throw new Error("Sesi tidak valid.");
      const deviceId = await getOrCreateDeviceId();
      const now = new Date();
      const clientSaleId = input.clientSaleId || crypto.randomUUID();
      const clientReceiptNo =
        input.clientReceiptNo || (await nextOfflineReceiptNo(storeId, now));

      const record: OfflineQueueItem = {
        clientSaleId,
        storeId,
        userId,
        deviceId,
        clientReceiptNo,
        serverReceiptNo: "",
        serverSaleId: "",
        shiftId: input.shiftId || "",
        occurredAt: toLocalIsoWithOffset(now),
        items: input.items.map((it) => ({
          productId: it.product.id,
          productName: it.product.name,
          qty: it.qty,
          clientUnitPrice: Number(it.product.price),
        })),
        subtotal: input.subtotal,
        cashReceived: input.cashReceived,
        change: input.change,
        status: "pending",
        attempts: 0,
        nextRetryAt: 0,
        lastError: "",
        needsReview: false,
        reviewReason: "",
        createdAtMs: now.getTime(),
      };
      await offlineDb.salesQueue.put(record);
      await refreshQueue();
      return record;
    },
    [storeId, userId, refreshQueue],
  );

  const syncNow = useCallback(
    async (forceRetryFailed = false) => {
      if (!storeId || !userId || connectionRef.current !== "online") return;
      await withSyncLock(async () => {
        const nowMs = Date.now();
        // Hanya sinkronkan antrean milik sesi (storeId + userId) yang sedang aktif.
        // Antrean toko lain ditahan utuh sampai pemiliknya login lagi.
        const all = await offlineDb.salesQueue
          .where("[storeId+userId]")
          .equals([storeId, userId])
          .sortBy("occurredAt");

        const batch = all
          .filter(
            (it) =>
              it.storeId === storeId &&
              it.userId === userId &&
              (it.status === "pending" ||
                (it.status === "failed" &&
                  (forceRetryFailed || it.nextRetryAt <= nowMs))),
          )
          .slice(0, MAX_BATCH);

        if (batch.length === 0) return;

        setIsSyncing(true);
        try {
          await offlineDb.salesQueue.bulkPut(
            batch.map((it) => ({ ...it, status: "syncing" as const })),
          );
          await refreshQueue();

          const res = await saleClient.syncOfflineSales({
            sales: batch.map((it) => ({
              clientSaleId: it.clientSaleId,
              clientReceiptNo: it.clientReceiptNo,
              deviceId: it.deviceId,
              occurredAt: it.occurredAt,
              cashierId: it.userId,
              shiftId: it.shiftId || "",
              items: it.items.map((line) => ({
                productId: line.productId,
                qty: BigInt(line.qty),
                clientUnitPrice: BigInt(line.clientUnitPrice),
                productName: line.productName,
              })),
              cashReceived: BigInt(it.cashReceived),
            })),
          });

          const byId = new Map(res.results.map((r) => [r.clientSaleId, r]));
          let syncedCount = 0;
          let reviewCount = 0;

          for (const it of batch) {
            const r = byId.get(it.clientSaleId);
            if (!r) {
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "failed",
                attempts: it.attempts + 1,
                nextRetryAt: Date.now() + 5000,
                lastError: "Tidak ada respons dari server.",
              });
              continue;
            }
            if (r.status === "created" || r.status === "duplicate") {
              syncedCount += 1;
              if (r.needsReview) reviewCount += 1;
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "synced",
                serverSaleId: r.saleId,
                serverReceiptNo: r.receiptNo,
                needsReview: r.needsReview,
                reviewReason: r.reviewReason,
                lastError: "",
              });
            } else {
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "conflict",
                lastError: r.message || "Terjadi konflik data produk.",
              });
            }
          }

          await refreshQueue();
          if (syncedCount > 0) {
            toast.success(
              reviewCount > 0
                ? `${syncedCount} transaksi tersinkron, ${reviewCount} perlu ditinjau`
                : `${syncedCount} transaksi tersinkron`,
            );
            onSyncedRef.current?.();
          }
        } catch (err) {
          const isAuth =
            err instanceof ConnectError && err.code === Code.Unauthenticated;
          const isPermanent =
            err instanceof ConnectError &&
            (err.code === Code.PermissionDenied ||
              err.code === Code.InvalidArgument);

          for (const it of batch) {
            if (isAuth) {
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "pending",
                lastError: "Sesi habis, silakan login ulang.",
              });
            } else if (isPermanent) {
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "conflict",
                lastError: errorText(err),
              });
            } else {
              const attempts = it.attempts + 1;
              const baseDelay = Math.min(60_000, 2000 * 2 ** (attempts - 1));
              const jitter = Math.floor(Math.random() * 1000);
              await offlineDb.salesQueue.update(it.clientSaleId, {
                status: "failed",
                attempts,
                nextRetryAt: Date.now() + baseDelay + jitter,
                lastError: errorText(err),
              });
            }
          }
          await refreshQueue();
          if (isAuth) {
            toast.error("Sesi berakhir. Login kembali untuk menyinkronkan antrian.");
          }
        } finally {
          setIsSyncing(false);
        }
      });
    },
    [storeId, userId, refreshQueue],
  );

  // Auto-sync saat kembali online atau secara berkala bila ada item tertunda.
  useEffect(() => {
    if (!storeId || !userId || connection !== "online") return;
    void syncNow(false);
    const id = setInterval(() => {
      void syncNow(false);
    }, 15000);
    return () => clearInterval(id);
  }, [storeId, userId, connection, syncNow]);

  const pendingCount = queue.filter(
    (it) =>
      it.status === "pending" ||
      it.status === "syncing" ||
      it.status === "failed",
  ).length;
  const conflictCount = queue.filter((it) => it.status === "conflict").length;

  const clearSyncedHistory = useCallback(async () => {
    if (!userId) return;
    const synced = queue.filter((it) => it.status === "synced");
    await offlineDb.salesQueue.bulkDelete(synced.map((it) => it.clientSaleId));
    await refreshQueue();
  }, [userId, queue, refreshQueue]);

  return {
    queue,
    pendingCount,
    conflictCount,
    otherStoresHeldCount: otherStoresHeld.count,
    otherStoresHasStale: otherStoresHeld.hasStaleOver7Days,
    isSyncing,
    enqueueSale,
    syncNow,
    refreshQueue,
    clearSyncedHistory,
  };
}
