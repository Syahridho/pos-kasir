import { useCallback, useEffect, useRef, useState } from "react";
import { toast } from "sonner";

import { salesMonitorClient } from "@/api";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import type {
  GetTodaySummaryResponse,
  SaleEvent,
} from "@/gen/pos/v1/sales_monitor_pb";
import { formatRupiah } from "@/lib/format";
import { errorText } from "@/lib/pos";
import {
  applySaleToSummary,
  mergeSalesFeed,
  playNotificationBeep,
  type SaleEventData,
  type TodaySummary,
} from "@/lib/salesMonitor";

export type ConnectionState = "live" | "connecting" | "disconnected";

function toSaleEventData(m: SaleEvent): SaleEventData {
  return {
    id: m.id,
    receiptNo: m.receiptNo,
    createdAt: m.createdAt,
    cashierId: m.cashierId,
    cashierName: m.cashierName || "Kasir",
    items: m.items.map((it) => ({
      productId: it.productId,
      productName: it.productName,
      price: Number(it.price),
      qty: Number(it.qty),
      subtotal: Number(it.subtotal),
    })),
    total: Number(m.total),
    cashReceived: Number(m.cashReceived),
    change: Number(m.change),
    paymentMethod: m.paymentMethod === PaymentMethod.QRIS ? "qris" : "cash",
    subtotal: Number(m.subtotal || m.total),
    discountAmount: Number(m.discountAmount || 0),
    discountName: m.discountName || "",
    couponCode: m.couponCode || "",
    hasProof: m.hasProof,
    proofId: m.proofId || "",
  };
}

function toTodaySummary(res: GetTodaySummaryResponse): TodaySummary {
  return {
    totalRevenue: Number(res.totalRevenue),
    transactionCount: Number(res.transactionCount),
    averageOrderValue: Number(res.averageOrderValue),
    totalDiscount: Number(res.totalDiscount || 0),
    openShiftOpeningCash: Number(res.openShiftOpeningCash || 0),
    estimatedDrawerCash: Number(res.estimatedDrawerCash || 0),
    openShiftCount: Number(res.openShiftCount || 0),
    topProducts: res.topProducts.map((p) => ({
      productId: p.productId,
      productName: p.productName,
      totalQty: Number(p.totalQty),
      totalRevenue: Number(p.totalRevenue),
    })),
    byCashier: res.byCashier.map((c) => ({
      cashierId: c.cashierId,
      cashierName: c.cashierName,
      transactionCount: Number(c.transactionCount),
      totalRevenue: Number(c.totalRevenue),
    })),
    hourly: res.hourly.map((h) => ({
      hour: h.hour,
      label: `${String(h.hour).padStart(2, "0")}:00`,
      transactionCount: Number(h.transactionCount),
      totalRevenue: Number(h.totalRevenue),
    })),
  };
}

export function useSalesStream() {
  const [summary, setSummary] = useState<TodaySummary | null>(null);
  const [feed, setFeed] = useState<SaleEventData[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [connection, setConnection] = useState<ConnectionState>("connecting");
  const [latestSaleId, setLatestSaleId] = useState<string | null>(null);
  const [soundEnabled, setSoundEnabled] = useState(false);

  const soundRef = useRef(soundEnabled);
  soundRef.current = soundEnabled;

  const lastSeenRef = useRef<string>("");
  const seenIdsRef = useRef<Set<string>>(new Set());

  const loadInitial = useCallback(async () => {
    setIsLoading(true);
    try {
      const [sumRes, recentRes] = await Promise.all([
        salesMonitorClient.getTodaySummary({}),
        salesMonitorClient.listRecentSales({ limit: 50 }),
      ]);
      const mappedFeed = recentRes.sales.map(toSaleEventData);
      seenIdsRef.current = new Set(mappedFeed.map((s) => s.id));
      if (mappedFeed[0]?.createdAt) {
        lastSeenRef.current = mappedFeed[0].createdAt;
      }
      setSummary(toTodaySummary(sumRes));
      setFeed(mappedFeed);
      setLoadError(null);
    } catch (e) {
      setLoadError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadInitial();
  }, [loadInitial]);

  useEffect(() => {
    let cancelled = false;
    let attempt = 0;
    let hadDisconnect = false;
    let controller = new AbortController();

    const syncMissedSales = async () => {
      try {
        const recent = await salesMonitorClient.listRecentSales({
          sinceTime: lastSeenRef.current || undefined,
          limit: 50,
        });
        const fresh = recent.sales
          .map(toSaleEventData)
          .filter((s) => !seenIdsRef.current.has(s.id));
        if (fresh.length > 0) {
          fresh.forEach((s) => seenIdsRef.current.add(s.id));
          if (fresh[0]?.createdAt) {
            lastSeenRef.current = fresh[0].createdAt;
          }
          setFeed((prev) => mergeSalesFeed(prev, fresh));
          const sumRes = await salesMonitorClient.getTodaySummary({});
          setSummary(toTodaySummary(sumRes));
        }
      } catch {
        // Akan dicoba lagi pada siklus reconnect berikutnya.
      }
    };

    const connect = async () => {
      while (!cancelled) {
        setConnection("connecting");
        controller = new AbortController();
        try {
          const stream = salesMonitorClient.streamSales(
            {},
            { signal: controller.signal },
          );
          setConnection("live");
          attempt = 0;
          if (hadDisconnect) {
            hadDisconnect = false;
            void syncMissedSales();
          }

          for await (const msg of stream) {
            if (cancelled) break;
            if (msg.event.case === "sale") {
              if (msg.event.value.eventType === "void") {
                const voidedId = msg.event.value.id;
                setFeed((prev) => prev.filter((s) => s.id !== voidedId));
                seenIdsRef.current.delete(voidedId);
                toast.info(
                  `Transaksi ${msg.event.value.receiptNo} dibatalkan`,
                );
                void salesMonitorClient
                  .getTodaySummary({})
                  .then((sumRes) => {
                    if (!cancelled) setSummary(toTodaySummary(sumRes));
                  })
                  .catch(() => {});
                continue;
              }
              if (msg.event.value.eventType === "proof_updated") {
                const updatedId = msg.event.value.id;
                const hasProof = msg.event.value.hasProof;
                const proofId = msg.event.value.proofId || "";
                setFeed((prev) =>
                  prev.map((s) =>
                    s.id === updatedId ? { ...s, hasProof, proofId } : s,
                  ),
                );
                continue;
              }
              const ev = toSaleEventData(msg.event.value);
              if (seenIdsRef.current.has(ev.id)) continue;
              seenIdsRef.current.add(ev.id);
              lastSeenRef.current = ev.createdAt;

              setFeed((prev) => mergeSalesFeed(prev, [ev]));
              setSummary((prev) => (prev ? applySaleToSummary(prev, ev) : prev));
              setLatestSaleId(ev.id);

              toast.success(
                `Transaksi baru ${ev.receiptNo} (${formatRupiah(ev.total)})`,
              );
              if (soundRef.current) {
                playNotificationBeep();
              }
            }
          }
        } catch {
          if (cancelled) break;
        }

        if (cancelled) break;
        hadDisconnect = true;
        setConnection("disconnected");
        const delayMs = Math.min(1000 * 2 ** attempt, 15000);
        attempt += 1;
        await new Promise((resolve) => setTimeout(resolve, delayMs));
      }
    };

    void connect();

    return () => {
      cancelled = true;
      controller.abort();
    };
  }, []);

  return {
    summary,
    feed,
    isLoading,
    loadError,
    connection,
    latestSaleId,
    soundEnabled,
    onToggleSound: () => setSoundEnabled((v) => !v),
    onRetryLoad: () => {
      void loadInitial();
    },
  };
}
