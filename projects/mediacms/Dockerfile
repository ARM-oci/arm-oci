# renovate: datasource=github-releases depName=mediacms-io/mediacms extractVersion=^v(?<version>.*)$
ARG VERSION=9.10.3

FROM debian:trixie-slim AS bento4-builder

ARG BENTO4_VERSION=1.6.0-641
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      cmake \
      gcc \
      g++ \
      make; \
    mkdir -p /src/bento4 /home/mediacms.io/bento4/bin /home/mediacms.io/bento4/utils; \
    curl -fsSL "https://github.com/axiomatic-systems/Bento4/archive/refs/tags/v${BENTO4_VERSION}.tar.gz" \
      | tar -xz --strip-components=1 -C /src/bento4; \
    mkdir -p /src/bento4/cmakebuild; \
    cd /src/bento4/cmakebuild; \
    cmake -DCMAKE_BUILD_TYPE=Release ..; \
    make -j"$(nproc)"; \
    find /src/bento4/cmakebuild -maxdepth 1 -type f -executable -exec cp {} /home/mediacms.io/bento4/bin/ \;; \
    cp -r /src/bento4/Source/Python/utils/* /home/mediacms.io/bento4/utils/; \
    curl -fsSL -o /tmp/qt-faststart.c "https://raw.githubusercontent.com/FFmpeg/FFmpeg/n7.1/tools/qt-faststart.c"; \
    gcc -O2 -o /usr/local/bin/qt-faststart /tmp/qt-faststart.c; \
    chmod 755 /usr/local/bin/qt-faststart; \
    rm -rf /var/lib/apt/lists/* /tmp/qt-faststart.c

FROM alpine:3.21 AS source
ARG VERSION

RUN apk add --no-cache ca-certificates curl tar
WORKDIR /src
RUN curl -fsSL "https://github.com/mediacms-io/mediacms/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz --strip-components=1

FROM python:3.15-slim-trixie

SHELL ["/bin/bash", "-c"]

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    CELERY_APP='cms' \
    VIRTUAL_ENV=/home/mediacms.io
ENV PATH="${VIRTUAL_ENV}/bin:${PATH}"

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      supervisor \
      nginx \
      imagemagick \
      ffmpeg \
      procps \
      build-essential \
      pkg-config \
      zlib1g-dev \
      zlib1g \
      libxml2-dev \
      libxmlsec1-dev \
      libxmlsec1t64-openssl \
      libpq-dev; \
    ln -sf /usr/bin/ffmpeg /usr/local/bin/ffmpeg; \
    ln -sf /usr/bin/ffprobe /usr/local/bin/ffprobe; \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /home/mediacms.io/mediacms/logs \
    && python3 -m venv "${VIRTUAL_ENV}"

COPY --from=source /src/requirements.txt /src/requirements-dev.txt /tmp/

RUN pip install --no-cache-dir uv \
    && uv pip install --no-binary lxml --no-binary xmlsec -r /tmp/requirements.txt \
    && rm -f /tmp/requirements.txt /tmp/requirements-dev.txt \
    && apt-get purge -y --auto-remove \
         build-essential \
         pkg-config \
         libxml2-dev \
         libxmlsec1-dev \
         libpq-dev \
    && rm -rf /var/lib/apt/lists/*

COPY --from=bento4-builder /home/mediacms.io/bento4 /home/mediacms.io/bento4
COPY --from=bento4-builder /usr/local/bin/qt-faststart /usr/local/bin/qt-faststart
COPY --from=source /src /home/mediacms.io/mediacms

WORKDIR /home/mediacms.io/mediacms
RUN cp deploy/docker/policy.xml /etc/ImageMagick-7/policy.xml \
    && chmod +x ./deploy/docker/entrypoint.sh ./deploy/docker/start.sh

ENV ENABLE_UWSGI='yes' \
    ENABLE_NGINX='yes' \
    ENABLE_CELERY_BEAT='yes' \
    ENABLE_CELERY_SHORT='yes' \
    ENABLE_CELERY_LONG='yes' \
    ENABLE_MIGRATIONS='yes'

EXPOSE 9000 80

ENTRYPOINT ["./deploy/docker/entrypoint.sh"]
CMD ["./deploy/docker/start.sh"]
