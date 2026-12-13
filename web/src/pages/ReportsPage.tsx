import { useCallback, useEffect, useState } from "react";
import { useSearchParams } from "react-router-dom";
import { toast } from "sonner";

import { getQrisProofPolicy, saleClient } from "@/api";
import { useAppShell } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { usePaymentProof } from "@/hooks/usePaymentProof";
import { useReceiptPrinter } from "@/hooks/useReceiptPrinter";
import { useReports } from "@/hooks/useReports";
import { useShiftHistory } from "@/hooks/useShiftHistory";
import { errorText } from "@/lib/pos";
import type { ReceiptData } from "@/lib/receiptEscPos";
import {
  buildReportSearchParams,
  parseReportFiltersFromSearch,
  type ReportFilters,
} from "@/lib/reportFilter";
import { downloadSalesReportPdf } from "@/lib/reportPdf";
import { ReportsView } from "@/views/ReportsView";

export function ReportsPage() {
  const { employee } = useAuth();
  const { storeSettings } = useAppShell();
  const [searchParams, setSearchParams] = useSearchParams();
  const printer = useReceiptPrinter();
  const paymentProof = usePaymentProof();

  const isOwner = employee?.role === "owner";
  const [filters, setFilters] = useState<ReportFilters>(() =>
    parseReportFiltersFromSearch(searchParams.toString(), isOwner),
  );
  const storeName = storeSettings?.storeName || "Toko POS";

  const [detailOpen, setDetailOpen] = useState(false);
  const [detailReceipt, setDetailReceipt] = useState<ReceiptData | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);
  const [detailError, setDetailError] = useState<string | null>(null);

  const [voidOpen, setVoidOpen] = useState(false);
  const [voidTarget, setVoidTarget] = useState<ReceiptData | null>(null);
  const [qrisProofEnabled, setQrisProofEnabled] = useState(false);

  useEffect(() => {
    let active = true;
    void getQrisProofPolicy()
      .then((res) => {
        if (active) setQrisProofEnabled(res.qrisProofEnabled);
      })
      .catch(() => {
        // Abaikan jika gagal memuat kebijakan bukti.
      });
    return () => {
      active = false;
    };
  }, []);

  const updateFilters = useCallback((patch: Partial<ReportFilters>) => {
    setFilters((prev) => ({ ...prev, ...patch }));
  }, []);

  useEffect(() => {
    setSearchParams(buildReportSearchParams(filters), { replace: true });
  }, [filters, setSearchParams]);

  const rep = useReports(filters, isOwner);
  const shiftHist = useShiftHistory({
    from: filters.from,
    to: filters.to,
    cashierId: isOwner ? filters.cashierId : "",
    enabled: filters.tab === "shift",
  });

  if (!employee) return null;

  const handleOpenDetail = async (saleId: string) => {
    setDetailOpen(true);
    setDetailLoading(true);
    setDetailError(null);
    try {
      const r = await rep.fetchDetail(saleId);
      setDetailReceipt(r);
    } catch (e) {
      setDetailError(errorText(e));
    } finally {
      setDetailLoading(false);
    }
  };

  const handleReprint = async (receipt: ReceiptData) => {
    try {
      await printer.printReceipt(receipt);
    } catch {
      toast.error("Gagal mencetak ulang struk.");
    }
  };

  return (
    <ReportsView
      isOwner={isOwner}
      filters={filters}
      onFiltersChange={updateFilters}
      sales={rep.sales}
      hasMore={rep.hasMore}
      isLoadingList={rep.isLoadingList}
      isLoadingMore={rep.isLoadingMore}
      listError={rep.listError}
      report={rep.report}
      isLoadingReport={rep.isLoadingReport}
      reportError={rep.reportError}
      cashiers={rep.cashiers}
      isExporting={rep.isExporting}
      onRetry={rep.reload}
      onLoadMore={() => {
        void rep.loadMore();
      }}
      onExportExcel={() => {
        void rep.exportExcel();
      }}
      onExportPdf={() => {
        if (!rep.report) return;
        downloadSalesReportPdf({
          storeName,
          from: filters.from,
          to: filters.to,
          report: rep.report,
        });
      }}
      detailOpen={detailOpen}
      detailReceipt={detailReceipt}
      detailLoading={detailLoading}
      detailError={detailError}
      onOpenDetail={(id) => {
        void handleOpenDetail(id);
      }}
      onDetailOpenChange={setDetailOpen}
      onReprintReceipt={(r) => {
        void handleReprint(r);
      }}
      onMarkReviewed={(saleId) => {
        saleClient
          .markSaleReviewed({ saleId })
          .then(() => {
            toast.success("Transaksi ditandai sudah ditinjau.");
            setDetailReceipt((prev) =>
              prev ? { ...prev, needsReview: false } : prev,
            );
            rep.reload();
          })
          .catch((e) => toast.error(errorText(e)));
      }}
      onFetchProofUrl={paymentProof.getProofUrl}
      qrisProofEnabled={qrisProofEnabled}
      onUploadProof={async (transactionId, bytes, mimeType) => {
        await paymentProof.uploadProof({
          clientRef: crypto.randomUUID(),
          transactionId,
          bytes,
          mimeType,
        });
        toast.success("Bukti transfer berhasil disimpan.");
        await handleOpenDetail(transactionId);
        rep.reload();
      }}
      onDeleteProof={async (proofId) => {
        await paymentProof.deleteProof(proofId);
        toast.success("Bukti transfer dihapus.");
        if (detailReceipt) {
          await handleOpenDetail(detailReceipt.transactionId);
        }
        rep.reload();
      }}
      voidOpen={voidOpen}
      voidTarget={voidTarget}
      onOpenVoid={(r) => {
        setDetailOpen(false);
        setVoidTarget(r);
        setVoidOpen(true);
      }}
      onVoidOpenChange={setVoidOpen}
      onVoidSuccess={() => {
        rep.reload();
      }}
      shifts={shiftHist.shifts}
      isLoadingShifts={shiftHist.isLoading}
      shiftsError={shiftHist.error}
      onRetryShifts={() => {
        void shiftHist.reload();
      }}
      onFetchShiftDetail={shiftHist.fetchDetail}
    />
  );
}
