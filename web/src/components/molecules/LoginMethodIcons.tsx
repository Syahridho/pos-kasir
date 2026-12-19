import { Mail } from "lucide-react";

import { GoogleLogo } from "@/components/atoms/GoogleLogo";
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from "@/components/ui/tooltip";
import type { EmployeeStatus, LoginMethod } from "@/lib/auth";
import { cn } from "@/lib/utils";

type LoginMethodIconsProps = {
  status: EmployeeStatus;
  loginMethods?: LoginMethod[];
  inviteMethod?: LoginMethod;
};

const methodLabels: Record<LoginMethod, string> = {
  email: "Email",
  google: "Google",
};

/**
 * Menampilkan ikon metode login yang terhubung pada akun karyawan.
 * Untuk status pending, menampilkan ikon metode pilihan saat undangan dalam gaya redup + tooltip "Belum login".
 */
export function LoginMethodIcons({
  status,
  loginMethods = [],
  inviteMethod = "google",
}: LoginMethodIconsProps) {
  const isPending = status === "pending";
  const items: LoginMethod[] = isPending ? [inviteMethod] : loginMethods;

  if (items.length === 0) {
    return <span className="text-xs text-muted-foreground">-</span>;
  }

  return (
    <TooltipProvider>
      <div className="inline-flex items-center gap-1.5">
        {items.map((method) => {
          const tooltipText = isPending
            ? `Belum login (${methodLabels[method]})`
            : methodLabels[method];
          const ariaLabel = isPending
            ? `${methodLabels[method]} — Belum login`
            : `Login ${methodLabels[method]}`;

          return (
            <Tooltip key={method}>
              <TooltipTrigger
                type="button"
                aria-label={ariaLabel}
                className={cn(
                  "inline-flex size-7 items-center justify-center rounded-full border border-border bg-surface text-foreground transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring",
                  isPending &&
                    "border-dashed border-border/80 bg-surface-muted/70 text-muted-foreground opacity-55 grayscale",
                )}
              >
                {method === "email" ? (
                  <Mail className="size-4 shrink-0" aria-hidden="true" />
                ) : (
                  <GoogleLogo className="size-4" />
                )}
              </TooltipTrigger>
              <TooltipContent>{tooltipText}</TooltipContent>
            </Tooltip>
          );
        })}
      </div>
    </TooltipProvider>
  );
}
