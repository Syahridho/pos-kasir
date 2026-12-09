import { useEffect, useRef, useState } from "react";

import { API_URL } from "@/api";

export type ConnectionState = "online" | "offline";

const PING_TIMEOUT_MS = 3000;
const ONLINE_PING_INTERVAL_MS = 30000;
const OFFLINE_PING_INTERVAL_MS = 10000;

export function useConnectionStatus(): ConnectionState {
  const [status, setStatus] = useState<ConnectionState>(() =>
    typeof navigator !== "undefined" && !navigator.onLine ? "offline" : "online",
  );
  const statusRef = useRef<ConnectionState>(status);
  statusRef.current = status;

  useEffect(() => {
    let active = true;
    let timer: ReturnType<typeof setTimeout> | null = null;

    const setSafeStatus = (next: ConnectionState) => {
      if (!active || statusRef.current === next) return;
      statusRef.current = next;
      setStatus(next);
    };

    const pingHealth = async () => {
      if (typeof navigator !== "undefined" && !navigator.onLine) {
        setSafeStatus("offline");
        return;
      }
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), PING_TIMEOUT_MS);
      try {
        const res = await fetch(`${API_URL}/healthz`, {
          method: "GET",
          cache: "no-store",
          signal: controller.signal,
        });
        setSafeStatus(res.ok ? "online" : "offline");
      } catch {
        setSafeStatus("offline");
      } finally {
        clearTimeout(timeout);
      }
    };

    const scheduleNext = () => {
      if (!active) return;
      const delay =
        statusRef.current === "online"
          ? ONLINE_PING_INTERVAL_MS
          : OFFLINE_PING_INTERVAL_MS;
      timer = setTimeout(() => {
        void pingHealth().finally(scheduleNext);
      }, delay);
    };

    const onOnline = () => {
      void pingHealth();
    };
    const onOffline = () => {
      setSafeStatus("offline");
    };

    window.addEventListener("online", onOnline);
    window.addEventListener("offline", onOffline);
    void pingHealth().finally(scheduleNext);

    return () => {
      active = false;
      if (timer) clearTimeout(timer);
      window.removeEventListener("online", onOnline);
      window.removeEventListener("offline", onOffline);
    };
  }, []);

  return status;
}
