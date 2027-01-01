# renovate: datasource=github-releases depName=mattermost/mattermost extractVersion=^v(?<version>.*)$
ARG VERSION=11.11.6

FROM debian:bookworm-slim AS fetcher
ARG VERSION

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl tar; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    curl -fsSL -o /tmp/mattermost.tar.gz \
      "https://releases.mattermost.com/${VERSION}/mattermost-team-${VERSION}-linux-arm64.tar.gz"; \
    tar -xzf /tmp/mattermost.tar.gz -C / --no-same-owner; \
    rm -f /tmp/mattermost.tar.gz; \
    mkdir -p /mattermost/data /mattermost/logs /mattermost/config /mattermost/plugins /mattermost/client/plugins /mattermost/.postgresql; \
    chmod 700 /mattermost/.postgresql

FROM debian:bookworm-slim

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates tzdata; \
    rm -rf /var/lib/apt/lists/*; \
    groupadd -g 2000 mattermost; \
    useradd -u 2000 -g 2000 -d /mattermost -s /sbin/nologin mattermost

COPY --from=fetcher --chown=2000:2000 /mattermost /mattermost

ENV PATH="/mattermost/bin:${PATH}" \
    MM_SERVICESETTINGS_ENABLELOCALMODE="true" \
    MM_INSTALL_TYPE="docker"

USER 2000:2000
WORKDIR /mattermost

EXPOSE 8065 8067 8074

VOLUME ["/mattermost/data", "/mattermost/logs", "/mattermost/config", "/mattermost/plugins", "/mattermost/client/plugins"]

HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
  CMD ["/mattermost/bin/mmctl", "system", "status", "--local"]

CMD ["/mattermost/bin/mattermost"]
