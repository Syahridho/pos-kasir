import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from "react";

import { getStoreReceiptSettings } from "@/api";
import { useAuth } from "@/hooks/useAuth";
import { useConnectionStatus, type ConnectionState } from "@/hooks/useConnectionStatus";
import { useOfflineQueue } from "@/hooks/useOfflineQueue";
import { usePwaInstall } from "@/hooks/usePwaInstall";
import { useStockFeature } from "@/hooks/useStockFeature";
import {
  loadStoreSettingsCache,
  saveStoreSettingsCache,
  type OfflineQueueItem,
} from "@/lib/offlineDb";
import type { StoreReceiptSettingsData } from "@/lib/receiptEscPos";

const defaultStoreSettings: StoreReceiptSettingsData = {
  storeName: "Toko POS",
  address: "",
  phone: "",
  footerText: "Terima kasih atas kunjungan Anda",
};

type AppShellContextValue = {
  connection: ConnectionState;
  isOffline: boolean;
  canInstallPwa: boolean;
  promptInstallPwa: () => Promise<void>;
  storeSettings: StoreReceiptSettingsData;
  refreshStoreSettings: () => Promise<void>;
  queue: OfflineQueueItem[];
  pendingCount: number;
  conflictCount: number;
  otherStoresHeldCount: number;
  otherStoresHasStale: boolean;
  isSyncing: boolean;
  enqueueSale: ReturnType<typeof useOfflineQueue>["enqueueSale"];
  syncNow: (forceRetryFailed?: boolean) => Promise<void>;
  clearSyncedHistory: () => Promise<void>;
  queueSheetOpen: boolean;
  setQueueSheetOpen: (open: boolean) => void;
  receiptSettingsOpen: boolean;
  setReceiptSettingsOpen: (open: boolean) => void;
  logoutWarnOpen: boolean;
  setLogoutWarnOpen: (open: boolean) => void;
  requestSignOut: () => void;
  confirmSignOut: () => void;
};

const AppShellContext = createContext<AppShellContextValue | null>(null);

export function AppShellProvider({ children }: { children: ReactNode }) {
  const { employee, signOut } = useAuth();
  const { stockFeatureEnabled } = useStockFeature();
  const connection = useConnectionStatus();
  const isOffline = connection === "offline";
  const pwa = usePwaInstall();

  const [storeSettings, setStoreSettings] =
    useState<StoreReceiptSettingsData>(defaultStoreSettings);
  const [queueSheetOpen, setQueueSheetOpen] = useState(false);
  const [receiptSettingsOpen, setReceiptSettingsOpen] = useState(false);
  const [logoutWarnOpen, setLogoutWarnOpen] = useState(false);

  const storeId = employee?.storeId ?? null;
  const offlineQueue = useOfflineQueue({
    storeId,
    userId: employee?.id ?? null,
    connection,
  });

  const refreshStoreSettings = useCallback(async () => {
    if (!storeId) return;
    try {
      const s = await getStoreReceiptSettings();
      setStoreSettings(s);
      void saveStoreSettingsCache(storeId, s, stockFeatureEnabled).catch(
        () => {},
      );
    } catch {
      // Abaikan jika gagal; pakai nilai cache/default.
    }
  }, [storeId, stockFeatureEnabled]);

  useEffect(() => {
    if (!employee || !storeId) return;
    loadStoreSettingsCache(storeId)
      .then((cached) => {
        if (cached) setStoreSettings(cached.settings);
      })
      .catch(() => {});
    void refreshStoreSettings();
    // Hanya fetch sekali saat sesi karyawan tersedia; perubahan berikutnya lewat refreshStoreSettings().
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [employee?.id, storeId]);

  const requestSignOut = useCallback(() => {
    if (offlineQueue.pendingCount + offlineQueue.conflictCount > 0) {
      setLogoutWarnOpen(true);
      return;
    }
    void signOut();
  }, [offlineQueue.pendingCount, offlineQueue.conflictCount, signOut]);

  const confirmSignOut = useCallback(() => {
    setLogoutWarnOpen(false);
    void signOut();
  }, [signOut]);

  return (
    <AppShellContext.Provider
      value={{
        connection,
        isOffline,
        canInstallPwa: pwa.canInstall,
        promptInstallPwa: pwa.promptInstall,
        storeSettings,
        refreshStoreSettings,
        queue: offlineQueue.queue,
        pendingCount: offlineQueue.pendingCount,
        conflictCount: offlineQueue.conflictCount,
        otherStoresHeldCount: offlineQueue.otherStoresHeldCount,
        otherStoresHasStale: offlineQueue.otherStoresHasStale,
        isSyncing: offlineQueue.isSyncing,
        enqueueSale: offlineQueue.enqueueSale,
        syncNow: offlineQueue.syncNow,
        clearSyncedHistory: offlineQueue.clearSyncedHistory,
        queueSheetOpen,
        setQueueSheetOpen,
        receiptSettingsOpen,
        setReceiptSettingsOpen,
        logoutWarnOpen,
        setLogoutWarnOpen,
        requestSignOut,
        confirmSignOut,
      }}
    >
      {children}
    </AppShellContext.Provider>
  );
}

export function useAppShell(): AppShellContextValue {
  const ctx = useContext(AppShellContext);
  if (!ctx) throw new Error("useAppShell harus dipakai di dalam AppShellProvider.");
  return ctx;
}
