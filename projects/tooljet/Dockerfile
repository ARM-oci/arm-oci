# renovate: datasource=github-releases depName=ToolJet/ToolJet extractVersion=^v(?<version>.*)$
ARG VERSION=4.0.20-lts

FROM node:22-bookworm AS builder
ARG VERSION

ENV NODE_OPTIONS="--max-old-space-size=8096" \
    npm_config_engine_strict=false

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends git python3 make g++; \
    rm -rf /var/lib/apt/lists/*; \
    npm install -g npm@10.9.9 @nestjs/cli copyfiles

WORKDIR /app
RUN git clone --depth 1 --branch "v${VERSION}" https://github.com/ToolJet/ToolJet.git /app

RUN set -eux; \
    # ibm_db's postinstall script explicitly rejects linux/arm64; skip plugin install scripts during install
    npm --prefix plugins install --ignore-scripts; \
    NODE_ENV=production npm --prefix plugins run build; \
    npm --prefix plugins prune --production

RUN set -eux; \
    npm --prefix frontend install; \
    npm --prefix frontend run build --production; \
    npm --prefix frontend prune --production

RUN set -eux; \
    NODE_ENV=production npm --prefix server install --engine-strict=false; \
    node server/scripts/compress-templates.js; \
    NODE_ENV=production npm --prefix server run build; \
    npm --prefix cli ci --include=dev --engine-strict=false; \
    npm --prefix cli run build; \
    node packs/build-builtin.mjs --install

FROM node:22-bookworm-slim

ENV NODE_ENV=production \
    NODE_OPTIONS="--max-old-space-size=4096"

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates postgresql-client freetds-dev libxml2 tini; \
    rm -rf /var/lib/apt/lists/*

COPY --from=redis:8.4-bookworm /usr/local/bin/redis-server /usr/local/bin/redis-cli /usr/bin/

WORKDIR /app

COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/plugins/dist ./plugins/dist
COPY --from=builder /app/plugins/client.js ./plugins/client.js
COPY --from=builder /app/plugins/node_modules ./plugins/node_modules
COPY --from=builder /app/plugins/packages/common ./plugins/packages/common
COPY --from=builder /app/plugins/package.json ./plugins/package.json
COPY --from=builder /app/frontend/build ./frontend/build
COPY --from=builder /app/packages/widget-definitions ./packages/widget-definitions
COPY --from=builder /app/server/package.json ./server/package.json
COPY --from=builder /app/server/.version ./server/.version
COPY --from=builder /app/server/node_modules ./server/node_modules
COPY --from=builder /app/server/templates ./server/templates
COPY --from=builder /app/server/scripts ./server/scripts
COPY --from=builder /app/server/dist ./server/dist
COPY --from=builder /app/server/builtin-packs ./server/builtin-packs
COPY --from=builder /app/docker/ce-entrypoint.sh ./server/entrypoint.sh

RUN set -eux; \
    chmod +x ./server/entrypoint.sh; \
    mkdir -p /var/lib/redis /var/log/redis; \
    printf 'bind 127.0.0.1\nport 6379\nprotected-mode yes\ndaemonize yes\nlogfile /var/log/redis/redis.log\ndir /var/lib/redis\n' \
      > /app/redis.conf; \
    chown -R 1000:1000 /app /var/lib/redis /var/log/redis

ENV npm_config_cache=/home/node/.npm \
    HOME=/home/node

USER 1000:1000
RUN npm install dotenv@10.0.0 joi@17.13.8 && npm cache clean --force

EXPOSE 3000

ENTRYPOINT ["/usr/bin/tini", "-g", "--", "./server/entrypoint.sh"]
