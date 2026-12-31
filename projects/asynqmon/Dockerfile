# renovate: datasource=github-releases depName=hibiken/asynqmon extractVersion=^v(?<version>.*)$
ARG VERSION=0.7.1

FROM alpine:3.21 AS source
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /src
RUN curl -fsSL "https://github.com/hibiken/asynqmon/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

FROM node:18-alpine AS frontend
WORKDIR /static
ENV NODE_OPTIONS=--openssl-legacy-provider

COPY --from=source /src/ui .
RUN yarn install --frozen-lockfile && yarn build

FROM golang:1.21-alpine AS backend
WORKDIR /build

COPY --from=source /src .
COPY --from=frontend /static/build ui/build

ENV CGO_ENABLED=0 GOOS=linux GOARCH=arm64
RUN go mod download \
    && go build -ldflags="-s -w" -o /asynqmon ./cmd/asynqmon

FROM scratch

COPY --from=source /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=backend /asynqmon /asynqmon

EXPOSE 8080
USER 65532:65532

ENTRYPOINT ["/asynqmon"]
