# renovate: datasource=github-releases depName=citusdata/citus extractVersion=^v(?<version>.*)$
ARG VERSION=15.0.0

FROM postgres:17-bookworm AS builder
ARG VERSION

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      build-essential \
      libcurl4-openssl-dev \
      libkrb5-dev \
      liblz4-dev \
      libssl-dev \
      libzstd-dev \
      "postgresql-server-dev-${PG_MAJOR}"; \
    mkdir -p /src/citus; \
    curl -fsSL "https://github.com/citusdata/citus/archive/refs/tags/v${VERSION}.tar.gz" \
      | tar -xz --strip-components=1 -C /src/citus; \
    cd /src/citus; \
    ./configure; \
    make -j"$(nproc)"; \
    make install

FROM postgres:17-bookworm

COPY --from=builder /usr/lib/postgresql/17/lib/citus* /usr/lib/postgresql/17/lib/
COPY --from=builder /usr/share/postgresql/17/extension/citus* /usr/share/postgresql/17/extension/

RUN echo "shared_preload_libraries = 'citus'" >> /usr/share/postgresql/postgresql.conf.sample \
    && printf 'CREATE EXTENSION IF NOT EXISTS citus;\n' > /docker-entrypoint-initdb.d/001-create-citus-extension.sql

# Note: Official postgres entrypoint starts as root solely to fix PGDATA permissions
# and immediately drops privileges to the unprivileged 'postgres' user via gosu.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD pg_isready -U "${POSTGRES_USER:-postgres}"
