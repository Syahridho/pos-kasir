import { useState, type FormEvent } from "react";
import { UserPlus } from "lucide-react";

import { FormField } from "@/components/molecules/FormField";
import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";

type AddEmployeeDialogProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  isSubmitting: boolean;
  onSubmit: (email: string, name?: string) => Promise<void>;
};

const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export function AddEmployeeDialog({
  open,
  onOpenChange,
  isSubmitting,
  onSubmit,
}: AddEmployeeDialogProps) {
  const [email, setEmail] = useState("");
  const [name, setName] = useState("");
  const [fieldError, setFieldError] = useState<string | null>(null);

  const handleOpenChange = (next: boolean) => {
    if (!next) {
      setEmail("");
      setName("");
      setFieldError(null);
    }
    onOpenChange(next);
  };

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    const cleanEmail = email.trim().toLowerCase();
    if (!emailRegex.test(cleanEmail)) {
      setFieldError("Masukkan alamat email Google yang valid.");
      return;
    }
    setFieldError(null);
    try {
      await onSubmit(cleanEmail, name.trim() || undefined);
      setEmail("");
      setName("");
    } catch (err) {
      setFieldError(
        err instanceof Error ? err.message : "Gagal menambahkan karyawan.",
      );
    }
  };

  return (
    <Dialog open={open} onOpenChange={handleOpenChange}>
      <DialogTrigger
        render={
          <Button size="sm">
            <UserPlus />
            Tambah karyawan
          </Button>
        }
      />
      <DialogContent className="sm:max-w-md">
        <form onSubmit={handleSubmit} noValidate>
          <DialogHeader>
            <DialogTitle>Tambah karyawan</DialogTitle>
            <DialogDescription>
              Masukkan email Google karyawan. Status akan menjadi aktif saat
              karyawan login pertama kali.
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-4 py-4">
            <FormField
              id="employee-email"
              label="Email Google"
              value={email}
              placeholder="kasir@gmail.com"
              error={fieldError}
              disabled={isSubmitting}
              autoFocus
              onChange={setEmail}
            />
            <FormField
              id="employee-name"
              label="Nama (opsional)"
              value={name}
              placeholder="Otomatis dari profil Google jika kosong"
              error={null}
              disabled={isSubmitting}
              onChange={setName}
            />
          </div>
          <DialogFooter>
            <Button
              type="button"
              variant="outline"
              onClick={() => handleOpenChange(false)}
              disabled={isSubmitting}
            >
              Batal
            </Button>
            <Button type="submit" disabled={isSubmitting}>
              {isSubmitting ? "Menyimpan..." : "Simpan"}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
