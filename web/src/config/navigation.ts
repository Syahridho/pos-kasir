import {
  Activity,
  Boxes,
  FileBarChart2,
  Package,
  Percent,
  Store,
  Users,
  type LucideIcon,
} from "lucide-react";

import type { Employee } from "@/lib/auth";

export type UserRole = Employee["role"];

export type NavItem = {
  id: string;
  label: string;
  path: string;
  icon: LucideIcon;
  roles: readonly UserRole[];
  requiresStockFeature?: boolean;
  requiresScheduleFeature?: boolean;
};

export const NAV_ITEMS: readonly NavItem[] = [
  {
    id: "kasir",
    label: "Kasir",
    path: "/",
    icon: Store,
    roles: ["owner", "cashier"],
  },
  {
    id: "produk",
    label: "Produk",
    path: "/produk",
    icon: Boxes,
    roles: ["owner"],
  },
  {
    id: "karyawan",
    label: "Karyawan",
    path: "/karyawan",
    icon: Users,
    roles: ["owner"],
  },
  {
    id: "pantau",
    label: "Pantau Penjualan",
    path: "/pantau",
    icon: Activity,
    roles: ["owner"],
  },
  {
    id: "stok",
    label: "Stok",
    path: "/stok",
    icon: Package,
    roles: ["owner"],
    requiresStockFeature: true,
  },
  {
    id: "diskon",
    label: "Diskon",
    path: "/diskon",
    icon: Percent,
    roles: ["owner"],
  },
  {
    id: "laporan",
    label: "Laporan",
    path: "/laporan",
    icon: FileBarChart2,
    roles: ["owner"],
  },
  {
    id: "riwayat",
    label: "Riwayat",
    path: "/riwayat",
    icon: FileBarChart2,
    roles: ["cashier"],
  },
  {
    id: "jadwal-kerja",
    label: "Jadwal Kerja",
    path: "/karyawan",
    icon: Users,
    roles: ["cashier"],
    requiresScheduleFeature: true,
  },
];

export function getVisibleNavItems(
  role: UserRole,
  stockFeatureEnabled: boolean,
  scheduleFeatureEnabled = false,
): NavItem[] {
  return NAV_ITEMS.filter((item) => {
    if (!item.roles.includes(role)) return false;
    if (item.requiresStockFeature && !stockFeatureEnabled) return false;
    if (item.requiresScheduleFeature && !scheduleFeatureEnabled) return false;
    return true;
  });
}
