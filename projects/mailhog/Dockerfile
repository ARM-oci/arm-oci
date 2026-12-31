# renovate: datasource=github-releases depName=mailhog/MailHog extractVersion=^v(?<version>.*)$
ARG VERSION=1.0.1

FROM golang:alpine AS builder
ARG VERSION

RUN apk add --no-cache git
ENV CGO_ENABLED=0 GOOS=linux GOARCH=arm64 GOTOOLCHAIN=auto
RUN go install "github.com/mailhog/MailHog@v${VERSION}"

FROM alpine:3.21

RUN apk add --no-cache ca-certificates \
    && adduser -D -u 1000 mailhog

COPY --from=builder /go/bin/MailHog /usr/local/bin/MailHog

USER mailhog
WORKDIR /home/mailhog

EXPOSE 1025 8025

ENTRYPOINT ["MailHog"]
