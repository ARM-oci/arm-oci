#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c 'java -version && test -x /opt/druid/bin/start-nano-quickstart && ls /opt/druid/lib/druid-server-*.jar'
