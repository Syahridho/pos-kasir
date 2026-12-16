import type { ReactNode } from "react";
import { Wifi, WifiOff } from "lucide-react";

import { Card } from "@/components/ui/card";
import { ThemeToggle } from "@/components/ui/theme-toggle";
import type { ConnectionState } from "@/hooks/useConnectionStatus";
import { cn } from "@/lib/utils";

type AuthLayoutProps = {
  connection?: ConnectionState;
  title?: string;
  subtitle?: string;
  children: ReactNode;
};

export function AuthLayout({
  connection,
  title = "Kasir",
  subtitle = "Masuk untuk mulai berjualan.",
  children,
}: AuthLayoutProps) {
  return (
    <div className="flex min-h-dvh flex-col bg-surface-muted text-foreground">
      <header className="flex items-center justify-end gap-2 px-4 pt-[calc(1rem+env(safe-area-inset-top))] sm:px-6">
        {connection && (
          <span
            role="status"
            className={cn(
              "inline-flex h-8 items-center gap-1.5 rounded-full border px-3 text-xs font-medium",
              connection === "offline"
                ? "border-warning/30 bg-warning-soft text-warning-soft-foreground"
                : "border-success/25 bg-success-soft text-success-soft-foreground",
            )}
          >
            {connection === "offline" ? (
              <>
                <WifiOff className="size-3.5 shrink-0" aria-hidden="true" />
                <span>Offline</span>
              </>
            ) : (
              <>
                <Wifi className="size-3.5 shrink-0" aria-hidden="true" />
                <span>Online</span>
              </>
            )}
          </span>
        )}
        <ThemeToggle className="size-9" />
      </header>

      <main className="flex flex-1 items-center justify-center p-4 pb-10 sm:p-6">
        <Card className="w-full max-w-[400px] gap-6 p-6 sm:p-7">
          <div className="space-y-1.5">
            <div className="flex items-center gap-2">
              <span
                aria-hidden="true"
                className="size-2.5 shrink-0 rounded-full bg-primary"
              />
              <h1 className="text-2xl font-semibold tracking-tight text-foreground">
                {title}
              </h1>
            </div>
            <p className="text-sm text-muted-foreground">{subtitle}</p>
          </div>
          {children}
        </Card>
      </main>
    </div>
  );
}
