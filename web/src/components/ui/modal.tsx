import type { ReactNode } from "react";

import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";
import { cn } from "@/lib/utils";

type ModalProps = {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  title: string;
  description?: string;
  steps?: { current: number; total: number };
  footer?: ReactNode;
  children: ReactNode;
  className?: string;
};

export function Modal({
  open,
  onOpenChange,
  title,
  description,
  steps,
  footer,
  children,
  className,
}: ModalProps) {
  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className={cn("sm:max-w-lg", className)}>
        {steps && steps.total > 1 ? (
          <div
            aria-label={`Langkah ${steps.current} dari ${steps.total}`}
            className="flex gap-1.5 pr-10"
          >
            {Array.from({ length: steps.total }).map((_, idx) => {
              const active = idx < steps.current;
              return (
                <div
                  key={idx}
                  className={cn(
                    "h-1.5 flex-1 rounded-full transition-colors",
                    active ? "bg-primary" : "bg-surface-muted",
                  )}
                />
              );
            })}
          </div>
        ) : null}
        <DialogHeader className="pr-8">
          <DialogTitle className="text-lg font-semibold">{title}</DialogTitle>
          {description ? (
            <DialogDescription>{description}</DialogDescription>
          ) : null}
        </DialogHeader>
        <div className="space-y-4">{children}</div>
        {footer ? <DialogFooter>{footer}</DialogFooter> : null}
      </DialogContent>
    </Dialog>
  );
}
