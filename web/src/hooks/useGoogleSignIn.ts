import { useEffect, useRef, useState, type RefObject } from "react";

type GoogleCredentialResponse = { credential: string };

type GoogleIdConfig = {
  client_id: string;
  callback: (response: GoogleCredentialResponse) => void;
  auto_select?: boolean;
  cancel_on_tap_outside?: boolean;
};

type GoogleButtonOptions = {
  type?: "standard" | "icon";
  theme?: "outline" | "filled_blue" | "filled_black";
  size?: "large" | "medium" | "small";
  text?: "signin_with" | "signup_with" | "continue_with" | "signin";
  shape?: "rectangular" | "pill";
  logo_alignment?: "left" | "center";
  width?: number;
};

type GoogleAccountsId = {
  initialize: (config: GoogleIdConfig) => void;
  renderButton: (parent: HTMLElement, options: GoogleButtonOptions) => void;
  disableAutoSelect: () => void;
};

declare global {
  interface Window {
    google?: { accounts: { id: GoogleAccountsId } };
  }
}

const SCRIPT_SRC = "https://accounts.google.com/gsi/client";

let scriptPromise: Promise<void> | null = null;

function loadGoogleScript(): Promise<void> {
  if (window.google?.accounts?.id) return Promise.resolve();
  if (scriptPromise) return scriptPromise;

  scriptPromise = new Promise((resolve, reject) => {
    const existing = document.querySelector<HTMLScriptElement>(
      `script[src^="${SCRIPT_SRC}"]`,
    );
    if (existing) {
      existing.addEventListener("load", () => resolve());
      existing.addEventListener("error", () =>
        reject(new Error("Skrip Google gagal dimuat.")),
      );
      return;
    }
    const script = document.createElement("script");
    // hl=id meminta tombol dan teks dalam Bahasa Indonesia bila tersedia.
    script.src = `${SCRIPT_SRC}?hl=id`;
    script.async = true;
    script.defer = true;
    script.onload = () => resolve();
    script.onerror = () => {
      scriptPromise = null;
      reject(new Error("Skrip Google gagal dimuat."));
    };
    document.head.appendChild(script);
  });

  return scriptPromise;
}

type UseGoogleSignIn = {
  containerRef: RefObject<HTMLDivElement | null>;
  ready: boolean;
  error: string | null;
};

export function useGoogleSignIn(
  clientId: string,
  onCredential: (credential: string) => void,
): UseGoogleSignIn {
  const containerRef = useRef<HTMLDivElement>(null);
  const callbackRef = useRef(onCredential);
  const [ready, setReady] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    callbackRef.current = onCredential;
  }, [onCredential]);

  	useEffect(() => {
		if (!clientId) return;

		let active = true;


    loadGoogleScript()
      .then(() => {
        const container = containerRef.current;
        const google = window.google;
        if (!active || !container || !google) return;

        google.accounts.id.initialize({
          client_id: clientId,
          auto_select: false,
          cancel_on_tap_outside: true,
          callback: (response) => {
            if (response.credential) callbackRef.current(response.credential);
          },
        });

        container.replaceChildren();
        google.accounts.id.renderButton(container, {
          type: "standard",
          theme: "outline",
          size: "large",
          text: "continue_with",
          shape: "rectangular",
          logo_alignment: "left",
          width: Math.min(Math.max(container.clientWidth, 200), 400),
        });
        setReady(true);
      })
      .catch((e: unknown) => {
        if (active) {
          setError(e instanceof Error ? e.message : "Skrip Google gagal dimuat.");
        }
      });

    return () => {
      active = false;
    };
  }, [clientId]);

  	const configError = clientId ? null : "VITE_GOOGLE_CLIENT_ID belum diisi.";

	return { containerRef, ready, error: error ?? configError };
}
