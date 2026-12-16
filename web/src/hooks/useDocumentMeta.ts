import { useEffect } from "react";

/** Memperbarui <title> dan <meta name="description"> dokumen per halaman. */
export function useDocumentMeta(title: string, description: string) {
  useEffect(() => {
    if (typeof document === "undefined") return;
    document.title = title;
    let meta = document.querySelector<HTMLMetaElement>(
      'meta[name="description"]',
    );
    if (!meta) {
      meta = document.createElement("meta");
      meta.name = "description";
      document.head.appendChild(meta);
    }
    meta.content = description;
  }, [title, description]);
}
