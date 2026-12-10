import { Monitor, Moon, Sun } from "lucide-react";

import { Button } from "@/components/ui/button";
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from "@/components/ui/tooltip";
import { useTheme } from "@/hooks/useTheme";

const themeLabels = {
  light: "Tema: Terang (klik untuk Gelap)",
  dark: "Tema: Gelap (klik untuk Sistem)",
  system: "Tema: Ikuti Sistem (klik untuk Terang)",
} as const;

export function ThemeToggle({ className }: { className?: string }) {
  const { theme, resolvedTheme, cycleTheme } = useTheme();
  const label = themeLabels[theme];

  return (
    <TooltipProvider>
      <Tooltip>
        <TooltipTrigger
          render={
            <Button
              type="button"
              variant="outline"
              size="icon"
              aria-label={label}
              onClick={cycleTheme}
              className={className}
            >
              {theme === "system" ? (
                <Monitor className="size-4" aria-hidden="true" />
              ) : resolvedTheme === "dark" ? (
                <Moon className="size-4" aria-hidden="true" />
              ) : (
                <Sun className="size-4" aria-hidden="true" />
              )}
            </Button>
          }
        />
        <TooltipContent>{label}</TooltipContent>
      </Tooltip>
    </TooltipProvider>
  );
}
