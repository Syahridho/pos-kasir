export const SHIFT_COLORS = [
  "#3b82f6", // biru
  "#10b981", // hijau
  "#f59e0b", // kuning/amber
  "#ef4444", // merah
  "#8b5cf6", // ungu
  "#ec4899", // pink
  "#06b6d4", // cyan
  "#64748b", // abu-abu
] as const;

export function todayWibDateStr(now: Date = new Date()): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Jakarta",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(now);
  const get = (t: string) => parts.find((p) => p.type === t)?.value ?? "";
  return `${get("year")}-${get("month")}-${get("day")}`;
}

export function parseYmdUtc(ymd: string): Date {
  const [y, m, d] = ymd.split("-").map(Number);
  return new Date(Date.UTC(y, m - 1, d));
}

/** Konversi Date lokal ke string "YYYY-MM-DD" tanpa pergeseran UTC. */
export function formatDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, "0");
  const d = String(date.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

/** Parse string "YYYY-MM-DD" ke Date lokal (jam 00:00 lokal) tanpa pergeseran UTC. */
export function parseDateKey(ymd: string): Date | undefined {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return undefined;
  const [y, m, d] = ymd.split("-").map(Number);
  const dt = new Date(y, m - 1, d);
  if (Number.isNaN(dt.getTime())) return undefined;
  return dt;
}

/** Hitung jumlah hari inklusif antara dua tanggal "YYYY-MM-DD". */
export function countInclusiveDays(fromYmd: string, toYmd: string): number {
  if (!fromYmd || !toYmd) return 0;
  const a = parseYmdUtc(fromYmd);
  const b = parseYmdUtc(toYmd);
  if (Number.isNaN(a.getTime()) || Number.isNaN(b.getTime()) || b < a) return 0;
  return Math.round((b.getTime() - a.getTime()) / 86_400_000) + 1;
}

export function addDaysYmd(ymd: string, days: number): string {
  const dt = parseYmdUtc(ymd);
  dt.setUTCDate(dt.getUTCDate() + days);
  return dt.toISOString().slice(0, 10);
}

/** Mengembalikan tanggal Senin (YYYY-MM-DD) untuk minggu yang memuat ymd. */
export function weekMondayYmd(ymd: string): string {
  const dt = parseYmdUtc(ymd);
  const day = dt.getUTCDay(); // 0=Min, 1=Sen..6=Sab
  const diff = day === 0 ? -6 : 1 - day;
  dt.setUTCDate(dt.getUTCDate() + diff);
  return dt.toISOString().slice(0, 10);
}

export function getWeekDates(mondayYmd: string): string[] {
  return Array.from({ length: 7 }, (_, i) => addDaysYmd(mondayYmd, i));
}

export function formatIndoDayDate(ymd: string): string {
  const dt = parseYmdUtc(ymd);
  if (Number.isNaN(dt.getTime())) return ymd;
  const weekday = new Intl.DateTimeFormat("id-ID", {
    timeZone: "UTC",
    weekday: "short",
  }).format(dt);
  const datePart = new Intl.DateTimeFormat("id-ID", {
    timeZone: "UTC",
    day: "numeric",
    month: "short",
    year: "numeric",
  }).format(dt);
  return `${weekday}, ${datePart}`;
}

export function formatIndoShortDay(ymd: string): {
  weekday: string;
  dayNum: string;
} {
  const dt = parseYmdUtc(ymd);
  const weekday = new Intl.DateTimeFormat("id-ID", {
    timeZone: "UTC",
    weekday: "short",
  }).format(dt);
  const dayNum = String(dt.getUTCDate());
  return { weekday, dayNum };
}
