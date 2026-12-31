#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint sh "$IMAGE" -c 'node --version && test -f /app/entrypoint.sh && test -d /app/node_modules'
