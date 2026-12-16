import path from "path";
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";
import { VitePWA } from "vite-plugin-pwa";

export default defineConfig({
  // Satu sumber konfigurasi di root proyek (../.env). Hanya variabel berawalan VITE_ yang diteruskan ke browser.
  envDir: path.resolve(__dirname, ".."),
  plugins: [
    react(),
    tailwindcss(),
    VitePWA({
      registerType: "prompt",
      includeAssets: ["icons/icon-192.svg", "icons/icon-512.svg"],
      manifest: {
        name: "POS Kasir",
        short_name: "POS Kasir",
        description: "Aplikasi kasir POS dengan dukungan mode offline",
        lang: "id",
        start_url: "/masuk",
        display: "standalone",
        theme_color: "#09090b",
        background_color: "#ffffff",
        icons: [
          {
            src: "/icons/icon-192.svg",
            sizes: "192x192",
            type: "image/svg+xml",
            purpose: "any",
          },
          {
            src: "/icons/icon-512.svg",
            sizes: "512x512",
            type: "image/svg+xml",
            purpose: "any",
          },
          {
            src: "/icons/icon-512.svg",
            sizes: "512x512",
            type: "image/svg+xml",
            purpose: "maskable",
          },
        ],
      },
      workbox: {
        maximumFileSizeToCacheInBytes: 5 * 1024 * 1024,
        globPatterns: ["**/*.{js,css,html,ico,png,svg,woff2}"],
        navigateFallback: "/index.html",
        navigateFallbackDenylist: [
          /^\/pos\.v1\./,
          /^\/auth/,
          /^\/api\/admin/,
          /^\/healthz/,
          /^\/upload/,
          /^\/proofs/,
        ],
        runtimeCaching: [
          {
            urlPattern: ({ url }) => url.pathname.startsWith("/uploads/"),
            handler: "CacheFirst",
            options: {
              cacheName: "product-images",
              expiration: {
                maxEntries: 200,
                maxAgeSeconds: 30 * 24 * 60 * 60,
              },
            },
          },
          {
            urlPattern: ({ url }) =>
              url.pathname.startsWith("/pos.v1.") ||
              url.pathname.startsWith("/auth") ||
              url.pathname.startsWith("/proofs/") ||
              url.pathname === "/healthz",
            handler: "NetworkOnly",
          },
        ],
      },
    }),
  ],
  resolve: { alias: { "@": path.resolve(__dirname, "./src") } },
  server: {
    proxy: {
      "/work/upload-attachment": {
        target: "http://localhost:8080",
        changeOrigin: true,
      },
      "/pos.v1.": "http://localhost:8080",
      "/auth": "http://localhost:8080",
      "/api/admin": "http://localhost:8080",
      "/upload": "http://localhost:8080",
      "/uploads": "http://localhost:8080",
      "/proofs": "http://localhost:8080",
      "/healthz": "http://localhost:8080",
    },
  },
});
