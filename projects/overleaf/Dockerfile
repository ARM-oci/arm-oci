# renovate: datasource=docker depName=sharelatex/sharelatex versioning=semver
ARG VERSION=6.4.2

FROM phusion/baseimage:noble-1.0.3

ENV TEXMFVAR=/var/lib/overleaf/tmp/texmf-var \
    DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      build-essential wget net-tools unzip time poppler-utils optipng nginx git \
      python3 python-is-python3 zlib1g-dev libpcre3-dev gettext-base libwww-perl \
      ca-certificates curl gnupg qpdf; \
    mkdir -p /etc/apt/keyrings; \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg; \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_24.x nodistro main" > /etc/apt/sources.list.d/nodesource.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends nodejs; \
    rm -rf /var/lib/apt/lists/* /etc/nginx/nginx.conf /etc/nginx/sites-enabled/default

ARG TEXLIVE_MIRROR=https://mirror.ox.ac.uk/sites/ctan.org/systems/texlive/tlnet
RUN set -eux; \
    mkdir /install-tl-unx; \
    curl -fsSL -o install-tl-unx.tar.gz "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz"; \
    curl -fsSL -o install-tl-unx.tar.gz.sha512 "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz.sha512"; \
    sha512sum -c install-tl-unx.tar.gz.sha512; \
    tar -xz -C /install-tl-unx --strip-components=1 -f install-tl-unx.tar.gz; \
    rm -f install-tl-unx.tar.gz install-tl-unx.tar.gz.sha512; \
    printf 'tlpdbopt_autobackup 0\ntlpdbopt_install_docfiles 0\ntlpdbopt_install_srcfiles 0\nselected_scheme scheme-basic\n' \
      >> /install-tl-unx/texlive.profile; \
    /install-tl-unx/install-tl -profile /install-tl-unx/texlive.profile -repository "${TEXLIVE_MIRROR}"; \
    "$(find /usr/local/texlive -name tlmgr)" path add; \
    tlmgr install --repository "${TEXLIVE_MIRROR}" latexmk texcount synctex etoolbox xetex; \
    tlmgr path add; \
    rm -rf /install-tl-unx

RUN set -eux; \
    adduser --system --group --home /overleaf --no-create-home overleaf; \
    mkdir -p /var/lib/overleaf/data/template_files /var/log/overleaf; \
    chown -R www-data:www-data /var/lib/overleaf /var/log/overleaf

WORKDIR /overleaf

ENV COREPACK_HOME=/opt/corepack
RUN set -eux; \
    git clone --depth 1 https://github.com/overleaf/overleaf.git /tmp/overleaf-src; \
    cp -a /tmp/overleaf-src/libraries /tmp/overleaf-src/services /tmp/overleaf-src/tools \
          /tmp/overleaf-src/.yarn /tmp/overleaf-src/package.json /tmp/overleaf-src/yarn.lock \
          /tmp/overleaf-src/.yarnrc.yml /tmp/overleaf-src/.pnp.register.mjs /overleaf/; \
    cp /tmp/overleaf-src/server-ce/genScript.js /tmp/overleaf-src/server-ce/services.js /overleaf/; \
    corepack enable && corepack install -g yarn@4.18.0; \
    COREPACK_ENABLE_NETWORK=0 node genScript install | bash; \
    node genScript compile | bash; \
    cp -a /tmp/overleaf-src/server-ce/runit/* /etc/service/; \
    mkdir -p /etc/overleaf /etc/nginx/templates /etc/nginx/sites-enabled /usr/local/share/latexmk; \
    cp /tmp/overleaf-src/server-ce/config/env.sh /etc/overleaf/env.sh; \
    cp /tmp/overleaf-src/server-ce/nginx/nginx.conf.template /etc/nginx/templates/nginx.conf.template; \
    cp /tmp/overleaf-src/server-ce/nginx/overleaf.conf /etc/nginx/sites-enabled/overleaf.conf; \
    cp /tmp/overleaf-src/server-ce/nginx/clsi-nginx.conf /etc/nginx/sites-enabled/clsi-nginx.conf; \
    cp /tmp/overleaf-src/server-ce/logrotate/overleaf /etc/logrotate.d/overleaf && chmod 644 /etc/logrotate.d/overleaf; \
    cp -a /tmp/overleaf-src/server-ce/cron /overleaf/cron; \
    cp /tmp/overleaf-src/server-ce/config/crontab-history /etc/cron.d/crontab-history && chmod 600 /etc/cron.d/crontab-history; \
    cp /tmp/overleaf-src/server-ce/config/crontab-deletion /etc/cron.d/crontab-deletion && chmod 600 /etc/cron.d/crontab-deletion; \
    cp -a /tmp/overleaf-src/server-ce/init_scripts/* /etc/my_init.d/; \
    cp -a /tmp/overleaf-src/server-ce/init_preshutdown_scripts/* /etc/my_init.pre_shutdown.d/; \
    cp /tmp/overleaf-src/server-ce/config/settings.js /etc/overleaf/settings.js; \
    cp /tmp/overleaf-src/server-ce/config/production.json /overleaf/services/history-v1/config/production.json; \
    cp /tmp/overleaf-src/server-ce/config/custom-environment-variables.json /overleaf/services/history-v1/config/custom-environment-variables.json; \
    cp /tmp/overleaf-src/server-ce/bin/grunt /usr/local/bin/grunt && chmod +x /usr/local/bin/grunt; \
    mkdir -p /overleaf/bin; \
    cp /tmp/overleaf-src/server-ce/bin/flush-history-queues /overleaf/bin/flush-history-queues && chmod +x /overleaf/bin/flush-history-queues; \
    cp /tmp/overleaf-src/server-ce/bin/force-history-resyncs /overleaf/bin/force-history-resyncs && chmod +x /overleaf/bin/force-history-resyncs; \
    cp /tmp/overleaf-src/server-ce/config/latexmkrc /usr/local/share/latexmk/LatexMk; \
    rm -rf /tmp/overleaf-src /root/.cache

ENV NODE_OPTIONS="--require /overleaf/.pnp.cjs --import /overleaf/.pnp.register.mjs" \
    SITE_MAINTENANCE_FILE="/etc/overleaf/site_status" \
    OVERLEAF_CONFIG="/etc/overleaf/settings.js" \
    WEB_API_USER="overleaf" \
    ADMIN_PRIVILEGE_AVAILABLE="true" \
    OVERLEAF_APP_NAME="Overleaf Community Edition" \
    OPTIMISE_PDF="true" \
    REQ_VALIDATION_MODE="enforce-log" \
    KILL_PROCESS_TIMEOUT=55 \
    KILL_ALL_PROCESSES_TIMEOUT=55 \
    GRACEFUL_SHUTDOWN_DELAY_SECONDS=1 \
    NODE_ENV="production" \
    LOG_LEVEL="info"

RUN touch "${SITE_MAINTENANCE_FILE}"

# Note: Phusion baseimage (/sbin/my_init) starts as root to supervise runit services
# (nginx, Overleaf Node services) which drop privileges to www-data / overleaf.
EXPOSE 80
ENTRYPOINT ["/sbin/my_init"]
