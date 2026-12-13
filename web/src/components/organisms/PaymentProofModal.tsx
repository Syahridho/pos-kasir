import { useEffect, useRef, useState } from "react";
import { RefreshCw } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";

type PaymentProofModalProps = {
  open: boolean;
  proofId: string | null;
  onOpenChange: (open: boolean) => void;
  onFetchUrl: (proofId: string) => Promise<{ url: string; expiresAt: string }>;
};

export function PaymentProofModal({
  open,
  proofId,
  onOpenChange,
  onFetchUrl,
}: PaymentProofModalProps) {
  const [url, setUrl] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [imgLoading, setImgLoading] = useState(false);
  const retriedOnceRef = useRef(false);
  const fetchRef = useRef(onFetchUrl);

  useEffect(() => {
    fetchRef.current = onFetchUrl;
  });

  const loadUrl = async (id: string) => {
    setLoading(true);
    setError(null);
    setImgLoading(true);
    try {
      const res = await fetchRef.current(id);
      setUrl(res.url);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Gagal memuat bukti.");
      setUrl(null);
      setImgLoading(false);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (!open || !proofId) {
      retriedOnceRef.current = false;
      queueMicrotask(() => {
        setUrl(null);
        setError(null);
      });
      return;
    }
    retriedOnceRef.current = false;
    queueMicrotask(() => {
      void loadUrl(proofId);
    });
  }, [open, proofId]);

  const handleImageError = () => {
    // Jika URL bertoken kadaluarsa, minta URL baru otomatis satu kali.
    if (proofId && !retriedOnceRef.current) {
      retriedOnceRef.current = true;
      void loadUrl(proofId);
      return;
    }
    setImgLoading(false);
    setError("Gagal memuat gambar bukti transfer.");
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Bukti Transfer QRIS</DialogTitle>
          <DialogDescription>
            Foto bukti pembayaran yang tersimpan untuk transaksi ini.
          </DialogDescription>
        </DialogHeader>

        <div className="flex min-h-[260px] flex-col items-center justify-center rounded-lg border bg-muted/20 p-3">
          {loading ? (
            <Skeleton className="h-60 w-full rounded-md motion-reduce:animate-none" />
          ) : error ? (
            <div className="space-y-3 text-center">
              <p className="text-sm text-destructive">{error}</p>
              {proofId && (
                <Button
                  type="button"
                  size="sm"
                  variant="outline"
                  onClick={() => {
                    retriedOnceRef.current = false;
                    void loadUrl(proofId);
                  }}
                >
                  <RefreshCw className="size-3.5" />
                  Coba lagi
                </Button>
              )}
            </div>
          ) : url ? (
            <div className="relative flex w-full items-center justify-center">
              {imgLoading && (
                <Skeleton className="absolute inset-0 rounded-md motion-reduce:animate-none" />
              )}
              <img
                src={url}
                alt="Bukti transfer QRIS"
                onLoad={() => setImgLoading(false)}
                onError={handleImageError}
                className="max-h-[65dvh] w-auto max-w-full rounded-md object-contain"
              />
            </div>
          ) : null}
        </div>

        <DialogFooter className="flex-row justify-between gap-2 sm:justify-between">
          {url ? (
            <a
              href={`${url}?download=1`}
              download
              className="inline-flex h-9 items-center rounded-md border px-3 text-xs font-medium hover:bg-muted"
            >
              Unduh Bukti
            </a>
          ) : (
            <span />
          )}
          <Button
            type="button"
            variant="outline"
            onClick={() => onOpenChange(false)}
          >
            Tutup
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
