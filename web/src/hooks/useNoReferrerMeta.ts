import { useEffect } from "react";

/**
 * Memasang <meta name="referrer" content="no-referrer"> selama halaman token aktif (K3).
 */
export function useNoReferrerMeta() {
  useEffect(() => {
    let meta = document.querySelector<HTMLMetaElement>('meta[name="referrer"]');
    const created = !meta;
    const prevContent = meta?.getAttribute("content") ?? null;

    if (!meta) {
      meta = document.createElement("meta");
      meta.name = "referrer";
      document.head.appendChild(meta);
    }
    meta.content = "no-referrer";

    return () => {
      if (!meta) return;
      if (created) {
        meta.remove();
      } else if (prevContent !== null) {
        meta.content = prevContent;
      }
    };
  }, []);
}
