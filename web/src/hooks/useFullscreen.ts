import { useCallback, useEffect, useState } from "react";
import { toast } from "sonner";

type FullscreenDocument = Document & {
  webkitFullscreenElement?: Element | null;
  webkitExitFullscreen?: () => Promise<void> | void;
};

type FullscreenElement = HTMLElement & {
  webkitRequestFullscreen?: (options?: FullscreenOptions) => Promise<void> | void;
};

export function getFullscreenElement(): Element | null {
  if (typeof document === "undefined") return null;
  const doc = document as FullscreenDocument;
  return doc.fullscreenElement ?? doc.webkitFullscreenElement ?? null;
}

function checkFullscreenSupported(): boolean {
  if (typeof document === "undefined") return false;
  const el = document.documentElement as FullscreenElement;
  const doc = document as FullscreenDocument;
  const canEnter =
    typeof el.requestFullscreen === "function" ||
    typeof el.webkitRequestFullscreen === "function";
  const canExit =
    typeof doc.exitFullscreen === "function" ||
    typeof doc.webkitExitFullscreen === "function";
  return canEnter && canExit;
}

export function useFullscreen() {
  const [isFullscreen, setIsFullscreen] = useState<boolean>(() =>
    Boolean(getFullscreenElement()),
  );
  const isSupported = checkFullscreenSupported();

  useEffect(() => {
    const sync = () => {
      setIsFullscreen(Boolean(getFullscreenElement()));
    };

    document.addEventListener("fullscreenchange", sync);
    document.addEventListener("webkitfullscreenchange", sync);
    return () => {
      document.removeEventListener("fullscreenchange", sync);
      document.removeEventListener("webkitfullscreenchange", sync);
    };
  }, []);

  const enter = useCallback(async (): Promise<boolean> => {
    if (!isSupported) return false;
    if (getFullscreenElement()) return true;

    const el = document.documentElement as FullscreenElement;
    try {
      if (typeof el.requestFullscreen === "function") {
        await el.requestFullscreen({ navigationUI: "hide" });
      } else if (typeof el.webkitRequestFullscreen === "function") {
        await el.webkitRequestFullscreen();
      }
      setIsFullscreen(Boolean(getFullscreenElement()));
      return true;
    } catch {
      toast.error("Gagal masuk ke mode layar penuh.");
      return false;
    }
  }, [isSupported]);

  const exit = useCallback(async (): Promise<boolean> => {
    if (!getFullscreenElement()) return true;

    const doc = document as FullscreenDocument;
    try {
      if (typeof doc.exitFullscreen === "function") {
        await doc.exitFullscreen();
      } else if (typeof doc.webkitExitFullscreen === "function") {
        await doc.webkitExitFullscreen();
      }
      setIsFullscreen(Boolean(getFullscreenElement()));
      return true;
    } catch {
      toast.error("Gagal keluar dari mode layar penuh.");
      return false;
    }
  }, []);

  const toggle = useCallback(async () => {
    if (getFullscreenElement()) {
      await exit();
    } else {
      await enter();
    }
  }, [enter, exit]);

  return {
    isFullscreen,
    isSupported,
    enter,
    exit,
    toggle,
  };
}
