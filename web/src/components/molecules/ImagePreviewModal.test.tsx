// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ImagePreviewModal } from "@/components/molecules/ImagePreviewModal";

describe("ImagePreviewModal", () => {
  afterEach(() => {
    cleanup();
  });

  it("renders image preview, shows loading/error states, and does not close when clicking the image", () => {
    const onClose = vi.fn();
    render(
      <ImagePreviewModal
        src="/uploads/attachments/sample.jpg"
        onClose={onClose}
      />,
    );

    expect(screen.getByText("Memuat lampiran")).toBeTruthy();

    const img = screen.getByAltText("Lampiran pengajuan") as HTMLImageElement;
    expect(img.className).toContain("object-contain");
    expect(img.className).toContain("max-h-[90vh]");
    expect(img.className).toContain("max-w-[90vw]");

    fireEvent.load(img);
    expect(screen.queryByText("Memuat lampiran")).toBeNull();

    // Klik pada gambar tidak menutup modal
    fireEvent.click(img);
    expect(onClose).not.toHaveBeenCalled();

    // Klik tombol tutup X menutup modal
    fireEvent.click(screen.getByRole("button", { name: "Tutup pratinjau" }));
    expect(onClose).toHaveBeenCalledTimes(1);
  });

  it("shows error message when image fails to load", () => {
    render(
      <ImagePreviewModal
        src="/uploads/attachments/broken.jpg"
        onClose={vi.fn()}
      />,
    );

    const img = screen.getByAltText("Lampiran pengajuan");
    fireEvent.error(img);
    expect(screen.getByText("Gagal memuat lampiran")).toBeTruthy();
  });

  it("renders iframe for pdf attachment", () => {
    render(
      <ImagePreviewModal
        src="/uploads/attachments/surat.pdf"
        onClose={vi.fn()}
      />,
    );

    const iframe = screen.getByTitle(
      "Pratinjau lampiran PDF",
    ) as HTMLIFrameElement;
    expect(iframe.getAttribute("src")).toBe("/uploads/attachments/surat.pdf");
  });
});
