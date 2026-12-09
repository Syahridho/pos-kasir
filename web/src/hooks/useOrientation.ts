import { useCallback, useEffect, useState } from "react";
import { toast } from "sonner";

import { getFullscreenElement } from "@/hooks/useFullscreen";

export type ScreenOrientationKind = "landscape" | "portrait";

type OrientationLockType = "landscape" | "portrait";

type ScreenOrientationLike = {
  type?: string;
  lock?: (orientation: OrientationLockType) => Promise<void>;
  unlock?: () => void;
  addEventListener?: (type: string, listener: EventListener) => void;
  removeEventListener?: (type: string, listener: EventListener) => void;
};

type ScreenWithOrientation = Screen & {
  orientation?: ScreenOrientationLike;
};

function getScreenOrientation(): ScreenOrientationLike | undefined {
  if (typeof screen === "undefined") return undefined;
  return (screen as ScreenWithOrientation).orientation;
}

function readCurrentOrientation(): ScreenOrientationKind {
  const so = getScreenOrientation();
  if (so?.type) {
    return so.type.startsWith("portrait") ? "portrait" : "landscape";
  }
  if (typeof window !== "undefined" && typeof window.matchMedia === "function") {
    return window.matchMedia("(orientation: landscape)").matches
      ? "landscape"
      : "portrait";
  }
  return "landscape";
}

function checkOrientationLockSupported(): boolean {
  const so = getScreenOrientation();
  return Boolean(so && typeof so.lock === "function");
}

type UseOrientationOptions = {
  enterFullscreen: () => Promise<boolean>;
};

export function useOrientation({ enterFullscreen }: UseOrientationOptions) {
  const [orientation, setOrientation] = useState<ScreenOrientationKind>(() =>
    readCurrentOrientation(),
  );
  const [isLocked, setIsLocked] = useState(false);
  const isSupported = checkOrientationLockSupported();

  // Sinkronkan orientasi fisik tablet lewat screen.orientation & fallback matchMedia/resize.
  useEffect(() => {
    const sync = () => {
      setOrientation(readCurrentOrientation());
    };

    const so = getScreenOrientation();
    so?.addEventListener?.("change", sync);
    window.addEventListener("resize", sync);

    const mql =
      typeof window.matchMedia === "function"
        ? window.matchMedia("(orientation: landscape)")
        : null;
    mql?.addEventListener?.("change", sync);

    return () => {
      so?.removeEventListener?.("change", sync);
      window.removeEventListener("resize", sync);
      mql?.removeEventListener?.("change", sync);
    };
  }, []);

  // Lepaskan kunci orientasi otomatis ketika keluar dari mode fullscreen.
  useEffect(() => {
    const handleFullscreenChange = () => {
      if (!getFullscreenElement()) {
        try {
          getScreenOrientation()?.unlock?.();
        } catch {
          // Abaikan bila perangkat tidak mendukung unlock.
        }
        setIsLocked(false);
      }
    };

    document.addEventListener("fullscreenchange", handleFullscreenChange);
    document.addEventListener("webkitfullscreenchange", handleFullscreenChange);
    return () => {
      document.removeEventListener("fullscreenchange", handleFullscreenChange);
      document.removeEventListener(
        "webkitfullscreenchange",
        handleFullscreenChange,
      );
    };
  }, []);

  const toggle = useCallback(async () => {
    const so = getScreenOrientation();
    if (!so?.lock) {
      toast.error(
        "Perangkat ini tidak mendukung kunci orientasi. Putar tablet secara manual.",
      );
      return;
    }

    const nextOrientation: OrientationLockType =
      orientation === "landscape" ? "portrait" : "landscape";

    if (!getFullscreenElement()) {
      const entered = await enterFullscreen();
      if (!entered) return;
    }

    try {
      await so.lock(nextOrientation);
      setIsLocked(true);
      setOrientation(nextOrientation);
    } catch {
      setIsLocked(false);
      toast.error(
        "Perangkat ini tidak mendukung kunci orientasi. Putar tablet secara manual.",
      );
    }
  }, [enterFullscreen, orientation]);

  return {
    orientation,
    isLocked,
    isSupported,
    toggle,
  };
}
