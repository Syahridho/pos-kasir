// @vitest-environment jsdom
import { useState } from "react";
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";

import { CurrencyInput } from "@/components/atoms/CurrencyInput";

function ControlledCurrency({
  initial = 0,
  onSpy,
}: {
  initial?: number;
  onSpy?: (v: number) => void;
}) {
  const [val, setVal] = useState(initial);
  return (
    <CurrencyInput
      aria-label="Modal Awal Laci"
      value={val}
      onChange={(next) => {
        setVal(next);
        onSpy?.(next);
      }}
    />
  );
}

describe("CurrencyInput", () => {
  afterEach(() => {
    cleanup();
  });

  it("formats thousands on input, ignores letters, handles paste, and emits integer", () => {
    const spy = vi.fn();
    render(<ControlledCurrency onSpy={spy} />);

    const input = screen.getByLabelText("Modal Awal Laci") as HTMLInputElement;
    expect(input.getAttribute("inputmode")).toBe("numeric");
    expect(input.type).toBe("text");
    expect(input.value).toBe("");

    fireEvent.change(input, { target: { value: "20000", selectionStart: 5 } });
    expect(input.value).toBe("20.000");
    expect(spy).toHaveBeenLastCalledWith(20000);

    // Paste format "Rp 20.000" atau "1.250.000"
    fireEvent.change(input, {
      target: { value: "Rp 1.250.000", selectionStart: 12 },
    });
    expect(input.value).toBe("1.250.000");
    expect(spy).toHaveBeenLastCalledWith(1250000);

    // Ketik huruf -> diabaikan, angka tetap
    fireEvent.change(input, {
      target: { value: "1.250.000abc", selectionStart: 12 },
    });
    expect(input.value).toBe("1.250.000");
    expect(spy).toHaveBeenLastCalledWith(1250000);

    // Kosongkan -> 0 dan tampilan kosong (placeholder "0")
    fireEvent.change(input, { target: { value: "", selectionStart: 0 } });
    expect(input.value).toBe("");
    expect(spy).toHaveBeenLastCalledWith(0);
  });

  it("preserves cursor position when editing a digit in the middle", () => {
    render(<ControlledCurrency initial={20000} />);
    const input = screen.getByLabelText("Modal Awal Laci") as HTMLInputElement;
    input.focus();

    // Awal "20.000". Sisipkan '5' setelah '20' (selectionStart = 3 pada "205.000")
    fireEvent.change(input, {
      target: { value: "205.000", selectionStart: 3 },
    });

    expect(input.value).toBe("205.000");
    expect(input.selectionStart).toBe(3);
  });

  it("caps input at 12 digits", () => {
    const spy = vi.fn();
    render(<ControlledCurrency onSpy={spy} />);
    const input = screen.getByLabelText("Modal Awal Laci") as HTMLInputElement;

    fireEvent.change(input, {
      target: { value: "123456789012345", selectionStart: 15 },
    });
    expect(spy).toHaveBeenLastCalledWith(123456789012);
    expect(input.value).toBe("123.456.789.012");
  });
});
