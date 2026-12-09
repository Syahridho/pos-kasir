import { Download, Loader2, RefreshCw, Wifi, WifiOff } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import { cn } from "@/lib/utils";

type OfflineStatusBadgeProps = {
  connection: ConnectionState;
  isSyncing: boolean;
  pendingCount: number;
  conflictCount: number;
  canInstall: boolean;
  onInstall: () => void;
  onOpenQueue: () => void;
};

export function OfflineStatusBadge({
  connection,
  isSyncing,
  pendingCount,
  conflictCount,
  canInstall,
  onInstall,
  onOpenQueue,
}: OfflineStatusBadgeProps) {
  const totalBadge = pendingCount + conflictCount;

  return (
    <div className="flex items-center gap-1.5">
      {canInstall && (
        <Button
          type="button"
          variant="outline"
          size="sm"
          onClick={onInstall}
          className="h-8 gap-1.5 text-xs"
        >
          <Download className="size-3.5" />
          <span className="hidden sm:inline">Pasang aplikasi</span>
        </Button>
      )}

      <Button
        type="button"
        variant="outline"
        size="sm"
        onClick={onOpenQueue}
        title="Buka antrian sinkronisasi"
        className={cn(
          "h-8 gap-1.5 px-2.5 text-xs",
          connection === "offline" &&
            "border-amber-500/50 bg-amber-500/10 text-amber-800 dark:text-amber-300",
        )}
      >
        {isSyncing ? (
          <>
            <Loader2 className="size-3.5 animate-spin text-primary" />
            <span className="hidden sm:inline">Menyinkronkan</span>
          </>
        ) : connection === "offline" ? (
          <>
            <WifiOff className="size-3.5 text-amber-600" />
            <span className="hidden sm:inline">Offline</span>
          </>
        ) : (
          <>
            <Wifi className="size-3.5 text-emerald-600" />
            <span className="hidden sm:inline">Online</span>
          </>
        )}

        {totalBadge > 0 && (
          <Badge
            variant={conflictCount > 0 ? "destructive" : "secondary"}
            className="h-4 min-w-4 px-1 text-[10px] tabular-nums"
          >
            {totalBadge}
          </Badge>
        )}

        {totalBadge === 0 && isSyncing && (
          <RefreshCw className="size-3 text-muted-foreground" />
        )}
      </Button>
    </div>
  );
}
