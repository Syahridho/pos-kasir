import type { ReactNode } from "react";
import { Link } from "react-router-dom";

import { buttonVariants } from "@/components/ui/button";
import { ThemeToggle } from "@/components/ui/theme-toggle";
import { cn } from "@/lib/utils";

type PublicLayoutProps = {
  registrationOpen: boolean;
  isCheckingRegistration?: boolean;
  children: ReactNode;
};

export function PublicLayout({
  registrationOpen,
  isCheckingRegistration = false,
  children,
}: PublicLayoutProps) {
  return (
    <div className="flex min-h-dvh flex-col overflow-x-clip bg-surface-muted text-foreground">
      <header className="border-b border-border bg-surface pt-[env(safe-area-inset-top)]">
        <div className="mx-auto flex min-h-16 max-w-5xl items-center justify-between gap-3 px-4 py-2 sm:px-6">
          <Link
            to="/"
            className="inline-flex min-h-11 items-center gap-2 rounded-[var(--radius-sm)] text-base font-semibold tracking-tight text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
          >
            <span
              aria-hidden="true"
              className="size-2.5 shrink-0 rounded-full bg-primary"
            />
            <span>POS Kasir</span>
          </Link>

          <nav
            aria-label="Navigasi publik"
            className="flex items-center gap-2 sm:gap-3"
          >
            <Link
              to="/masuk"
              className="inline-flex min-h-11 items-center rounded-[var(--radius-md)] px-3 text-sm font-medium text-foreground hover:bg-surface-muted focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Masuk
            </Link>

            {!isCheckingRegistration && registrationOpen && (
              <Link
                to="/daftar"
                className={cn(
                  buttonVariants({ size: "sm" }),
                  "min-h-11 px-4",
                )}
              >
                Daftar toko
              </Link>
            )}

            <ThemeToggle className="size-11" />
          </nav>
        </div>
      </header>

      <main className="flex-1">{children}</main>

      <footer className="border-t border-border bg-surface">
        <div className="mx-auto flex max-w-5xl flex-col gap-3 px-4 py-6 text-sm text-muted-foreground sm:flex-row sm:items-center sm:justify-between sm:px-6">
          <div className="flex flex-wrap items-center gap-x-5 gap-y-2">
            <Link
              to="/kebijakan-privasi"
              className="inline-flex min-h-11 items-center underline-offset-4 hover:text-foreground hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Kebijakan Privasi
            </Link>
            <Link
              to="/ketentuan-layanan"
              className="inline-flex min-h-11 items-center underline-offset-4 hover:text-foreground hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
            >
              Ketentuan Layanan
            </Link>
          </div>
          <p className="text-xs text-muted-foreground">
            Kontak dukungan: [email-dukungan@domain-anda.com]
          </p>
        </div>
      </footer>
    </div>
  );
}
