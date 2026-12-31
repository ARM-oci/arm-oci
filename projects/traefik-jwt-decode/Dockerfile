# renovate: datasource=github-tags depName=SimonSchneider/traefik-jwt-decode
ARG VERSION=0.0.44

FROM golang:alpine AS builder
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /src
RUN curl -fsSL "https://github.com/SimonSchneider/traefik-jwt-decode/archive/refs/tags/${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

ENV CGO_ENABLED=0 GOOS=linux GOARCH=arm64 GOTOOLCHAIN=auto
RUN go build -ldflags="-s -w" -o /traefik-jwt-decode ./cmd

FROM scratch

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=builder /traefik-jwt-decode /traefik-jwt-decode

EXPOSE 8080
USER 65532:65532

ENTRYPOINT ["/traefik-jwt-decode"]
