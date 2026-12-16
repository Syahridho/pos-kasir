// @vitest-environment jsdom
import { MemoryRouter } from "react-router-dom";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";

import { ThemeProvider } from "@/hooks/useTheme";
import { LandingView } from "@/views/LandingView";

afterEach(cleanup);

function renderLanding(registrationOpen: boolean) {
  return render(
    <ThemeProvider>
      <MemoryRouter>
        <LandingView registrationOpen={registrationOpen} />
      </MemoryRouter>
    </ThemeProvider>,
  );
}

describe("LandingView", () => {
  it("shows Daftar toko CTA when registration is open", () => {
    renderLanding(true);

    expect(
      screen.getByRole("heading", {
        name: /Kasir tunai dan QRIS yang tetap jalan saat internet putus/i,
      }),
    ).toBeTruthy();
    expect(screen.getAllByRole("link", { name: "Daftar toko" }).length).toBeGreaterThanOrEqual(2);
    expect(screen.getAllByRole("link", { name: "Masuk" }).length).toBeGreaterThanOrEqual(2);
    expect(screen.getByRole("link", { name: "Kebijakan Privasi" }).getAttribute("href")).toBe(
      "/kebijakan-privasi",
    );
    expect(screen.getByRole("link", { name: "Ketentuan Layanan" }).getAttribute("href")).toBe(
      "/ketentuan-layanan",
    );
  });

  it("hides Daftar toko CTA and shows honest closed notice without mentioning allowlist", () => {
    renderLanding(false);

    expect(screen.queryByRole("link", { name: "Daftar toko" })).toBeNull();
    expect(screen.getByText("Pendaftaran toko baru belum dibuka.")).toBeTruthy();
    expect(screen.getAllByRole("link", { name: "Masuk" }).length).toBeGreaterThanOrEqual(2);
    expect(document.body.textContent?.toLowerCase()).not.toContain("allowlist");
  });
});
