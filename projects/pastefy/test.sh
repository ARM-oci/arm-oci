#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint sh "$IMAGE" -c 'test "$(id -u)" = "1000" && java -version && test -f /usr/local/lib/backend.jar'
