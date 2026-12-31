# renovate: datasource=github-releases depName=apache/druid extractVersion=^druid-(?<version>.*)$
ARG VERSION=39.0.0

FROM alpine:3.21 AS fetcher
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /opt
RUN set -eux; \
    curl -fsSL "https://archive.apache.org/dist/druid/${VERSION}/apache-druid-${VERSION}-bin.tar.gz" \
      | tar -xz; \
    mv "apache-druid-${VERSION}" druid; \
    for f in druid.sh peon.sh deduplicate_jars.sh; do \
      curl -fsSL -o "/${f}" "https://raw.githubusercontent.com/apache/druid/druid-${VERSION}/distribution/docker/${f}"; \
      chmod 755 "/${f}"; \
    done

FROM eclipse-temurin:17-jre-jammy

ENV DRUID_HOME=/opt/druid
ENV PATH="${DRUID_HOME}/bin:${PATH}"

RUN groupadd -r -g 1000 druid \
    && useradd -r -u 1000 -g druid -d /opt/druid druid \
    && mkdir -p /opt/druid/var /opt/shared

COPY --from=fetcher /druid.sh /peon.sh /deduplicate_jars.sh /
COPY --from=fetcher --chown=1000:1000 /opt/druid /opt/druid

RUN /deduplicate_jars.sh /opt/druid \
    && chown -R 1000:1000 /opt/druid /opt/shared \
    && chmod 775 /opt/druid/var /opt/shared

USER 1000:1000
VOLUME /opt/druid/var
WORKDIR /opt/druid

EXPOSE 8081 8082 8083 8091 8200 8888

ENTRYPOINT ["/druid.sh"]
