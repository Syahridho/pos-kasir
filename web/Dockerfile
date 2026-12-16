# syntax=docker/dockerfile:1

FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Nilai VITE_* ditanam langsung ke bundle JavaScript publik saat `npm run build` (build-time, bukan runtime).
# Jangan pernah meneruskan rahasia lewat ARG/ENV berawalan VITE_.
ARG VITE_GOOGLE_CLIENT_ID
ENV VITE_GOOGLE_CLIENT_ID=${VITE_GOOGLE_CLIENT_ID}
# Kosongkan VITE_API_URL agar browser memakai URL relatif (/auth, /pos.v1.) lewat proxy.
ENV VITE_API_URL=

RUN npm run build

FROM caddy:2.9-alpine AS runtime
COPY --from=builder /app/dist /srv
