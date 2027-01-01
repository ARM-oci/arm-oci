# renovate: datasource=github-releases depName=apache/bookkeeper extractVersion=^release-(?<version>.*)$
ARG VERSION=4.18.1

FROM alpine:3.25 AS fetcher
ARG VERSION

RUN apk add --no-cache curl tar

WORKDIR /tmp/bk
RUN set -eux; \
    DISTRO_NAME="bookkeeper-server-${VERSION}-bin"; \
    DISTRO_URL="https://archive.apache.org/dist/bookkeeper/bookkeeper-${VERSION}/${DISTRO_NAME}.tar.gz"; \
    curl -fsSL -o "${DISTRO_NAME}.tar.gz" "${DISTRO_URL}"; \
    curl -fsSL -o "${DISTRO_NAME}.tar.gz.sha512" "${DISTRO_URL}.sha512"; \
    sha512sum -c "${DISTRO_NAME}.tar.gz.sha512"; \
    tar -xzf "${DISTRO_NAME}.tar.gz"; \
    mv "bookkeeper-server-${VERSION}" /opt/bookkeeper; \
    curl -fsSL "https://github.com/apache/bookkeeper/archive/refs/tags/release-${VERSION}.tar.gz" \
      | tar -xz --strip-components=2 -C /opt/bookkeeper "bookkeeper-release-${VERSION}/docker/scripts"; \
    mkdir -p /opt/bookkeeper/conf /opt/bookkeeper/logs /opt/bookkeeper/data; \
    chmod -R ug+rwx /opt/bookkeeper/conf /opt/bookkeeper/logs /opt/bookkeeper/data; \
    chmod -R a+rx /opt/bookkeeper/scripts /opt/bookkeeper/bin; \
    rm -rf /tmp/bk

FROM eclipse-temurin:25-jre-noble

ENV BOOKIE_PORT=3181 \
    BOOKIE_HTTP_PORT=8080 \
    BK_USER=bookkeeper \
    BK_HOME=/opt/bookkeeper \
    ZK_dataDir=/opt/bookkeeper/data/zookeeper/data \
    ZK_dataLogDir=/opt/bookkeeper/data/zookeeper/txlog \
    BK_DATA_DIR=/opt/bookkeeper/data \
    BK_journalDirectory=/opt/bookkeeper/data/journal \
    BK_ledgerDirectories=/opt/bookkeeper/data/ledgers \
    ZK_SHELL_HOME=/opt/bookkeeper/data

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates python3; \
    rm -rf /var/lib/apt/lists/*; \
    useradd -u 10000 -g 0 -d "${BK_HOME}" -M -s /bin/bash "${BK_USER}"

COPY --from=fetcher --chown=10000:0 /opt/bookkeeper /opt/bookkeeper

WORKDIR /opt/bookkeeper
USER 10000

EXPOSE 3181 8080

ENTRYPOINT ["/bin/bash", "/opt/bookkeeper/scripts/entrypoint.sh"]
CMD ["bookie"]

HEALTHCHECK --interval=10s --timeout=60s \
  CMD /bin/bash /opt/bookkeeper/scripts/healthcheck.sh
