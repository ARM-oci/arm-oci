# renovate: datasource=github-releases depName=kubernetes-sigs/kustomize extractVersion=^kustomize/v(?<version>.*)$
ARG VERSION=5.8.3

FROM alpine:3.25 AS fetcher
ARG VERSION

RUN apk add --no-cache curl tar

WORKDIR /tmp/kustomize
RUN set -eux; \
    curl -fsSL -o kustomize.tar.gz \
      "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv${VERSION}/kustomize_v${VERSION}_linux_arm64.tar.gz"; \
    curl -fsSL -o checksums.txt \
      "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv${VERSION}/checksums.txt"; \
    grep "kustomize_v${VERSION}_linux_arm64.tar.gz" checksums.txt | awk '{print $1 "  kustomize.tar.gz"}' | sha256sum -c -; \
    tar -xzf kustomize.tar.gz; \
    chmod +x kustomize

FROM alpine:3.25

RUN apk add --no-cache ca-certificates git

COPY --from=fetcher /tmp/kustomize/kustomize /usr/local/bin/kustomize

USER 65532:65532
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/kustomize"]
CMD ["version"]
