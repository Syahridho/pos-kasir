import { useCallback, useEffect, useState } from "react";
import { CalendarOff, Pencil, Plus, Trash2 } from "lucide-react";
import { toast } from "sonner";

import { workScheduleClient } from "@/api";
import { DatePicker } from "@/components/molecules/DatePicker";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Dialog,
  DialogContent,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Skeleton } from "@/components/ui/skeleton";
import { Switch } from "@/components/ui/switch";
import type { WorkHoliday } from "@/gen/pos/v1/work_schedule_pb";
import { errorText } from "@/lib/pos";
import { formatIndoDayDate, todayWibDateStr } from "@/lib/workSchedule";

type WorkHolidaysPanelProps = {
  isOwner: boolean;
  isOffline: boolean;
};

export function WorkHolidaysPanel({
  isOwner,
  isOffline,
}: WorkHolidaysPanelProps) {
  const [holidays, setHolidays] = useState<WorkHoliday[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editing, setEditing] = useState<WorkHoliday | null>(null);
  const [date, setDate] = useState(() => todayWibDateStr());
  const [name, setName] = useState("");
  const [note, setNote] = useState("");
  const [repeatYearly, setRepeatYearly] = useState(false);
  const [isSaving, setIsSaving] = useState(false);

  const load = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const res = await workScheduleClient.listWorkHolidays({ year: 0 });
      setHolidays(res.holidays);
    } catch (e) {
      setError(errorText(e));
    } finally {
      setIsLoading(false);
    }
  }, []);

  useEffect(() => {
    let cancelled = false;
    workScheduleClient
      .listWorkHolidays({ year: 0 })
      .then((res) => {
        if (!cancelled) {
          setHolidays(res.holidays);
          setError(null);
        }
      })
      .catch((e) => {
        if (!cancelled) setError(errorText(e));
      })
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const openCreate = () => {
    setEditing(null);
    setDate(todayWibDateStr());
    setName("");
    setNote("");
    setRepeatYearly(false);
    setDialogOpen(true);
  };

  const openEdit = (h: WorkHoliday) => {
    setEditing(h);
    setDate(h.date);
    setName(h.name);
    setNote(h.note);
    setRepeatYearly(h.repeatYearly);
    setDialogOpen(true);
  };

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim()) {
      toast.error("Nama hari libur wajib diisi.");
      return;
    }
    setIsSaving(true);
    try {
      if (editing) {
        await workScheduleClient.updateWorkHoliday({
          id: editing.id,
          date,
          name: name.trim(),
          note: note.trim(),
          repeatYearly,
        });
        toast.success("Hari libur diperbarui.");
      } else {
        await workScheduleClient.createWorkHoliday({
          date,
          name: name.trim(),
          note: note.trim(),
          repeatYearly,
        });
        toast.success("Hari libur ditambahkan.");
      }
      setDialogOpen(false);
      await load();
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setIsSaving(false);
    }
  };

  const handleDelete = async (h: WorkHoliday) => {
    try {
      await workScheduleClient.deleteWorkHoliday({ id: h.id });
      toast.success(`Hari libur "${h.name}" dihapus.`);
      await load();
    } catch (err) {
      toast.error(errorText(err));
    }
  };

  return (
    <Card>
      <CardHeader className="flex flex-row items-center justify-between gap-2 pb-2">
        <CardTitle className="flex items-center gap-2 text-base">
          <CalendarOff className="size-4 text-rose-600" />
          Hari Libur & Tanggal Merah
        </CardTitle>
        {isOwner && (
          <Button
            type="button"
            size="sm"
            disabled={isOffline}
            onClick={openCreate}
          >
            <Plus className="size-4" />
            Tambah Libur
          </Button>
        )}
      </CardHeader>
      <CardContent>
        {isLoading ? (
          <div className="space-y-2">
            <Skeleton className="h-10 w-full motion-reduce:animate-none" />
            <Skeleton className="h-10 w-full motion-reduce:animate-none" />
          </div>
        ) : error ? (
          <div className="flex items-center justify-between text-sm">
            <span className="text-destructive">{error}</span>
            <Button variant="outline" size="sm" onClick={() => void load()}>
              Coba lagi
            </Button>
          </div>
        ) : holidays.length === 0 ? (
          <p className="py-6 text-center text-xs text-muted-foreground">
            Belum ada hari libur yang ditandai.
          </p>
        ) : (
          <div className="space-y-2">
            {holidays.map((h) => (
              <div
                key={h.id}
                className="flex flex-wrap items-center justify-between gap-2 rounded-lg border p-3 text-sm"
              >
                <div>
                  <div className="flex items-center gap-2">
                    <span className="font-semibold">{h.name}</span>
                    {h.repeatYearly && (
                      <Badge variant="secondary">Tahunan</Badge>
                    )}
                  </div>
                  <p className="text-xs text-muted-foreground">
                    {formatIndoDayDate(h.date)}
                    {h.note ? ` · ${h.note}` : ""}
                  </p>
                </div>
                {isOwner && (
                  <div className="flex items-center gap-1">
                    <Button
                      type="button"
                      variant="ghost"
                      size="icon-sm"
                      disabled={isOffline}
                      aria-label="Ubah hari libur"
                      onClick={() => openEdit(h)}
                    >
                      <Pencil className="size-4" />
                    </Button>
                    <Button
                      type="button"
                      variant="ghost"
                      size="icon-sm"
                      disabled={isOffline}
                      aria-label="Hapus hari libur"
                      onClick={() => void handleDelete(h)}
                    >
                      <Trash2 className="size-4 text-destructive" />
                    </Button>
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </CardContent>

      <Dialog open={dialogOpen} onOpenChange={setDialogOpen}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>
              {editing ? "Ubah Hari Libur" : "Tambah Hari Libur"}
            </DialogTitle>
          </DialogHeader>
          <form onSubmit={handleSave} className="space-y-3">
            <div className="space-y-1.5">
              <Label htmlFor="hol-date">Tanggal</Label>
              <DatePicker
                id="hol-date"
                value={date}
                onChange={setDate}
                holidayDates={holidays.map((h) => h.date)}
                disabled={isSaving}
                title="Pilih Tanggal Libur"
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="hol-name">Nama Hari Libur</Label>
              <Input
                id="hol-name"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Contoh: Hari Raya Idul Fitri"
                disabled={isSaving}
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="hol-note">Keterangan (opsional)</Label>
              <Input
                id="hol-note"
                value={note}
                onChange={(e) => setNote(e.target.value)}
                placeholder="Contoh: Toko tutup setengah hari"
                disabled={isSaving}
              />
            </div>
            <div className="flex items-center justify-between rounded-md border px-3 py-2">
              <Label htmlFor="hol-repeat" className="text-sm">
                Berulang setiap tahun
              </Label>
              <Switch
                id="hol-repeat"
                checked={repeatYearly}
                onCheckedChange={setRepeatYearly}
              />
            </div>
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => setDialogOpen(false)}
                disabled={isSaving}
              >
                Batal
              </Button>
              <Button type="submit" disabled={isSaving || !date || !name.trim()}>
                {isSaving ? "Menyimpan..." : "Simpan"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </Card>
  );
}
