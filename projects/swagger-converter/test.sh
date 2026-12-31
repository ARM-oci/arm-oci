#!/usr/bin/env bash
set -euo pipefail

IMAGE="$1"
echo "Testing ${IMAGE}..."
docker run --rm --entrypoint sh "$IMAGE" -c 'java -version && test -f /swagger-converter/jetty-runner.jar && test -f /swagger-converter/server.war'
