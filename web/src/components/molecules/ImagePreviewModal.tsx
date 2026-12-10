import { useState } from "react";
import { AlertTriangle, X } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogTitle,
} from "@/components/ui/dialog";
import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

type ImagePreviewModalProps = {
  src: string | null;
  onClose: () => void;
};

type LoadStatus = "loading" | "ready" | "error";

function isPdfUrl(url: string): boolean {
  const clean = url.split("?")[0]?.split("#")[0]?.toLowerCase() ?? "";
  return clean.endsWith(".pdf");
}

function ImagePreviewBody({
  src,
  onClose,
}: {
  src: string;
  onClose: () => void;
}) {
  const [status, setStatus] = useState<LoadStatus>("loading");
  const isPdf = isPdfUrl(src);

  return (
    <div
      onClick={(e) => e.stopPropagation()}
      className="relative flex max-h-[90vh] max-w-[90vw] items-center justify-center"
    >
      {status === "loading" && (
        <div
          aria-busy="true"
          className="flex h-64 w-64 items-center justify-center rounded-lg bg-background/90 p-4 sm:h-80 sm:w-80"
        >
          <span className="sr-only">Memuat lampiran</span>
          <Skeleton className="h-full w-full rounded-md motion-reduce:animate-none" />
        </div>
      )}

      {status === "error" && (
        <div className="flex flex-col items-center gap-3 rounded-xl bg-background p-6 text-center shadow-lg">
          <AlertTriangle
            className="size-8 text-destructive"
            aria-hidden="true"
          />
          <p className="text-sm font-medium text-foreground">
            Gagal memuat lampiran
          </p>
          <Button type="button" variant="outline" size="sm" onClick={onClose}>
            Tutup
          </Button>
        </div>
      )}

      {isPdf ? (
        <iframe
          src={src}
          title="Pratinjau lampiran PDF"
          onLoad={() => setStatus("ready")}
          onError={() => setStatus("error")}
          className={cn(
            "h-[85vh] w-[85vw] max-w-4xl rounded-lg bg-white shadow-xl",
            status !== "ready" && "hidden",
          )}
        />
      ) : (
        <img
          src={src}
          alt="Lampiran pengajuan"
          onLoad={() => setStatus("ready")}
          onError={() => setStatus("error")}
          className={cn(
            "max-h-[90vh] max-w-[90vw] rounded-lg object-contain shadow-xl",
            status !== "ready" && "hidden",
          )}
        />
      )}
    </div>
  );
}

export function ImagePreviewModal({ src, onClose }: ImagePreviewModalProps) {
  return (
    <Dialog
      open={Boolean(src)}
      onOpenChange={(open) => {
        if (!open) onClose();
      }}
    >
      <DialogContent
        showCloseButton={false}
        onClick={onClose}
        className="fixed inset-0 top-0 left-0 flex h-dvh w-screen max-w-none translate-x-0 translate-y-0 items-center justify-center rounded-none border-0 bg-black/70 p-4 shadow-none ring-0 sm:max-w-none"
      >
        <DialogTitle className="sr-only">Pratinjau Lampiran</DialogTitle>
        <Button
          type="button"
          variant="outline"
          size="icon"
          aria-label="Tutup pratinjau"
          onClick={(e) => {
            e.stopPropagation();
            onClose();
          }}
          className="fixed top-4 right-4 z-10 size-10 rounded-full border-white/20 bg-black/60 text-white hover:bg-black/80 hover:text-white"
        >
          <X className="size-5" aria-hidden="true" />
        </Button>

        {src ? <ImagePreviewBody key={src} src={src} onClose={onClose} /> : null}
      </DialogContent>
    </Dialog>
  );
}
