import { X } from "lucide-react";

import { Button } from "@/components/ui/button";

type OnboardingChecklistCardProps = {
  onOpenSettings: () => void;
  onOpenProducts: () => void;
  onOpenEmployees: () => void;
  onDismiss: () => void;
};

/** Sambutan satu kalimat pasca pendaftaran toko baru (bukan tur panjang). */
export function OnboardingChecklistCard({
  onOpenSettings,
  onOpenProducts,
  onDismiss,
}: OnboardingChecklistCardProps) {
  return (
    <div
      role="status"
      className="mb-3 flex flex-wrap items-center justify-between gap-2 rounded-[var(--radius-md)] border border-primary/30 bg-surface px-3.5 py-2.5 text-sm"
    >
      <p className="min-w-0 text-foreground">
        Toko Anda siap dipakai. Mulai dengan menambah produk pertama atau atur
        info toko di Pengaturan.
      </p>
      <div className="flex shrink-0 items-center gap-1.5">
        <Button
          type="button"
          variant="outline"
          size="sm"
          onClick={onOpenProducts}
        >
          Tambah produk
        </Button>
        <Button
          type="button"
          variant="ghost"
          size="sm"
          onClick={onOpenSettings}
        >
          Pengaturan
        </Button>
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          aria-label="Tutup sambutan"
          onClick={onDismiss}
        >
          <X className="size-4" aria-hidden="true" />
        </Button>
      </div>
    </div>
  );
}
