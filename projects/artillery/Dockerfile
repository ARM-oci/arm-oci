# renovate: datasource=npm depName=artillery
ARG VERSION=2.0.34

FROM node:22-alpine
ARG VERSION

RUN set -eux; \
    apk add --no-cache tini; \
    npm install -g "artillery@${VERSION}"; \
    npm cache clean --force; \
    rm -rf /root/.npm /tmp/*

ENV NODE_ENV=production \
    ARTILLERY_DISABLE_TELEMETRY=true \
    HOME=/tmp

USER 65532:65532
WORKDIR /workspace

ENTRYPOINT ["/sbin/tini", "--", "artillery"]
CMD ["--help"]
