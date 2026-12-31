#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint sh "$IMAGE" -c 'java -version && test -f /usr/local/lib/backend.jar'
