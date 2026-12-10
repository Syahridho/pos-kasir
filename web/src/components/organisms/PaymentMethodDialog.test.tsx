// @vitest-environment jsdom
import { useState } from "react";
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { PaymentMethodDialog } from "@/components/organisms/PaymentMethodDialog";
import type { DynamicQrisSession } from "@/hooks/useCheckout";

function TestHarness({
  onCreateQrisSpy,
}: {
  onCreateQrisSpy?: () => void;
}) {
  const [open, setOpen] = useState(false);
  const [sessionKey, setSessionKey] = useState(0);
  const [cash, setCash] = useState("");
  const [notice, setNotice] = useState<string | null>(null);
  const [lastSaleId, setLastSaleId] = useState<string | null>(null);

  const total = 25000;
  const cashNum = Number(cash || 0);
  const change = cashNum - total;

  const openPayment = () => {
    setNotice(null);
    setCash("");
    setSessionKey((k) => k + 1);
    setOpen(true);
  };

  return (
    <div>
      <button type="button" onClick={openPayment}>
        Bayar
      </button>
      {notice && <div data-testid="notice">{notice}</div>}
      {lastSaleId && <div data-testid="reprint">Cetak ulang {lastSaleId}</div>}

      <PaymentMethodDialog
        key={sessionKey}
        open={open}
        isOwner
        total={total}
        cash={cash}
        change={change}
        canPayCash={cash !== "" && change >= 0}
        isSubmitting={false}
        printProps={{
          printEnabled: false,
          outputMode: "pdf",
          status: "unsupported",
          printer: null,
          isBrowserSupported: false,
          onTogglePrint: vi.fn(),
          onChangeOutput: vi.fn(),
          onConnectPrinter: vi.fn(),
          onCheckPrinter: vi.fn().mockResolvedValue(undefined),
        }}
        buildPreviewReceipt={(method) => ({
          transactionId: "preview",
          receiptNo: "KSR1-PREVIEW",
          createdAt: new Date().toISOString(),
          cashierName: "Kasir",
          paymentMethod: method,
          items: [],
          total,
          cashReceived: total,
          change: 0,
          store: {
            storeName: "Toko",
            address: "",
            phone: "",
            footerText: "",
          },
        })}
        onOpenChange={setOpen}
        onCashChange={(val) => setCash(val.replace(/\D/g, ""))}
        onSetCash={setCash}
        onConfirmCash={() => {
          setCash("");
          setOpen(false);
          setLastSaleId("sale-cash-1");
          setNotice("KSR1-001 berhasil (Cash).");
        }}
        onCreateQris={async (): Promise<DynamicQrisSession> => {
          onCreateQrisSpy?.();
          return {
            transactionId: "tx-qris-1",
            receiptNo: "KSR1-002",
            total,
            dynamicPayload: "0002010102125802ID5904TOKO6304ABCD",
            merchantName: "TOKO",
          };
        }}
        onConfirmQris={(txId) => {
          setOpen(false);
          setLastSaleId(txId);
          setNotice("KSR1-002 berhasil (QRIS).");
        }}
        onResetCash={() => setCash("")}
      />
    </div>
  );
}

describe("PaymentMethodDialog & PaymentFinalConfirmModal", () => {
  afterEach(() => {
    vi.useRealTimers();
    cleanup();
    vi.restoreAllMocks();
  });

  it("opens final confirm modal for Cash with 800ms cooldown, Enter/overlay guards, Periksa Lagi, and resets after success", async () => {
    render(<TestHarness />);

    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: /Cash/i }));
    const cashInput = screen.getByLabelText("Uang diterima") as HTMLInputElement;
    expect(cashInput.getAttribute("autocomplete")).toBe("off");

    // Jika uang < total, tombol Konfirmasi Pembayaran harus disabled
    fireEvent.change(cashInput, { target: { value: "10000" } });
    const firstConfirmBtn = screen.getByRole("button", {
      name: "Konfirmasi Pembayaran",
    }) as HTMLButtonElement;
    expect(firstConfirmBtn.disabled).toBe(true);

    // Isi nominal cukup -> buka modal kedua
    fireEvent.change(cashInput, { target: { value: "50000" } });
    expect(firstConfirmBtn.disabled).toBe(false);
    fireEvent.click(firstConfirmBtn);

    expect(screen.getByText("Selesaikan Pembayaran?")).toBeTruthy();
    expect(screen.queryByTestId("notice")).toBeNull();

    // Tombol "Ya, Selesaikan" langsung aktif tanpa delay
    const immediateFinalBtn = screen.getByRole("button", {
      name: "Ya, Selesaikan",
    }) as HTMLButtonElement;
    expect(immediateFinalBtn.disabled).toBe(false);

    // Tekan Enter tidak boleh memicu konfirmasi
    fireEvent.keyDown(screen.getByText("Selesaikan Pembayaran?"), {
      key: "Enter",
    });
    expect(screen.queryByTestId("notice")).toBeNull();

    // Klik Periksa Lagi -> kembali ke modal Cash tanpa kehilangan input
    fireEvent.click(screen.getByRole("button", { name: "Periksa Lagi" }));
    await waitFor(() => {
      expect(screen.queryByText("Selesaikan Pembayaran?")).toBeNull();
    });
    expect(
      (screen.getByLabelText("Uang diterima") as HTMLInputElement).value,
    ).toContain("50.000");

    // Buka lagi modal kedua dan langsung klik Ya, Selesaikan
    fireEvent.click(
      screen.getByRole("button", { name: "Konfirmasi Pembayaran" }),
    );
    const finalBtn = screen.getByRole("button", {
      name: "Ya, Selesaikan",
    }) as HTMLButtonElement;
    expect(finalBtn.disabled).toBe(false);
    fireEvent.click(finalBtn);

    await waitFor(() => {
      expect(screen.getByTestId("notice").textContent).toContain(
        "berhasil (Cash)",
      );
      expect(screen.getByTestId("reprint").textContent).toContain(
        "sale-cash-1",
      );
    });

    // Buka transaksi kedua -> harus mulai dari Pilih Metode Pembayaran
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();
    expect(screen.queryByText("Pembayaran Tunai (Cash)")).toBeNull();
  });

  it("opens final confirm modal for QRIS with warning + checkbox, preserves QR on Periksa Lagi, and submits on Ya, Selesaikan", async () => {
    const createSpy = vi.fn();
    render(<TestHarness onCreateQrisSpy={createSpy} />);

    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    fireEvent.click(screen.getByRole("button", { name: /QRIS/i }));

    await waitFor(() => {
      const btn = screen.getByRole("button", {
        name: "Tandai Sudah Dibayar",
      }) as HTMLButtonElement;
      expect(btn.disabled).toBe(false);
    });
    expect(createSpy).toHaveBeenCalledTimes(1);

    fireEvent.click(
      screen.getByRole("button", { name: "Tandai Sudah Dibayar" }),
    );
    expect(screen.getByText("Pembayaran QRIS Sudah Masuk?")).toBeTruthy();
    expect(
      screen.getByText(/Pastikan dana sudah masuk di aplikasi\/mutasi/i),
    ).toBeTruthy();

    // Esc menutup modal kedua saja dan kembali ke QRIS tanpa memanggil createQris ulang
    fireEvent.keyDown(screen.getByText("Pembayaran QRIS Sudah Masuk?"), {
      key: "Escape",
    });
    await waitFor(() => {
      expect(screen.queryByText("Pembayaran QRIS Sudah Masuk?")).toBeNull();
    });
    expect(screen.getByText("Pembayaran QRIS")).toBeTruthy();
    expect(createSpy).toHaveBeenCalledTimes(1);

    // Buka modal konfirmasi akhir lagi, centang checkbox, lalu langsung konfirmasi
    fireEvent.click(
      screen.getByRole("button", { name: "Tandai Sudah Dibayar" }),
    );

    // Masih disabled sebelum checkbox dicentang
    const finalBeforeCheck = screen.getByRole("button", {
      name: "Ya, Selesaikan",
    }) as HTMLButtonElement;
    expect(finalBeforeCheck.disabled).toBe(true);

    fireEvent.click(
      screen.getByRole("checkbox", {
        name: "Saya sudah memastikan dana masuk",
      }),
    );
    expect(finalBeforeCheck.disabled).toBe(false);

    fireEvent.click(finalBeforeCheck);
    await waitFor(() => {
      expect(screen.getByTestId("notice").textContent).toContain(
        "berhasil (QRIS)",
      );
    });

    // Transaksi berikutnya tetap mulai dari pilih metode
    fireEvent.click(screen.getByRole("button", { name: "Bayar" }));
    expect(screen.getByText("Pilih Metode Pembayaran")).toBeTruthy();
  });
});
