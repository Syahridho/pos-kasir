import { useState } from "react";
import { CalendarCog } from "lucide-react";
import { toast } from "sonner";

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Label } from "@/components/ui/label";
import { Switch } from "@/components/ui/switch";
import {
  useWorkScheduleSettings,
  type WorkScheduleSettingsState,
} from "@/hooks/useWorkScheduleSettings";
import { errorText } from "@/lib/pos";

type WorkScheduleSettingsDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

export function WorkScheduleSettingsDialog({
  open,
  onOpenChange,
}: WorkScheduleSettingsDialogProps) {
  const { settings, updateSettings } = useWorkScheduleSettings();
  const [draft, setDraft] = useState<WorkScheduleSettingsState | null>(null);
  const [isSaving, setIsSaving] = useState(false);

  const current = draft ?? settings;

  const handleOpenChange = (next: boolean) => {
    if (!next) {
      setDraft(null);
    }
    onOpenChange(next);
  };

  const handleSave = async () => {
    setIsSaving(true);
    try {
      await updateSettings(current);
      toast.success("Pengaturan jadwal kerja disimpan.");
      setDraft(null);
      onOpenChange(false);
    } catch (e) {
      toast.error(errorText(e));
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <CalendarCog className="size-4 text-primary" />
            Pengaturan Jadwal Kerja
          </DialogTitle>
          <DialogDescription>
            Aktifkan fitur jadwal kerja sesuai kebutuhan toko. Jika dimatikan,
            data tetap tersimpan aman.
          </DialogDescription>
        </DialogHeader>

        <div className="space-y-4">
          <div className="flex items-center justify-between gap-4 rounded-lg border p-3">
            <div className="space-y-0.5">
              <Label htmlFor="ws-master" className="font-medium">
                Aktifkan Jadwal Kerja
              </Label>
              <p className="text-xs text-muted-foreground">
                Saklar utama untuk tab Jadwal Kerja dan papan penugasan shift.
              </p>
            </div>
            <Switch
              id="ws-master"
              checked={current.scheduleEnabled}
              onCheckedChange={(checked) =>
                setDraft({
                  ...current,
                  scheduleEnabled: checked,
                  holidayEnabled: checked ? current.holidayEnabled : false,
                  swapEnabled: checked ? current.swapEnabled : false,
                  leaveEnabled: checked ? current.leaveEnabled : false,
                })
              }
            />
          </div>

          <div className="flex items-center justify-between gap-4 rounded-lg border p-3">
            <div className="space-y-0.5">
              <Label htmlFor="ws-holiday" className="font-medium">
                Aktifkan Hari Libur
              </Label>
              <p className="text-xs text-muted-foreground">
                Tandai tanggal merah atau hari libur toko di kalender jadwal.
              </p>
            </div>
            <Switch
              id="ws-holiday"
              disabled={!current.scheduleEnabled}
              checked={current.scheduleEnabled && current.holidayEnabled}
              onCheckedChange={(checked) =>
                setDraft({ ...current, holidayEnabled: checked })
              }
            />
          </div>

          <div className="flex items-center justify-between gap-4 rounded-lg border p-3">
            <div className="space-y-0.5">
              <Label htmlFor="ws-swap" className="font-medium">
                Aktifkan Tukar Shift
              </Label>
              <p className="text-xs text-muted-foreground">
                Izinkan karyawan mengajukan tukar shift antar rekan dengan
                persetujuan Owner.
              </p>
            </div>
            <Switch
              id="ws-swap"
              disabled={!current.scheduleEnabled}
              checked={current.scheduleEnabled && current.swapEnabled}
              onCheckedChange={(checked) =>
                setDraft({ ...current, swapEnabled: checked })
              }
            />
          </div>

          <div className="flex items-center justify-between gap-4 rounded-lg border p-3">
            <div className="space-y-0.5">
              <Label htmlFor="ws-leave" className="font-medium">
                Aktifkan Pengajuan Cuti / Izin / Sakit
              </Label>
              <p className="text-xs text-muted-foreground">
                Karyawan dapat mengajukan cuti/izin/sakit dan Owner dapat
                mencatat atau menyetujui.
              </p>
            </div>
            <Switch
              id="ws-leave"
              disabled={!current.scheduleEnabled}
              checked={current.scheduleEnabled && current.leaveEnabled}
              onCheckedChange={(checked) =>
                setDraft({ ...current, leaveEnabled: checked })
              }
            />
          </div>
        </div>

        <DialogFooter>
          <Button
            type="button"
            variant="outline"
            onClick={() => handleOpenChange(false)}
            disabled={isSaving}
          >
            Batal
          </Button>
          <Button
            type="button"
            onClick={() => void handleSave()}
            disabled={isSaving}
          >
            {isSaving ? "Menyimpan..." : "Simpan"}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
