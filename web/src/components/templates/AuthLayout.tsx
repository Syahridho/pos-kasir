import type { ReactNode } from "react";

export function AuthLayout({ children }: { children: ReactNode }) {
  return (
    <div className="flex min-h-screen items-center justify-center bg-muted/40 p-4">
      <div className="w-full max-w-sm space-y-6 rounded-xl border bg-card p-6 shadow-sm">
        <div className="space-y-1 text-center">
          <p className="text-xl font-semibold text-foreground">Kasir</p>
          <p className="text-sm text-muted-foreground">
            Masuk untuk mulai berjualan.
          </p>
        </div>
        {children}
      </div>
    </div>
  );
}
