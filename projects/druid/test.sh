#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint bash "$IMAGE" -c 'test "$(id -u)" = "1000" && java -version && test -x /druid.sh && test -x /peon.sh && ls /opt/druid/lib/druid-server-*.jar'
