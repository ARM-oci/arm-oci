# renovate: datasource=github-tags depName=arunbandari/mongo-gui extractVersion=^v(?<version>.*)$
ARG VERSION=0.0.21

FROM alpine:3.21 AS source
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /app
RUN curl -fsSL "https://github.com/arunbandari/mongo-gui/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

FROM node:20-bookworm-slim
WORKDIR /app

COPY --from=source /app /app
RUN npm install --omit=dev && npm cache clean --force

EXPOSE 4321

ENTRYPOINT ["sh", "/app/entrypoint.sh"]
