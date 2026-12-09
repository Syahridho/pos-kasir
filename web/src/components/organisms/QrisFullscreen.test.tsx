// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { QrisPayment } from "@/components/organisms/QrisPayment";

describe("QrisPayment & QrisFullscreen", () => {
  afterEach(() => {
    cleanup();
    vi.restoreAllMocks();
  });

  it("opens centered QRIS modal with backdrop, wake lock, and closes via Esc, backdrop click, or X button without calling Fullscreen API", () => {
    const releaseMock = vi.fn().mockResolvedValue(undefined);
    const wakeLockRequest = vi.fn().mockResolvedValue({ release: releaseMock });
    Object.defineProperty(navigator, "wakeLock", {
      configurable: true,
      value: { request: wakeLockRequest },
    });

    const requestFullscreenMock = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(document.documentElement, "requestFullscreen", {
      configurable: true,
      value: requestFullscreenMock,
    });

    render(
      <QrisPayment
        amount={244644}
        status="ready"
        dynamicPayload="00020101021226580016ID.CO.QRIS.WWW01189360091430000000010303UME51440014ID.CO.QRIS.WWW0215ID10200000000010303UME52045812530336054062446445802ID5924Syahridho Arjuna S Makan6007JAKARTA6105123406304ABCD"
        merchantName="Syahridho Arjuna S, Makan"
        errorMessage={null}
        printSection={<div>Toggle Cetak Struk</div>}
        onRetry={vi.fn()}
        onConfirm={vi.fn()}
        onCancel={vi.fn()}
      />,
    );

    fireEvent.click(screen.getByRole("button", { name: "Layar penuh" }));

    const dialog = screen.getByRole("dialog", { name: "Tampilan penuh QRIS" });
    expect(dialog).toBeTruthy();
    expect(dialog.className).toContain("bg-black/60");
    expect(dialog.className).toContain("backdrop-blur-sm");
    expect(dialog.textContent).toContain("Syahridho Arjuna S, Makan");
    expect(dialog.textContent).toContain("Rp244.644");
    expect(dialog.textContent).not.toContain("Tandai Sudah Dibayar");
    expect(dialog.textContent).not.toContain("Pastikan dana sudah masuk");
    expect(requestFullscreenMock).not.toHaveBeenCalled();
    expect(wakeLockRequest).toHaveBeenCalledWith("screen");

    // Tutup lewat Esc
    fireEvent.keyDown(window, { key: "Escape" });
    expect(
      screen.queryByRole("dialog", { name: "Tampilan penuh QRIS" }),
    ).toBeNull();
    expect(
      screen.getByRole("button", { name: "Tandai Sudah Dibayar" }),
    ).toBeTruthy();
    expect(screen.getByText("Toggle Cetak Struk")).toBeTruthy();

    // Buka lagi dan tutup lewat klik backdrop
    fireEvent.click(screen.getByRole("button", { name: "Layar penuh" }));
    const backdrop = screen.getByRole("dialog", { name: "Tampilan penuh QRIS" });
    fireEvent.click(backdrop);
    expect(
      screen.queryByRole("dialog", { name: "Tampilan penuh QRIS" }),
    ).toBeNull();

    // Buka lagi dan tutup lewat tombol X
    fireEvent.click(screen.getByRole("button", { name: "Layar penuh" }));
    fireEvent.click(screen.getByRole("button", { name: "Tutup layar penuh" }));
    expect(
      screen.queryByRole("dialog", { name: "Tampilan penuh QRIS" }),
    ).toBeNull();
  });
});
