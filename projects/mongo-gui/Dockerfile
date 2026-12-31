# renovate: datasource=github-tags depName=arunbandari/mongo-gui extractVersion=^v(?<version>.*)$
ARG VERSION=0.0.21

FROM alpine:3.21 AS source
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /app
RUN curl -fsSL "https://github.com/arunbandari/mongo-gui/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

FROM node:26-bookworm-slim
WORKDIR /app

COPY --from=source --chown=1000:1000 /app /app
RUN npm install --omit=dev \
    && npm cache clean --force \
    && chown -R 1000:1000 /app

USER 1000:1000
EXPOSE 4321

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:4321').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

ENTRYPOINT ["sh", "/app/entrypoint.sh"]
