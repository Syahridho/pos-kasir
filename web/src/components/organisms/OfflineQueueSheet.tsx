import { AlertTriangle, CheckCircle2, Loader2, RefreshCw, Trash2 } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetFooter,
  SheetHeader,
  SheetTitle,
} from "@/components/ui/sheet";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import { formatRupiah } from "@/lib/format";
import type { OfflineQueueItem, OfflineQueueStatus } from "@/lib/offlineDb";
import { formatWibDateTime } from "@/lib/reportFilter";

const statusBadge: Record<
  OfflineQueueStatus,
  { label: string; variant: "default" | "secondary" | "destructive" | "outline" }
> = {
  pending: { label: "Menunggu", variant: "secondary" },
  syncing: { label: "Menyinkronkan", variant: "default" },
  synced: { label: "Tersinkron", variant: "outline" },
  failed: { label: "Gagal", variant: "destructive" },
  conflict: { label: "Konflik", variant: "destructive" },
};

type OfflineQueueSheetProps = {
  open: boolean;
  connection: ConnectionState;
  isSyncing: boolean;
  queue: OfflineQueueItem[];
  otherStoresHeldCount?: number;
  otherStoresHasStale?: boolean;
  onOpenChange: (open: boolean) => void;
  onSyncNow: () => void;
  onClearSynced: () => void;
};

export function OfflineQueueSheet({
  open,
  connection,
  isSyncing,
  queue,
  otherStoresHeldCount = 0,
  otherStoresHasStale = false,
  onOpenChange,
  onSyncNow,
  onClearSynced,
}: OfflineQueueSheetProps) {
  const hasPendingOrFailed = queue.some(
    (q) => q.status === "pending" || q.status === "failed",
  );
  const hasSynced = queue.some((q) => q.status === "synced");

  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent className="flex w-full flex-col sm:max-w-md">
        <SheetHeader>
          <SheetTitle>Antrian Sinkronisasi</SheetTitle>
          <SheetDescription>
            Transaksi tunai yang dibuat saat offline akan dikirim otomatis saat
            koneksi kembali.
          </SheetDescription>
        </SheetHeader>

        <div className="flex-1 space-y-2.5 overflow-y-auto px-4 py-2">
          {otherStoresHeldCount > 0 && (
            <div
              role="status"
              className={
                otherStoresHasStale
                  ? "space-y-1 rounded-lg border border-warning/40 bg-warning-soft px-3 py-2.5 text-xs text-warning-soft-foreground"
                  : "space-y-1 rounded-lg border border-border bg-surface-muted px-3 py-2.5 text-xs text-muted-foreground"
              }
            >
              <p className="font-medium text-foreground">
                {otherStoresHeldCount} transaksi toko lain tertahan di perangkat ini
              </p>
              <p>
                {otherStoresHasStale
                  ? "Peringatan: ada antrean toko lain yang tertahan lebih dari 7 hari. Minta pemilik akun toko tersebut masuk kembali untuk menyinkronkan."
                  : "Data terkunci dan tidak dapat dibaca atau dikirim dari sesi toko ini."}
              </p>
            </div>
          )}

          {queue.length === 0 ? (
            <div className="flex flex-col items-center justify-center gap-2 py-12 text-center text-sm text-muted-foreground">
              <CheckCircle2 className="size-8 text-emerald-600/70" />
              <p>Semua transaksi sudah tersinkron.</p>
            </div>
          ) : (
            queue.map((item) => {
              const meta = statusBadge[item.status];
              return (
                <div
                  key={item.clientSaleId}
                  className="space-y-1.5 rounded-lg border bg-card p-3 text-xs"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-semibold text-foreground">
                      {item.clientReceiptNo}
                      {item.status !== "synced" && (
                        <span className="ml-1.5 font-normal text-muted-foreground">
                          (Sementara)
                        </span>
                      )}
                    </span>
                    <Badge variant={meta.variant}>{meta.label}</Badge>
                  </div>

                  {item.serverReceiptNo && (
                    <p className="text-emerald-700 dark:text-emerald-400">
                      Nomor resmi: <span className="font-medium">{item.serverReceiptNo}</span>
                    </p>
                  )}

                  <div className="flex items-center justify-between text-muted-foreground">
                    <span>{formatWibDateTime(item.occurredAt)} WIB</span>
                    <span className="font-semibold text-foreground tabular-nums">
                      {formatRupiah(item.subtotal)}
                    </span>
                  </div>

                  <p className="text-muted-foreground">
                    {item.items.map((it) => `${it.productName} (${it.qty})`).join(", ")}
                  </p>

                  {item.needsReview && (
                    <div className="flex items-center gap-1.5 rounded bg-amber-500/10 px-2 py-1 text-amber-800 dark:text-amber-300">
                      <AlertTriangle className="size-3.5 shrink-0" />
                      <span>Perlu ditinjau: {item.reviewReason}</span>
                    </div>
                  )}

                  {item.lastError && item.status !== "synced" && (
                    <p className="text-destructive">{item.lastError}</p>
                  )}
                </div>
              );
            })
          )}
        </div>

        <SheetFooter className="flex-row justify-between gap-2 border-t pt-3">
          {hasSynced ? (
            <Button
              type="button"
              variant="ghost"
              size="sm"
              onClick={onClearSynced}
            >
              <Trash2 className="size-3.5" />
              Bersihkan
            </Button>
          ) : (
            <div />
          )}
          <Button
            type="button"
            size="sm"
            disabled={connection !== "online" || isSyncing || !hasPendingOrFailed}
            onClick={onSyncNow}
          >
            {isSyncing ? (
              <Loader2 className="size-3.5 animate-spin" />
            ) : (
              <RefreshCw className="size-3.5" />
            )}
            {connection !== "online"
              ? "Menunggu koneksi"
              : isSyncing
                ? "Menyinkronkan..."
                : "Sinkronkan sekarang"}
          </Button>
        </SheetFooter>
      </SheetContent>
    </Sheet>
  );
}
