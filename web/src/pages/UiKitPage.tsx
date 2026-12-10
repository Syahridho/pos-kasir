import { useState } from "react";
import { Inbox, Plus, Sparkles } from "lucide-react";
import { toast } from "sonner";

import { DatePicker } from "@/components/molecules/DatePicker";
import { DateRangePicker } from "@/components/molecules/DateRangePicker";
import { PosLayout } from "@/components/templates/PosLayout";
import {
  Badge,
  Button,
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
  EmptyState,
  FileInput,
  Input,
  Label,
  Modal,
  PageHeader,
  Skeleton,
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
  Tabs,
  TabsContent,
  TabsList,
  TabsTrigger,
  ThemeToggle,
} from "@/components/ui";
import { useTheme } from "@/hooks/useTheme";

export function UiKitPage() {
  const { theme, setTheme } = useTheme();
  const [modalOpen, setModalOpen] = useState(false);
  const [step, setStep] = useState(1);
  const [date, setDate] = useState("2026-12-10");
  const [range, setRange] = useState({
    startDate: "2026-12-10",
    endDate: "2026-12-12",
  });

  return (
    <PosLayout>
      <div className="space-y-8">
        <PageHeader
          title="UI Kit POS Kasir"
          description="Panduan komponen, token warna, mode terang/gelap, dan tombol chunky."
          action={
            <div className="flex items-center gap-2">
              <Button
                type="button"
                variant={theme === "light" ? "primary" : "outline"}
                size="sm"
                onClick={() => setTheme("light")}
              >
                Terang
              </Button>
              <Button
                type="button"
                variant={theme === "dark" ? "primary" : "outline"}
                size="sm"
                onClick={() => setTheme("dark")}
              >
                Gelap
              </Button>
              <Button
                type="button"
                variant={theme === "system" ? "primary" : "outline"}
                size="sm"
                onClick={() => setTheme("system")}
              >
                Sistem
              </Button>
              <ThemeToggle />
            </div>
          }
        />

        <Card>
          <CardHeader>
            <CardTitle>Tombol (Chunky & Varian)</CardTitle>
            <CardDescription>
              Border 2px dengan border bawah 4px dan efek tekan pada varian non-ghost.
            </CardDescription>
          </CardHeader>
          <CardContent className="flex flex-wrap items-center gap-3">
            <Button variant="primary" leftIcon={<Plus />}>
              Primary
            </Button>
            <Button variant="secondary">Secondary</Button>
            <Button variant="outline">Outline</Button>
            <Button variant="ghost">Ghost</Button>
            <Button variant="danger">Danger</Button>
            <Button variant="primary" loading>
              Memuat...
            </Button>
            <Button
              variant="outline"
              onClick={() => toast.success("Contoh notifikasi berhasil!")}
            >
              Uji Toast
            </Button>
            <Button variant="primary" onClick={() => setModalOpen(true)}>
              Buka Modal Multi-Langkah
            </Button>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Badge Status Semantik</CardTitle>
          </CardHeader>
          <CardContent className="flex flex-wrap gap-2">
            <Badge variant="neutral">Netral</Badge>
            <Badge variant="success">Disetujui</Badge>
            <Badge variant="warning">Menunggu</Badge>
            <Badge variant="danger">Ditolak</Badge>
            <Badge variant="info">Menunggu Owner</Badge>
            <Badge variant="outline">CUTI</Badge>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>Form, Tabs & Date Picker</CardTitle>
          </CardHeader>
          <CardContent className="space-y-6">
            <Tabs defaultValue="satu">
              <TabsList>
                <TabsTrigger value="satu">Daftar</TabsTrigger>
                <TabsTrigger value="dua">Jadwal</TabsTrigger>
                <TabsTrigger value="tiga">Pengajuan</TabsTrigger>
              </TabsList>
              <TabsContent value="satu" className="pt-3 text-muted-foreground">
                Contoh konten tab dengan gaya segmented control.
              </TabsContent>
              <TabsContent value="dua" className="pt-3 text-muted-foreground">
                Tab Jadwal Kerja.
              </TabsContent>
              <TabsContent value="tiga" className="pt-3 text-muted-foreground">
                Tab Pengajuan Cuti/Izin/Sakit.
              </TabsContent>
            </Tabs>

            <div className="grid gap-4 sm:grid-cols-2">
              <div className="space-y-1.5">
                <Label htmlFor="uk-input">Input Teks (44px)</Label>
                <Input id="uk-input" placeholder="Masukkan nama karyawan..." />
              </div>
              <FileInput
                id="uk-file"
                label="FileInput"
                helperText="Maksimal 2 MB (JPG/PNG)"
              />
              <div className="space-y-1.5">
                <Label htmlFor="uk-date">DatePicker</Label>
                <DatePicker id="uk-date" value={date} onChange={setDate} />
              </div>
              <div className="space-y-1.5">
                <Label htmlFor="uk-range">DateRangePicker</Label>
                <DateRangePicker
                  id="uk-range"
                  startDate={range.startDate}
                  endDate={range.endDate}
                  onChange={setRange}
                />
              </div>
            </div>
          </CardContent>
        </Card>

        <div className="grid gap-6 md:grid-cols-2">
          <Card>
            <CardHeader>
              <CardTitle>Tabel & Skeleton</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Nama</TableHead>
                    <TableHead>Status</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  <TableRow>
                    <TableCell className="font-medium">Siti Kasir</TableCell>
                    <TableCell>
                      <Badge variant="success">Aktif</Badge>
                    </TableCell>
                  </TableRow>
                </TableBody>
              </Table>
              <Skeleton className="h-10 w-full" />
            </CardContent>
          </Card>

          <EmptyState
            icon={<Inbox className="size-6" />}
            title="Belum ada data"
            description="Contoh komponen EmptyState dengan tombol aksi."
            action={
              <Button size="sm" leftIcon={<Sparkles />}>
                Tambah Data
              </Button>
            }
          />
        </div>
      </div>

      <Modal
        open={modalOpen}
        onOpenChange={setModalOpen}
        title="Contoh Modal Multi-Langkah"
        description="Modal memakai radius 20px, padding 24px, dan progress bar bersegmen."
        steps={{ current: step, total: 3 }}
        footer={
          <>
            <Button variant="outline" onClick={() => setModalOpen(false)}>
              Tutup
            </Button>
            <Button
              variant="primary"
              onClick={() => setStep((s) => (s >= 3 ? 1 : s + 1))}
            >
              Langkah Berikutnya ({step}/3)
            </Button>
          </>
        }
      >
        <p className="text-sm text-muted-foreground">
          Konten langkah {step} dari 3. Tekan Escape atau klik overlay untuk
          menutup.
        </p>
      </Modal>
    </PosLayout>
  );
}
