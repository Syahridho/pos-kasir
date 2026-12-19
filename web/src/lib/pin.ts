const COMMON_WEAK_PINS = new Set([
  "000000",
  "111111",
  "222222",
  "333333",
  "444444",
  "555555",
  "666666",
  "777777",
  "888888",
  "999999",
  "012345",
  "123456",
  "234567",
  "345678",
  "456789",
  "567890",
  "987654",
  "876543",
  "765432",
  "654321",
  "543210",
  "098765",
  "121212",
  "123123",
  "112233",
  "010101",
  "101010",
  "102030",
]);

/**
 * Mengembalikan true jika PIN 6 angka terlalu mudah ditebak
 * (angka sama semua, berurutan naik/turun, atau pola berulang umum).
 */
export function isWeakPin(pin: string): boolean {
  if (!/^\d{6}$/.test(pin)) return false;
  if (COMMON_WEAK_PINS.has(pin)) return true;

  // Semua digit identik
  if (/^(\d)\1{5}$/.test(pin)) return true;

  // Berurutan naik atau turun (+1 / -1)
  let ascending = true;
  let descending = true;
  for (let i = 1; i < pin.length; i++) {
    const diff = Number(pin[i]) - Number(pin[i - 1]);
    if (diff !== 1) ascending = false;
    if (diff !== -1) descending = false;
  }
  return ascending || descending;
}

/**
 * Mengekstrak durasi kunci (dalam detik) dari pesan error backend
 * seperti "terlalu banyak percobaan PIN salah, akun terkunci selama 15 menit"
 * atau "coba lagi dalam 12 menit".
 */
export function parsePinLockoutSeconds(message: string): number | null {
  const match = /(?:selama|dalam)\s+(\d+)\s+menit/i.exec(message);
  if (!match) return null;
  const minutes = Number.parseInt(match[1], 10);
  if (!Number.isFinite(minutes) || minutes <= 0) return null;
  return minutes * 60;
}

/**
 * Memformat sisa detik menjadi mm:ss (contoh: 895 -> "14:55").
 */
export function formatPinCountdown(totalSeconds: number): string {
  const clamped = Math.max(0, Math.floor(totalSeconds));
  const mins = Math.floor(clamped / 60);
  const secs = clamped % 60;
  return `${String(mins).padStart(2, "0")}:${String(secs).padStart(2, "0")}`;
}
