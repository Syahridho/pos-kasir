import { useEffect, useRef, useState } from "react";
import { Image as ImageIcon } from "lucide-react";

import { Skeleton } from "@/components/ui/skeleton";
import { cn } from "@/lib/utils";

type ProductImageProps = {
  /** Alamat gambar absolut, atau null untuk placeholder. */
  src: string | null;
  alt: string;
  className?: string;
};

type ImageLoadState = "loading" | "loaded" | "error";

export function ProductImage({ src, alt, className }: ProductImageProps) {
  const imgRef = useRef<HTMLImageElement | null>(null);
  const [state, setState] = useState<ImageLoadState>(src ? "loading" : "error");

  useEffect(() => {
    if (!src) {
      setState("error");
      return;
    }
    const img = imgRef.current;
    if (img && img.complete) {
      setState(img.naturalWidth > 0 ? "loaded" : "error");
      return;
    }
    setState("loading");
  }, [src]);

  const showPlaceholder = !src || state === "error";

  return (
    <div
      className={cn(
        "relative mb-2 flex aspect-[4/3] items-center justify-center overflow-hidden rounded-md bg-muted",
        className,
      )}
    >
      {!showPlaceholder && state === "loading" && (
        <Skeleton
          aria-hidden="true"
          className="absolute inset-0 size-full rounded-none motion-reduce:animate-none"
        />
      )}

      {showPlaceholder ? (
        <ImageIcon
          className="size-4 text-muted-foreground"
          strokeWidth={1.5}
          aria-hidden="true"
        />
      ) : (
        <img
          ref={imgRef}
          src={src}
          alt={alt}
          loading="lazy"
          decoding="async"
          onLoad={() => setState("loaded")}
          onError={() => setState("error")}
          className={cn(
            "size-full object-cover transition-opacity duration-300 motion-reduce:transition-none",
            state === "loaded" ? "opacity-100" : "opacity-0",
          )}
        />
      )}
    </div>
  );
}
