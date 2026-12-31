# renovate: datasource=github-releases depName=stoplightio/spectral extractVersion=^v(?<version>.*)$
ARG VERSION=6.17.1

FROM alpine:3.25 AS fetcher
ARG VERSION

RUN apk add --no-cache curl

RUN curl -fsSL -o /usr/local/bin/spectral \
      "https://github.com/stoplightio/spectral/releases/download/v${VERSION}/spectral-alpine-arm64" \
    && chmod +x /usr/local/bin/spectral

FROM alpine:3.25

RUN apk add --no-cache ca-certificates libstdc++ libgcc

COPY --from=fetcher /usr/local/bin/spectral /usr/local/bin/spectral

USER 65532:65532
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/spectral"]
CMD ["--help"]
