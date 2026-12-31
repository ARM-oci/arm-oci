# renovate: datasource=github-releases depName=apache/druid extractVersion=^druid-(?<version>.*)$
ARG VERSION=39.0.0

FROM alpine:3.21 AS fetcher
ARG VERSION

RUN apk add --no-cache curl tar
WORKDIR /opt
RUN curl -fsSL "https://archive.apache.org/dist/druid/${VERSION}/apache-druid-${VERSION}-bin.tar.gz" \
    | tar -xz \
    && mv "apache-druid-${VERSION}" druid

FROM eclipse-temurin:17-jre-jammy

ENV DRUID_HOME=/opt/druid
ENV PATH="${DRUID_HOME}/bin:${PATH}"

RUN groupadd -r -g 1000 druid \
    && useradd -r -u 1000 -g druid -d /opt/druid druid

COPY --from=fetcher --chown=1000:1000 /opt/druid /opt/druid

USER 1000:1000
WORKDIR /opt/druid

EXPOSE 8081 8082 8083 8091 8200 8888

ENTRYPOINT ["bin/start-nano-quickstart"]
