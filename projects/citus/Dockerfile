# renovate: datasource=github-releases depName=citusdata/citus extractVersion=^v(?<version>.*)$
ARG VERSION=15.0.0

FROM postgres:19-bookworm AS builder
ARG VERSION

ARG HLL_VERSION=2.21
ARG TOPN_VERSION=2.7.1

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
    mkdir -p /src/citus /src/hll /src/topn; \
    curl -fsSL "https://github.com/citusdata/citus/archive/refs/tags/v${VERSION}.tar.gz" \
      | tar -xz --strip-components=1 -C /src/citus; \
    cd /src/citus && ./configure && make -j"$(nproc)" && make install; \
    curl -fsSL "https://github.com/citusdata/postgresql-hll/archive/refs/tags/v${HLL_VERSION}.tar.gz" \
      | tar -xz --strip-components=1 -C /src/hll; \
    cd /src/hll && make -j"$(nproc)" && make install; \
    curl -fsSL "https://github.com/citusdata/postgresql-topn/archive/refs/tags/v${TOPN_VERSION}.tar.gz" \
      | tar -xz --strip-components=1 -C /src/topn; \
    cd /src/topn && make -j"$(nproc)" && make install

FROM postgres:19-bookworm

COPY --from=builder /usr/lib/postgresql/17/lib/citus* /usr/lib/postgresql/17/lib/
COPY --from=builder /usr/lib/postgresql/17/lib/hll* /usr/lib/postgresql/17/lib/
COPY --from=builder /usr/lib/postgresql/17/lib/topn* /usr/lib/postgresql/17/lib/
COPY --from=builder /usr/share/postgresql/17/extension/citus* /usr/share/postgresql/17/extension/
COPY --from=builder /usr/share/postgresql/17/extension/hll* /usr/share/postgresql/17/extension/
COPY --from=builder /usr/share/postgresql/17/extension/topn* /usr/share/postgresql/17/extension/

RUN echo "shared_preload_libraries = 'citus'" >> /usr/share/postgresql/postgresql.conf.sample \
    && printf 'CREATE EXTENSION IF NOT EXISTS citus;\n' > /docker-entrypoint-initdb.d/001-create-citus-extension.sql

# Note: Official postgres entrypoint starts as root solely to fix PGDATA permissions
# and immediately drops privileges to the unprivileged 'postgres' user via gosu.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD pg_isready -U "${POSTGRES_USER:-postgres}"
