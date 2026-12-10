import { describe, expect, it } from "vitest";

import {
  countInclusiveDays,
  formatDateKey,
  parseDateKey,
} from "@/lib/workSchedule";

describe("workSchedule date helpers", () => {
  it("formats and parses local YYYY-MM-DD without UTC off-by-one shift", () => {
    const dt = new Date(2026, 11, 10, 0, 15, 0); // 10 Des 2026 00:15 lokal
    const key = formatDateKey(dt);
    expect(key).toBe("2026-12-10");

    const parsed = parseDateKey(key);
    expect(parsed).toBeDefined();
    expect(parsed?.getFullYear()).toBe(2026);
    expect(parsed?.getMonth()).toBe(11);
    expect(parsed?.getDate()).toBe(10);
  });

  it("counts inclusive days accurately", () => {
    expect(countInclusiveDays("2026-12-10", "2026-12-10")).toBe(1);
    expect(countInclusiveDays("2026-12-10", "2026-12-12")).toBe(3);
    expect(countInclusiveDays("2026-12-12", "2026-12-10")).toBe(0);
  });
});
