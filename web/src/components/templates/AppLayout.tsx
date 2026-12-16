import { useEffect, useRef, useState } from "react";
import { WifiOff } from "lucide-react";
import { Outlet, useLocation, useNavigate } from "react-router-dom";

import { DisplayControls } from "@/components/layout/DisplayControls";
import { OfflineStatusBadge } from "@/components/molecules/OfflineStatusBadge";
import { UserMenu } from "@/components/molecules/UserMenu";
import { AccountPasswordDialog } from "@/components/organisms/AccountPasswordDialog";
import { OfflineQueueSheet } from "@/components/organisms/OfflineQueueSheet";
import { StoreReceiptSettingsDialog } from "@/components/organisms/StoreReceiptSettingsDialog";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { ThemeToggle } from "@/components/ui/theme-toggle";
import { getVisibleNavItems } from "@/config/navigation";
import { useAppShell } from "@/hooks/useAppShell";
import { useAuth } from "@/hooks/useAuth";
import { useStockFeature } from "@/hooks/useStockFeature";
import { useWorkScheduleSettings } from "@/hooks/useWorkScheduleSettings";

export function AppLayout() {
  const {
    status,
    employee,
    offlineExpired,
    alreadyRegisteredNotice,
    dismissAlreadyRegisteredNotice,
    markPasswordConfigured,
  } = useAuth();
  const [passwordDialogOpen, setPasswordDialogOpen] = useState(false);
  const {
    stockFeatureEnabled,
    isStockFeatureLoading,
    setStockFeatureEnabled,
  } = useStockFeature();
  const shell = useAppShell();
  const { settings: workSettings } = useWorkScheduleSettings();
  const location = useLocation();
  const navigate = useNavigate();
  const headerRef = useRef<HTMLElement | null>(null);
  const [headerHeight, setHeaderHeight] = useState(66);

  useEffect(() => {
    const el = headerRef.current;
    if (!el) return;
    const updateHeight = () => {
      const h = el.getBoundingClientRect().height;
      if (h > 0) setHeaderHeight(Math.round(h));
    };
    updateHeight();
    const ro =
      typeof ResizeObserver !== "undefined"
        ? new ResizeObserver(updateHeight)
        : null;
    ro?.observe(el);
    window.addEventListener("resize", updateHeight);
    return () => {
      ro?.disconnect();
      window.removeEventListener("resize", updateHeight);
    };
  }, []);

  if (!employee) return null;

  const navItems = getVisibleNavItems(
    employee.role,
    stockFeatureEnabled,
    workSettings.scheduleEnabled,
  );

  return (
    <div
      style={{ "--header-h": `${headerHeight}px` } as React.CSSProperties}
      className="min-h-dvh overflow-x-clip bg-surface-muted"
    >
      <header
        ref={headerRef}
        className="sticky top-0 z-30 border-b-2 border-border bg-surface pt-[env(safe-area-inset-top)] pl-[env(safe-area-inset-left)] pr-[env(safe-area-inset-right)]"
      >
        <div className="mx-auto flex h-16 max-w-[1200px] items-center justify-between gap-2 px-3 sm:gap-3 sm:px-6 lg:px-8">
          <div className="flex min-w-0 items-center gap-4">
            <span className="truncate text-sm font-semibold text-foreground">
              POS Kasir
            </span>

            {status === "memuat" || isStockFeatureLoading ? (
              <div
                aria-busy="true"
                className="hidden items-center gap-1.5 md:flex"
              >
                <Skeleton className="h-7 w-14 motion-reduce:animate-none" />
                <Skeleton className="h-7 w-16 motion-reduce:animate-none" />
                <Skeleton className="h-7 w-20 motion-reduce:animate-none" />
              </div>
            ) : (
              <nav
                aria-label="Navigasi utama"
                className="hidden items-center gap-1 md:flex"
              >
                {navItems.map((item) => {
                  const active = location.pathname === item.path;
                  const disabled = shell.isOffline && item.path !== "/";
                  return (
                    <Button
                      key={item.id}
                      type="button"
                      variant={active ? "secondary" : "ghost"}
                      size="sm"
                      disabled={disabled}
                      title={disabled ? "Butuh internet" : undefined}
                      onClick={() => navigate(item.path)}
                      className={active ? "border-primary/40 bg-accent text-accent-foreground" : undefined}
                    >
                      {item.label}
                    </Button>
                  );
                })}
              </nav>
            )}
          </div>

          <div className="flex shrink-0 items-center gap-2">
            <OfflineStatusBadge
              connection={shell.connection}
              isSyncing={shell.isSyncing}
              pendingCount={shell.pendingCount}
              conflictCount={shell.conflictCount}
              canInstall={shell.canInstallPwa}
              onInstall={() => {
                void shell.promptInstallPwa();
              }}
              onOpenQueue={() => shell.setQueueSheetOpen(true)}
            />
            <DisplayControls />
            <ThemeToggle />
            <UserMenu
              employee={employee}
              navItems={navItems}
              activePath={location.pathname}
              isOffline={shell.isOffline}
              onNavigate={(path) => navigate(path)}
              onOpenReceiptSettings={
                employee.role === "owner"
                  ? () => shell.setReceiptSettingsOpen(true)
                  : undefined
              }
              onOpenPasswordSettings={() => setPasswordDialogOpen(true)}
              onSignOut={shell.requestSignOut}
            />
          </div>
        </div>
      </header>

      <main className="pb-24 sm:pb-6">
        {alreadyRegisteredNotice && (
          <div className="mx-auto max-w-[1200px] px-3 pt-3 sm:px-6 lg:px-8">
            <div
              role="status"
              aria-live="polite"
              className="flex items-center justify-between gap-3 rounded-[var(--radius-md)] border border-primary/30 bg-accent px-4 py-2.5 text-sm text-foreground"
            >
              <span>{alreadyRegisteredNotice}</span>
              <button
                type="button"
                onClick={dismissAlreadyRegisteredNotice}
                className="shrink-0 text-xs font-medium text-primary underline-offset-4 hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                Tutup
              </button>
            </div>
          </div>
        )}
        {shell.isOffline && offlineExpired ? (
          <div className="p-4 md:p-6">
            <div className="mx-auto max-w-md rounded-xl border bg-background p-6 text-center shadow-sm">
              <WifiOff className="mx-auto mb-3 size-10 text-amber-600" />
              <h1 className="text-base font-semibold text-foreground">
                Sesi Offline Berakhir
              </h1>
              <p className="mt-1 text-sm text-muted-foreground">
                Sambungkan internet untuk melanjutkan dan memvalidasi ulang sesi
                Anda.
              </p>
            </div>
          </div>
        ) : (
          <Outlet />
        )}
      </main>

      <OfflineQueueSheet
        open={shell.queueSheetOpen}
        connection={shell.connection}
        isSyncing={shell.isSyncing}
        queue={shell.queue}
        otherStoresHeldCount={shell.otherStoresHeldCount}
        otherStoresHasStale={shell.otherStoresHasStale}
        onOpenChange={shell.setQueueSheetOpen}
        onSyncNow={() => {
          void shell.syncNow(true);
        }}
        onClearSynced={() => {
          void shell.clearSyncedHistory();
        }}
      />

      <AccountPasswordDialog
        open={passwordDialogOpen}
        hasPassword={Boolean(employee.hasPassword)}
        onOpenChange={setPasswordDialogOpen}
        onSuccess={markPasswordConfigured}
      />

      {employee.role === "owner" && (
        <StoreReceiptSettingsDialog
          open={shell.receiptSettingsOpen}
          onOpenChange={(open) => {
            shell.setReceiptSettingsOpen(open);
            if (!open) {
              void shell.refreshStoreSettings();
            }
          }}
          onStockFeatureChanged={setStockFeatureEnabled}
        />
      )}

      <AlertDialog
        open={shell.logoutWarnOpen}
        onOpenChange={shell.setLogoutWarnOpen}
      >
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Masih ada antrian offline</AlertDialogTitle>
            <AlertDialogDescription>
              Ada {shell.pendingCount + shell.conflictCount} transaksi offline
              yang belum tersinkron ke server. Antrean tetap disimpan di
              perangkat untuk toko ini dan tidak dihapus. Untuk perangkat
              bersama, selesaikan sinkronisasi sebelum berganti akun toko.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Batal</AlertDialogCancel>
            <AlertDialogAction
              variant="destructive"
              onClick={shell.confirmSignOut}
            >
              Tetap Keluar
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
