import type { InputHTMLAttributes } from "react";
import { Upload } from "lucide-react";

import { Label } from "@/components/ui/label";
import { cn } from "@/lib/utils";

type FileInputProps = Omit<InputHTMLAttributes<HTMLInputElement>, "type"> & {
  id: string;
  label?: string;
  helperText?: string;
  error?: string;
};

export function FileInput({
  id,
  label,
  helperText,
  error,
  className,
  ...props
}: FileInputProps) {
  return (
    <div className="space-y-1.5">
      {label ? <Label htmlFor={id}>{label}</Label> : null}
      <div
        className={cn(
          "flex min-h-11 items-center gap-2 rounded-[var(--radius-md)] border-2 border-input bg-surface px-3 py-1.5 transition-colors focus-within:border-ring focus-within:ring-3 focus-within:ring-ring/25",
          error && "border-destructive",
          className,
        )}
      >
        <Upload className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        <input
          id={id}
          type="file"
          className="w-full cursor-pointer text-xs text-foreground file:mr-3 file:cursor-pointer file:rounded-[var(--radius-sm)] file:border-0 file:bg-surface-muted file:px-2.5 file:py-1 file:text-xs file:font-semibold file:text-foreground hover:file:bg-muted"
          {...props}
        />
      </div>
      {error ? (
        <p className="text-xs text-danger">{error}</p>
      ) : helperText ? (
        <p className="text-xs text-muted-foreground">{helperText}</p>
      ) : null}
    </div>
  );
}
