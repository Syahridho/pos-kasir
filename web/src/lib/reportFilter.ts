export type ReportTab = "ringkasan" | "transaksi" | "produk" | "shift";

export type ReportFilters = {
  from: string; // YYYY-MM-DD (WIB)
  to: string;   // YYYY-MM-DD (WIB)
  cashierId: string;
  paymentMethod: "" | "cash" | "qris";
  status: "" | "paid" | "voided";
  onlyNeedsReview: boolean;
  search: string;
  tab: ReportTab;
  groupBy: "day" | "hour";
};

export function toWibDateStr(d: Date = new Date()): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Jakarta",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(d);
  const get = (t: string) => parts.find((p) => p.type === t)?.value ?? "";
  return `${get("year")}-${get("month")}-${get("day")}`;
}

export function getPresetRange(
  preset: "today" | "yesterday" | "7d" | "this_month" | "last_month",
  now: Date = new Date(),
): { from: string; to: string } {
  const todayStr = toWibDateStr(now);
  const [y, m, d] = todayStr.split("-").map(Number);
  const base = new Date(Date.UTC(y, m - 1, d));

  const fmt = (dt: Date) => dt.toISOString().slice(0, 10);

  if (preset === "today") {
    return { from: todayStr, to: todayStr };
  }
  if (preset === "yesterday") {
    const prev = new Date(base);
    prev.setUTCDate(prev.getUTCDate() - 1);
    const s = fmt(prev);
    return { from: s, to: s };
  }
  if (preset === "7d") {
    const start = new Date(base);
    start.setUTCDate(start.getUTCDate() - 6);
    return { from: fmt(start), to: todayStr };
  }
  if (preset === "this_month") {
    const start = new Date(Date.UTC(y, m - 1, 1));
    return { from: fmt(start), to: todayStr };
  }
  const start = new Date(Date.UTC(y, m - 2, 1));
  const end = new Date(Date.UTC(y, m - 1, 0));
  return { from: fmt(start), to: fmt(end) };
}

export function parseReportFiltersFromSearch(
  searchStr: string,
  isOwner: boolean,
): ReportFilters {
  const sp = new URLSearchParams(searchStr);
  const today = toWibDateStr();
  const from = /^\d{4}-\d{2}-\d{2}$/.test(sp.get("from") ?? "")
    ? (sp.get("from") as string)
    : today;
  const to = /^\d{4}-\d{2}-\d{2}$/.test(sp.get("to") ?? "")
    ? (sp.get("to") as string)
    : from;
  const pmRaw = sp.get("pm");
  const paymentMethod = pmRaw === "cash" || pmRaw === "qris" ? pmRaw : "";
  const stRaw = sp.get("status");
  const status = stRaw === "paid" || stRaw === "voided" ? stRaw : "";
  const tabRaw = sp.get("tab");
  let tab: ReportTab = isOwner ? "ringkasan" : "transaksi";
  if (tabRaw === "shift") {
    tab = "shift";
  } else if (isOwner && (tabRaw === "ringkasan" || tabRaw === "transaksi" || tabRaw === "produk")) {
    tab = tabRaw;
  }
  const groupBy = sp.get("group") === "hour" ? "hour" : "day";

  return {
    from,
    to,
    cashierId: isOwner ? (sp.get("cashier") ?? "") : "",
    paymentMethod,
    status,
    onlyNeedsReview: sp.get("review") === "1",
    search: sp.get("q") ?? "",
    tab,
    groupBy,
  };
}

export function buildReportSearchParams(f: ReportFilters): URLSearchParams {
  const sp = new URLSearchParams();
  sp.set("from", f.from);
  sp.set("to", f.to);
  if (f.cashierId) sp.set("cashier", f.cashierId);
  if (f.paymentMethod) sp.set("pm", f.paymentMethod);
  if (f.status) sp.set("status", f.status);
  if (f.onlyNeedsReview) sp.set("review", "1");
  if (f.search.trim()) sp.set("q", f.search.trim());
  if (f.tab !== "ringkasan") sp.set("tab", f.tab);
  if (f.groupBy !== "day") sp.set("group", f.groupBy);
  return sp;
}

export function formatWibDateTime(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "-";
  const datePart = new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    day: "2-digit",
    month: "short",
    year: "numeric",
  }).format(d);
  const timePart = new Intl.DateTimeFormat("id-ID", {
    timeZone: "Asia/Jakarta",
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  })
    .format(d)
    .replace(".", ":");
  return `${datePart}, ${timePart}`;
}
