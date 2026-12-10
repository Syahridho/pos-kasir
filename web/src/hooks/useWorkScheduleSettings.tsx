/* eslint-disable react-refresh/only-export-components */
import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from "react";

import { workScheduleClient } from "@/api";
import { useAuth } from "@/hooks/useAuth";

export type WorkScheduleSettingsState = {
  scheduleEnabled: boolean;
  holidayEnabled: boolean;
  swapEnabled: boolean;
  leaveEnabled: boolean;
};

const defaultSettings: WorkScheduleSettingsState = {
  scheduleEnabled: false,
  holidayEnabled: false,
  swapEnabled: false,
  leaveEnabled: false,
};

type WorkScheduleSettingsContextValue = {
  settings: WorkScheduleSettingsState;
  pendingLeaveCount: number;
  pendingSwapCount: number;
  isLoading: boolean;
  refresh: () => Promise<void>;
  updateSettings: (next: WorkScheduleSettingsState) => Promise<void>;
};

const WorkScheduleSettingsContext =
  createContext<WorkScheduleSettingsContextValue | null>(null);

export function WorkScheduleSettingsProvider({
  children,
}: {
  children: ReactNode;
}) {
  const { status } = useAuth();
  const [settings, setSettings] =
    useState<WorkScheduleSettingsState>(defaultSettings);
  const [pendingLeaveCount, setPendingLeaveCount] = useState(0);
  const [pendingSwapCount, setPendingSwapCount] = useState(0);
  const [isLoading, setIsLoading] = useState(true);

  const refresh = useCallback(async () => {
    if (status !== "siap") {
      setSettings(defaultSettings);
      setPendingLeaveCount(0);
      setPendingSwapCount(0);
      setIsLoading(false);
      return;
    }
    try {
      const res = await workScheduleClient.getWorkScheduleSettings({});
      if (res.settings) {
        setSettings({
          scheduleEnabled: res.settings.scheduleEnabled,
          holidayEnabled: res.settings.holidayEnabled,
          swapEnabled: res.settings.swapEnabled,
          leaveEnabled: res.settings.leaveEnabled,
        });
      }
      setPendingLeaveCount(res.pendingLeaveCount);
      setPendingSwapCount(res.pendingSwapCount);
    } catch {
      // Biarkan fallback default (mati) jika gagal / offline.
    } finally {
      setIsLoading(false);
    }
  }, [status]);

  useEffect(() => {
    if (status !== "siap") return;
    let cancelled = false;
    workScheduleClient
      .getWorkScheduleSettings({})
      .then((res) => {
        if (cancelled) return;
        if (res.settings) {
          setSettings({
            scheduleEnabled: res.settings.scheduleEnabled,
            holidayEnabled: res.settings.holidayEnabled,
            swapEnabled: res.settings.swapEnabled,
            leaveEnabled: res.settings.leaveEnabled,
          });
        }
        setPendingLeaveCount(res.pendingLeaveCount);
        setPendingSwapCount(res.pendingSwapCount);
      })
      .catch(() => {})
      .finally(() => {
        if (!cancelled) setIsLoading(false);
      });
    return () => {
      cancelled = true;
    };
  }, [status]);

  const updateSettings = useCallback(
    async (next: WorkScheduleSettingsState) => {
      const res = await workScheduleClient.updateWorkScheduleSettings({
        settings: {
          scheduleEnabled: next.scheduleEnabled,
          holidayEnabled: next.holidayEnabled,
          swapEnabled: next.swapEnabled,
          leaveEnabled: next.leaveEnabled,
        },
      });
      if (res.settings) {
        setSettings({
          scheduleEnabled: res.settings.scheduleEnabled,
          holidayEnabled: res.settings.holidayEnabled,
          swapEnabled: res.settings.swapEnabled,
          leaveEnabled: res.settings.leaveEnabled,
        });
      }
      await refresh();
    },
    [refresh],
  );

  return (
    <WorkScheduleSettingsContext.Provider
      value={{
        settings,
        pendingLeaveCount,
        pendingSwapCount,
        isLoading,
        refresh,
        updateSettings,
      }}
    >
      {children}
    </WorkScheduleSettingsContext.Provider>
  );
}

export function useWorkScheduleSettings() {
  const ctx = useContext(WorkScheduleSettingsContext);
  if (!ctx) {
    return {
      settings: defaultSettings,
      pendingLeaveCount: 0,
      pendingSwapCount: 0,
      isLoading: false,
      refresh: async () => {},
      updateSettings: async () => {},
    };
  }
  return ctx;
}
