#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint /bin/sh "$IMAGE" -c \
  'node --version && redis-server --version && test -f /app/server/dist/src/main.js && test -x /app/server/entrypoint.sh'
