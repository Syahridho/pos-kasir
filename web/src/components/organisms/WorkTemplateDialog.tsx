import { useState } from "react";
import { Check, Pencil, Plus } from "lucide-react";
import { toast } from "sonner";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Switch } from "@/components/ui/switch";
import type { WorkShiftTemplate } from "@/gen/pos/v1/work_schedule_pb";
import { errorText } from "@/lib/pos";
import { SHIFT_COLORS } from "@/lib/workSchedule";
import { cn } from "@/lib/utils";

type WorkTemplateDialogProps = {
  open: boolean;
  templates: WorkShiftTemplate[];
  onOpenChange: (open: boolean) => void;
  onCreate: (input: {
    name: string;
    startTime: string;
    endTime: string;
    color: string;
  }) => Promise<void>;
  onUpdate: (input: {
    id: string;
    name: string;
    startTime: string;
    endTime: string;
    color: string;
    isActive: boolean;
  }) => Promise<void>;
};

export function WorkTemplateDialog({
  open,
  templates,
  onOpenChange,
  onCreate,
  onUpdate,
}: WorkTemplateDialogProps) {
  const [editing, setEditing] = useState<WorkShiftTemplate | null>(null);
  const [name, setName] = useState("");
  const [startTime, setStartTime] = useState("07:00");
  const [endTime, setEndTime] = useState("15:00");
  const [color, setColor] = useState<string>(SHIFT_COLORS[0]);
  const [isActive, setIsActive] = useState(true);
  const [isSaving, setIsSaving] = useState(false);

  const resetForm = () => {
    setEditing(null);
    setName("");
    setStartTime("07:00");
    setEndTime("15:00");
    setColor(SHIFT_COLORS[0]);
    setIsActive(true);
  };

  const startEdit = (t: WorkShiftTemplate) => {
    setEditing(t);
    setName(t.name);
    setStartTime(t.startTime || "07:00");
    setEndTime(t.endTime || "15:00");
    setColor(t.color || SHIFT_COLORS[0]);
    setIsActive(t.isActive);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim()) {
      toast.error("Nama template shift wajib diisi.");
      return;
    }
    setIsSaving(true);
    try {
      if (editing) {
        await onUpdate({
          id: editing.id,
          name: name.trim(),
          startTime,
          endTime,
          color,
          isActive,
        });
        toast.success("Template shift diperbarui.");
      } else {
        await onCreate({
          name: name.trim(),
          startTime,
          endTime,
          color,
        });
        toast.success("Template shift ditambahkan.");
      }
      resetForm();
    } catch (err) {
      toast.error(errorText(err));
    } finally {
      setIsSaving(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>Template Shift Kerja</DialogTitle>
          <DialogDescription>
            Buat atau ubah pola jam kerja untuk diseret ke jadwal mingguan.
          </DialogDescription>
        </DialogHeader>

        <div className="max-h-48 space-y-2 overflow-y-auto pr-1">
          {templates.length === 0 ? (
            <p className="rounded-md border border-dashed p-3 text-center text-xs text-muted-foreground">
              Belum ada template shift. Tambahkan di bawah ini.
            </p>
          ) : (
            templates.map((t) => (
              <div
                key={t.id}
                className="flex items-center justify-between gap-2 rounded-md border px-3 py-2 text-sm"
              >
                <div className="flex items-center gap-2">
                  <span
                    className="size-3.5 shrink-0 rounded-full"
                    style={{ backgroundColor: t.color || "#3b82f6" }}
                  />
                  <span className="font-medium">{t.name}</span>
                  <span className="text-xs text-muted-foreground">
                    {t.startTime}–{t.endTime}
                  </span>
                  {!t.isActive && <Badge variant="secondary">Nonaktif</Badge>}
                </div>
                <Button
                  type="button"
                  variant="ghost"
                  size="xs"
                  onClick={() => startEdit(t)}
                >
                  <Pencil className="size-3.5" />
                  Ubah
                </Button>
              </div>
            ))
          )}
        </div>

        <form onSubmit={handleSubmit} className="space-y-3 border-t pt-3">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold uppercase tracking-wide text-muted-foreground">
              {editing ? `Ubah: ${editing.name}` : "Tambah Template Baru"}
            </span>
            {editing && (
              <Button
                type="button"
                variant="ghost"
                size="xs"
                onClick={resetForm}
              >
                Batal ubah
              </Button>
            )}
          </div>

          <div className="grid gap-3 sm:grid-cols-3">
            <div className="space-y-1 sm:col-span-1">
              <Label htmlFor="tpl-name">Nama Shift</Label>
              <Input
                id="tpl-name"
                value={name}
                onChange={(e) => setName(e.target.value)}
                placeholder="Pagi"
                disabled={isSaving}
              />
            </div>
            <div className="space-y-1">
              <Label htmlFor="tpl-start">Jam Mulai</Label>
              <Input
                id="tpl-start"
                type="time"
                value={startTime}
                onChange={(e) => setStartTime(e.target.value)}
                disabled={isSaving}
              />
            </div>
            <div className="space-y-1">
              <Label htmlFor="tpl-end">Jam Selesai</Label>
              <Input
                id="tpl-end"
                type="time"
                value={endTime}
                onChange={(e) => setEndTime(e.target.value)}
                disabled={isSaving}
              />
            </div>
          </div>

          <div className="space-y-1.5">
            <Label>Warna Chip</Label>
            <div className="flex flex-wrap gap-2">
              {SHIFT_COLORS.map((c) => {
                const selected = color.toLowerCase() === c.toLowerCase();
                return (
                  <button
                    key={c}
                    type="button"
                    aria-label={`Pilih warna ${c}`}
                    aria-pressed={selected}
                    onClick={() => setColor(c)}
                    className={cn(
                      "flex size-8 items-center justify-center rounded-full border-2 transition",
                      selected ? "border-foreground scale-110" : "border-transparent",
                    )}
                    style={{ backgroundColor: c }}
                  >
                    {selected && <Check className="size-4 text-white" />}
                  </button>
                );
              })}
            </div>
          </div>

          {editing && (
            <div className="flex items-center justify-between rounded-md border px-3 py-2">
              <Label htmlFor="tpl-active" className="text-sm">
                Template aktif
              </Label>
              <Switch
                id="tpl-active"
                checked={isActive}
                onCheckedChange={setIsActive}
              />
            </div>
          )}

          <DialogFooter>
            <Button type="submit" disabled={isSaving}>
              <Plus className="size-4" />
              {isSaving
                ? "Menyimpan..."
                : editing
                  ? "Simpan Perubahan"
                  : "Tambah Template"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
