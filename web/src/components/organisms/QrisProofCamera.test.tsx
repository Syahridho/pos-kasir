// @vitest-environment jsdom
import "@testing-library/jest-dom/vitest";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { PaymentProofCamera } from "./PaymentProofCamera";
import { QrisProofUploadSection } from "./QrisProofUploadSection";

describe("QrisProofUploadSection & PaymentProofCamera", () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("renders Ambil foto bukti button and fallback capture=environment without gallery option", () => {
    const { container } = render(
      <QrisProofUploadSection
        isUploading={false}
        proofId={null}
        error={null}
        onCaptureBytes={vi.fn()}
        onRetakeBytes={vi.fn()}
      />,
    );

    expect(screen.getByText("Foto bukti transfer")).toBeInTheDocument();
    expect(screen.getByText("Wajib")).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: /Ambil foto bukti/i }),
    ).toBeInTheDocument();
    expect(screen.queryByText(/galeri/i)).not.toBeInTheDocument();

    const fileInput = container.querySelector('input[type="file"]');
    expect(fileInput).toHaveAttribute("capture", "environment");
    expect(fileInput).toHaveAttribute("accept", "image/*");
  });

  it("shows Indonesian inline error on NotAllowedError and stops tracks on close", async () => {
    const stopMock = vi.fn();
    const getUserMediaMock = vi
      .fn()
      .mockRejectedValueOnce(
        new DOMException("Permission denied", "NotAllowedError"),
      )
      .mockResolvedValueOnce({
        getTracks: () => [{ stop: stopMock }],
      });

    Object.defineProperty(window, "isSecureContext", {
      value: true,
      configurable: true,
    });
    Object.defineProperty(navigator, "mediaDevices", {
      value: {
        getUserMedia: getUserMediaMock,
        enumerateDevices: vi.fn().mockResolvedValue([]),
      },
      configurable: true,
    });

    const onOpenChange = vi.fn();
    const { rerender } = render(
      <PaymentProofCamera
        open
        onOpenChange={onOpenChange}
        onCapture={vi.fn()}
      />,
    );

    expect(
      await screen.findByText(
        "Izin kamera ditolak. Aktifkan izin kamera di pengaturan browser, lalu coba lagi.",
      ),
    ).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /Coba lagi/i }));
    await waitFor(() => expect(getUserMediaMock).toHaveBeenCalledTimes(2));

    rerender(
      <PaymentProofCamera
        open={false}
        onOpenChange={onOpenChange}
        onCapture={vi.fn()}
      />,
    );
    await waitFor(() => expect(stopMock).toHaveBeenCalled());
  });
});
