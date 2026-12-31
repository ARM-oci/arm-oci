#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint sh "$IMAGE" -c 'test "$(id -u)" = "1000" && node --version && test -f /app/entrypoint.sh && test -d /app/node_modules'
