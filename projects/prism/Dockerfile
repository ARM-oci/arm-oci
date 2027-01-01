# renovate: datasource=npm depName=@stoplight/prism-cli
ARG VERSION=5.16.0

FROM node:26-alpine
ARG VERSION

RUN set -eux; \
    apk add --no-cache tini; \
    npm install -g "@stoplight/prism-cli@${VERSION}"; \
    npm cache clean --force; \
    rm -rf /root/.npm /tmp/*

ENV NODE_ENV=production \
    SCARF_ANALYTICS=false \
    HOME=/tmp

USER 65532:65532
WORKDIR /workspace

EXPOSE 4010

ENTRYPOINT ["/sbin/tini", "--", "prism"]
CMD ["--help"]
