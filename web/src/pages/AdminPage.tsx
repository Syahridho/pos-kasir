import { useCallback, useEffect, useState, type FormEvent } from "react";
import {
  Activity,
  ArrowLeft,
  Building2,
  Eye,
  EyeOff,
  FileText,
  LayoutDashboard,
  Loader2,
  LogOut,
  RefreshCw,
  Search,
  Settings,
  ShieldAlert,
  ShieldCheck,
} from "lucide-react";

import {
  adminActivateStore,
  adminGetMe,
  adminGetOverview,
  adminGetRegistrationSettings,
  adminGetStoreDetail,
  adminGetSystemHealth,
  adminListAuditLogs,
  adminListStores,
  adminLogin,
  adminLogout,
  adminRevokeStoreSessions,
  adminSuspendStore,
  adminUpdateRegistrationSettings,
  type AdminAuditLogItem,
  type AdminOverviewData,
  type AdminRegistrationSettings,
  type AdminStoreDetail,
  type AdminStoreSummary,
  type AdminSystemHealth,
  type PlatformAdminUser,
} from "@/api";
import { AuthLayout } from "@/components/templates/AuthLayout";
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
import { ThemeToggle } from "@/components/ui/theme-toggle";
import { useDocumentMeta } from "@/hooks/useDocumentMeta";
import { formatRupiah } from "@/lib/format";
import { cn } from "@/lib/utils";

type AdminTab = "ringkasan" | "usaha" | "pendaftaran" | "audit" | "sistem";

type StoreActionModal = {
  storeId: number;
  storeName: string;
  kind: "suspend" | "activate" | "revoke";
} | null;

function formatDateTime(iso: string): string {
  if (!iso) return "-";
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  return new Intl.DateTimeFormat("id-ID", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  }).format(d);
}

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

const ACTION_LABELS: Record<string, string> = {
  admin_login_success: "Login admin",
  store_suspended: "Usaha dinonaktifkan",
  store_activated: "Usaha diaktifkan",
  store_sessions_revoked: "Sesi usaha dicabut",
  registration_settings_updated: "Pengaturan pendaftaran diubah",
};

export function AdminPage() {
  useDocumentMeta("Admin Platform — POS Kasir", "Panel pengelolaan platform POS Kasir.");

  const [checking, setChecking] = useState(true);
  const [admin, setAdmin] = useState<PlatformAdminUser | null>(null);

  // Login form state
  const [loginEmail, setLoginEmail] = useState("");
  const [loginPassword, setLoginPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [loginBusy, setLoginBusy] = useState(false);
  const [loginError, setLoginError] = useState<string | null>(null);

  // Dashboard state
  const [tab, setTab] = useState<AdminTab>("ringkasan");
  const [overview, setOverview] = useState<AdminOverviewData | null>(null);
  const [stores, setStores] = useState<AdminStoreSummary[]>([]);
  const [storeQuery, setStoreQuery] = useState("");
  const [storeStatus, setStoreStatus] = useState<"" | "active" | "suspended">("");
  const [selectedStore, setSelectedStore] = useState<AdminStoreDetail | null>(null);
  const [regSettings, setRegSettings] = useState<AdminRegistrationSettings | null>(null);
  const [regEnabledDraft, setRegEnabledDraft] = useState(false);
  const [regAllowlistDraft, setRegAllowlistDraft] = useState("");
  const [regReasonDraft, setRegReasonDraft] = useState("");
  const [regSaving, setRegSaving] = useState(false);
  const [auditLogs, setAuditLogs] = useState<AdminAuditLogItem[]>([]);
  const [health, setHealth] = useState<AdminSystemHealth | null>(null);

  const [loadingTab, setLoadingTab] = useState(false);
  const [banner, setBanner] = useState<{ kind: "ok" | "err"; text: string } | null>(null);

  // Action modal (suspend / activate / revoke)
  const [actionModal, setActionModal] = useState<StoreActionModal>(null);
  const [actionReason, setActionReason] = useState("");
  const [actionBusy, setActionBusy] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    adminGetMe()
      .then((me) => {
        if (active) setAdmin(me);
      })
      .catch(() => {
        if (active) setAdmin(null);
      })
      .finally(() => {
        if (active) setChecking(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const loadCurrentTab = useCallback(async () => {
    if (!admin) return;
    setLoadingTab(true);
    try {
      if (tab === "ringkasan") {
        setOverview(await adminGetOverview());
      } else if (tab === "usaha") {
        const res = await adminListStores({ q: storeQuery, status: storeStatus });
        setStores(res.stores);
      } else if (tab === "pendaftaran") {
        const res = await adminGetRegistrationSettings();
        setRegSettings(res);
        setRegEnabledDraft(res.registrationEnabled);
        setRegAllowlistDraft(res.registrationAllowlist);
      } else if (tab === "audit") {
        const res = await adminListAuditLogs();
        setAuditLogs(res.logs);
      } else if (tab === "sistem") {
        setHealth(await adminGetSystemHealth());
      }
    } catch (e) {
      setBanner({
        kind: "err",
        text: e instanceof Error ? e.message : "Gagal memuat data admin.",
      });
    } finally {
      setLoadingTab(false);
    }
  }, [admin, tab, storeQuery, storeStatus]);

  useEffect(() => {
    if (!admin) return;
    const timer = window.setTimeout(() => {
      void loadCurrentTab();
    }, 0);
    return () => window.clearTimeout(timer);
  }, [admin, loadCurrentTab]);

  async function handleLogin(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setLoginError(null);
    if (!loginEmail.trim() || !loginPassword) {
      setLoginError("Email dan password wajib diisi.");
      return;
    }
    setLoginBusy(true);
    try {
      const me = await adminLogin(loginEmail.trim(), loginPassword);
      setAdmin(me);
      setLoginPassword("");
    } catch (err) {
      setLoginError(
        err instanceof Error ? err.message : "Email atau password salah.",
      );
    } finally {
      setLoginBusy(false);
    }
  }

  async function handleLogout() {
    await adminLogout().catch(() => {});
    setAdmin(null);
    setSelectedStore(null);
    setBanner(null);
  }

  async function openStoreDetail(id: number) {
    setBanner(null);
    setLoadingTab(true);
    try {
      const detail = await adminGetStoreDetail(id);
      setSelectedStore(detail);
    } catch (err) {
      setBanner({
        kind: "err",
        text: err instanceof Error ? err.message : "Gagal memuat detail usaha.",
      });
    } finally {
      setLoadingTab(false);
    }
  }

  async function handleConfirmStoreAction(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!actionModal) return;
    setActionError(null);
    const trimmed = actionReason.trim();
    if (trimmed.length < 3) {
      setActionError("Alasan minimal 3 karakter.");
      return;
    }
    setActionBusy(true);
    try {
      let msg = "";
      if (actionModal.kind === "suspend") {
        msg = (await adminSuspendStore(actionModal.storeId, trimmed)).message;
      } else if (actionModal.kind === "activate") {
        msg = (await adminActivateStore(actionModal.storeId, trimmed)).message;
      } else {
        msg = (await adminRevokeStoreSessions(actionModal.storeId, trimmed)).message;
      }
      setBanner({ kind: "ok", text: msg });
      const targetId = actionModal.storeId;
      setActionModal(null);
      setActionReason("");
      if (selectedStore && selectedStore.store.id === targetId) {
        await openStoreDetail(targetId);
      }
      await loadCurrentTab();
    } catch (err) {
      setActionError(err instanceof Error ? err.message : "Aksi gagal dijalankan.");
    } finally {
      setActionBusy(false);
    }
  }

  async function handleSaveRegistration(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setBanner(null);
    setRegSaving(true);
    try {
      const res = await adminUpdateRegistrationSettings({
        registrationEnabled: regEnabledDraft,
        registrationAllowlist: regAllowlistDraft,
        reason: regReasonDraft.trim(),
      });
      setRegSettings(res);
      setRegEnabledDraft(res.registrationEnabled);
      setRegAllowlistDraft(res.registrationAllowlist);
      setRegReasonDraft("");
      setBanner({
        kind: "ok",
        text: res.message ?? "Pengaturan pendaftaran berhasil diperbarui.",
      });
    } catch (err) {
      setBanner({
        kind: "err",
        text:
          err instanceof Error
            ? err.message
            : "Gagal menyimpan pengaturan pendaftaran.",
      });
    } finally {
      setRegSaving(false);
    }
  }

  if (checking) {
    return (
      <AuthLayout title="Admin Platform" subtitle="Memeriksa sesi admin...">
        <div className="flex items-center justify-center py-6 text-sm text-muted-foreground">
          <Loader2 className="mr-2 size-4 animate-spin" aria-hidden="true" />
          Memuat...
        </div>
      </AuthLayout>
    );
  }

  if (!admin) {
    return (
      <AuthLayout
        title="Masuk Admin"
        subtitle="Panel pengelolaan usaha dan sistem POS Kasir."
      >
        <form onSubmit={(e) => void handleLogin(e)} noValidate className="space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="admin-email">Email admin</Label>
            <Input
              id="admin-email"
              type="email"
              inputMode="email"
              autoComplete="username"
              required
              disabled={loginBusy}
              value={loginEmail}
              onChange={(e) => {
                setLoginEmail(e.target.value);
                if (loginError) setLoginError(null);
              }}
              placeholder="admin@contoh.com"
              className="min-h-11"
            />
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="admin-password">Password</Label>
            <div className="relative">
              <Input
                id="admin-password"
                type={showPassword ? "text" : "password"}
                autoComplete="current-password"
                required
                disabled={loginBusy}
                value={loginPassword}
                onChange={(e) => {
                  setLoginPassword(e.target.value);
                  if (loginError) setLoginError(null);
                }}
                placeholder="Masukkan password admin"
                className="min-h-11 pr-11"
              />
              <button
                type="button"
                disabled={loginBusy}
                onClick={() => setShowPassword((prev) => !prev)}
                aria-label={
                  showPassword ? "Sembunyikan password" : "Tampilkan password"
                }
                className="absolute right-0 top-0 flex size-11 items-center justify-center rounded-r-[var(--radius-md)] text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                {showPassword ? (
                  <EyeOff className="size-4" aria-hidden="true" />
                ) : (
                  <Eye className="size-4" aria-hidden="true" />
                )}
              </button>
            </div>
          </div>

          {loginError && (
            <div
              role="alert"
              aria-live="polite"
              className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2.5 text-sm text-danger-soft-foreground"
            >
              {loginError}
            </div>
          )}

          <Button type="submit" disabled={loginBusy} className="min-h-11 w-full">
            {loginBusy ? (
              <>
                <Loader2 className="size-4 animate-spin" aria-hidden="true" />
                <span>Memeriksa...</span>
              </>
            ) : (
              "Masuk Admin"
            )}
          </Button>

          <div className="border-t border-border pt-3 text-xs text-muted-foreground">
            <a
              href="/"
              className="font-medium text-foreground underline-offset-4 hover:underline"
            >
              Kembali ke beranda
            </a>
          </div>
        </form>
      </AuthLayout>
    );
  }

  const navItems: { id: AdminTab; label: string; icon: typeof LayoutDashboard }[] = [
    { id: "ringkasan", label: "Ringkasan", icon: LayoutDashboard },
    { id: "usaha", label: "Usaha", icon: Building2 },
    { id: "pendaftaran", label: "Pendaftaran", icon: Settings },
    { id: "audit", label: "Audit", icon: FileText },
    { id: "sistem", label: "Sistem", icon: Activity },
  ];

  return (
    <div className="min-h-dvh bg-surface-muted text-foreground">
      <header className="sticky top-0 z-30 border-b-2 border-border bg-surface">
        <div className="mx-auto flex h-16 max-w-[1200px] items-center justify-between gap-3 px-4 sm:px-6">
          <div className="flex min-w-0 items-center gap-3">
            <span className="truncate text-sm font-semibold">
              POS Kasir · Admin
            </span>
            <nav aria-label="Navigasi admin" className="hidden items-center gap-1 md:flex">
              {navItems.map((item) => {
                const Icon = item.icon;
                const active = tab === item.id;
                return (
                  <Button
                    key={item.id}
                    type="button"
                    variant={active ? "secondary" : "ghost"}
                    size="sm"
                    onClick={() => {
                      setTab(item.id);
                      setSelectedStore(null);
                      setBanner(null);
                    }}
                    className={cn(
                      active && "border-primary/40 bg-accent text-accent-foreground",
                    )}
                  >
                    <Icon className="size-4" aria-hidden="true" />
                    {item.label}
                  </Button>
                );
              })}
            </nav>
          </div>

          <div className="flex shrink-0 items-center gap-2">
            <span className="hidden text-xs text-muted-foreground sm:inline">
              {admin.email}
            </span>
            <ThemeToggle />
            <Button
              type="button"
              variant="outline"
              size="sm"
              onClick={() => void handleLogout()}
            >
              <LogOut className="size-4" aria-hidden="true" />
              <span className="hidden sm:inline">Keluar</span>
            </Button>
          </div>
        </div>

        {/* Mobile nav */}
        <div className="flex gap-1 overflow-x-auto border-t border-border px-3 py-2 md:hidden">
          {navItems.map((item) => {
            const active = tab === item.id;
            return (
              <Button
                key={item.id}
                type="button"
                variant={active ? "secondary" : "ghost"}
                size="sm"
                onClick={() => {
                  setTab(item.id);
                  setSelectedStore(null);
                  setBanner(null);
                }}
                className="shrink-0"
              >
                {item.label}
              </Button>
            );
          })}
        </div>
      </header>

      <main className="mx-auto max-w-[1200px] space-y-5 px-4 py-6 sm:px-6">
        {banner && (
          <div
            role={banner.kind === "err" ? "alert" : "status"}
            className={cn(
              "flex items-center justify-between gap-3 rounded-[var(--radius-md)] border px-4 py-2.5 text-sm",
              banner.kind === "err"
                ? "border-danger/30 bg-danger-soft text-danger-soft-foreground"
                : "border-primary/30 bg-accent text-foreground",
            )}
          >
            <span>{banner.text}</span>
            <button
              type="button"
              onClick={() => setBanner(null)}
              className="text-xs font-medium underline-offset-4 hover:underline"
            >
              Tutup
            </button>
          </div>
        )}

        {/* TAB: RINGKASAN */}
        {tab === "ringkasan" && (
          <div className="space-y-4">
            <div className="flex items-center justify-between gap-3">
              <div>
                <h1 className="text-xl font-semibold">Ringkasan Platform</h1>
                <p className="text-sm text-muted-foreground">
                  Statistik agregat seluruh usaha di POS Kasir.
                </p>
              </div>
              <Button
                type="button"
                variant="outline"
                size="sm"
                disabled={loadingTab}
                onClick={() => void loadCurrentTab()}
              >
                <RefreshCw
                  className={cn("size-4", loadingTab && "animate-spin")}
                  aria-hidden="true"
                />
                Muat ulang
              </Button>
            </div>

            {overview && (
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
                <MetricCard
                  label="Total Usaha"
                  value={String(overview.totalStores)}
                  sub={`${overview.activeStores} aktif · ${overview.suspendedStores} dinonaktifkan`}
                />
                <MetricCard
                  label="Usaha Baru (7 Hari)"
                  value={String(overview.newStores7d)}
                  sub="Pendaftaran 7 hari terakhir"
                />
                <MetricCard
                  label="Total Pengguna & Produk"
                  value={`${overview.totalEmployees} pengguna`}
                  sub={`${overview.totalProducts} produk aktif`}
                />
                <MetricCard
                  label="Omzet Hari Ini (WIB)"
                  value={formatRupiah(overview.todayRevenue)}
                  sub={`${overview.todaySalesCount} transaksi lunas`}
                />
                <MetricCard
                  label="Omzet 30 Hari Terakhir"
                  value={formatRupiah(overview.monthRevenue)}
                  sub={`${overview.monthSalesCount} transaksi lunas`}
                />
              </div>
            )}
          </div>
        )}

        {/* TAB: USAHA */}
        {tab === "usaha" && !selectedStore && (
          <div className="space-y-4">
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <h1 className="text-xl font-semibold">Daftar Usaha</h1>
                <p className="text-sm text-muted-foreground">
                  Pantau semua usaha terdaftar beserta ringkasan aktivitasnya.
                </p>
              </div>
              <div className="flex flex-wrap items-center gap-2">
                <div className="relative flex-1 sm:w-64">
                  <Search
                    className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground"
                    aria-hidden="true"
                  />
                  <Input
                    value={storeQuery}
                    onChange={(e) => setStoreQuery(e.target.value)}
                    placeholder="Cari nama toko / email..."
                    className="min-h-11 pl-9"
                  />
                </div>
                {(["", "active", "suspended"] as const).map((st) => (
                  <Button
                    key={st || "all"}
                    type="button"
                    size="sm"
                    variant={storeStatus === st ? "default" : "outline"}
                    onClick={() => setStoreStatus(st)}
                    className="min-h-11"
                  >
                    {st === "" ? "Semua" : st === "active" ? "Aktif" : "Nonaktif"}
                  </Button>
                ))}
              </div>
            </div>

            <div className="overflow-x-auto rounded-[var(--radius-lg)] border-2 border-border bg-surface">
              <table className="w-full text-left text-sm">
                <thead className="border-b border-border bg-surface-muted text-xs text-muted-foreground">
                  <tr>
                    <th className="px-4 py-3 font-medium">Usaha</th>
                    <th className="px-4 py-3 font-medium">Pemilik</th>
                    <th className="px-4 py-3 font-medium">Status</th>
                    <th className="px-4 py-3 font-medium">Karyawan / Produk</th>
                    <th className="px-4 py-3 font-medium">30 Hari Terakhir</th>
                    <th className="px-4 py-3 text-right font-medium">Aksi</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {stores.length === 0 ? (
                    <tr>
                      <td
                        colSpan={6}
                        className="px-4 py-8 text-center text-muted-foreground"
                      >
                        {loadingTab ? "Memuat daftar usaha..." : "Tidak ada usaha ditemukan."}
                      </td>
                    </tr>
                  ) : (
                    stores.map((s) => (
                      <tr key={s.id} className="hover:bg-surface-muted/50">
                        <td className="px-4 py-3">
                          <p className="font-medium text-foreground">{s.name}</p>
                          <p className="text-xs text-muted-foreground">
                            ID #{s.id} · Daftar {formatDateTime(s.createdAt)}
                          </p>
                        </td>
                        <td className="px-4 py-3">
                          <p className="text-foreground">{s.ownerName || "-"}</p>
                          <p className="text-xs text-muted-foreground">
                            {s.ownerEmail || "-"}
                          </p>
                        </td>
                        <td className="px-4 py-3">
                          <Badge
                            variant={s.status === "active" ? "default" : "destructive"}
                          >
                            {s.status === "active" ? "Aktif" : "Nonaktif"}
                          </Badge>
                        </td>
                        <td className="px-4 py-3 tabular-nums">
                          {s.employeeCount} orang · {s.productCount} produk
                        </td>
                        <td className="px-4 py-3 tabular-nums">
                          <p className="font-medium">{formatRupiah(s.revenue30d)}</p>
                          <p className="text-xs text-muted-foreground">
                            {s.salesCount30d} transaksi
                          </p>
                        </td>
                        <td className="px-4 py-3 text-right">
                          <Button
                            type="button"
                            size="sm"
                            variant="outline"
                            onClick={() => void openStoreDetail(s.id)}
                          >
                            Detail
                          </Button>
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* DETAIL USAHA */}
        {tab === "usaha" && selectedStore && (
          <div className="space-y-5">
            <div className="flex flex-wrap items-center justify-between gap-3">
              <div className="flex items-center gap-3">
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => setSelectedStore(null)}
                  className="min-h-11"
                >
                  <ArrowLeft className="size-4" aria-hidden="true" />
                  Kembali
                </Button>
                <div>
                  <div className="flex items-center gap-2">
                    <h1 className="text-xl font-semibold">
                      {selectedStore.store.name}
                    </h1>
                    <Badge
                      variant={
                        selectedStore.store.status === "active"
                          ? "default"
                          : "destructive"
                      }
                    >
                      {selectedStore.store.status === "active"
                        ? "Aktif"
                        : "Nonaktif"}
                    </Badge>
                  </div>
                  <p className="text-xs text-muted-foreground">
                    ID #{selectedStore.store.id} · Pemilik:{" "}
                    {selectedStore.store.ownerName} ({selectedStore.store.ownerEmail})
                  </p>
                </div>
              </div>

              <div className="flex flex-wrap gap-2">
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  className="min-h-11"
                  onClick={() => {
                    setActionReason("");
                    setActionError(null);
                    setActionModal({
                      storeId: selectedStore.store.id,
                      storeName: selectedStore.store.name,
                      kind: "revoke",
                    });
                  }}
                >
                  Cabut Semua Sesi
                </Button>
                {selectedStore.store.status === "active" ? (
                  <Button
                    type="button"
                    variant="destructive"
                    size="sm"
                    className="min-h-11"
                    onClick={() => {
                      setActionReason("");
                      setActionError(null);
                      setActionModal({
                        storeId: selectedStore.store.id,
                        storeName: selectedStore.store.name,
                        kind: "suspend",
                      });
                    }}
                  >
                    <ShieldAlert className="size-4" aria-hidden="true" />
                    Nonaktifkan Usaha
                  </Button>
                ) : (
                  <Button
                    type="button"
                    size="sm"
                    className="min-h-11"
                    onClick={() => {
                      setActionReason("");
                      setActionError(null);
                      setActionModal({
                        storeId: selectedStore.store.id,
                        storeName: selectedStore.store.name,
                        kind: "activate",
                      });
                    }}
                  >
                    <ShieldCheck className="size-4" aria-hidden="true" />
                    Aktifkan Usaha
                  </Button>
                )}
              </div>
            </div>

            {selectedStore.store.suspendedReason && (
              <div
                role="alert"
                className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-4 py-3 text-sm text-danger-soft-foreground"
              >
                Alasan dinonaktifkan: {selectedStore.store.suspendedReason} (
                {formatDateTime(selectedStore.store.suspendedAt)})
              </div>
            )}

            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
              <MetricCard
                label="Total Omzet"
                value={formatRupiah(selectedStore.store.totalRevenue)}
                sub={`${selectedStore.store.totalSalesCount} transaksi lunas`}
              />
              <MetricCard
                label="Karyawan & Produk"
                value={`${selectedStore.store.employeeCount} orang`}
                sub={`${selectedStore.store.productCount} produk aktif`}
              />
              <MetricCard
                label="Shift Terbuka"
                value={String(selectedStore.store.openShiftsCount)}
                sub={`Fitur stok: ${selectedStore.store.stockFeatureEnabled ? "Aktif" : "Nonaktif"}`}
              />
              <MetricCard
                label="Transaksi Terakhir"
                value={formatDateTime(selectedStore.store.lastSaleAt)}
                sub={selectedStore.store.phone || "Tanpa nomor telepon"}
              />
            </div>

            <div className="rounded-[var(--radius-lg)] border-2 border-border bg-surface">
              <div className="border-b border-border px-4 py-3">
                <h2 className="text-sm font-semibold">Daftar Karyawan</h2>
              </div>
              <div className="overflow-x-auto">
                <table className="w-full text-left text-sm">
                  <thead className="border-b border-border bg-surface-muted text-xs text-muted-foreground">
                    <tr>
                      <th className="px-4 py-2.5 font-medium">Nama</th>
                      <th className="px-4 py-2.5 font-medium">Email</th>
                      <th className="px-4 py-2.5 font-medium">Peran</th>
                      <th className="px-4 py-2.5 font-medium">Status</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-border">
                    {selectedStore.employees.map((emp) => (
                      <tr key={emp.id}>
                        <td className="px-4 py-2.5 font-medium">
                          {emp.name || "(Menunggu login)"}
                        </td>
                        <td className="px-4 py-2.5 text-muted-foreground">
                          {emp.email}
                        </td>
                        <td className="px-4 py-2.5">
                          {emp.role === "owner" ? "Owner" : "Karyawan"}
                        </td>
                        <td className="px-4 py-2.5">
                          <Badge
                            variant={
                              emp.status === "active"
                                ? "default"
                                : emp.status === "pending"
                                  ? "secondary"
                                  : "destructive"
                            }
                          >
                            {emp.status}
                          </Badge>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        )}

        {/* TAB: PENDAFTARAN */}
        {tab === "pendaftaran" && (
          <div className="max-w-xl space-y-4">
            <div>
              <h1 className="text-xl font-semibold">Pengaturan Pendaftaran</h1>
              <p className="text-sm text-muted-foreground">
                Atur saklar pendaftaran toko baru dan daftar beta (allowlist)
                tanpa perlu restart server.
              </p>
            </div>

            <form
              onSubmit={(e) => void handleSaveRegistration(e)}
              className="space-y-4 rounded-[var(--radius-lg)] border-2 border-border bg-surface p-5"
            >
              <div className="flex items-start justify-between gap-4">
                <div className="min-w-0 space-y-1">
                  <Label htmlFor="admin-reg-toggle" className="text-sm font-medium">
                    Buka Pendaftaran Toko Baru
                  </Label>
                  <p className="text-xs text-muted-foreground">
                    Jika nonaktif, halaman /daftar menampilkan status belum
                    dibuka dan pendaftaran mandiri ditolak.
                  </p>
                </div>
                <Switch
                  id="admin-reg-toggle"
                  checked={regEnabledDraft}
                  disabled={regSaving}
                  onCheckedChange={setRegEnabledDraft}
                  className="shrink-0"
                />
              </div>

              <div className="space-y-1.5">
                <Label htmlFor="admin-reg-allowlist">
                  Allowlist Beta (opsional)
                </Label>
                <textarea
                  id="admin-reg-allowlist"
                  rows={4}
                  disabled={regSaving}
                  value={regAllowlistDraft}
                  onChange={(e) => setRegAllowlistDraft(e.target.value)}
                  placeholder="Kosongkan untuk mengizinkan semua email saat pendaftaran dibuka, atau pisahkan email dengan koma / baris baru."
                  className="w-full rounded-[var(--radius-md)] border border-border bg-background px-3 py-2 text-sm text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                />
              </div>

              <div className="space-y-1.5">
                <Label htmlFor="admin-reg-reason">Catatan perubahan (opsional)</Label>
                <Input
                  id="admin-reg-reason"
                  disabled={regSaving}
                  value={regReasonDraft}
                  onChange={(e) => setRegReasonDraft(e.target.value)}
                  placeholder="Contoh: Buka beta gelombang 1"
                  className="min-h-11"
                />
              </div>

              {regSettings && (
                <p className="text-xs text-muted-foreground">
                  Sumber aktif:{" "}
                  <span className="font-medium text-foreground">
                    {regSettings.source === "database"
                      ? "Database (Panel Admin)"
                      : "Default .env"}
                  </span>
                  {regSettings.updatedAt
                    ? ` · Diperbarui ${formatDateTime(regSettings.updatedAt)}`
                    : ""}
                </p>
              )}

              <Button type="submit" disabled={regSaving} className="min-h-11">
                {regSaving ? "Menyimpan..." : "Simpan Pengaturan"}
              </Button>
            </form>
          </div>
        )}

        {/* TAB: AUDIT */}
        {tab === "audit" && (
          <div className="space-y-4">
            <div className="flex items-center justify-between gap-3">
              <div>
                <h1 className="text-xl font-semibold">Log Audit Admin</h1>
                <p className="text-sm text-muted-foreground">
                  Seluruh aksi sensitif admin tercatat otomatis.
                </p>
              </div>
              <Button
                type="button"
                variant="outline"
                size="sm"
                disabled={loadingTab}
                onClick={() => void loadCurrentTab()}
              >
                <RefreshCw
                  className={cn("size-4", loadingTab && "animate-spin")}
                  aria-hidden="true"
                />
                Muat ulang
              </Button>
            </div>

            <div className="overflow-x-auto rounded-[var(--radius-lg)] border-2 border-border bg-surface">
              <table className="w-full text-left text-sm">
                <thead className="border-b border-border bg-surface-muted text-xs text-muted-foreground">
                  <tr>
                    <th className="px-4 py-3 font-medium">Waktu</th>
                    <th className="px-4 py-3 font-medium">Admin</th>
                    <th className="px-4 py-3 font-medium">Aksi</th>
                    <th className="px-4 py-3 font-medium">Usaha Target</th>
                    <th className="px-4 py-3 font-medium">Alasan</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {auditLogs.length === 0 ? (
                    <tr>
                      <td
                        colSpan={5}
                        className="px-4 py-8 text-center text-muted-foreground"
                      >
                        Belum ada catatan audit.
                      </td>
                    </tr>
                  ) : (
                    auditLogs.map((l) => (
                      <tr key={l.id}>
                        <td className="px-4 py-3 whitespace-nowrap text-xs text-muted-foreground">
                          {formatDateTime(l.createdAt)}
                        </td>
                        <td className="px-4 py-3">{l.adminEmail}</td>
                        <td className="px-4 py-3 font-medium">
                          {ACTION_LABELS[l.action] ?? l.action}
                        </td>
                        <td className="px-4 py-3">
                          {l.targetStoreId
                            ? `#${l.targetStoreId} ${l.targetStoreName}`
                            : "-"}
                        </td>
                        <td className="px-4 py-3 text-muted-foreground">
                          {l.reason || "-"}
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {/* TAB: SISTEM */}
        {tab === "sistem" && (
          <div className="space-y-4">
            <div className="flex items-center justify-between gap-3">
              <div>
                <h1 className="text-xl font-semibold">Kesehatan Sistem</h1>
                <p className="text-sm text-muted-foreground">
                  Status koneksi layanan utama dan penyimpanan unggahan.
                </p>
              </div>
              <Button
                type="button"
                variant="outline"
                size="sm"
                disabled={loadingTab}
                onClick={() => void loadCurrentTab()}
              >
                <RefreshCw
                  className={cn("size-4", loadingTab && "animate-spin")}
                  aria-hidden="true"
                />
                Periksa ulang
              </Button>
            </div>

            {health && (
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
                <MetricCard
                  label="PostgreSQL"
                  value={health.databaseOk ? "Terhubung" : "Gangguan"}
                  sub="Database utama"
                />
                <MetricCard
                  label="Redis"
                  value={health.redisOk ? "Terhubung" : "Gangguan"}
                  sub={
                    health.redisMemory
                      ? `Memori terpakai: ${health.redisMemory}`
                      : "Sesi & rate limit"
                  }
                />
                <MetricCard
                  label="Layanan Email (SMTP)"
                  value={health.smtpConfigured ? "Aktif" : "Belum diatur"}
                  sub="Pengiriman verifikasi & undangan"
                />
                <MetricCard
                  label="Penyimpanan Uploads"
                  value={formatBytes(health.uploadBytes)}
                  sub={`${health.uploadFiles} file tersimpan`}
                />
              </div>
            )}
          </div>
        )}
      </main>

      {/* Modal konfirmasi aksi toko (wajib alasan) */}
      <Dialog
        open={Boolean(actionModal)}
        onOpenChange={(open) => {
          if (!open && !actionBusy) {
            setActionModal(null);
            setActionError(null);
          }
        }}
      >
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>
              {actionModal?.kind === "suspend"
                ? `Nonaktifkan ${actionModal.storeName}?`
                : actionModal?.kind === "activate"
                  ? `Aktifkan kembali ${actionModal.storeName}?`
                  : `Cabut semua sesi ${actionModal?.storeName ?? ""}?`}
            </DialogTitle>
            <DialogDescription>
              {actionModal?.kind === "suspend"
                ? "Seluruh karyawan usaha ini akan langsung keluar dan tidak dapat mengakses kasir."
                : actionModal?.kind === "activate"
                  ? "Pemilik dan karyawan usaha ini akan kembali dapat masuk."
                  : "Seluruh perangkat yang sedang login di usaha ini akan diminta masuk ulang."}
            </DialogDescription>
          </DialogHeader>

          <form
            onSubmit={(e) => void handleConfirmStoreAction(e)}
            className="space-y-4"
          >
            <div className="space-y-1.5">
              <Label htmlFor="admin-action-reason">Alasan (wajib)</Label>
              <Input
                id="admin-action-reason"
                required
                disabled={actionBusy}
                value={actionReason}
                onChange={(e) => {
                  setActionReason(e.target.value);
                  if (actionError) setActionError(null);
                }}
                placeholder="Tuliskan alasan tindakan ini..."
                className="min-h-11"
              />
            </div>

            {actionError && (
              <div
                role="alert"
                className="rounded-[var(--radius-md)] border border-danger/30 bg-danger-soft px-3.5 py-2 text-sm text-danger-soft-foreground"
              >
                {actionError}
              </div>
            )}

            <DialogFooter className="gap-2">
              <Button
                type="button"
                variant="outline"
                disabled={actionBusy}
                onClick={() => setActionModal(null)}
                className="min-h-11"
              >
                Batal
              </Button>
              <Button
                type="submit"
                variant={actionModal?.kind === "suspend" ? "destructive" : "default"}
                disabled={actionBusy}
                className="min-h-11"
              >
                {actionBusy ? "Memproses..." : "Konfirmasi"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  );
}

function MetricCard({
  label,
  value,
  sub,
}: {
  label: string;
  value: string;
  sub: string;
}) {
  return (
    <div className="rounded-[var(--radius-lg)] border-2 border-border bg-surface p-4">
      <p className="text-xs font-medium text-muted-foreground">{label}</p>
      <p className="mt-1 text-2xl font-semibold tabular-nums text-foreground">
        {value}
      </p>
      <p className="mt-1 text-xs text-muted-foreground">{sub}</p>
    </div>
  );
}
