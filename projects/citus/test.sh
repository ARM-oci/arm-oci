#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c 'postgres --version && ls /usr/share/postgresql/17/extension/citus.control && ls /usr/lib/postgresql/17/lib/citus.so'
