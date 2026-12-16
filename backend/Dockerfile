# syntax=docker/dockerfile:1

FROM golang:1.27-alpine AS builder
WORKDIR /src

RUN apk add --no-cache ca-certificates tzdata

COPY go.mod go.sum ./
RUN go mod download

COPY cmd/ ./cmd/
COPY gen/ ./gen/
COPY internal/ ./internal/

RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/pos-server ./cmd/server

FROM alpine:3.21 AS runtime
RUN apk add --no-cache ca-certificates tzdata wget \
    && addgroup -S pos \
    && adduser -S -G pos -H -D pos \
    && mkdir -p /app/uploads/attachments /app/uploads/proofs \
    && chown -R pos:pos /app

WORKDIR /app
COPY --from=builder /out/pos-server /app/pos-server

USER pos:pos
ENV TZ=Asia/Jakarta
ENV PORT=8080

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1

ENTRYPOINT ["/app/pos-server"]
