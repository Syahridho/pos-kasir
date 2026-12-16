import { useState } from "react";
import { KeyRound, LogOut, Settings } from "lucide-react";

import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import type { NavItem } from "@/config/navigation";
import type { Employee } from "@/lib/auth";
import { cn } from "@/lib/utils";

const roleLabel = { owner: "Owner", cashier: "Karyawan" } as const;

function initials(name: string, email: string): string {
  const source = name.trim() || email.trim();
  const parts = source.split(/\s+/).slice(0, 2);
  return parts.map((part) => part[0]?.toUpperCase() ?? "").join("") || "?";
}

type UserMenuProps = {
  employee: Employee;
  navItems: readonly NavItem[];
  activePath: string;
  isOffline?: boolean;
  onNavigate: (path: string) => void;
  onOpenReceiptSettings?: () => void;
  onOpenPasswordSettings?: () => void;
  onSignOut: () => void;
};

export function UserMenu({
  employee,
  navItems,
  activePath,
  isOffline = false,
  onNavigate,
  onOpenReceiptSettings,
  onOpenPasswordSettings,
  onSignOut,
}: UserMenuProps) {
  const [imgError, setImgError] = useState(false);
  const showAvatar = Boolean(employee.avatarUrl) && !imgError;

  return (
    <DropdownMenu>
      <DropdownMenuTrigger
        render={
          <Button variant="ghost" className="h-9 gap-2 px-1.5 sm:px-2">
            {showAvatar ? (
              <img
                src={employee.avatarUrl}
                alt={employee.name || employee.email}
                referrerPolicy="no-referrer"
                onError={() => setImgError(true)}
                className="size-7 shrink-0 rounded-full object-cover"
              />
            ) : (
              <span className="flex size-7 shrink-0 items-center justify-center rounded-full bg-muted text-xs font-medium text-foreground">
                {initials(employee.name, employee.email)}
              </span>
            )}
            <span className="hidden sm:flex sm:items-center sm:gap-2">
              <span className="max-w-36 truncate text-sm">
                {employee.name || employee.email}
              </span>
              <Badge variant={employee.role === "owner" ? "default" : "secondary"}>
                {roleLabel[employee.role]}
              </Badge>
            </span>
          </Button>
        }
      />
      <DropdownMenuContent align="end" className="w-60">
        <DropdownMenuGroup>
          <DropdownMenuLabel>
            <span className="block truncate text-sm font-medium text-foreground">
              {employee.name || employee.email}
            </span>
            <span className="block truncate text-xs text-muted-foreground">
              {employee.email} · {roleLabel[employee.role]}
            </span>
          </DropdownMenuLabel>
        </DropdownMenuGroup>

        {/* Pada layar kecil, semua item navbar tersedia di dropdown agar konsisten lintas halaman. */}
        <div className="md:hidden">
          <DropdownMenuSeparator />
          <DropdownMenuGroup>
            <DropdownMenuLabel>Navigasi</DropdownMenuLabel>
            {navItems.map((item) => {
              const Icon = item.icon;
              const disabled = isOffline && item.path !== "/";
              const active = activePath === item.path;
              return (
                <DropdownMenuItem
                  key={item.id}
                  disabled={disabled}
                  className={cn(active && "bg-accent font-medium")}
                  onClick={() => onNavigate(item.path)}
                >
                  <Icon />
                  {item.label}
                </DropdownMenuItem>
              );
            })}
          </DropdownMenuGroup>
        </div>

        {employee.role === "owner" && onOpenReceiptSettings ? (
          <>
            <DropdownMenuSeparator />
            <DropdownMenuItem
              disabled={isOffline}
              onClick={onOpenReceiptSettings}
            >
              <Settings />
              Pengaturan Toko
            </DropdownMenuItem>
          </>
        ) : null}

        {onOpenPasswordSettings ? (
          <>
            {!(employee.role === "owner" && onOpenReceiptSettings) && (
              <DropdownMenuSeparator />
            )}
            <DropdownMenuItem
              disabled={isOffline}
              onClick={onOpenPasswordSettings}
            >
              <KeyRound />
              {employee.hasPassword ? "Ubah password" : "Buat password"}
            </DropdownMenuItem>
          </>
        ) : null}

        <DropdownMenuSeparator />
        <DropdownMenuItem variant="destructive" onClick={onSignOut}>
          <LogOut />
          Keluar
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
