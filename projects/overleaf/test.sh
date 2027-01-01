#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint /bin/bash "$IMAGE" -c \
  'node --version && pdflatex --version | head -n 1 && nginx -v && test -f /etc/overleaf/settings.js'
