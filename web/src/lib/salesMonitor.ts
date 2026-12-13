export type SaleEventItem = {
  productId: string;
  productName: string;
  price: number;
  qty: number;
  subtotal: number;
};

export type SaleEventData = {
  id: string;
  receiptNo: string;
  createdAt: string;
  cashierId: string;
  cashierName: string;
  items: SaleEventItem[];
  total: number;
  cashReceived: number;
  change: number;
  paymentMethod: "cash" | "qris";
  subtotal?: number;
  discountAmount?: number;
  discountName?: string;
  couponCode?: string;
  hasProof?: boolean;
  proofId?: string;
};

export type TopProduct = {
  productId: string;
  productName: string;
  totalQty: number;
  totalRevenue: number;
};

export type CashierSales = {
  cashierId: string;
  cashierName: string;
  transactionCount: number;
  totalRevenue: number;
};

export type HourlySales = {
  hour: number;
  label: string;
  transactionCount: number;
  totalRevenue: number;
};

export type TodaySummary = {
  totalRevenue: number;
  transactionCount: number;
  averageOrderValue: number;
  totalDiscount: number;
  openShiftOpeningCash?: number;
  estimatedDrawerCash?: number;
  openShiftCount?: number;
  topProducts: TopProduct[];
  byCashier: CashierSales[];
  hourly: HourlySales[];
};

const MAX_FEED_ITEMS = 50;

export function formatWibTime(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  return new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hour12: false,
  }).format(d);
}

export function wibHour(iso: string): number {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return new Date().getHours();
  const str = new Intl.DateTimeFormat("en-US", {
    timeZone: "Asia/Jakarta",
    hour: "2-digit",
    hour12: false,
  }).format(d);
  const h = Number.parseInt(str, 10);
  return Number.isNaN(h) ? 0 : h % 24;
}

export function mergeSalesFeed(
  existing: SaleEventData[],
  incoming: SaleEventData[],
): SaleEventData[] {
  const seen = new Set<string>();
  const combined = [...incoming, ...existing].filter((item) => {
    if (seen.has(item.id)) return false;
    seen.add(item.id);
    return true;
  });
  combined.sort(
    (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime(),
  );
  return combined.slice(0, MAX_FEED_ITEMS);
}

export function applySaleToSummary(
  prev: TodaySummary,
  sale: SaleEventData,
): TodaySummary {
  const transactionCount = prev.transactionCount + 1;
  const totalRevenue = prev.totalRevenue + sale.total;
  const averageOrderValue =
    transactionCount > 0 ? Math.floor(totalRevenue / transactionCount) : 0;

  // Update top produk
  const productMap = new Map<string, TopProduct>();
  for (const p of prev.topProducts) {
    productMap.set(p.productId, { ...p });
  }
  for (const it of sale.items) {
    const cur = productMap.get(it.productId);
    if (cur) {
      cur.totalQty += it.qty;
      cur.totalRevenue += it.subtotal;
    } else {
      productMap.set(it.productId, {
        productId: it.productId,
        productName: it.productName,
        totalQty: it.qty,
        totalRevenue: it.subtotal,
      });
    }
  }
  const topProducts = Array.from(productMap.values())
    .sort((a, b) => b.totalQty - a.totalQty || b.totalRevenue - a.totalRevenue)
    .slice(0, 5);

  // Update per karyawan
  const cashierMap = new Map<string, CashierSales>();
  for (const c of prev.byCashier) {
    cashierMap.set(c.cashierId, { ...c });
  }
  const curCashier = cashierMap.get(sale.cashierId);
  if (curCashier) {
    curCashier.transactionCount += 1;
    curCashier.totalRevenue += sale.total;
  } else {
    cashierMap.set(sale.cashierId, {
      cashierId: sale.cashierId,
      cashierName: sale.cashierName || "Kasir",
      transactionCount: 1,
      totalRevenue: sale.total,
    });
  }
  const byCashier = Array.from(cashierMap.values()).sort(
    (a, b) => b.totalRevenue - a.totalRevenue,
  );

  // Update per jam
  const hour = wibHour(sale.createdAt);
  const hourly = prev.hourly.map((pt) =>
    pt.hour === hour
      ? {
          ...pt,
          transactionCount: pt.transactionCount + 1,
          totalRevenue: pt.totalRevenue + sale.total,
        }
      : pt,
  );

  return {
    totalRevenue,
    transactionCount,
    averageOrderValue,
    totalDiscount: prev.totalDiscount + (sale.discountAmount ?? 0),
    openShiftOpeningCash: prev.openShiftOpeningCash ?? 0,
    estimatedDrawerCash:
      (prev.estimatedDrawerCash ?? 0) +
      (sale.paymentMethod === "cash" ? sale.total : 0),
    openShiftCount: prev.openShiftCount ?? 0,
    topProducts,
    byCashier,
    hourly,
  };
}

export function playNotificationBeep(): void {
  try {
    const AudioCtx =
      window.AudioContext ||
      (window as unknown as { webkitAudioContext?: typeof AudioContext })
        .webkitAudioContext;
    if (!AudioCtx) return;
    const ctx = new AudioCtx();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    osc.frequency.setValueAtTime(880, ctx.currentTime);
    gain.gain.setValueAtTime(0.08, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.18);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start();
    osc.stop(ctx.currentTime + 0.18);
  } catch {
    // Abaikan jika browser memblokir autoplay audio.
  }
}
