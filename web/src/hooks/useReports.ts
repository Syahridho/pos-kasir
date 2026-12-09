import { useCallback, useEffect, useState } from "react";
import { toast } from "sonner";

import { listEmployees, reportClient } from "@/api";
import type {
  GetSalesReportResponse,
  SaleSummaryRow,
} from "@/gen/pos/v1/report_pb";
import { ReportGroupBy } from "@/gen/pos/v1/report_pb";
import { PaymentMethod } from "@/gen/pos/v1/sale_pb";
import type { Employee } from "@/lib/auth";
import { errorText } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";
import type { ReportFilters } from "@/lib/reportFilter";

export function useReports(filters: ReportFilters, isOwner: boolean) {
  const [sales, setSales] = useState<SaleSummaryRow[]>([]);
  const [nextCursor, setNextCursor] = useState("");
  const [hasMore, setHasMore] = useState(false);
  const [isLoadingList, setIsLoadingList] = useState(true);
  const [isLoadingMore, setIsLoadingMore] = useState(false);
  const [listError, setListError] = useState<string | null>(null);

  const [report, setReport] = useState<GetSalesReportResponse | null>(null);
  const [isLoadingReport, setIsLoadingReport] = useState(isOwner);
  const [reportError, setReportError] = useState<string | null>(null);

  const [cashiers, setCashiers] = useState<Employee[]>([]);
  const [isExporting, setIsExporting] = useState(false);
  const [tick, setTick] = useState(0);

  useEffect(() => {
    if (!isOwner) return;
    listEmployees()
      .then(setCashiers)
      .catch(() => {});
  }, [isOwner]);

  useEffect(() => {
    let active = true;
    setIsLoadingList(true);
    setListError(null);

    reportClient
      .listSales({
        from: filters.from,
        to: filters.to,
        cashierId: isOwner ? filters.cashierId : "",
        paymentMethod: filters.paymentMethod,
        status: filters.status,
        search: filters.search,
        onlyNeedsReview: isOwner ? filters.onlyNeedsReview : false,
        pageSize: 25,
        cursor: "",
      })
      .then((res) => {
        if (!active) return;
        setSales(res.sales);
        setNextCursor(res.nextCursor);
        setHasMore(res.hasMore);
      })
      .catch((e) => {
        if (active) setListError(errorText(e));
      })
      .finally(() => {
        if (active) setIsLoadingList(false);
      });

    return () => {
      active = false;
    };
  }, [
    filters.from,
    filters.to,
    filters.cashierId,
    filters.paymentMethod,
    filters.status,
    filters.onlyNeedsReview,
    filters.search,
    isOwner,
    tick,
  ]);

  useEffect(() => {
    if (!isOwner) {
      setIsLoadingReport(false);
      return;
    }
    let active = true;
    setIsLoadingReport(true);
    setReportError(null);

    reportClient
      .getSalesReport({
        from: filters.from,
        to: filters.to,
        groupBy:
          filters.groupBy === "hour" ? ReportGroupBy.HOUR : ReportGroupBy.DAY,
      })
      .then((res) => {
        if (!active) return;
        setReport(res);
      })
      .catch((e) => {
        if (active) setReportError(errorText(e));
      })
      .finally(() => {
        if (active) setIsLoadingReport(false);
      });

    return () => {
      active = false;
    };
  }, [filters.from, filters.to, filters.groupBy, isOwner, tick]);

  const reload = useCallback(() => {
    setTick((t) => t + 1);
  }, []);

  const loadMore = useCallback(async () => {
    if (!hasMore || !nextCursor || isLoadingMore) return;
    setIsLoadingMore(true);
    try {
      const res = await reportClient.listSales({
        from: filters.from,
        to: filters.to,
        cashierId: isOwner ? filters.cashierId : "",
        paymentMethod: filters.paymentMethod,
        status: filters.status,
        search: filters.search,
        onlyNeedsReview: isOwner ? filters.onlyNeedsReview : false,
        pageSize: 25,
        cursor: nextCursor,
      });
      setSales((prev) => [...prev, ...res.sales]);
      setNextCursor(res.nextCursor);
      setHasMore(res.hasMore);
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setIsLoadingMore(false);
    }
  }, [
    hasMore,
    nextCursor,
    isLoadingMore,
    filters.from,
    filters.to,
    filters.cashierId,
    filters.paymentMethod,
    filters.status,
    filters.onlyNeedsReview,
    filters.search,
    isOwner,
  ]);

  const fetchDetail = useCallback(async (saleId: string): Promise<ReceiptData> => {
    const res = await reportClient.getSalesDetail({ saleId });
    const r = res.receipt;
    if (!r) throw new Error("Detail transaksi tidak ditemukan.");
    return {
      transactionId: r.transactionId,
      receiptNo: r.receiptNo,
      createdAt: r.createdAt,
      cashierName: r.cashierName,
      paymentMethod: r.paymentMethod === PaymentMethod.QRIS ? "qris" : "cash",
      items: r.items.map((it) => ({
        name: it.name,
        price: Number(it.price),
        qty: Number(it.qty),
        subtotal: Number(it.subtotal),
      })),
      total: Number(r.total),
      cashReceived: Number(r.cashReceived),
      change: Number(r.change),
      subtotal: Number(r.subtotal || r.total),
      discountAmount: Number(r.discountAmount || 0),
      discountName: r.discountName || "",
      couponCode: r.couponCode || "",
      status: r.status || "paid",
      voidedAt: r.voidedAt || "",
      voidedByName: r.voidedByName || "",
      voidReasonCode: r.voidReasonCode || "",
      voidNote: r.voidNote || "",
      refundAmount: Number(r.refundAmount || 0),
      refundMethod: r.refundMethod || "",
      source: r.source || "online",
      needsReview: r.needsReview,
      reviewReason: r.reviewReason || "",
      clientReceiptNo: r.clientReceiptNo || "",
      store: {
        storeName: r.store?.storeName ?? "Toko POS",
        address: r.store?.address ?? "",
        phone: r.store?.phone ?? "",
        footerText: r.store?.footerText ?? "Terima kasih",
      },
    };
  }, []);

  const exportExcel = useCallback(async () => {
    if (isExporting) return;
    setIsExporting(true);
    try {
      const res = await reportClient.exportSalesReport({
        from: filters.from,
        to: filters.to,
        format: "xlsx",
      });
      const bytes = new Uint8Array(res.data);
      const blob = new Blob([bytes], {
        type:
          res.contentType ||
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      });
      const url = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = url;
      a.download =
        res.filename ||
        `laporan-penjualan_${filters.from}_sd_${filters.to}.xlsx`;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      toast.success("Laporan Excel berhasil diunduh.");
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setIsExporting(false);
    }
  }, [filters.from, filters.to, isExporting]);

  return {
    sales,
    hasMore,
    isLoadingList,
    isLoadingMore,
    listError,
    report,
    isLoadingReport,
    reportError,
    cashiers,
    isExporting,
    reload,
    loadMore,
    fetchDetail,
    exportExcel,
  };
}
