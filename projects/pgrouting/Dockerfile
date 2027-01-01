# renovate: datasource=docker depName=postgres versioning=semver
ARG VERSION=17.4

FROM postgres:19-bookworm

ENV POSTGIS_MAJOR=3

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      "postgresql-${PG_MAJOR}-postgis-${POSTGIS_MAJOR}" \
      "postgresql-${PG_MAJOR}-postgis-${POSTGIS_MAJOR}-scripts" \
      "postgresql-${PG_MAJOR}-pgrouting" \
      "postgresql-${PG_MAJOR}-pgrouting-scripts"; \
    rm -rf /var/lib/apt/lists/*; \
    printf 'CREATE EXTENSION IF NOT EXISTS postgis;\nCREATE EXTENSION IF NOT EXISTS pgrouting;\n' \
      > /docker-entrypoint-initdb.d/10_pgrouting.sql

# Note: Official postgres entrypoint starts as root solely to fix PGDATA permissions
# and immediately drops privileges to the unprivileged 'postgres' user via gosu.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD pg_isready -U "${POSTGRES_USER:-postgres}"
