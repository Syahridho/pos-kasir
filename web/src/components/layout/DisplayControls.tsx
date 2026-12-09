import { useEffect, useState } from "react";
import {
  Maximize,
  Minimize,
  RectangleHorizontal,
  RectangleVertical,
} from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from "@/components/ui/tooltip";
import { useFullscreen } from "@/hooks/useFullscreen";
import { useOrientation } from "@/hooks/useOrientation";
import { cn } from "@/lib/utils";

function readIsCoarsePointer(): boolean {
  if (typeof window === "undefined" || typeof window.matchMedia !== "function") {
    return false;
  }
  return window.matchMedia("(pointer: coarse)").matches;
}

export function DisplayControls() {
  const fullscreen = useFullscreen();
  const orientation = useOrientation({ enterFullscreen: fullscreen.enter });
  const [isCoarsePointer, setIsCoarsePointer] = useState<boolean>(() =>
    readIsCoarsePointer(),
  );

  useEffect(() => {
    if (typeof window.matchMedia !== "function") return;
    const mql = window.matchMedia("(pointer: coarse)");
    const sync = () => setIsCoarsePointer(mql.matches);
    sync();
    mql.addEventListener?.("change", sync);
    return () => mql.removeEventListener?.("change", sync);
  }, []);

  const showFullscreen = fullscreen.isSupported;
  const showOrientation = orientation.isSupported && isCoarsePointer;

  if (!showFullscreen && !showOrientation) {
    return null;
  }

  const fullscreenLabel = fullscreen.isFullscreen
    ? "Keluar layar penuh"
    : "Layar penuh";
  const orientationLabel =
    orientation.orientation === "landscape"
      ? "Ubah ke vertikal"
      : "Ubah ke horizontal";

  return (
    <TooltipProvider>
      <div className="flex items-center gap-1.5">
        {showFullscreen && (
          <Tooltip>
            <TooltipTrigger
              render={
                <Button
                  type="button"
                  variant="outline"
                  size="icon"
                  aria-label={fullscreenLabel}
                  aria-pressed={fullscreen.isFullscreen}
                  onClick={() => {
                    void fullscreen.toggle();
                  }}
                  className="size-11 min-h-11 min-w-11"
                >
                  {fullscreen.isFullscreen ? (
                    <Minimize className="size-4" aria-hidden="true" />
                  ) : (
                    <Maximize className="size-4" aria-hidden="true" />
                  )}
                </Button>
              }
            />
            <TooltipContent>{fullscreenLabel}</TooltipContent>
          </Tooltip>
        )}

        {showOrientation && (
          <Tooltip>
            <TooltipTrigger
              render={
                <Button
                  type="button"
                  variant="outline"
                  size="icon"
                  aria-label={orientationLabel}
                  aria-pressed={orientation.isLocked}
                  onClick={() => {
                    void orientation.toggle();
                  }}
                  className={cn(
                    "size-11 min-h-11 min-w-11",
                    orientation.isLocked &&
                      "border-primary bg-primary text-primary-foreground hover:bg-primary/90 hover:text-primary-foreground",
                  )}
                >
                  {orientation.orientation === "landscape" ? (
                    <RectangleHorizontal
                      className="size-4"
                      aria-hidden="true"
                    />
                  ) : (
                    <RectangleVertical
                      className="size-4"
                      aria-hidden="true"
                    />
                  )}
                </Button>
              }
            />
            <TooltipContent>{orientationLabel}</TooltipContent>
          </Tooltip>
        )}
      </div>
    </TooltipProvider>
  );
}
