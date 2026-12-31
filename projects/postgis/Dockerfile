# renovate: datasource=docker depName=postgres versioning=semver
ARG VERSION=17.4

FROM postgres:17-bookworm

ENV POSTGIS_MAJOR=3

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      "postgresql-${PG_MAJOR}-postgis-${POSTGIS_MAJOR}" \
      "postgresql-${PG_MAJOR}-postgis-${POSTGIS_MAJOR}-scripts"; \
    rm -rf /var/lib/apt/lists/*
