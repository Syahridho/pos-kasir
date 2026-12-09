// @vitest-environment jsdom
import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { DisplayControls } from "@/components/layout/DisplayControls";

describe("DisplayControls", () => {
  let fullscreenEl: Element | null = null;
  let orientationType = "landscape-primary";
  let orientationListeners = new Set<EventListener>();
  let coarsePointer = true;

  let requestFullscreenMock: ReturnType<typeof vi.fn>;
  let exitFullscreenMock: ReturnType<typeof vi.fn>;
  let lockMock: ReturnType<typeof vi.fn>;
  let unlockMock: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    fullscreenEl = null;
    orientationType = "landscape-primary";
    orientationListeners = new Set();
    coarsePointer = true;

    requestFullscreenMock = vi.fn().mockImplementation(async () => {
      fullscreenEl = document.documentElement;
      document.dispatchEvent(new Event("fullscreenchange"));
    });
    exitFullscreenMock = vi.fn().mockImplementation(async () => {
      fullscreenEl = null;
      document.dispatchEvent(new Event("fullscreenchange"));
    });

    Object.defineProperty(document, "fullscreenElement", {
      configurable: true,
      get: () => fullscreenEl,
    });
    Object.defineProperty(document.documentElement, "requestFullscreen", {
      configurable: true,
      value: requestFullscreenMock,
    });
    Object.defineProperty(document, "exitFullscreen", {
      configurable: true,
      value: exitFullscreenMock,
    });

    lockMock = vi.fn().mockImplementation(async (next: string) => {
      orientationType =
        next === "portrait" ? "portrait-primary" : "landscape-primary";
    });
    unlockMock = vi.fn();

    Object.defineProperty(window.screen, "orientation", {
      configurable: true,
      value: {
        get type() {
          return orientationType;
        },
        lock: lockMock,
        unlock: unlockMock,
        addEventListener: (_type: string, fn: EventListener) => {
          orientationListeners.add(fn);
        },
        removeEventListener: (_type: string, fn: EventListener) => {
          orientationListeners.delete(fn);
        },
      },
    });

    Object.defineProperty(window, "matchMedia", {
      configurable: true,
      value: vi.fn().mockImplementation((query: string) => ({
        matches:
          query === "(pointer: coarse)"
            ? coarsePointer
            : orientationType.startsWith("landscape"),
        media: query,
        addEventListener: vi.fn(),
        removeEventListener: vi.fn(),
      })),
    });
  });

  afterEach(() => {
    cleanup();
    vi.restoreAllMocks();
  });

  it("syncs fullscreen state on click and external fullscreenchange, and unlocks orientation on exit", async () => {
    render(<DisplayControls />);

    const fsBtn = screen.getByRole("button", { name: "Layar penuh" });
    expect(fsBtn.getAttribute("aria-pressed")).toBe("false");

    await act(async () => {
      fireEvent.click(fsBtn);
    });
    expect(requestFullscreenMock).toHaveBeenCalledWith({
      navigationUI: "hide",
    });

    const exitFsBtn = screen.getByRole("button", { name: "Keluar layar penuh" });
    expect(exitFsBtn.getAttribute("aria-pressed")).toBe("true");

    // Lock orientasi (sekarang sudah fullscreen -> langsung lock ke portrait)
    const orientBtn = screen.getByRole("button", { name: "Ubah ke vertikal" });
    await act(async () => {
      fireEvent.click(orientBtn);
    });
    expect(lockMock).toHaveBeenCalledWith("portrait");
    expect(
      screen
        .getByRole("button", { name: "Ubah ke horizontal" })
        .getAttribute("aria-pressed"),
    ).toBe("true");

    // Simulasikan keluar fullscreen lewat Esc / gestur sistem
    act(() => {
      fullscreenEl = null;
      document.dispatchEvent(new Event("fullscreenchange"));
    });

    expect(
      screen.getByRole("button", { name: "Layar penuh" }).getAttribute("aria-pressed"),
    ).toBe("false");
    expect(unlockMock).toHaveBeenCalledTimes(1);
    expect(
      screen
        .getByRole("button", { name: "Ubah ke horizontal" })
        .getAttribute("aria-pressed"),
    ).toBe("false");
  });

  it("auto-enters fullscreen before locking orientation and syncs on physical rotation", async () => {
    render(<DisplayControls />);

    const orientBtn = screen.getByRole("button", { name: "Ubah ke vertikal" });
    await act(async () => {
      fireEvent.click(orientBtn);
    });

    expect(requestFullscreenMock).toHaveBeenCalledTimes(1);
    expect(lockMock).toHaveBeenCalledWith("portrait");

    // Putar tablet secara fisik kembali ke landscape
    act(() => {
      orientationType = "landscape-primary";
      orientationListeners.forEach((fn) => fn(new Event("change")));
    });
    expect(
      screen.getByRole("button", { name: "Ubah ke vertikal" }),
    ).toBeTruthy();
  });

  it("hides unsupported controls", () => {
    Object.defineProperty(document.documentElement, "requestFullscreen", {
      configurable: true,
      value: undefined,
    });
    Object.defineProperty(window.screen, "orientation", {
      configurable: true,
      value: undefined,
    });

    const { container } = render(<DisplayControls />);
    expect(container.firstChild).toBeNull();
  });

  it("hides orientation button on non-coarse desktop pointer", () => {
    coarsePointer = false;
    render(<DisplayControls />);

    expect(screen.getByRole("button", { name: "Layar penuh" })).toBeTruthy();
    expect(screen.queryByRole("button", { name: /Ubah ke/i })).toBeNull();
  });
});
